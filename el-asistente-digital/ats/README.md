# Página ATS de El Asistente Digital

Publicada el 2026-12-12 por orden de Jason en llamada, con dos
ampliaciones dictadas el mismo día.
Link: https://sitio-rd.github.io/-/el-asistente-digital/ats/

## Qué hace

1. El usuario elige uno de los 30 puestos guardados (menú desplegable de
   selección cerrada, sin escribir texto libre; cambio pedido por Jason el
   2026-12-12).
2. Sube su currículum en PDF, Word (.docx) o texto (.txt), o pega el texto.
   Al subirlo ve la vista previa de las hojas en un carrusel horizontal
   deslizable con indicador «Página 1 de N» (cambio pedido por Jason el
   2026-12-12): el PDF se renderiza hoja por hoja con pdf.js en el
   navegador de la persona, hasta 10 hojas, sin subir las imágenes a
   ningún servidor; el Word muestra su contenido convertido con mammoth
   en una tarjeta tipo hoja; el TXT y el texto pegado muestran el texto
   en una tarjeta tipo hoja. El avance se guarda en el dispositivo de la
   persona (localStorage e IndexedDB para las imágenes de las hojas):
   al actualizar la página se restauran puesto, vista previa, resultado
   y recomendaciones sin crear otra evaluación, y el botón «Borrar y
   empezar de nuevo» limpia lo guardado (cambio pedido por Jason el
   2026-12-12). En cuanto la persona sube su currículum, la zona de
   subida se compacta: queda pequeña, mostrando el archivo elegido y
   que tocando se cambia (reestructuración pedida por Jason el
   2026-12-12 para quitar texto distractor).
3. La página lo analiza como un ATS según el puesto elegido y le muestra su
   porcentaje (alto, medio o bajo), con desglose, palabras clave encontradas
   y faltantes, revisión de estructura y problemas de legibilidad. El
   gancho de correos va en versión corta aprobada por Jason el
   2026-12-12: «Tenemos X correos de empresas que buscan [puesto]. Con
   un mejor currículum hecho con nosotros, aplica a más empresas y
   consigue empleo más rápido». El apartado «Consejos para subir tu
   porcentaje» y la sección final «¿Qué revisa este análisis?» se
   quitaron de la vista en la misma reestructuración; los consejos y
   problemas siguen guardándose completos en el desglose de Supabase
   para que Muse los use al escribir las recomendaciones.
4. La evaluación se envía de inmediato a Supabase (tabla
   `evaluaciones_ats`). El vigilante cada 5 segundos
   (`~/hooks/scripts/evaluaciones-ats-nuevas.sh`) despierta a Muse, que
   identifica los puntos de mejora y escribe las recomendaciones en la
   tabla. La página consulta su evaluación cada pocos segundos y muestra
   las recomendaciones debajo del ATS como tarjetas en carrusel horizontal
   deslizable, en una sección destacada con recuadro rojizo suave estilo
   del recuadro «Así funciona», título rojo oscuro y tarjetas blancas con
   acento rojizo para que se distinga del resto de la página (elección de
   Jason el 2026-12-12, fuera de la paleta a propósito). Sin pedir
   nombre ni teléfono.
5. Al escribir las recomendaciones, el trabajador extrae del texto del
   currículum el nombre y el teléfono si aparecen y los guarda en la tabla
   `personas_evaluadas`. Si en 24 horas la persona no escribe por
   WhatsApp, a Jason se le entrega el número y, por separado, el mensaje
   listo para enviarle; él decide si se comunica (decisión de Jason el
   2026-12-12).
6. Sección «Nuestros servicios» con precios a la vista (orden de Jason
   el 2026-12-12, reemplaza la decisión anterior de no mostrar
   precios), tras el resultado y antes de los modelos, cada servicio
   con botón de WhatsApp al negocio (+1 829-425-6997) y mensaje
   prellenado específico:
   - Currículum sencillo RD$350.
   - Currículum profesional RD$500.
   - Plan de búsqueda de empleo RD$700: siete días buscando ofertas
     activas de empresas que buscan personas con el perfil del
     cliente, indicándole el correo o WhatsApp donde enviar su
     currículum (precio nuevo dictado por Jason el 2026-12-12; antes
     RD$500). Se dice «siete días», sin «5 días laborables» ni «una
     semana»: corrección de Jason el mismo día.
   El precio por correo no va en la página. La página es la puerta de
   una campaña: el cliente ve los modelos, evalúa su currículum y ahí
   mismo puede orientarse, crear su currículum o tomar el plan.
   Botón flotante de WhatsApp fijo en la esquina inferior, siempre
   visible, con mensaje general de orientación (orden de Jason el
   2026-12-12).
   Ventana flotante de ofertas (orden de Jason el 2026-12-12): al
   minuto de estar en la página aparece flotante el mismo apartado de
   servicios (las tres ofertas con precios y botones de WhatsApp),
   con un botón «Cerrar ventana» abajo para cerrarla al instante; si
   el cliente no lo presiona, se cierra en automático a los cinco
   segundos de estar abierta. Una sola vez por visita: solo vuelve a
   aparecer si sale de la página, vuelve a entrar y pasa otro minuto
   (no se guarda nada entre visitas). La sección de abajo no se mueve.
