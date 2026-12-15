-- ============================================================
-- Venantor Barber Shop - Supabase PostgreSQL Schema
-- Jalankan script ini di Supabase Dashboard -> SQL Editor
-- ============================================================

-- 1. Tabel Kapster / Barber
create table if not exists public.barbers (
    id uuid primary key default gen_random_uuid(),
    name text not null,
    specialty text not null default 'Classic & Fade Cut',
    phone text,
    is_active boolean not null default true,
    rating numeric(2,1) not null default 5.0,
    created_at timestamptz not null default now()
);

-- 2. Tabel Layanan & Daftar Harga
create table if not exists public.services (
    id uuid primary key default gen_random_uuid(),
    name text not null,
    price integer not null,
    duration_minutes integer not null default 30,
    description text,
    is_active boolean not null default true,
    created_at timestamptz not null default now()
);

-- 3. Tabel Booking / Antrean & Transaksi
create table if not exists public.bookings (
    id uuid primary key default gen_random_uuid(),
    customer_name text not null,
    customer_phone text,
    barber_id uuid references public.barbers(id) on delete set null,
    service_id uuid references public.services(id) on delete set null,
    barber_name text not null,
    service_name text not null,
    booking_date text not null, -- format YYYY-MM-DD
    booking_time text not null, -- format HH:mm
    status text not null default 'pending' check (status in ('pending', 'in_progress', 'completed', 'cancelled')),
    total_price integer not null default 0,
    notes text,
    created_at timestamptz not null default now()
);

-- Index untuk query dashboard admin
create index if not exists idx_bookings_date on public.bookings(booking_date);
create index if not exists idx_bookings_status on public.bookings(status);

-- ============================================================
-- Row Level Security (RLS)
-- Catatan: Untuk demo/development, policy dibuka untuk anon key.
-- Untuk produksi, wajib aktifkan Supabase Auth & batasi role admin.
-- ============================================================
alter table public.barbers enable row level security;
alter table public.services enable row level security;
alter table public.bookings enable row level security;

create policy "Allow all access to barbers" on public.barbers for all using (true) with check (true);
create policy "Allow all access to services" on public.services for all using (true) with check (true);
create policy "Allow all access to bookings" on public.bookings for all using (true) with check (true);

-- ============================================================
-- Seed Data Awal (Opsional)
-- ============================================================
insert into public.barbers (name, specialty, phone, is_active, rating) values
('Rizky Pratama', 'Skin Fade & Beard Trim', '081234567890', true, 4.9),
('Dimas Saputra', 'Classic Pompadour & Taper', '081298765432', true, 4.8),
('Bagas Wijaya', 'Hair Coloring & Perm', '081355566677', false, 4.7);

insert into public.services (name, price, duration_minutes, description, is_active) values
('Gentleman Cut', 45000, 30, 'Potong rambut rapi + keramas + styling pomade', true),
('Skin Fade + Wash', 55000, 40, 'Gradasi fade presisi + hair wash & tonic', true),
('Beard Trim & Shave', 30000, 20, 'Rapikan jenggot & kumis dengan hot towel', true),
('Full Grooming Package', 75000, 60, 'Potong rambut, cukur jenggot, keramas, pijat kepala', true);

