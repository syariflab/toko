
-- Marketplace multi-toko foundation for Loji Express.
create table if not exists public.stores (
 id uuid primary key default gen_random_uuid(), nama_toko text not null, slug text not null unique,
 deskripsi text not null default '', logo_url text, alamat text, latitude numeric(10,7), longitude numeric(10,7),
 whatsapp text, aktif boolean not null default true, timezone text not null default 'Asia/Jakarta',
 jadwal_aktif boolean not null default true, buka_sementara boolean not null default false, alasan_tutup text,
 created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
 constraint stores_latitude_range check (latitude is null or latitude between -90 and 90),
 constraint stores_longitude_range check (longitude is null or longitude between -180 and 180)
);
create table if not exists public.store_products (
 id uuid primary key default gen_random_uuid(), store_id uuid not null references public.stores(id) on delete restrict,
 product_id text not null references public.products(id) on delete restrict, harga numeric(12,2) not null check (harga>=0),
 stok integer not null default 0 check (stok>=0), aktif boolean not null default true,
 created_at timestamptz not null default now(), updated_at timestamptz not null default now(), unique(store_id,product_id)
);
create table if not exists public.store_operating_hours (
 id uuid primary key default gen_random_uuid(), store_id uuid not null references public.stores(id) on delete cascade,
 hari smallint not null check(hari between 0 and 6), jam_buka time, jam_tutup time, tutup boolean not null default false,
 created_at timestamptz not null default now(), updated_at timestamptz not null default now(), unique(store_id,hari),
 constraint operating_hours_valid check ((tutup and jam_buka is null and jam_tutup is null) or
 (not tutup and jam_buka is not null and jam_tutup is not null and jam_buka<>jam_tutup))
);
create table if not exists public.store_closures (
 id uuid primary key default gen_random_uuid(), store_id uuid not null references public.stores(id) on delete cascade,
 tanggal date not null, jam_mulai time, jam_selesai time, alasan text, tutup_sehari boolean not null default true,
 created_at timestamptz not null default now(),
 constraint store_closure_time_valid check ((tutup_sehari and jam_mulai is null and jam_selesai is null) or
 (not tutup_sehari and jam_mulai is not null and jam_selesai is not null and jam_mulai<>jam_selesai))
);
create table if not exists public.checkouts (
 id uuid primary key default gen_random_uuid(), nomor_checkout text not null unique, nama_pelanggan text not null,
 telepon_pelanggan text, alamat_pengiriman text not null, latitude numeric(10,7), longitude numeric(10,7),
 subtotal numeric(12,2) not null default 0 check(subtotal>=0), total_ongkir numeric(12,2) not null default 0 check(total_ongkir>=0),
 total numeric(12,2) not null default 0 check(total>=0), metode_pembayaran text not null default 'cod' check(metode_pembayaran='cod'),
 status text not null default 'menunggu' check(status in ('menunggu','diproses','menunggu_pengambilan','dalam_pengiriman','selesai','dibatalkan','bermasalah')),
 catatan text, created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
alter table public.orders add column if not exists checkout_id uuid references public.checkouts(id) on delete set null,
 add column if not exists store_id uuid references public.stores(id) on delete restrict,
 add column if not exists nama_toko_snapshot text, add column if not exists alamat_toko_snapshot text,
 add column if not exists store_latitude_snapshot numeric(10,7), add column if not exists store_longitude_snapshot numeric(10,7);
alter table public.order_items add column if not exists store_product_id uuid references public.store_products(id) on delete restrict,
 add column if not exists store_id uuid references public.stores(id) on delete restrict, add column if not exists nama_toko_snapshot text;
create table if not exists public.couriers (
 id uuid primary key default gen_random_uuid(), user_id uuid unique references auth.users(id) on delete set null,
 nama text not null, telepon text, aktif boolean not null default true, created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.delivery_tasks (
 id uuid primary key default gen_random_uuid(), checkout_id uuid not null unique references public.checkouts(id) on delete restrict,
 courier_id uuid references public.couriers(id) on delete set null,
 status text not null default 'menunggu' check(status in ('menunggu','ditugaskan','mengambil_barang','siap_diantar','dalam_pengiriman','terkirim','gagal','dibatalkan')),
 total_ongkir numeric(12,2) not null default 0 check(total_ongkir>=0), catatan text, assigned_at timestamptz,
 picked_up_at timestamptz, delivered_at timestamptz, created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.delivery_stops (
 id uuid primary key default gen_random_uuid(), delivery_task_id uuid not null references public.delivery_tasks(id) on delete cascade,
 store_id uuid references public.stores(id) on delete restrict, order_id uuid references public.orders(id) on delete restrict,
 tipe text not null check(tipe in ('toko','pelanggan')), urutan smallint not null check(urutan>0), nama_lokasi text not null,
 alamat text not null, latitude numeric(10,7), longitude numeric(10,7),
 status text not null default 'menunggu' check(status in ('menunggu','tiba','selesai','gagal')),
 catatan text, selesai_at timestamptz, created_at timestamptz not null default now(), unique(delivery_task_id,urutan)
);
create table if not exists public.payments (
 id uuid primary key default gen_random_uuid(), checkout_id uuid not null unique references public.checkouts(id) on delete restrict,
 metode text not null default 'cod' check(metode='cod'), jumlah_tagihan numeric(12,2) not null check(jumlah_tagihan>=0),
 jumlah_diterima numeric(12,2) not null default 0 check(jumlah_diterima>=0),
 status text not null default 'menunggu' check(status in ('menunggu','diterima_kurir','disetor','diverifikasi','selisih','gagal')),
 diterima_at timestamptz, disetor_at timestamptz, diverifikasi_at timestamptz, catatan text,
 created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.cash_transactions (
 id uuid primary key default gen_random_uuid(), payment_id uuid not null references public.payments(id) on delete restrict,
 courier_id uuid references public.couriers(id) on delete set null,
 tipe text not null check(tipe in ('diterima_dari_pelanggan','disetor_ke_admin','koreksi')),
 jumlah numeric(12,2) not null check(jumlah>0), referensi text, catatan text,
 dicatat_oleh uuid references auth.users(id) on delete set null, created_at timestamptz not null default now()
);
create table if not exists public.store_settlements (
 id uuid primary key default gen_random_uuid(), order_id uuid not null unique references public.orders(id) on delete restrict,
 store_id uuid not null references public.stores(id) on delete restrict,
 nilai_barang numeric(12,2) not null default 0 check(nilai_barang>=0), potongan numeric(12,2) not null default 0 check(potongan>=0),
 nilai_bersih numeric(12,2) not null default 0 check(nilai_bersih>=0),
 status text not null default 'belum_dibayar' check(status in ('belum_dibayar','diproses','dibayar','disengketakan')),
 dibayar_at timestamptz, catatan text, created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
insert into public.stores(nama_toko,slug,deskripsi,latitude,longitude,whatsapp,aktif,timezone,jadwal_aktif)
values('Toko Loji Express','loji-express','Toko awal Loji Express. Produk lama dipertahankan sebagai penawaran toko ini.',-6.5187284,107.2301741,'6285119818675',true,'Asia/Jakarta',false)
on conflict(slug) do nothing;
insert into public.store_products(store_id,product_id,harga,stok,aktif)
select s.id,p.id,p.harga,p.stok,p.aktif from public.stores s cross join public.products p where s.slug='loji-express'
on conflict(store_id,product_id) do nothing;
alter table public.stores enable row level security;
alter table public.store_products enable row level security;
alter table public.store_operating_hours enable row level security;
alter table public.store_closures enable row level security;
alter table public.checkouts enable row level security;
alter table public.couriers enable row level security;
alter table public.delivery_tasks enable row level security;
alter table public.delivery_stops enable row level security;
alter table public.payments enable row level security;
alter table public.cash_transactions enable row level security;
alter table public.store_settlements enable row level security;
create policy "Public can read active stores" on public.stores for select to anon,authenticated using(aktif=true);
create policy "Admins manage stores" on public.stores for all to authenticated using((select public.is_loji_admin())) with check((select public.is_loji_admin()));
create policy "Public can read active store offers" on public.store_products for select to anon,authenticated using(aktif=true and exists(select 1 from public.stores s where s.id=store_id and s.aktif=true));
create policy "Admins manage store offers" on public.store_products for all to authenticated using((select public.is_loji_admin())) with check((select public.is_loji_admin()));
create policy "Public can read operating hours of active stores" on public.store_operating_hours for select to anon,authenticated using(exists(select 1 from public.stores s where s.id=store_id and s.aktif=true));
create policy "Admins manage store operating hours" on public.store_operating_hours for all to authenticated using((select public.is_loji_admin())) with check((select public.is_loji_admin()));
create policy "Public can read scheduled closures of active stores" on public.store_closures for select to anon,authenticated using(exists(select 1 from public.stores s where s.id=store_id and s.aktif=true));
create policy "Admins manage store closures" on public.store_closures for all to authenticated using((select public.is_loji_admin())) with check((select public.is_loji_admin()));
create policy "Admins manage checkouts" on public.checkouts for all to authenticated using((select public.is_loji_admin())) with check((select public.is_loji_admin()));
create policy "Admins manage couriers" on public.couriers for all to authenticated using((select public.is_loji_admin())) with check((select public.is_loji_admin()));
create policy "Admins manage delivery tasks" on public.delivery_tasks for all to authenticated using((select public.is_loji_admin())) with check((select public.is_loji_admin()));
create policy "Admins manage delivery stops" on public.delivery_stops for all to authenticated using((select public.is_loji_admin())) with check((select public.is_loji_admin()));
create policy "Admins manage payments" on public.payments for all to authenticated using((select public.is_loji_admin())) with check((select public.is_loji_admin()));
create policy "Admins manage cash transactions" on public.cash_transactions for all to authenticated using((select public.is_loji_admin())) with check((select public.is_loji_admin()));
create policy "Admins manage store settlements" on public.store_settlements for all to authenticated using((select public.is_loji_admin())) with check((select public.is_loji_admin()));
grant select on public.stores,public.store_products,public.store_operating_hours,public.store_closures to anon,authenticated;
grant all on public.stores,public.store_products,public.store_operating_hours,public.store_closures,public.checkouts,public.couriers,public.delivery_tasks,public.delivery_stops,public.payments,public.cash_transactions,public.store_settlements to authenticated;
comment on table public.stores is 'Toko mitra yang menawarkan produk di marketplace Loji Express.';
comment on table public.store_products is 'Penawaran produk per toko; harga dan stok dikelola terpisah dari katalog produk.';
comment on table public.store_operating_hours is 'Jadwal operasional mingguan per toko; hari menggunakan 0=Minggu sampai 6=Sabtu.';
comment on table public.store_closures is 'Penutupan khusus atau jam operasional khusus berdasarkan tanggal.';
comment on table public.checkouts is 'Transaksi induk pelanggan yang dapat memiliki beberapa pesanan toko.';
comment on table public.delivery_tasks is 'Satu tugas pengiriman terpusat Loji Express untuk satu checkout.';
comment on table public.store_settlements is 'Catatan penyelesaian pembayaran bersih per pesanan toko.';
