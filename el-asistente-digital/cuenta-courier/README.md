# Cuenta de courier — El Asistente Digital

Formulario público para recoger los datos de un cliente y crearle su cuenta
de courier en República Dominicana.

- URL: https://sitio-rd.github.io/-/el-asistente-digital/cuenta-courier/
- Fuente local: `~/workspace/el-asistente-digital/cuenta-courier/index.html`
- Supabase: proyecto `iogkqxlnejcrztwhntec`
  - `public.couriers`: lista de couriers disponibles en Santo Domingo con sus
    sucursales en la columna `sucursales` (jsonb, objetos
    `{nombre, direccion, ubicacion, lat, lng}` con link de Google Maps
    y coordenadas cuando se pudieron obtener); los
    desplegables de courier y sucursal del formulario se cargan en vivo
    desde esta tabla y muestran «Ver ubicación» al elegir sucursal.
  - `public.cuentas_courier`: envíos del formulario (actualiza el mismo
    registro por teléfono al reenviar).
- SQL: `supabase-couriers.sql` (correr una vez en el SQL Editor de Supabase).
- Logo: se carga por link desde Supabase Storage; nunca subirlo a GitHub.
- Vigilante: hook `cuentas-courier-nuevas`, revisa Supabase cada 5 segundos
  y avisa a Jason en su chat de WhatsApp con los datos faltantes.

- Ubicación del cliente (opcional): botón de geolocalización, mapa Leaflet +
  OpenStreetMap con buscador Nominatim y pin movible, o link de Google Maps
  pegado. La distancia en línea recta preselecciona 15 sucursales y OSRM
  (gratis, sin llave) calcula distancia y tiempo por carretera en una sola
  petición; muestra las 8 más cercanas por carretera y preselecciona la
  primera. Si OSRM falla o tarda más de 6 segundos, muestra las 8 por
  distancia en línea recta, rotuladas como tal. El cliente puede cambiar
  courier/sucursal manualmente. El envío guarda `datos.ubicacionCliente`
  con lat, lng y método.
