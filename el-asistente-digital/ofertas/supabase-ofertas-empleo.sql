-- Ofertas de empleo en Santo Domingo: El Asistente Digital
-- Proyecto Supabase: iogkqxlnejcrztwhntec
-- Correr una sola vez en el SQL Editor del dashboard de Supabase.
-- Es idempotente: se puede correr de nuevo sin duplicar tablas ni políticas.
--
-- Diseño de seguridad (importante):
-- 1. public.ofertas_empleo guarda SOLO los datos seguros que se ven en la
--    página pública: puesto, empresa, zona, jornada, salario, requisitos,
--    descripción, fecha de publicación y tipo de fuente.
-- 2. public.ofertas_contactos guarda los datos privados para aplicar:
--    correo, teléfono, WhatsApp y enlace de la fuente. Esa tabla no tiene
--    ningún permiso para anon ni para authenticated, y tiene RLS activado
--    sin políticas públicas. Nadie puede leerla desde la página.
-- 3. La columna huella (clave interna de deduplicación) vive en la tabla
--    pública pero SIN permiso de lectura para anon: los permisos de anon
--    son por columna y solo cubren los campos seguros. Aunque alguien
--    inspeccione la página y llame la API a mano, no puede leer la huella,
--    el id ni las fechas internas de registro.
-- 4. Nunca escribir el correo o el teléfono de aplicación en descripcion,
--    requisitos ni huella. Esos datos van únicamente en ofertas_contactos.
--    La huella debe ser un hash o clave interna sin datos de contacto.
-- 5. La página lee con la publishable key (rol anon). Las inserciones se
--    hacen internamente con la service role key o desde el SQL Editor,
--    nunca desde el navegador del visitante.

-- ---------------------------------------------------------------------
-- Tabla pública de ofertas (solo datos seguros)
-- ---------------------------------------------------------------------

create table if not exists public.ofertas_empleo (
  id bigint generated always as identity primary key,
  codigo text not null unique
    check (btrim(codigo) <> ''),
  puesto text not null
    check (btrim(puesto) <> ''),
  empresa text,
  zona text not null default 'Santo Domingo'
    check (zona ilike '%santo domingo%'),
  jornada text,
  salario text,
  requisitos text,
  descripcion text,
  fecha_publicacion date not null,
  fuente_tipo text
    check (fuente_tipo is null or fuente_tipo in
      ('instagram', 'facebook', 'grupo', 'whatsapp', 'internet')),
  huella text not null unique
    check (btrim(huella) <> ''),
  activo boolean not null default true,
  creado_en timestamptz not null default now(),
  actualizado_en timestamptz not null default now()
);

comment on table public.ofertas_empleo is
  'Ofertas de empleo en Santo Domingo que se muestran en la página pública. Solo datos seguros, sin contactos de aplicación.';
comment on column public.ofertas_empleo.codigo is
  'Código público de la oferta, por ejemplo OF-20261212-001. Identifica la oferta en el botón de WhatsApp.';
comment on column public.ofertas_empleo.fecha_publicacion is
  'Fecha en que la oferta se publicó en su fuente. Obligatoria: se muestra en la página y define la antigüedad.';
comment on column public.ofertas_empleo.huella is
  'Clave interna de deduplicación (hash). Sin permiso de lectura para anon. Nunca debe contener correo ni teléfono.';
comment on column public.ofertas_empleo.activo is
  'false retira la oferta de la página sin borrarla.';

create index if not exists ofertas_empleo_puesto_idx
  on public.ofertas_empleo (puesto);
create index if not exists ofertas_empleo_fecha_publicacion_idx
  on public.ofertas_empleo (fecha_publicacion desc);
create index if not exists ofertas_empleo_activo_idx
  on public.ofertas_empleo (activo);
create index if not exists ofertas_empleo_activo_fecha_idx
  on public.ofertas_empleo (activo, fecha_publicacion desc);

-- actualizado_en se mueve solo en cada actualización interna.
create or replace function public.ofertas_empleo_tocar_actualizado()
returns trigger
language plpgsql
as $$
begin
  new.actualizado_en = now();
  return new;
end;
$$;

drop trigger if exists ofertas_empleo_actualizado_en on public.ofertas_empleo;
create trigger ofertas_empleo_actualizado_en
  before update on public.ofertas_empleo
  for each row execute function public.ofertas_empleo_tocar_actualizado();

-- ---------------------------------------------------------------------
-- Tabla privada de contactos de aplicación (nunca pública)
-- ---------------------------------------------------------------------

create table if not exists public.ofertas_contactos (
  id bigint generated always as identity primary key,
  oferta_id bigint not null unique
    references public.ofertas_empleo (id) on delete cascade,
  codigo text not null unique
    check (btrim(codigo) <> ''),
  correo_aplicacion text,
  telefono_aplicacion text,
  whatsapp_aplicacion text,
  url_fuente text,
  notas_internas text,
  creado_en timestamptz not null default now(),
  check (
    nullif(btrim(coalesce(correo_aplicacion, '')), '') is not null
    or nullif(btrim(coalesce(telefono_aplicacion, '')), '') is not null
    or nullif(btrim(coalesce(whatsapp_aplicacion, '')), '') is not null
  )
);

