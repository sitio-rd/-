-- Currículos — El Asistente Digital
-- Proyecto Supabase: iogkqxlnejcrztwhntec (el-asistente-digital)
-- Correr en el SQL Editor del dashboard de Supabase (una sola vez).
-- Crea la tabla curriculos con políticas anon permisivas (orden de Jason:
-- "activa todos los permisos", mismo patrón que citas) y permite subir
-- las fotos del formulario al bucket público "imagenes", carpeta curriculos/.

create table if not exists public.curriculos (
  id bigint generated always as identity primary key,
  telefono text not null,
  nombre text not null,
  correo text not null,
  datos jsonb not null default '{}'::jsonb,
  foto_cedula_frente text,
  foto_cedula_detras text,
  foto_curriculo text,
  foto_licencia_frente text,
  creado_en timestamptz not null default now(),
  actualizado_en timestamptz not null default now()
);
create index if not exists curriculos_telefono_idx on public.curriculos (telefono);

alter table public.curriculos enable row level security;

drop policy if exists "anon insert curriculos" on public.curriculos;
create policy "anon insert curriculos" on public.curriculos
  for insert to anon with check (true);
drop policy if exists "anon select curriculos" on public.curriculos;
create policy "anon select curriculos" on public.curriculos
  for select to anon using (true);
drop policy if exists "anon update curriculos" on public.curriculos;
create policy "anon update curriculos" on public.curriculos
  for update to anon using (true) with check (true);
drop policy if exists "anon delete curriculos" on public.curriculos;
create policy "anon delete curriculos" on public.curriculos
  for delete to anon using (true);

-- Fotos del formulario: subir y leer en la carpeta curriculos/ del bucket imagenes.
drop policy if exists "anon subir fotos curriculos" on storage.objects;
create policy "anon subir fotos curriculos" on storage.objects
  for insert to anon
  with check (bucket_id = 'imagenes' and name like 'curriculos/%');
drop policy if exists "anon actualizar fotos curriculos" on storage.objects;
create policy "anon actualizar fotos curriculos" on storage.objects
  for update to anon
  using (bucket_id = 'imagenes' and name like 'curriculos/%')
  with check (bucket_id = 'imagenes' and name like 'curriculos/%');
drop policy if exists "anon leer fotos curriculos" on storage.objects;
create policy "anon leer fotos curriculos" on storage.objects
  for select to anon
  using (bucket_id = 'imagenes' and name like 'curriculos/%');


-- Actualización 2026-12-11: foto opcional de la licencia de conducir
-- (solo parte delantera). Para bases ya creadas, correr esta línea en el
-- SQL Editor del dashboard de Supabase.
alter table public.curriculos
  add column if not exists foto_licencia_frente text;

-- Rellena la columna desde el respaldo en datos, por si algún cliente
-- envió la foto antes de crearse la columna.
update public.curriculos
   set foto_licencia_frente = datos->>'fotoLicenciaFrente'
 where foto_licencia_frente is null
   and coalesce(datos->>'fotoLicenciaFrente', '') <> '';
