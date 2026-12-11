# Formulario de currículo — El Asistente Digital

Página pública para que el cliente llene los datos de su currículo:
`https://sitio-rd.github.io/-/el-asistente-digital/curriculo/`

- Formulario en español, 8 secciones: datos personales (con fotos de la
  cédula por delante y por detrás, foto para el currículo y foto
  opcional de la licencia de conducir por delante), puesto que
  busca, estudios, experiencia laboral (repetible), habilidades, cursos
  (repetible), idiomas (opcional, repetible) y 3 referencias personales.
- **Autoguardado**: cada cambio se guarda en el `localStorage` del
  dispositivo (incluidas las fotos comprimidas). Si recarga la página,
  todo sigue ahí.
- **Recuperación**: arriba, el cliente escribe su número de teléfono y la
  página carga su último registro guardado en Supabase para revisarlo o
  completarlo, hoy o cualquier otro día.
- Al enviar, guarda el registro completo en la tabla `curriculos` del
  proyecto Supabase `iogkqxlnejcrztwhntec` (campo `datos` jsonb con todo
  el formulario) y sube las fotos al bucket público `imagenes`, carpeta
  `curriculos/`, con nombres aleatorios. Si el cliente ya había enviado,
  actualiza su mismo registro.
- El logo se carga por enlace desde Supabase Storage; **nunca** se sube a
  GitHub (orden de Jason). Tampoco se sube ninguna foto de clientes.

## Puesta en marcha (una sola vez)

Correr `supabase-curriculos.sql` en el SQL Editor del dashboard de
Supabase. Crea la tabla `curriculos`, políticas anon permisivas (mismo
patrón que citas, orden de Jason de activar todos los permisos) y el
permiso para subir las fotos a `imagenes/curriculos/`.
La foto opcional de la licencia se guarda en la columna
`foto_licencia_frente`; en bases ya creadas hay que correr el
`alter table ... add column if not exists foto_licencia_frente` que va
incluido al final del SQL.

## Vigilante

El vigilante de `../vigilante-citas/` también revisa la tabla
`curriculos` cada 5 s: espeja cada envío nuevo en
`curriculos-nuevas.jsonl` y deja el resumen de WhatsApp en
`resumenes/curriculo-<id>.txt`. No envía mensajes por sí solo.
