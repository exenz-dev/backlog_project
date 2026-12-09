-- Hito 3: Buscador y ficha de juego (RF-17 a RF-19)
-- Tabla publica public.games (lectura publica, escritura solo desde Edge Functions)
-- y tablas internas en esquema private para token OAuth de Twitch,
-- mapa dinamico de plataformas de IGDB y control de ritmo (<= 4 req/s).

create table public.games (
  igdb_id bigint primary key,
  title text not null,
  cover_url text,
  summary text not null default '',
  platforms jsonb not null default '[]'::jsonb,
  genres text[] not null default '{}'::text[],
  developer text,
  release_date date,
  cached_at timestamptz not null default now()
);

create index games_title_lower_idx on public.games (lower(title));
create index games_cached_at_idx on public.games (cached_at desc);

alter table public.games enable row level security;

revoke all on public.games from public;
grant select on public.games to anon, authenticated;

create policy "games_select_public"
  on public.games
  for select
  to anon, authenticated
  using (true);

-- Cache interno del token OAuth de Twitch (solo accesible con service_role)
create table private.igdb_tokens (
  id smallint primary key default 1 check (id = 1),
  access_token text not null,
  expires_at timestamptz not null,
  updated_at timestamptz not null default now()
);

-- Cache dinamico de plataformas obtenidas desde /v4/platforms de IGDB
create table private.igdb_platform_groups (
  group_key text primary key check (group_key in ('pc', 'playstation', 'xbox', 'switch')),
  platform_ids integer[] not null default '{}'::integer[],
  cached_at timestamptz not null default now()
);

-- Control ligero de ritmo para respetar el limite de 4 peticiones/segundo a IGDB
create table private.igdb_rate_limit (
  id smallint primary key default 1 check (id = 1),
  next_allowed_at timestamptz not null default now()
);

insert into private.igdb_rate_limit (id, next_allowed_at)
values (1, now())
on conflict (id) do nothing;

create or replace function private.acquire_igdb_wait_ms()
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_now timestamptz := clock_timestamp();
  v_next timestamptz;
  v_wait_ms integer;
begin
  select next_allowed_at
    into v_next
    from private.igdb_rate_limit
   where id = 1
     for update;

  if v_next is null or v_next <= v_now then
    v_wait_ms := 0;
    update private.igdb_rate_limit
       set next_allowed_at = v_now + interval '260 milliseconds'
     where id = 1;
  else
    v_wait_ms := ceil(extract(epoch from (v_next - v_now)) * 1000)::integer;
    update private.igdb_rate_limit
       set next_allowed_at = v_next + interval '260 milliseconds'
     where id = 1;
  end if;

  return greatest(v_wait_ms, 0);
end;
$$;

revoke all on function private.acquire_igdb_wait_ms() from public, anon, authenticated;
grant execute on function private.acquire_igdb_wait_ms() to service_role;
