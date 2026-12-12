# Página pública de ofertas de empleo

El Asistente Digital. Especificación de Jason del 2026-12-12, guardada en
`~/workspace/el-asistente-digital/caja/ideas/pagina-ofertas-empleo.md`.

## Qué es

Una página pública, móvil primero y en español, donde cualquier persona
busca ofertas de empleo en Santo Domingo por palabra libre o eligiendo uno
de los 30 puestos más buscados guardados. Cada oferta muestra puesto,
empresa si viene, zona, jornada, salario si viene, requisitos, descripción,
código, fecha de publicación obligatoria y su antigüedad en días.

La información para aplicar a un empleo cuesta **RD$50 por oferta** y se
entrega por WhatsApp al número del negocio, +1 829-425-6997. El botón de
cada oferta abre WhatsApp con un mensaje que identifica la oferta por
código, puesto, empresa si viene y fecha de publicación.

Estado de esta entrega: archivos locales solamente. La página todavía no
está publicada en GitHub, no se creó ningún cron y no se tocó Supabase en
vivo.

## Archivos

- `index.html`: la página completa, con el mismo estilo y paleta de la
  página ATS (azul oscuro #155A83, azul medio #2B7FAB, cian #3FBCD2, aqua
  #96D4DD, fondo #EBF7F8, naranja #FFA63D), el logo servido desde Supabase
  Storage y el botón flotante de WhatsApp.
- `supabase-ofertas-empleo.sql`: SQL completo e idempotente para crear las
  tablas y la seguridad en Supabase.
- `README.md`: este archivo.

## URL destino

Cuando Jason ordene publicarla, la página va en:

https://sitio-rd.github.io/-/el-asistente-digital/ofertas/

La página acepta enlaces con filtro listo para compartir, por ejemplo
`?puesto=Cajero` con uno de los 30 puestos exactos, o `?q=ventas` con una
palabra libre.

## Cómo se actualiza vía Supabase

La página no se republica para agregar ofertas. Lee en vivo desde Supabase
(proyecto `iogkqxlnejcrztwhntec`) con la misma publishable key de la página
ATS, usando REST sobre la tabla `ofertas_empleo`:

- Solo pide campos seguros: `codigo`, `puesto`, `empresa`, `zona`,
  `jornada`, `salario`, `requisitos`, `descripcion`, `fecha_publicacion` y
  `fuente_tipo`.
- Filtra `activo=eq.true` y fecha de publicación de 31 días o menos, y
  ordena por fecha de publicación descendente.
- Nunca pide ni muestra correo, teléfono ni WhatsApp de aplicación. Esos
  datos no existen en el código de la página.

Para publicar una oferta nueva se inserta una fila en `ofertas_empleo` con
los datos seguros y una fila unida en `ofertas_contactos` con el correo,
teléfono o WhatsApp de aplicación y el enlace de la fuente. La inserción
es interna, con la service role key o desde el SQL Editor del dashboard,
nunca desde el navegador. El SQL trae un ejemplo comentado con datos de
relleno claramente marcados.

Seguridad definida en el SQL:

- `ofertas_contactos` no tiene ningún permiso para `anon` ni
  `authenticated`, y tiene RLS activado sin políticas públicas. Nadie puede
  leerla desde la página, ni inspeccionando el código ni llamando la API.
- En `ofertas_empleo`, `anon` solo tiene permiso de lectura por columna
  sobre los campos seguros (más `activo`, que la página usa para filtrar).
  La `huella` de deduplicación, el `id` y las fechas internas de registro
  no son legibles por `anon`.
- La única política pública permite leer ofertas activas con fecha de
  publicación de 31 días o menos. No hay permisos de insertar, actualizar
  ni borrar para el público en ninguna tabla.
- Todo texto que viene de Supabase se pinta en la página con `textContent`,
  nunca como HTML, para evitar inyección de código desde una oferta.
- Nunca se debe escribir el correo o teléfono de aplicación en
  `descripcion`, `requisitos` ni `huella`. La huella es un hash o clave
  interna de deduplicación sin datos de contacto.

Si la tabla todavía no existe en Supabase, la página muestra el estado
vacío amable en vez de un error técnico, así se puede publicar la página
antes de crear las tablas. Si hay un problema de conexión real, muestra un
mensaje amable con botón de reintentar. Sin ofertas para un puesto muestra
el estado vacío con botón de WhatsApp general y enlace a la página ATS:
https://sitio-rd.github.io/-/el-asistente-digital/ats/

## Reglas de calificación, antigüedad y división

- Todas las ofertas son siempre en Santo Domingo. La base de datos exige
  que `zona` contenga Santo Domingo (acepta variantes como Santo Domingo
  Este) y la página vuelve a filtrar en el cliente por si acaso.
- Una oferta solo califica si se puede aplicar por correo electrónico o
  por número telefónico o WhatsApp. Si aplicar exige otro medio, no se
  publica. La tabla privada exige al menos uno de esos tres contactos.
- Antes de publicar se organizan todos los detalles encontrados y la fecha
  de publicación es obligatoria: sin fecha válida la oferta no se muestra.
- Las fuentes son Instagram, Facebook, grupos, canales de WhatsApp e
  internet, registradas en `fuente_tipo`.
- Sin duplicados: la `huella` es única, así la misma oferta encontrada en
  días posteriores no se vuelve a agregar.
- Antigüedad máxima de 31 días. Una oferta de 32 días o más nunca se
  muestra: la política RLS la oculta, la consulta la excluye y la página
  la filtra también en el cliente aunque venga en la respuesta.
- División visible en dos secciones:
  - **Ofertas activas (15 días o menos)**: aún no se ha encontrado
    empleado para el puesto.
  - **Aún se buscan (16 a 31 días): es probable que ya hayan encontrado
    empleado**.
- La antigüedad se calcula en el cliente desde `fecha_publicacion` y se
  muestra como "Publicada hoy", "Hace 1 día" o "Hace N días".
- Búsqueda diaria planteada por Jason a las 3:00 p. m. para los 30
  puestos: si de un puesto se consiguen 10 ofertas ese día, se pasa al
  siguiente puesto. Ese cron no forma parte de esta entrega local.

## Precio

RD$50 por cada empleo u oferta cuya información de aplicación se entregue
por WhatsApp. El precio se anuncia en el encabezado de la página y en el
botón de cada oferta.

## Paso pendiente en Supabase

El archivo `supabase-ofertas-empleo.sql` debe correrse una vez en el SQL
Editor del dashboard de Supabase del proyecto `iogkqxlnejcrztwhntec`. Es
idempotente, así que correrlo de nuevo no duplica nada. Después de
correrlo conviene verificar que la página carga ofertas reales y que una
lectura pública de `ofertas_contactos` es rechazada.
