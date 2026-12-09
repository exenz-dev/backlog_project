-- Permite a las Edge Functions (service_role) escribir en public.games (cache de IGDB)
-- manteniendo bloqueada la escritura para anon y authenticated.

grant select, insert, update, delete on public.games to service_role;
grant select, insert, update, delete on public.profiles to service_role;
