# S.O.S PY FINAL — JORGE FERREIRA
## Informe técnico de componente 1: Dashboard y centro de control

**Fecha:** 19-12-2026  
**Componente:** Dashboard web, API de operaciones y canal de eventos en tiempo real.  
**Estado de esta entrega:** mejoras de producto y correcciones de compatibilidad aplicadas en la copia de trabajo; validación automatizada del backend aprobada. La compilación frontend queda pendiente por indisponibilidad de descarga de dependencias en este entorno.

## 1. Objetivo del componente

Concentrar la operación del centro de monitoreo: autenticación de operadores, visualización de emergencias, mapa, historial, analíticas, administración de usuarios, auditoría, asistencia AI bajo permisos, evidencias, respaldos y coordinación de móviles policiales.

## 2. Funcionalidades existentes identificadas en el código

- Autenticación del panel con sesión firmada y verificación de cuenta activa.
- Autorización basada en roles y permisos aplicada en el servidor.
- API para emergencias, eventos, unidades policiales, asignaciones, ubicaciones, evidencias y analíticas.
- WebSocket con namespace separado para el dashboard, móviles ciudadanos y móviles policiales.
- Persistencia SQLite, migraciones, integridad relacional y transacciones.
- Gestión de evidencias con validación de carga, streaming, previsualización temporal y respaldos.
- Recomendación de unidades y políticas para calidad de ubicación.
- Asistente AI con políticas de contexto, frescura de fuentes y restricciones operativas.
- Auditoría, limitación de solicitudes y endpoints de salud.

## 3. Cambios aplicados en esta entrega

1. Unificación de la marca del acceso del operador como **S.O.S PY FINAL — JORGE FERREIRA**.
2. Cambio del idioma del documento HTML principal a español.
3. Sustitución de la acción ficticia «Olvidé mi clave» por una indicación honesta: recuperación gestionada por administrador; no existe flujo de recuperación por correo en el backend actual.
4. Mejora de accesibilidad del formulario: etiquetas asociadas a campos, autocompletado apropiado, campos obligatorios, etiquetas accesibles y estado del control para mostrar/ocultar contraseña.
5. Cambio del texto de acceso a «Acceder al panel».
6. Actualización de la identidad del encabezado lateral a **S.O.S PY FINAL / JORGE FERREIRA**.
7. Conversión del bloque de perfil no funcional en un contenedor informativo, evitando presentar un control sin acción.
8. Rediseño del indicador de conexión: ahora identifica expresamente el **canal en tiempo real**, distingue conectado/reconectando/desconectado y permite reintentar mediante un botón accesible por teclado.
9. Conexión de los eventos de reconexión del administrador Socket.IO al estado visual del panel.
10. Corrección de una incompatibilidad de dependencias detectada: `react-leaflet-cluster` 4.x exige React 19 y React-Leaflet 5, mientras que el proyecto usa React 18 y React-Leaflet 4. Se fijó `react-leaflet-cluster` en 3.1.1, cuya matriz de peers es compatible con React 18 y React-Leaflet 4, y se agregaron sus hojas CSS requeridas.
11. Eliminación de la instrucción insegura/desactualizada que sugería iniciar sesión con credenciales demo `admin/admin123`.
12. Actualización de la guía de despliegue para reflejar la ubicación real del servicio, las variables de entorno obligatorias, los volúmenes persistentes y el uso de HTTPS.
13. Ampliación del ejemplo de entorno con variables para JWT, bootstrap del administrador, CORS y Firebase Admin; el archivo contiene espacios en blanco, no credenciales reales.

## 4. Validaciones ejecutadas

- `node --check server.js`: PASS.
- Suite de pruebas Node: PASS (19 pruebas).
- Suite SQLite aislada e integración relacional: PASS (10 pruebas).
- Verificación JSON de `package.json` y `package-lock.json`: PASS.
- Comprobación de consistencia del pin `react-leaflet-cluster` 3.1.1 y sus peers: PASS.
- Análisis sintáctico TS/TSX de los cinco archivos modificados: PASS.
- Inspección estática de marca y retirada de la acción de recuperación ficticia: PASS.
- Revisión estática de archivos de configuración: no se encontraron `.env`, bases de datos, llaves PEM, certificados ni archivos de cuenta de servicio en el directorio del dashboard.
- Compilación TypeScript/React: NO EJECUTADA. No hay `node_modules`; `npm ci --offline` no pudo obtener paquetes no cacheados y el intento de instalación normal agotó el tiempo de espera.

## 5. Limitaciones y pendientes obligatorios

1. Instalar dependencias en un entorno con acceso confiable a npm y ejecutar `npm ci`.
2. Ejecutar `npm run build`, pruebas frontend y pruebas Playwright de flujos críticos.
3. Validar visualmente login, mapa, alertas, asignación, evidencias y vistas de historial en navegador de escritorio y móvil.
4. Ejecutar pruebas integrales con Firebase de prueba y dispositivos Android autorizados.
5. Revisar el comportamiento del mapa y clustering con carga de marcadores representativa y conectividad degradada.
6. Configurar secretos reales solo en el gestor seguro del proveedor, nunca en archivos versionados.
7. Confirmar almacenamiento persistente, backups y restauración en infraestructura de prueba.
8. Incorporar monitoreo, alertamiento de disponibilidad y procedimientos operativos antes de cualquier piloto.

## 6. Decisión de seguridad sobre Firebase

Los dos archivos `google-services.json` detectados pertenecen a la app ciudadana Flutter, no al dashboard. Son configuraciones cliente Firebase; no equivalen por sí solas a una cuenta de servicio privada. Se mantienen fuera de esta entrega del dashboard. Las credenciales Firebase Admin deben configurarse en el servidor mediante el gestor de secretos, usando `FIREBASE_SERVICE_ACCOUNT_JSON` o identidad de servicio del proveedor.

## 7. Conclusión

El Dashboard tiene una base funcional amplia y sus pruebas automatizadas de backend y SQLite continúan aprobadas. Esta entrega mejora la identidad, accesibilidad, honestidad de estados, configuración operativa y compatibilidad del mapa. No se declara compilación frontend aprobada porque el entorno no permitió instalar dependencias. Tampoco se declara el componente listo para operación policial real: faltan build, pruebas de navegador, integración Firebase, dispositivos, infraestructura y aprobación institucional.