comment on table public.ofertas_contactos is
  'Datos privados para aplicar a cada oferta. Sin acceso público: se entregan por WhatsApp después del pago de RD$50.';
comment on column public.ofertas_contactos.codigo is
  'Mismo código público de la oferta, para localizar el contacto cuando el cliente escribe por WhatsApp.';

-- ---------------------------------------------------------------------
-- Seguridad: RLS y permisos mínimos
-- ---------------------------------------------------------------------

alter table public.ofertas_empleo enable row level security;
alter table public.ofertas_contactos enable row level security;

-- Supabase concede permisos amplios por defecto a las tablas nuevas de
-- public. Primero se quita todo y después se concede solo lo necesario.
revoke all on table public.ofertas_empleo from public, anon, authenticated;
revoke all on table public.ofertas_contactos from public, anon, authenticated;
revoke all on sequence public.ofertas_empleo_id_seq from public, anon, authenticated;
revoke all on sequence public.ofertas_contactos_id_seq from public, anon, authenticated;

-- anon solo puede leer, y solo estas columnas seguras. activo se incluye
-- porque la página filtra activo=eq.true y es un dato sin sensibilidad.
-- Quedan fuera id, huella, creado_en y actualizado_en.
grant usage on schema public to anon;
grant select (
  codigo, puesto, empresa, zona, jornada, salario, requisitos,
  descripcion, fecha_publicacion, fuente_tipo, activo
) on table public.ofertas_empleo to anon;

-- Sin insert, update ni delete para anon ni authenticated en ninguna de
-- las dos tablas. ofertas_contactos no recibe ningún permiso público.

-- Trabajo interno: la service role key puede leer y escribir ambas tablas.
-- La service role además salta RLS, por eso su clave nunca va en la página.
grant select, insert, update, delete
  on table public.ofertas_empleo, public.ofertas_contactos to service_role;
grant usage, select
  on sequence public.ofertas_empleo_id_seq, public.ofertas_contactos_id_seq
  to service_role;

-- Única política pública: anon lee ofertas activas de 31 días o menos.
-- Una oferta de 32 días o más deja de verse sola, aunque siga activa.
drop policy if exists "anon select ofertas activas recientes"
  on public.ofertas_empleo;
create policy "anon select ofertas activas recientes"
  on public.ofertas_empleo
  for select
  to anon
  using (
    activo = true
    and fecha_publicacion >= current_date - 31
  );

-- ofertas_contactos queda con RLS activado y sin ninguna política:
-- anon y authenticated no pueden leer ni escribir ni una fila.

-- ---------------------------------------------------------------------
-- Cómo insertar una oferta nueva (interno, ejemplo comentado)
-- ---------------------------------------------------------------------
-- Antes de insertar, verificar que la oferta califica: es en Santo
-- Domingo, tiene fecha de publicación y se puede aplicar por correo,
-- teléfono o WhatsApp. Si aplicar exige otro medio, no se publica.
-- La huella evita duplicados: si la misma oferta aparece otro día, la
-- inserción choca con el unique de huella y no se duplica.
--
-- Ejemplo con datos de relleno claramente marcados. No ejecutar tal cual:
-- begin;
-- with nueva as (
--   insert into public.ofertas_empleo (
--     codigo, puesto, empresa, zona, jornada, salario, requisitos,
--     descripcion, fecha_publicacion, fuente_tipo, huella
--   ) values (
--     'OF-EJEMPLO-000',                 -- código real: OF-AAAAMMDD-NNN
--     'Puesto de ejemplo',
--     'Empresa de ejemplo',
--     'Santo Domingo Este',             -- siempre debe decir Santo Domingo
--     'Tiempo completo',
--     'Salario de ejemplo',
--     'Requisitos de ejemplo',
--     'Descripción de ejemplo, sin correo ni teléfono.',
--     current_date,                     -- fecha real de la publicación
--     'instagram',                      -- instagram, facebook, grupo, whatsapp o internet
--     'huella-de-ejemplo-no-usar'       -- hash interno, sin datos de contacto
--   )
--   returning id, codigo
-- )
-- insert into public.ofertas_contactos (
--   oferta_id, codigo, correo_aplicacion, telefono_aplicacion,
--   whatsapp_aplicacion, url_fuente, notas_internas
-- )
-- select
--   id,
--   codigo,
--   'correo-de-ejemplo@ejemplo.invalid',
--   null,
--   null,
--   'https://ejemplo.invalid/publicacion',
--   'Nota interna de ejemplo.'
-- from nueva;
-- commit;

-- ---------------------------------------------------------------------
-- Cómo retirar ofertas vencidas (interno)
-- ---------------------------------------------------------------------
-- La página y la política RLS ya ocultan toda oferta de 32 días o más.
-- Como limpieza diaria se puede desactivar lo vencido así:
--
-- update public.ofertas_empleo
-- set activo = false
-- where activo = true
--   and fecha_publicacion < current_date - 31;
--
-- Para retirar una oferta puntual antes de tiempo:
--
-- update public.ofertas_empleo
-- set activo = false
-- where codigo = 'OF-EJEMPLO-000';
