-- Hito 5: Reseñas y moderación (RF-11 a RF-16, RF-19)
-- Crea public.blocks, public.reviews y public.reports con RLS estricto,
-- garantia en BD de RF-11 (solo crear reseña si el juego está en Terminados;
-- editar/borrar permitido después), bloqueo bilateral en profiles/lists/list_entries/reviews,
-- denuncias únicas por autor y objetivo (CU-08) y RPC para listar usuarios bloqueados propios.

create table public.blocks (
  blocker_id uuid not null references public.profiles (id) on delete cascade,
  blocked_id uuid not null references public.profiles (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (blocker_id, blocked_id),
  constraint blocks_no_self_block check (blocker_id <> blocked_id)
);

create index blocks_blocked_id_idx
  on public.blocks (blocked_id, blocker_id);

alter table public.blocks enable row level security;

revoke all on public.blocks from public;
grant select, insert, delete on public.blocks to authenticated;
grant select, insert, update, delete on public.blocks to service_role;

create policy "blocks_select_own"
  on public.blocks
  for select
  to authenticated
  using ((select auth.uid()) = blocker_id);

create policy "blocks_insert_own"
  on public.blocks
  for insert
  to authenticated
  with check ((select auth.uid()) = blocker_id and blocker_id <> blocked_id);

create policy "blocks_delete_own"
  on public.blocks
  for delete
  to authenticated
  using ((select auth.uid()) = blocker_id);

-- Comprobacion bilateral de bloqueo (RF-16): ninguno ve perfiles, listas ni reseñas del otro.
create or replace function private.is_blocked_between(
  p_user_a uuid,
  p_user_b uuid
)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select case
    when p_user_a is null or p_user_b is null or p_user_a = p_user_b then false
    else exists (
      select 1
      from public.blocks b
      where (b.blocker_id = p_user_a and b.blocked_id = p_user_b)
         or (b.blocker_id = p_user_b and b.blocked_id = p_user_a)
    )
  end;
$$;

grant usage on schema private to anon, authenticated;
revoke all on function private.is_blocked_between(uuid, uuid) from public;
grant execute on function private.is_blocked_between(uuid, uuid) to anon, authenticated, service_role;

-- Actualizar RLS de profiles, lists y list_entries para respetar bloqueos bilaterales (RF-16)
drop policy if exists "profiles_select_public" on public.profiles;
create policy "profiles_select_visible"
  on public.profiles
  for select
  to anon, authenticated
  using (
    (select auth.uid()) = id
    or not private.is_blocked_between((select auth.uid()), id)
  );

drop policy if exists "lists_select_own_or_public" on public.lists;
create policy "lists_select_visible"
  on public.lists
  for select
  to anon, authenticated
  using (
    (select auth.uid()) = owner_id
    or (
      is_public = true
      and not private.is_blocked_between((select auth.uid()), owner_id)
    )
  );

drop policy if exists "list_entries_select_own_or_public" on public.list_entries;
create policy "list_entries_select_visible"
  on public.list_entries
  for select
  to anon, authenticated
  using (
    exists (
      select 1
      from public.lists l
      where l.id = list_id
        and (
          l.owner_id = (select auth.uid())
          or (
            l.is_public = true
            and not private.is_blocked_between((select auth.uid()), l.owner_id)
          )
        )
    )
  );

-- RPC para que un usuario pueda ver y desbloquear las cuentas que ha bloqueado (Ajustes -> Usuarios bloqueados)
create or replace function public.get_my_blocked_users()
returns table (
  blocked_id uuid,
  username text,
  display_name text,
  avatar_url text,
  blocked_at timestamptz
)
language sql
stable
security definer
set search_path = ''
as $$
  select
    b.blocked_id,
    p.username,
    p.display_name,
    p.avatar_url,
    b.created_at as blocked_at
  from public.blocks b
  join public.profiles p on p.id = b.blocked_id
  where b.blocker_id = (select auth.uid())
  order by b.created_at desc;
$$;

revoke all on function public.get_my_blocked_users() from public, anon;
grant execute on function public.get_my_blocked_users() to authenticated;

-- Tabla public.reviews (RF-11 a RF-15)
create table public.reviews (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  game_id bigint not null references public.games (igdb_id) on delete cascade,
  rating numeric(2,1) not null,
  body text not null default '',
  has_spoilers boolean not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint reviews_rating_half_step check (
    rating >= 1.0 and rating <= 5.0 and (rating * 2) = trunc(rating * 2)
  ),
  constraint reviews_body_length check (char_length(body) <= 5000),
  constraint reviews_user_game_unique unique (user_id, game_id)
);

create index reviews_game_created_idx
  on public.reviews (game_id, created_at desc);

create index reviews_user_created_idx
  on public.reviews (user_id, created_at desc);

alter table public.reviews enable row level security;

revoke all on public.reviews from public;
grant select on public.reviews to anon, authenticated;
grant insert, update, delete on public.reviews to authenticated;
grant select, insert, update, delete on public.reviews to service_role;

create policy "reviews_select_visible"
  on public.reviews
  for select
  to anon, authenticated
  using (
    (select auth.uid()) = user_id
    or not private.is_blocked_between((select auth.uid()), user_id)
  );

create policy "reviews_insert_own"
  on public.reviews
  for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

create policy "reviews_update_own"
  on public.reviews
  for update
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "reviews_delete_own"
  on public.reviews
  for delete
  to authenticated
  using ((select auth.uid()) = user_id);

create trigger reviews_set_updated_at
  before update on public.reviews
  for each row
  execute function private.set_updated_at();

-- Regla RF-11 garantizada en base de datos:
-- solo se puede CREAR una reseña si el juego está en la lista Terminados del autor.
-- Editar o borrar la reseña sigue permitido después aunque salga de Terminados (RF-15).
create or replace function private.enforce_review_requires_finished()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not exists (
    select 1
    from public.list_entries le
    join public.lists l on l.id = le.list_id
    where l.owner_id = new.user_id
      and l.kind = 'finished'
      and le.game_id = new.game_id
  ) then
    raise exception 'game_not_finished'
      using errcode = '42501',
            detail = 'Solo se puede reseñar un juego que esté en la lista Terminados.';
  end if;

  new.body := btrim(coalesce(new.body, ''));
  return new;
end;
$$;

revoke all on function private.enforce_review_requires_finished() from public, anon, authenticated;

create trigger reviews_require_finished_on_insert
  before insert on public.reviews
  for each row
  execute function private.enforce_review_requires_finished();

create or replace function private.protect_review_identity()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  if new.user_id <> old.user_id or new.game_id <> old.game_id then
    raise exception 'cannot_change_review_identity'
      using errcode = '42501',
            detail = 'No se puede cambiar el autor ni el juego de una reseña.';
  end if;
  new.body := btrim(coalesce(new.body, ''));
  return new;
end;
$$;

revoke all on function private.protect_review_identity() from public, anon, authenticated;
grant execute on function private.protect_review_identity() to authenticated, service_role;

create trigger reviews_protect_identity_on_update
  before update on public.reviews
  for each row
  execute function private.protect_review_identity();

-- Tabla public.reports (RF-16, CU-08): el usuario solo inserta; revision desde panel de Supabase.
create table public.reports (
  id uuid primary key default gen_random_uuid(),
  reporter_id uuid not null references public.profiles (id) on delete cascade,
  review_id uuid references public.reviews (id) on delete cascade,
  profile_id uuid references public.profiles (id) on delete cascade,
  reason text not null,
  status text not null default 'pending',
  created_at timestamptz not null default now(),
  constraint reports_single_target check (
    (review_id is not null and profile_id is null)
    or (review_id is null and profile_id is not null)
  ),
  constraint reports_reason_length check (char_length(btrim(reason)) between 3 and 1000),
  constraint reports_status_allowed check (status in ('pending', 'reviewed', 'dismissed')),
  constraint reports_no_self_profile check (profile_id is null or profile_id <> reporter_id)
);

create unique index reports_unique_review_per_reporter
  on public.reports (reporter_id, review_id)
  where review_id is not null;

create unique index reports_unique_profile_per_reporter
  on public.reports (reporter_id, profile_id)
  where profile_id is not null;

create index reports_review_id_idx on public.reports (review_id) where review_id is not null;
create index reports_profile_id_idx on public.reports (profile_id) where profile_id is not null;

alter table public.reports enable row level security;

revoke all on public.reports from public;
grant insert on public.reports to authenticated;
grant select, insert, update, delete on public.reports to service_role;

create policy "reports_insert_own"
  on public.reports
  for insert
  to authenticated
  with check (
    (select auth.uid()) = reporter_id
    and status = 'pending'
  );

create or replace function private.validate_report_target()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_review_author uuid;
begin
  new.reason := btrim(coalesce(new.reason, ''));
  if new.review_id is not null then
    select r.user_id
      into v_review_author
      from public.reviews r
     where r.id = new.review_id;

    if v_review_author is null then
      raise exception 'report_target_not_found' using errcode = '23503';
    end if;
    if v_review_author = new.reporter_id then
      raise exception 'cannot_report_own_review'
        using errcode = '42501',
              detail = 'No puedes denunciar tu propia reseña.';
    end if;
  end if;
  return new;
end;
$$;

revoke all on function private.validate_report_target() from public, anon, authenticated;

create trigger reports_validate_target
  before insert on public.reports
  for each row
  execute function private.validate_report_target();
