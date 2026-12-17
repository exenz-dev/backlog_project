-- Hito 4: Listas (RF-05, RF-07 a RF-10, RF-20)
-- Crea public.lists y public.list_entries con RLS estricto, creacion automatica
-- y proteccion de las 4 listas fijas, unicidad de nombre por usuario,
-- exclusividad Backlog/Jugando/Terminados garantizada en base de datos
-- y RPCs atomicas para mover entre exclusivas y reordenar listas.

create table public.lists (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references public.profiles (id) on delete cascade,
  name text not null,
  name_lower text generated always as (lower(btrim(name))) stored not null,
  kind text not null,
  is_public boolean not null default false,
  position integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint lists_name_length check (char_length(btrim(name)) between 1 and 60),
  constraint lists_kind_allowed check (
    kind in ('backlog', 'playing', 'finished', 'favorites', 'custom')
  ),
  constraint lists_position_non_negative check (position >= 0),
  constraint lists_owner_name_unique unique (owner_id, name_lower)
);

create unique index lists_owner_fixed_kind_unique
  on public.lists (owner_id, kind)
  where kind <> 'custom';

create index lists_owner_position_idx
  on public.lists (owner_id, position, created_at);

create index lists_public_owner_position_idx
  on public.lists (owner_id, position, created_at)
  where is_public = true;

create table public.list_entries (
  list_id uuid not null references public.lists (id) on delete cascade,
  game_id bigint not null references public.games (igdb_id) on delete cascade,
  added_at timestamptz not null default now(),
  position integer not null default 0,
  primary key (list_id, game_id),
  constraint list_entries_position_non_negative check (position >= 0)
);

create index list_entries_game_id_idx
  on public.list_entries (game_id);

create index list_entries_list_position_idx
  on public.list_entries (list_id, position, added_at desc);

-- Permisos explicitos y RLS
alter table public.lists enable row level security;
alter table public.list_entries enable row level security;

revoke all on public.lists from public;
grant select on public.lists to anon, authenticated;
grant insert, update, delete on public.lists to authenticated;
grant select, insert, update, delete on public.lists to service_role;

revoke all on public.list_entries from public;
grant select on public.list_entries to anon, authenticated;
grant insert, update, delete on public.list_entries to authenticated;
grant select, insert, update, delete on public.list_entries to service_role;

create policy "lists_select_own_or_public"
  on public.lists
  for select
  to anon, authenticated
  using (is_public = true or (select auth.uid()) = owner_id);

create policy "lists_insert_own_custom"
  on public.lists
  for insert
  to authenticated
  with check ((select auth.uid()) = owner_id and kind = 'custom');

create policy "lists_update_own"
  on public.lists
  for update
  to authenticated
  using ((select auth.uid()) = owner_id)
  with check ((select auth.uid()) = owner_id);

create policy "lists_delete_own_custom"
  on public.lists
  for delete
  to authenticated
  using ((select auth.uid()) = owner_id and kind = 'custom');

create policy "list_entries_select_own_or_public"
  on public.list_entries
  for select
  to anon, authenticated
  using (
    exists (
      select 1
      from public.lists l
      where l.id = list_id
        and (l.is_public = true or l.owner_id = (select auth.uid()))
    )
  );

create policy "list_entries_insert_own"
  on public.list_entries
  for insert
  to authenticated
  with check (
    exists (
      select 1
      from public.lists l
      where l.id = list_id
        and l.owner_id = (select auth.uid())
    )
  );

create policy "list_entries_update_own"
  on public.list_entries
  for update
  to authenticated
  using (
    exists (
      select 1
      from public.lists l
      where l.id = list_id
        and l.owner_id = (select auth.uid())
    )
  )
  with check (
    exists (
      select 1
      from public.lists l
      where l.id = list_id
        and l.owner_id = (select auth.uid())
    )
  );

create policy "list_entries_delete_own"
  on public.list_entries
  for delete
  to authenticated
  using (
    exists (
      select 1
      from public.lists l
      where l.id = list_id
        and l.owner_id = (select auth.uid())
    )
  );

-- Trigger updated_at en public.lists
create trigger lists_set_updated_at
  before update on public.lists
  for each row
  execute function private.set_updated_at();

-- Proteccion de listas fijas (RF-07): no se pueden borrar ni renombrar,
-- salvo borrado en cascada al eliminar la cuenta del usuario (RF-06).
create or replace function private.protect_fixed_lists()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  if tg_op = 'DELETE' then
    if old.kind <> 'custom'
       and exists (select 1 from public.profiles p where p.id = old.owner_id) then
      raise exception 'cannot_delete_fixed_list'
        using errcode = '42501',
              detail = 'No se pueden borrar las listas fijas.';
    end if;
    return old;
  end if;

  if tg_op = 'UPDATE' then
    new.name := btrim(new.name);
    if new.owner_id <> old.owner_id or new.kind <> old.kind then
      raise exception 'cannot_change_list_identity'
        using errcode = '42501',
              detail = 'No se puede cambiar el propietario ni el tipo de la lista.';
    end if;
    if old.kind <> 'custom' and new.name <> old.name then
      raise exception 'cannot_rename_fixed_list'
        using errcode = '42501',
              detail = 'No se pueden renombrar las listas fijas.';
    end if;
    return new;
  end if;

  return new;
end;
$$;

