-- Hito 7: Pulido y RGPD (RNF-07, RNF-08)
-- Registra la fecha de consentimiento explicito de privacidad en public.profiles.

alter table public.profiles
  add column if not exists privacy_consent_at timestamptz;

create or replace function private.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_username text;
  v_display_name text;
  v_consent_at timestamptz;
begin
  v_username := btrim(coalesce(new.raw_user_meta_data ->> 'username', ''));
  if v_username !~ '^[A-Za-z0-9_]{3,20}$' then
    raise exception 'invalid_username'
      using errcode = '22023',
            detail = 'El @nombre debe tener entre 3 y 20 caracteres (letras, numeros y guion bajo).';
  end if;

  v_display_name := btrim(coalesce(new.raw_user_meta_data ->> 'display_name', ''));
  if v_display_name = '' then
    v_display_name := v_username;
  end if;

  if lower(coalesce(new.raw_user_meta_data ->> 'privacy_consent', '')) = 'true' then
    v_consent_at := now();
  else
    v_consent_at := null;
  end if;

  insert into public.profiles (id, username, display_name, privacy_consent_at)
  values (new.id, v_username, left(v_display_name, 50), v_consent_at);

  return new;
end;
$$;

revoke all on function private.handle_new_user() from public, anon, authenticated;
