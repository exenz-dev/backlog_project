-- Hito 6: Feedback (RF-22 a RF-24, CU-09)
-- Crea public.feedback con RLS de solo insercion para usuarios autenticados
-- e indice (user_id, created_at desc) para el limite de 5 envios/dia en send-feedback.

create table public.feedback (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  type text not null,
  description text not null,
  app_version text not null default '',
  os text not null default '',
  device text not null default '',
  status text not null default 'new',
  created_at timestamptz not null default now(),
  constraint feedback_type_allowed check (type in ('bug', 'suggestion')),
  constraint feedback_description_length check (
    char_length(btrim(description)) between 1 and 2000
  ),
  constraint feedback_status_allowed check (
    status in ('new', 'reviewed', 'resolved', 'dismissed')
  )
);

create index feedback_user_created_idx
  on public.feedback (user_id, created_at desc);

alter table public.feedback enable row level security;

revoke all on public.feedback from public;
grant insert on public.feedback to authenticated;
grant select, insert, update, delete on public.feedback to service_role;

create policy "feedback_insert_own"
  on public.feedback
  for insert
  to authenticated
  with check (
    (select auth.uid()) = user_id
    and status = 'new'
  );