revoke all on function private.protect_fixed_lists() from public, anon, authenticated;
grant execute on function private.protect_fixed_lists() to authenticated, service_role;

create trigger lists_protect_fixed
  before update or delete on public.lists
  for each row
  execute function private.protect_fixed_lists();

-- Creacion automatica de las 4 listas fijas al crear un perfil (RF-07, RF-05)
create or replace function private.create_default_lists_for_profile()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.lists (owner_id, name, kind, is_public, position)
  values
    (new.id, 'Backlog', 'backlog', false, 0),
    (new.id, 'Jugando', 'playing', false, 1),
    (new.id, 'Terminados', 'finished', false, 2),
    (new.id, 'Favoritos', 'favorites', false, 3)
  on conflict do nothing;

  return new;
end;
$$;

revoke all on function private.create_default_lists_for_profile() from public, anon, authenticated;

create trigger on_profile_created_create_default_lists
  after insert on public.profiles
  for each row
  execute function private.create_default_lists_for_profile();

-- Backfill de las 4 listas fijas para perfiles ya existentes
insert into public.lists (owner_id, name, kind, is_public, position)
select p.id, defaults.name, defaults.kind, false, defaults.position
from public.profiles p
cross join (
  values
    ('Backlog', 'backlog', 0),
    ('Jugando', 'playing', 1),
    ('Terminados', 'finished', 2),
    ('Favoritos', 'favorites', 3)
) as defaults (name, kind, position)
on conflict do nothing;

-- Regla RF-10 garantizada en base de datos:
-- un juego solo puede estar a la vez en Backlog, Jugando o Terminados.
create or replace function private.enforce_exclusive_game_lists()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_owner_id uuid;
  v_kind text;
begin
  select l.owner_id, l.kind
    into v_owner_id, v_kind
    from public.lists l
   where l.id = new.list_id;

  if v_kind in ('backlog', 'playing', 'finished') then
    perform pg_advisory_xact_lock(
      hashtext(v_owner_id::text || ':' || new.game_id::text)
    );

    if exists (
      select 1
      from public.list_entries le
      join public.lists l on l.id = le.list_id
      where l.owner_id = v_owner_id
        and l.kind in ('backlog', 'playing', 'finished')
        and le.game_id = new.game_id
        and le.list_id <> new.list_id
    ) then
      raise exception 'exclusive_list_conflict'
        using errcode = '23505',
              detail = 'Un juego solo puede estar a la vez en Backlog, Jugando o Terminados.';
    end if;
  end if;

  return new;
end;
$$;

revoke all on function private.enforce_exclusive_game_lists() from public, anon, authenticated;

create trigger list_entries_enforce_exclusivity
  before insert or update on public.list_entries
  for each row
  execute function private.enforce_exclusive_game_lists();

-- RPC atomica para asignar o mover un juego a Backlog / Jugando / Terminados (RF-09, RF-10)
create or replace function public.set_game_exclusive_list(
  p_game_id bigint,
  p_target_list_id uuid
)
returns jsonb
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_target_kind text;
  v_prev_list_id uuid;
  v_prev_kind text;
begin
  if v_uid is null then
    raise exception 'unauthenticated' using errcode = '42501';
  end if;

  select l.kind
    into v_target_kind
    from public.lists l
   where l.id = p_target_list_id
     and l.owner_id = v_uid;

  if v_target_kind is null or v_target_kind not in ('backlog', 'playing', 'finished') then
    raise exception 'invalid_exclusive_list' using errcode = '22023';
  end if;

  perform pg_advisory_xact_lock(
    hashtext(v_uid::text || ':' || p_game_id::text)
  );

  select le.list_id, l.kind
    into v_prev_list_id, v_prev_kind
    from public.list_entries le
    join public.lists l on l.id = le.list_id
   where l.owner_id = v_uid
     and l.kind in ('backlog', 'playing', 'finished')
     and le.game_id = p_game_id
   limit 1;

  if v_prev_list_id is not null and v_prev_list_id <> p_target_list_id then
    delete from public.list_entries
     where list_id = v_prev_list_id
       and game_id = p_game_id;
  end if;

  insert into public.list_entries (list_id, game_id)
  values (p_target_list_id, p_game_id)
  on conflict (list_id, game_id) do nothing;

  return jsonb_build_object(
    'previous_list_id', v_prev_list_id,
    'previous_kind', v_prev_kind,
    'target_list_id', p_target_list_id,
    'target_kind', v_target_kind
  );
end;
$$;

revoke all on function public.set_game_exclusive_list(bigint, uuid) from public, anon;
grant execute on function public.set_game_exclusive_list(bigint, uuid) to authenticated;

-- RPC atomica para reordenar las listas del usuario actual (RF-05)
create or replace function public.reorder_my_lists(
  p_list_ids uuid[]
)
returns void
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
begin
  if v_uid is null then
    raise exception 'unauthenticated' using errcode = '42501';
  end if;

  update public.lists as l
     set position = ord.new_position
    from (
      select id, (ordinality - 1)::integer as new_position
      from unnest(p_list_ids) with ordinality as t(id, ordinality)
    ) as ord
   where l.id = ord.id
     and l.owner_id = v_uid;
end;
$$;

revoke all on function public.reorder_my_lists(uuid[]) from public, anon;
grant execute on function public.reorder_my_lists(uuid[]) to authenticated;
