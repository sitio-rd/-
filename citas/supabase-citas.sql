-- Citas para el CV — El Asistente Digital
-- Proyecto Supabase: rgqsiogdccmtqswbuvch
-- Correr en el SQL Editor del dashboard de Supabase.
-- Crea las tablas, RLS con politicas para la pagina publica (anon),
-- un indice unico anti doble-reserva y horarios ocupados de ejemplo.

create table if not exists public.citas (
  id bigint generated always as identity primary key,
  telefono text not null,
  nombre text not null,
  fecha date not null,
  hora_inicio time not null,
  hora_fin time not null,
  servicio text not null default 'CV con Jason',
  estado text not null default 'confirmada',
  creado_en timestamptz not null default now()
);
create index if not exists citas_telefono_idx on public.citas (telefono);
create index if not exists citas_fecha_idx on public.citas (fecha);
create unique index if not exists citas_slot_unico
  on public.citas (fecha, hora_inicio) where estado = 'confirmada';

create table if not exists public.bloqueos (
  id bigint generated always as identity primary key,
  fecha date not null,
  hora_inicio time not null,
  hora_fin time not null,
  motivo text not null default 'Ocupado',
  creado_en timestamptz not null default now()
);
create index if not exists bloqueos_fecha_idx on public.bloqueos (fecha);

alter table public.citas enable row level security;
alter table public.bloqueos enable row level security;

drop policy if exists "anon insert citas" on public.citas;
create policy "anon insert citas" on public.citas
  for insert to anon with check (true);
drop policy if exists "anon select citas" on public.citas;
create policy "anon select citas" on public.citas
  for select to anon using (true);
drop policy if exists "anon select bloqueos" on public.bloqueos;
create policy "anon select bloqueos" on public.bloqueos
  for select to anon using (true);

-- Semilla: varios horarios ocupados en los proximos 12 dias habiles,
-- para que la agenda se vea realista (2-3 por dia, patron fijo).
do $$
declare
  offs int;
  d date;
  slots time[] := array['08:00'::time,'09:30'::time,'11:00'::time,'12:30'::time,'14:00'::time,'15:30'::time,'17:00'::time];
  i int;
begin
  for offs in 1..12 loop
    d := current_date + offs;
    if extract(dow from d) in (0,6) then continue; end if;
    for i in 1..7 loop
      if (offs + i) % 3 = 0 then
        insert into public.bloqueos (fecha, hora_inicio, hora_fin, motivo)
        values (d, slots[i], slots[i] + interval '90 minutes', 'Ocupado');
      end if;
    end loop;
  end loop;
end $$;
