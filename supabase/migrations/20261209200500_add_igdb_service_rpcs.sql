-- Hito 3: RPCs internas exclusivas de service_role para que las Edge Functions
-- accedan a la cache de IGDB en el esquema private sin exponer private en PostgREST.

create or replace function public._igdb_get_token()
returns table (access_token text, expires_at timestamptz)
language sql
security definer
set search_path = ''
as $$
  select t.access_token, t.expires_at
    from private.igdb_tokens t
   where t.id = 1;
$$;

create or replace function public._igdb_save_token(
  p_access_token text,
  p_expires_at timestamptz
)
returns void
language sql
security definer
set search_path = ''
as $$
  insert into private.igdb_tokens (id, access_token, expires_at, updated_at)
  values (1, p_access_token, p_expires_at, now())
  on conflict (id) do update
    set access_token = excluded.access_token,
        expires_at = excluded.expires_at,
        updated_at = now();
$$;

create or replace function public._igdb_get_platform_groups()
returns table (group_key text, platform_ids integer[], cached_at timestamptz)
language sql
security definer
set search_path = ''
as $$
  select g.group_key, g.platform_ids, g.cached_at
    from private.igdb_platform_groups g;
$$;

create or replace function public._igdb_save_platform_group(
  p_group_key text,
  p_platform_ids integer[]
)
returns void
language sql
security definer
set search_path = ''
as $$
  insert into private.igdb_platform_groups (group_key, platform_ids, cached_at)
  values (p_group_key, coalesce(p_platform_ids, '{}'::integer[]), now())
  on conflict (group_key) do update
    set platform_ids = excluded.platform_ids,
        cached_at = now();
$$;

create or replace function public._igdb_acquire_wait_ms()
returns integer
language sql
security definer
set search_path = ''
as $$
  select private.acquire_igdb_wait_ms();
$$;

revoke all on function public._igdb_get_token() from public, anon, authenticated;
revoke all on function public._igdb_save_token(text, timestamptz) from public, anon, authenticated;
revoke all on function public._igdb_get_platform_groups() from public, anon, authenticated;
revoke all on function public._igdb_save_platform_group(text, integer[]) from public, anon, authenticated;
revoke all on function public._igdb_acquire_wait_ms() from public, anon, authenticated;

grant execute on function public._igdb_get_token() to service_role;
grant execute on function public._igdb_save_token(text, timestamptz) to service_role;
grant execute on function public._igdb_get_platform_groups() to service_role;
grant execute on function public._igdb_save_platform_group(text, integer[]) to service_role;
grant execute on function public._igdb_acquire_wait_ms() to service_role;