7. Debajo está la sección «Modelos de currículum», con el espacio listo
   para las tarjetas de modelos que Jason enviará luego.

Es un plus de confianza para que el cliente se anime a crear su currículum
con El Asistente Digital.

## Motor

Sin inteligencia artificial en la página: reglas y palabras clave por
puesto, basadas en una oferta de trabajo real buscada por puesto en
República Dominicana (fuentes abajo), sumadas a las revisiones de
estructura y legibilidad propias de un ATS. Puntuación transparente y
estable: palabras clave del puesto 55 puntos, estructura 35,
legibilidad 10. El mismo currículum con el mismo puesto siempre da el
mismo porcentaje. Las recomendaciones personalizadas las escribe Muse
desde el vigilante, sin inventar experiencia del cliente.

La lectura de PDF usa pdf.js y la de Word usa mammoth, ambas por CDN; si
no cargan, pegar el texto sigue funcionando.

## Base de datos

Proyecto Supabase iogkqxlnejcrztwhntec. El SQL de las tablas
`evaluaciones_ats` y `personas_evaluadas` está en
`supabase-evaluaciones-ats.sql` y se corre una sola vez en el SQL Editor
del dashboard. Políticas anon permisivas y grants, mismo patrón que
`curriculos`. La página usa la llave publicable.

## Fuentes de palabras clave (ofertas reales, 2026-12-12)

1. Vendedor / Representante de ventas: Asesor Comercial Puerta a Puerta,
   https://do.computrabajo.com/ofertas-de-trabajo/oferta-de-trabajo-de-asesor-comercial-puerta-a-puerta-en-santo-domingo-de-guzman-5B0613EB1640C23F61373E686DCF3405
2. Cajero: Cajera Para Santo Domingo Oeste,
   https://do.jobstery.com/empleo/9978339/cajera-para-santo-domingo-oeste
3. Atención al cliente / Servicio al cliente: Representante de servicio
   al cliente, https://corpshore.com.do/es/careers/jobs/representante-servicio-al-cliente-santo-domingo
4. Auxiliar de almacén: Stock Assistant HUB Luperón (Delivery Hero),
   https://careers.deliveryhero.com/job/stock-assistant-hub-luperon-in-santo-domingo-dominican-republic-jid-11715
5. Agente de call center (bilingüe español-inglés): Asociado bilingüe de
   experiencia del cliente,
   https://corpshore.com.do/es/careers/jobs/bilingual-customer-experience-associate-santo-domingo
6. Asistente administrativo: Asistente Administrativa y Comercial,
   https://ipl.aldaba.com/detalle_of.php?oferta=33083068&offset=1&brw=1
7. Recepcionista: Recepcionista sector salud Santo Domingo,
   https://saplic.com/empleo/recepcionista-sector-salud-santo-domingo-d-n-distrito-nacional-40806
8. Mensajero / Delivery: Mensajero Motorizado Smart Condo Dominicana,
   https://do.jooble.org/jdp/-1016575739315193278
9. Chofer: Chofer para Santo Domingo Oeste,
   https://do.jooble.org/jdp/220889510015592066
10. Seguridad / Vigilante: Agente de Seguridad Física Santo Domingo,
    https://www.buscojobs.com.do/agente-de-seguridad-fisica-santo-domingo-en-distrito-nacional-ID-543404
11. Limpieza / Conserje: Conserje en Santo Domingo,
    https://do.trabajosdiarios.com/trabajo/3110685/conserje-en-distrito-nacional
12. Cocinero / Ayudante de cocina: Ayudante de Cocina en Santo Domingo,
    https://do.jobstery.com/empleo/9219434/ayudante-de-cocina
13. Camarero / Mesero: Camarera en Grupo Aguiar, Santo Domingo,
    https://do.computrabajo.com/ofertas-de-trabajo/oferta-de-trabajo-de-camarera-en-santo-domingo-de-guzman-06A2A04680267AAB61373E686DCF3405
