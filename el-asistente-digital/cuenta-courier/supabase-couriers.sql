-- Couriers y cuentas courier — El Asistente Digital
-- Proyecto Supabase: iogkqxlnejcrztwhntec (el-asistente-digital)
-- Correr en el SQL Editor del dashboard de Supabase.
-- Políticas anon/authenticated permisivas por orden de Jason:
-- "activa todos los permisos" (mismo patrón que citas/curriculos).

create table if not exists public.couriers (
  id bigint generated always as identity primary key,
  nombre text not null unique,
  sitio_web text,
  telefono text,
  whatsapp text,
  direccion text,
  tarifa_libra text,
  sucursales jsonb not null default '[]'::jsonb,
  notas text,
  creado_en timestamptz not null default now()
);

alter table public.couriers
  add column if not exists sucursales jsonb not null default '[]'::jsonb;

create table if not exists public.cuentas_courier (
  id bigint generated always as identity primary key,
  telefono text not null unique,
  nombre text not null,
  correo text not null,
  cedula text,
  datos jsonb not null default '{}'::jsonb,
  creado_en timestamptz not null default now(),
  actualizado_en timestamptz not null default now()
);
create index if not exists cuentas_courier_telefono_idx
  on public.cuentas_courier (telefono);

alter table public.couriers enable row level security;
alter table public.cuentas_courier enable row level security;

grant select, insert, update, delete on public.couriers to anon, authenticated;
grant select, insert, update, delete on public.cuentas_courier to anon, authenticated;
grant usage, select on sequence public.couriers_id_seq to anon, authenticated;
grant usage, select on sequence public.cuentas_courier_id_seq to anon, authenticated;

drop policy if exists "anon select couriers" on public.couriers;
create policy "anon select couriers" on public.couriers
  for select to anon using (true);
drop policy if exists "anon insert couriers" on public.couriers;
create policy "anon insert couriers" on public.couriers
  for insert to anon with check (true);
drop policy if exists "anon update couriers" on public.couriers;
create policy "anon update couriers" on public.couriers
  for update to anon using (true) with check (true);
drop policy if exists "anon delete couriers" on public.couriers;
create policy "anon delete couriers" on public.couriers
  for delete to anon using (true);

drop policy if exists "authenticated select couriers" on public.couriers;
create policy "authenticated select couriers" on public.couriers
  for select to authenticated using (true);
drop policy if exists "authenticated insert couriers" on public.couriers;
create policy "authenticated insert couriers" on public.couriers
  for insert to authenticated with check (true);
drop policy if exists "authenticated update couriers" on public.couriers;
create policy "authenticated update couriers" on public.couriers
  for update to authenticated using (true) with check (true);
drop policy if exists "authenticated delete couriers" on public.couriers;
create policy "authenticated delete couriers" on public.couriers
  for delete to authenticated using (true);

drop policy if exists "anon select cuentas_courier" on public.cuentas_courier;
create policy "anon select cuentas_courier" on public.cuentas_courier
  for select to anon using (true);
drop policy if exists "anon insert cuentas_courier" on public.cuentas_courier;
create policy "anon insert cuentas_courier" on public.cuentas_courier
  for insert to anon with check (true);
drop policy if exists "anon update cuentas_courier" on public.cuentas_courier;
create policy "anon update cuentas_courier" on public.cuentas_courier
  for update to anon using (true) with check (true);
drop policy if exists "anon delete cuentas_courier" on public.cuentas_courier;
create policy "anon delete cuentas_courier" on public.cuentas_courier
  for delete to anon using (true);

drop policy if exists "authenticated select cuentas_courier" on public.cuentas_courier;
create policy "authenticated select cuentas_courier" on public.cuentas_courier
  for select to authenticated using (true);
drop policy if exists "authenticated insert cuentas_courier" on public.cuentas_courier;
create policy "authenticated insert cuentas_courier" on public.cuentas_courier
  for insert to authenticated with check (true);
drop policy if exists "authenticated update cuentas_courier" on public.cuentas_courier;
create policy "authenticated update cuentas_courier" on public.cuentas_courier
  for update to authenticated using (true) with check (true);
drop policy if exists "authenticated delete cuentas_courier" on public.cuentas_courier;
create policy "authenticated delete cuentas_courier" on public.cuentas_courier
  for delete to authenticated using (true);

-- Foto opcional de la cédula del formulario: subir/actualizar/leer en la
-- carpeta cuentas-courier/ del bucket público imagenes.
drop policy if exists "anon subir fotos cuentas courier" on storage.objects;
create policy "anon subir fotos cuentas courier" on storage.objects
  for insert to anon
  with check (bucket_id = 'imagenes' and name like 'cuentas-courier/%');
drop policy if exists "anon actualizar fotos cuentas courier" on storage.objects;
create policy "anon actualizar fotos cuentas courier" on storage.objects
  for update to anon
  using (bucket_id = 'imagenes' and name like 'cuentas-courier/%')
  with check (bucket_id = 'imagenes' and name like 'cuentas-courier/%');
drop policy if exists "anon leer fotos cuentas courier" on storage.objects;
create policy "anon leer fotos cuentas courier" on storage.objects
  for select to anon
  using (bucket_id = 'imagenes' and name like 'cuentas-courier/%');
drop policy if exists "authenticated subir fotos cuentas courier" on storage.objects;
create policy "authenticated subir fotos cuentas courier" on storage.objects
  for insert to authenticated
  with check (bucket_id = 'imagenes' and name like 'cuentas-courier/%');
drop policy if exists "authenticated actualizar fotos cuentas courier" on storage.objects;
create policy "authenticated actualizar fotos cuentas courier" on storage.objects
  for update to authenticated
  using (bucket_id = 'imagenes' and name like 'cuentas-courier/%')
  with check (bucket_id = 'imagenes' and name like 'cuentas-courier/%');
drop policy if exists "authenticated leer fotos cuentas courier" on storage.objects;
create policy "authenticated leer fotos cuentas courier" on storage.objects
  for select to authenticated
  using (bucket_id = 'imagenes' and name like 'cuentas-courier/%');
