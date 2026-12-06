-- DC MOTRIX: tabla para configuración del taller.
-- La tabla public.promotions ya existía en Supabase y se reutiliza con sus columnas actuales.

create table if not exists public.workshop_settings (
  id boolean primary key default true check (id is true),
  business_name text not null default 'DC MOTRIX',
  slogan text,
  phone text,
  whatsapp text,
  email text,
  address text,
  reference text,
  opening_hours text,
  emergency_hours text,
  mobile_service text,
  payment_methods text[] not null default '{}',
  updated_at timestamptz not null default now()
);

alter table public.workshop_settings enable row level security;

drop policy if exists "Admins manage workshop settings" on public.workshop_settings;
create policy "Admins manage workshop settings"
on public.workshop_settings
for all
to authenticated
using (
  exists (
    select 1 from public.admin_users au
    where au.user_id = (select auth.uid()) and au.is_active = true
  )
)
with check (
  exists (
    select 1 from public.admin_users au
    where au.user_id = (select auth.uid()) and au.is_active = true
  )
);

grant select, insert, update, delete on public.workshop_settings to authenticated;