14. Bartender: Bartender en Santo Domingo,
    https://do.jobstery.com/empleo/7801422/bartender
15. Housekeeping / Camarista de hotel: Camarera de Habitaciones, Hotel La
    Llave del Mar Zona Colonial,
    https://do.computrabajo.com/empresas/ofertas-de-trabajo-de-hotel-la-llave-del-mar-zona-colonial-735593AD37A0601B
16. Operario de producción (zona franca): Operador de Producción INVEMA,
    Zona Franca Quisqueya,
    https://www.facebook.com/invemacorp/posts/pfbid0tb1Fd5kbS85ameSxXcx69G1C6T7yoDf3tyo5gB51oE8TrTmxzYntw2cWR3GAPJbxl
17. Empacador: Personal Para Empaque en Santo Domingo,
    https://do.jobstery.com/empleo/10175443/personal-para-empaque-de-frutas-y-vegetales-por-dias
18. Encargado de inventario / Despachador: Encargado de Almacén en Santo
    Domingo, https://do.jobstery.com/empleo/10595739/encargado-de-almacen
19. Promotor de ventas: Promotor de Ventas Electrodomésticos en Salesland,
    https://do.computrabajo.com/ofertas-de-trabajo/oferta-de-trabajo-de-promotor-de-ventas-electrodomesticos-experiencia-en-linea-blanca-y-electrodomesticos-en-santo-domingo-de-guzman-4AD42D19C0B8EC6D61373E686DCF3405
20. Community manager / Manejo de redes sociales: Community manager en
    Gómez Joa Inversiones,
    https://do.computrabajo.com/ofertas-de-trabajo/oferta-de-trabajo-de-community-manager-distrito-nacional-en-santo-domingo-de-guzman-726CE569DD59BA0C61373E686DCF3405
21. Auxiliar de contabilidad: Auxiliar contable y administrativo, Santo
    Domingo, https://do.computrabajo.com/ofertas-de-trabajo/oferta-de-trabajo-de-auxiliar-contable-y-administrativo-con-experiencia-en-santo-domingo-de-guzman-B88790BD6131360161373E686DCF3405
22. Auxiliar de enfermería: Auxiliar de enfermería en Orthonet, Santo
    Domingo, https://do.computrabajo.com/ofertas-de-trabajo/oferta-de-trabajo-de-auxiliar-de-enfermeria-puede-ser-estudiante-en-santo-domingo-de-guzman-50321184C6B945AB61373E686DCF3405
23. Dependiente de farmacia: Dependiente de Farmacia varios sectores de
    Santo Domingo,
    https://tuempleord.do/empleo/dependiente-de-farmacia-varios-sectores-de-santo-domingo/
24. Electricista: Contratista Eléctrico, Santo Domingo Este,
    https://do.computrabajo.com/ofertas-de-trabajo/oferta-de-trabajo-de-contratista-electrico-en-santo-domingo-este-AA723EB05A20534E61373E686DCF3405
25. Técnico en refrigeración y aire acondicionado: Técnico de
    Refrigeración, Santo Domingo Este,
    https://www.buscojobs.com.do/tecnico-de-refrigeracion-en-santo-domingo-este-ID-542491
26. Mecánico automotriz: Técnico Especialista Automotriz, Santo Domingo,
    https://do.jobstery.com/empleo/10223332/tecnico-a-especialista-automotriz
27. Estilista / Peluquero / Barbero: Estilista Barbero, The Hair Clinic of
    Santo Domingo, https://www.instagram.com/p/DePuwmFhEyX/
28. Manicurista / Técnica de uñas: Técnica de Uñas Acrílicas Manicurista,
    https://do.jooble.org/jdp/5174721673876299298
29. Maestro / Tutor de inglés: English Teacher Dominican Republic,
    Children International,
    https://ngohiring.com/job/english-teacher-dominican-republic/
30. Soporte técnico / Desarrollador de software: Soporte Técnico de Campo
    Nivel I, Quantium PSA, Santo Domingo,
    https://do.trabajosdiarios.com/trabajo/3109361/soporte-tecnico-de-campo-nivel-i-en-santo-domingo

## Pendientes

- Modelos de currículum de Jason para la sección de modelos.
- Tablas `evaluaciones_ats` y `personas_evaluadas` creadas el 2026-12-12
  y seguimiento a las 24 horas activo según la decisión de Jason (el
  número y el mensaje se le entregan a él, nadie escribe automáticamente
  a la persona).
