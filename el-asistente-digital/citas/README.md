# Sistema de citas — El Asistente Digital

Citas de 1 hora y 30 minutos para hacer el CV del cliente y enviarlo juntos
con Jason. Horario de trabajo: **lunes a viernes, 8:00 AM – 7:00 PM**.
No se trabaja los fines de semana.

## Páginas

| Página | Para quién | Qué hace |
|---|---|---|
| `index.html` | Cliente (pública) | Reserva su cita en 4 pasos: número de celular, nombre, fecha y hora. Al poner el número busca sus citas anteriores, muestra el historial y rellena el nombre. Al confirmar muestra el resumen de la cita. |
| `dueno.html` | Solo Jason (**página oculta**) | Todas las citas en secciones Hoy, Próximas y Pasadas, agrupadas por fecha, con contadores, buscador por nombre o teléfono, auto-refresco cada 30 s y botón de actualizar. También muestra los bloqueos como "Ocupado". |

**No hay ningún enlace de `index.html` a `dueno.html`.** Solo Jason tiene
el enlace del panel del dueño; no lo compartas.

## Configuración (la llave de Supabase)

Cada página tiene al inicio de su `<script>` una sola constante:

```js
const SUPABASE_ANON_KEY = 'REEMPLAZAR_ANON_KEY';
```

Reemplaza `REEMPLAZAR_ANON_KEY` por la llave **Publishable** del proyecto Supabase
(Dashboard > Settings > API Keys > Publishable key, empieza con sb_publishable_). Es el único lugar por página
donde va la llave. Mientras siga el placeholder, la página muestra un aviso
de "Configuración pendiente" y las consultas fallan con un mensaje amable.

La base es el proyecto nuevo `iogkqxlnejcrztwhntec` (cuenta Supabase nueva
de El Asistente Digital, creada 2026-12-09; el proyecto viejo
`rgqsiogdccmtqswbuvch` ya no se usa para las citas). Las páginas hablan directo con
PostgREST (`/rest/v1`) con `apikey` + `Authorization: Bearer`.

## Tablas (`supabase-citas.sql`)

Corre ese archivo en el SQL Editor del dashboard de Supabase. Crea:

- **`citas`**: `telefono`, `nombre`, `fecha`, `hora_inicio`, `hora_fin`,
  `servicio` ('CV con Jason'), `estado` ('confirmada'). Índice único
  `(fecha, hora_inicio)` para citas confirmadas: impide la doble reserva.
  Si dos personas confirman el mismo horario a la vez, la segunda recibe
  "Ese horario se acaba de ocupar, elige otro".
- **`bloqueos`**: `fecha`, `hora_inicio`, `hora_fin`, `motivo` ('Ocupado').
  Un horario con bloqueo se muestra ocupado aunque no tenga cita.
  El SQL siembra bloqueos de ejemplo (2-3 por día, próximos 12 días
  hábiles) para que la agenda se vea realista.

## Horarios

7 horarios por día, cada uno de 1.5 h:

| Inicio | Fin | En pantalla |
|---|---|---|
| 08:00 | 09:30 | 8:00 AM |
| 09:30 | 11:00 | 9:30 AM |
| 11:00 | 12:30 | 11:00 AM |
| 12:30 | 14:00 | 12:30 PM |
| 14:00 | 15:30 | 2:00 PM |
| 15:30 | 17:00 | 3:30 PM |
| 17:00 | 18:30 | 5:00 PM |

La fecha no permite fines de semana ni fechas pasadas, máximo 30 días
adelante. El número debe ser dominicano (809, 829 u 849, 10 dígitos).

## Cómo se despliega

1. Corre `supabase-citas.sql` en el SQL Editor de Supabase (una sola vez).
2. Reemplaza `REEMPLAZAR_ANON_KEY` en `index.html` y en `dueno.html`.
3. Sube **toda la carpeta `el-asistente-digital/citas/`** al repositorio `sitio-rd/-`
   (misma estructura: `el-asistente-digital/citas/index.html`,
   `el-asistente-digital/citas/dueno.html`). El logo se carga por enlace
   desde Supabase Storage; nunca se sube a GitHub.
4. Las páginas quedan en:
   - Reserva: `https://sitio-rd.github.io/-/el-asistente-digital/citas/`
   - Dueño (oculta): `https://sitio-rd.github.io/-/el-asistente-digital/citas/dueno.html`

GitHub Pages tarda 1-2 minutos en publicar después de cada subida.

## Vigilante de citas nuevas

En `../vigilante-citas/` hay un script Node que revisa Supabase cada 5 s
y deja listos los resúmenes de WhatsApp para cada cita nueva. Ver su
`README.md`. No envía mensajes por sí solo.
