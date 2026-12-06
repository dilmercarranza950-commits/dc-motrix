-- DC MOTRIX: tablas para promociones y configuración del taller
-- Ejecutar en Supabase SQL Editor con un usuario propietario del proyecto.

create table if not exists public.promotions (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text,
  discount_type text not null check (discount_type in ('percentage','fixed')),
  discount_value numeric(10,2) not null check (discount_value > 0),
  start_date date,
  end_date date,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint promotions_valid_dates check (start_date is null or end_date is null or end_date >= start_date),
  constraint promotions_valid_percentage check (discount_type <> 'percentage' or discount_value <= 100)
);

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

alter table public.promotions enable row level security;
alter table public.workshop_settings enable row level security;

drop policy if exists "Admins manage promotions" on public.promotions;
create policy "Admins manage promotions"
on public.promotions
for all
to authenticated
using (
  exists (
    select 1 from public.admin_users au
    where au.user_id = auth.uid() and au.is_active = true
  )
)
with check (
  exists (
    select 1 from public.admin_users au
    where au.user_id = auth.uid() and au.is_active = true
  )
);

drop policy if exists "Admins manage workshop settings" on public.workshop_settings;
create policy "Admins manage workshop settings"
on public.workshop_settings
for all
to authenticated
using (
  exists (
    select 1 from public.admin_users au
    where au.user_id = auth.uid() and au.is_active = true
  )
)
with check (
  exists (
    select 1 from public.admin_users au
    where au.user_id = auth.uid() and au.is_active = true
  )
);

grant select, insert, update, delete on public.promotions to authenticated;
grant select, insert, update, delete on public.workshop_settings to authenticated;
