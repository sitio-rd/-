-- Evaluaciones ATS — El Asistente Digital
-- Proyecto Supabase: iogkqxlnejcrztwhntec (el-asistente-digital)
-- Correr en el SQL Editor del dashboard de Supabase (una sola vez).
-- Crea la tabla evaluaciones_ats con políticas anon permisivas, mismo
-- patrón que curriculos, más los grants que necesita el rol anon.
--
-- Flujo: la página ATS inserta la evaluación (estado pendiente), el
-- vigilante cada 5 segundos despierta a Muse, Muse escribe las
-- recomendaciones y marca estado lista, y la página las muestra.

create table if not exists public.evaluaciones_ats (
  id bigint generated always as identity primary key,
  puesto text not null,
  porcentaje int not null,
  nivel text not null,
  desglose jsonb not null default '{}'::jsonb,
  texto_cv text not null,
  recomendaciones jsonb,
  estado text not null default 'pendiente',
  creado_en timestamptz not null default now(),
  actualizado_en timestamptz not null default now()
);
create index if not exists evaluaciones_ats_estado_idx
  on public.evaluaciones_ats (estado, creado_en);

alter table public.evaluaciones_ats enable row level security;

grant select, insert, update, delete on public.evaluaciones_ats to anon;
grant usage, select on sequence public.evaluaciones_ats_id_seq to anon;

drop policy if exists "anon insert evaluaciones_ats" on public.evaluaciones_ats;
create policy "anon insert evaluaciones_ats" on public.evaluaciones_ats
  for insert to anon with check (true);
drop policy if exists "anon select evaluaciones_ats" on public.evaluaciones_ats;
create policy "anon select evaluaciones_ats" on public.evaluaciones_ats
  for select to anon using (true);
drop policy if exists "anon update evaluaciones_ats" on public.evaluaciones_ats;
create policy "anon update evaluaciones_ats" on public.evaluaciones_ats
  for update to anon using (true) with check (true);
drop policy if exists "anon delete evaluaciones_ats" on public.evaluaciones_ats;
create policy "anon delete evaluaciones_ats" on public.evaluaciones_ats
  for delete to anon using (true);

-- Captura de posible cliente (ampliación de Jason, 2026-12-12).
-- Al escribir las recomendaciones, el trabajador extrae del texto del
-- currículum el nombre y el teléfono si aparecen y los guarda aquí.
-- El seguimiento a las 24 horas está diseñado pero NO activado:
-- faltan decisiones de Jason (permiso en la página vs número tomado
-- del CV, y levantar el alcance solo-Jason del vigilante).

create table if not exists public.personas_evaluadas (
  id bigint generated always as identity primary key,
  evaluacion_id bigint references public.evaluaciones_ats(id) on delete set null,
  nombre text,
  telefono text,
  puesto text,
  porcentaje int,
  evaluado_en timestamptz not null default now(),
  contacto_whatsapp_en timestamptz,
  seguimiento_enviado_en timestamptz,
  estado text not null default 'sin_contacto'
);
create index if not exists personas_evaluadas_telefono_idx
  on public.personas_evaluadas (telefono);
create index if not exists personas_evaluadas_estado_idx
  on public.personas_evaluadas (estado, evaluado_en);

alter table public.personas_evaluadas enable row level security;

grant select, insert, update, delete on public.personas_evaluadas to anon;
grant usage, select on sequence public.personas_evaluadas_id_seq to anon;

drop policy if exists "anon insert personas_evaluadas" on public.personas_evaluadas;
create policy "anon insert personas_evaluadas" on public.personas_evaluadas
  for insert to anon with check (true);
drop policy if exists "anon select personas_evaluadas" on public.personas_evaluadas;
create policy "anon select personas_evaluadas" on public.personas_evaluadas
  for select to anon using (true);
drop policy if exists "anon update personas_evaluadas" on public.personas_evaluadas;
create policy "anon update personas_evaluadas" on public.personas_evaluadas
  for update to anon using (true) with check (true);
drop policy if exists "anon delete personas_evaluadas" on public.personas_evaluadas;
create policy "anon delete personas_evaluadas" on public.personas_evaluadas
  for delete to anon using (true);
