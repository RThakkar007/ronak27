-- ClearNest Home Services — Initial PostgreSQL / Supabase Migration
-- Includes atomic double-booking prevention, idempotent webhook tracking,
-- RLS boundaries, and live tracking cleanup on arrival.

create extension if not exists "pgcrypto";

create table if not exists public.cities (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  state text not null,
  active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.service_areas (
  id uuid primary key default gen_random_uuid(),
  city_id uuid not null references public.cities(id) on delete cascade,
  neighborhood text not null,
  pincode text not null unique,
  active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.services (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique,
  title text not null,
  price_inr integer not null check (price_inr >= 0),
  duration_minutes integer not null check (duration_minutes > 0),
  inclusions text[] not null default '{}',
  active boolean not null default true,
  updated_at timestamptz not null default now()
);

create table if not exists public.professionals (
  id uuid primary key default gen_random_uuid(),
  user_id uuid unique,
  full_name text not null,
  phone text,
  active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.blocked_slots (
  id uuid primary key default gen_random_uuid(),
  service_date date not null,
  slot_label text not null,
  reason text,
  created_at timestamptz not null default now(),
  unique (service_date, slot_label)
);

create table if not exists public.bookings (
  id uuid primary key default gen_random_uuid(),
  booking_ref text not null unique,
  customer_user_id uuid,
  customer_name text not null,
  customer_phone text not null,
  address_line text not null,
  pincode text not null references public.service_areas(pincode),
  service_id uuid not null references public.services(id),
  professional_id uuid references public.professionals(id),
  service_date date not null,
  slot_label text not null,
  total_price_inr integer not null,
  payment_mode text not null check (payment_mode in ('razorpay', 'pay_on_service')),
  payment_status text not null default 'pending' check (payment_status in ('pending', 'paid', 'refunded', 'failed')),
  status text not null default 'confirmed' check (status in ('confirmed', 'on_the_way', 'arrived', 'completed', 'cancelled')),
  pro_lat double precision,
  pro_lng double precision,
  tracking_active boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Atomic double-booking prevention: only one active (non-cancelled) booking per slot
create unique index if not exists idx_bookings_unique_active_slot
  on public.bookings (service_date, slot_label)
  where status <> 'cancelled';

-- Idempotent webhook event log (prevents duplicate Razorpay webhook processing)
create table if not exists public.webhook_events (
  event_id text primary key,
  provider text not null,
  payload jsonb not null,
  processed_at timestamptz not null default now()
);

-- Stop tracking automatically when a booking reaches arrived/completed/cancelled
create or replace function public.clear_tracking_on_arrival()
returns trigger as $$
begin
  if new.status in ('arrived', 'completed', 'cancelled') then
    new.tracking_active := false;
    new.pro_lat := null;
    new.pro_lng := null;
  end if;
  new.updated_at := now();
  return new;
end;
$$ language plpgsql;

drop trigger if exists trg_clear_tracking_on_arrival on public.bookings;
create trigger trg_clear_tracking_on_arrival
  before update on public.bookings
  for each row execute function public.clear_tracking_on_arrival();

-- Row-Level Security
alter table public.cities enable row level security;
alter table public.service_areas enable row level security;
alter table public.services enable row level security;
alter table public.professionals enable row level security;
alter table public.blocked_slots enable row level security;
alter table public.bookings enable row level security;
alter table public.webhook_events enable row level security;

-- Public read access for storefront catalog & coverage
create policy "Public can read active cities" on public.cities for select using (active = true);
create policy "Public can read active service areas" on public.service_areas for select using (active = true);
create policy "Public can read active services" on public.services for select using (active = true);

-- Customer can only read their own bookings
create policy "Customers read own bookings" on public.bookings
  for select using (auth.uid() = customer_user_id);
