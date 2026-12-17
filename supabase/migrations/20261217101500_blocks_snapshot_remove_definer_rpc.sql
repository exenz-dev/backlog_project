-- Elimina la RPC SECURITY DEFINER en public guardando el @nombre/nombre en public.blocks
-- mediante trigger interno, para listar y desbloquear usuarios propios bajo RLS puro.

drop function if exists public.get_my_blocked_users();

alter table public.blocks
  add column if not exists blocked_username text not null default '',
  add column if not exists blocked_display_name text not null default '';

create or replace function private.populate_block_snapshot()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_username text;
  v_display_name text;
begin
  select p.username, p.display_name
    into v_username, v_display_name
    from public.profiles p
   where p.id = new.blocked_id;

  if v_username is null then
    raise exception 'blocked_profile_not_found' using errcode = '23503';
  end if;

  new.blocked_username := v_username;
  new.blocked_display_name := coalesce(v_display_name, '');
  return new;
end;
$$;

revoke all on function private.populate_block_snapshot() from public, anon, authenticated;

drop trigger if exists blocks_populate_snapshot on public.blocks;
create trigger blocks_populate_snapshot
  before insert on public.blocks
  for each row
  execute function private.populate_block_snapshot();
