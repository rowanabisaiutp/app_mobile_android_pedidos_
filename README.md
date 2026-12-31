# Sistema de Ventas — Gestión de Pedidos y Caja (Flutter)

Aplicación móvil hecha en **Flutter** (enfocada en **Android**) para gestionar pedidos y entregas de un negocio: roles **Administrador** y **Repartidor**, catálogo de productos y categorías, pedidos con estados, apertura/cierre de caja con historial e intercambio de datos **sin conexión** entre dispositivos mediante **códigos QR**.

Toda la información se guarda **localmente en el dispositivo** con SQLite (`sqflite`). **No tiene servidor, backend, red social ni inicio de sesión**: el rol se elige tocando una tarjeta.

> Nombre interno del paquete: `app_productos`. En Android la app se muestra como **"Sistema de Ventas"**.

---

## 1. Explicación no técnica

### ¿Qué es y para qué sirve?

Es una app para tomar pedidos, organizar entregas y llevar el control de la caja de un negocio (por ejemplo, una tienda de comida rápida: el diseño usa colores rojo/amarillo y emojis de comida). Funciona sin internet y sin cuentas de usuario: al abrirla se elige si se entra como **Administrador** o como **Repartidor**.

- El **Administrador** abre la caja con un monto inicial, captura productos y categorías, crea pedidos, consulta reportes y cierra la caja al terminar la jornada.
- El **Repartidor** ve los pedidos, los marca como entregados o cancelados y puede generar reportes en QR para que el administrador los escanee. No necesita abrir caja.

### ¿Qué permite hacer?

| Área | Qué hace |
|---|---|
| **Roles** | Pantalla inicial para elegir Administrador o Repartidor; se puede cambiar de rol desde el botón correspondiente (sin contraseña) |
| **Caja** | Apertura con monto inicial; cierre con resumen (inicial, ventas, esperado); historial de cortes con detalle de pedidos archivados |
| **Productos** | Alta, edición, eliminación y búsqueda de productos con nombre, precio, descripción, emoji, categoría e imagen opcional de la galería |
| **Categorías** | Alta, edición, eliminación y color de categorías |
| **Pedidos** | Registro del cliente (nombre, teléfono, email y dirección opcionales), notas, hora de entrega futura, selección de productos con cantidad y descuento; estados: pendiente, confirmado, entregado y cancelado |
| **Repartidor** | Lista de pedidos con filtro por estado, detalle, marcar entregado, cancelar, eliminar y generar QR de pedidos o de un reporte de entregas |
| **Reportes** | Resumen de los pedidos activos (ventas totales, pedidos por estado y tabla de detalle) e historial de cortes de caja |
| **Transferencia por QR** | Exportar/importar categorías, productos y pedidos entre dispositivos sin internet; el administrador también escanea el reporte del repartidor para actualizar estados |

### ¿Cómo se usa en el día a día?

1. **Administrador:** elige el rol, captura el monto inicial de caja, crea categorías y productos y empieza a levantar pedidos.
2. Para entregar, genera un **QR de pedidos** y el repartidor lo escanea en su dispositivo para importarlos.
3. El repartidor actualiza los estados y genera un **QR de reporte**; el administrador lo escanea desde la lista de pedidos para actualizar los estados en su dispositivo.
4. Al final, el administrador cierra caja: los pedidos del día se archivan en el historial de cortes y la lista de pedidos activos se vacía.

### Lo que NO incluye (o funciona de forma limitada)

- **No hay inicio de sesión ni seguridad por contraseña/PIN:** cualquiera que abra la app puede elegir "Administrador". El rol solo separa pantallas, no protege la información.
- **No hay nube, respaldo ni sincronización en tiempo real:** los datos viven solo en el dispositivo. Desinstalar la app (o borrar sus datos) elimina todo. La única forma de pasar datos es por QR.
- **No hay inventario/stock**, control de existencias, proveedores ni códigos de barras (los QR son de la propia app, no de productos comerciales).
- **No hay cobros:** no se registra método de pago, cambio, propina, impuestos ni facturación.
- **No hay impresión térmica, PDF, exportación a Excel ni envío por WhatsApp/correo.**
- **No hay pantalla de clientes:** los clientes se crean al hacer un pedido, pero no se pueden listar, editar ni eliminar desde la interfaz.
- **No hay reparto en mapa, rutas, notificaciones ni firma de entrega.**
- **Los descuentos son por producto** y no tienen tope: se pueden capturar mayores al subtotal de esa línea.
- En el **QR de productos** solo caben **10 productos**, el nombre se recorta a 15 caracteres y el precio se envía sin decimales; el de **categorías** también admite **10** y no incluye la descripción.
- Al **editar o eliminar un producto**, los pedidos activos que lo usan cambian de precio o pierden esa línea, porque los pedidos activos no guardan una copia del precio/nombre del producto (solo los pedidos archivados en un corte guardan copia).
- En el **cierre de caja** no se captura el efectivo contado: se toma como monto final el esperado, así que la diferencia siempre es **$0.00**.
- **Los reportes no filtran por fecha** y suman **todos** los estados del pedido (incluidos pendientes y cancelados) como "ventas"; al cerrar caja la pestaña Reportes queda vacía porque los pedidos pasan al historial.
- En el reporte que se abre al escanear el QR del repartidor, **"Guardar Reporte" solo muestra un aviso** (no guarda nada) e **"Importar Nuevos"** tiene fallas: puede duplicar productos de pedidos existentes y los pedidos desconocidos no se conservan al recargar.

### Avisos importantes de seguridad y privacidad

- La base de datos local **no está cifrada** y guarda datos personales de clientes (nombre, teléfono, email y dirección) y el historial de ventas.
- Los **QR no están firmados ni cifrados**: cualquier QR con el formato esperado puede importar productos/categorías o cambiar estados de pedidos.
- El script `android/generate_keystore.bat` incluye **contraseñas y datos personales escritos en el código**; no debe usarse tal cual ni publicarse. Genera credenciales propias y mantén la keystore fuera de Git.
- No uses la app con datos reales sensibles sin añadir antes autenticación, cifrado y respaldo.

---

## 2. Resumen técnico

### Stack

| Capa | Tecnología |
|---|---|
| Lenguaje / framework | **Dart** + **Flutter** (SDK `>=3.35.0`, Dart `>=3.9.0` según `pubspec.lock`; `environment.sdk: ^3.9.0`) |
| Estado | **Provider** (`ChangeNotifierProvider`) con controladores por entidad |
| Base de datos | **SQLite** local con **sqflite**, archivo `app_productos.db`, versión 6 |
| Cámara / QR | **mobile_scanner** para escanear y **qr_flutter** para dibujar QR |
| Imágenes | **image_picker** (galería), **path_provider** y **path** para copiar fotos a la carpeta de documentos de la app |
| Utilidades | **intl** (moneda y fechas), `cupertino_icons`, `flutter_launcher_icons` (dev) |
| Red / backend | **Ninguno**: no hay paquetes HTTP, API, Firebase ni autenticación |
| Plataforma objetivo | **Android** (`applicationId com.appsales.productos`, label "Sistema de Ventas"). El repo incluye carpetas generadas para iOS, web, Linux, macOS y Windows, pero el código usa `dart:io`, `sqflite` y `mobile_scanner`; iOS no declara descripciones de uso de cámara/galería en `Info.plist` |

### Estructura del proyecto

```
.
├── lib/
│   ├── main.dart                  # MultiProvider + AppInitializer (rol → caja → home)
│   ├── models/                    # User, Product, Category, Customer, Order, OrderItem, CashRegister, CashClosing
│   ├── controllers/               # User, Product, Category, Customer, Order, CashRegister (ChangeNotifier)
│   ├── database/database_helper.dart  # Esquema SQLite v6, CRUD y archivado de cortes
│   ├── views/
│   │   ├── auth/                  # role_selection_view
│   │   ├── orders/                # lista, creación, selección de productos, detalle, reporte de entregas
│   │   ├── products/              # lista, formulario y escáner QR
│   │   ├── categories/            # lista, formulario y escáner QR
│   │   ├── cash/                  # apertura, cierre, historial y detalle de ventas archivadas
│   │   ├── reports/               # reportes, escáner de pedidos y escáner de reporte del repartidor
│   │   ├── delivery/              # delivery_home_view (vista del repartidor)
│   │   └── home_view.dart         # pestañas del administrador
│   ├── widgets/                   # custom_text_field, empty_state, status_badge
│   └── utils/                     # tema, validadores, formateadores, helpers de imagen/mensajes/IDs, responsive
├── test/widget_test.dart          # Plantilla del contador de Flutter; no prueba la app
├── assets/
│   ├── venta.png                  # Icono fuente para flutter_launcher_icons
│   └── 4-900x675.jpg              # Fondo por defecto de tarjetas
├── android/ ios/ linux/ macos/ web/ windows/  # Andamiaje Flutter
├── FIRMAR_APP.md                  # Guía de firma y publicación en Google Play
├── NOTAS_VERSION_GOOGLE_PLAY.md   # Textos de tienda (no son documentación técnica)
└── pubspec.yaml / pubspec.lock
```

### Modelo de datos (SQLite `app_productos.db`, versión 6)

| Tabla | Campos principales | Notas |
|---|---|---|
| `users` | `id`, `name`, `role` (`admin` / `delivery`) | Solo guarda el rol elegido; se borra y reinscribe al cambiar de rol |
| `categories` | `id`, `name`, `color` (`#RRGGBB`), `description`, `createdAt` | Sin unicidad de nombre |
| `products` | `id`, `name`, `price`, `description`, `categoryId`, `imageUrl`, `emoji` | Sin stock ni estado activo/inactivo; `categoryId` sin FK |
| `customers` | `id`, `name`, `phone`, `email`, `address` | Se crean al pedir y al importar; no se borran al cerrar caja |
| `orders` | `id`, `customerId` FK, `createdAt`, `status`, `notes`, `deliveryTime` | Estados: `pending`, `confirmed`, `delivered`, `cancelled` |
| `order_items` | `id` autoincremental, `orderId`, `productId`, `quantity`, `discount` | El descuento es un monto absoluto por línea; el total se calcula con el precio actual del producto |
| `cash_registers` | `id`, `initialAmount`, `openedAt`, `closedAt`, `finalAmount`, `isOpen` | Solo se consulta el registro abierto (`isOpen = 1`) |
| `cash_closings` | `id`, `date`, `initialAmount`, `finalAmount`, `sales`, `expectedAmount`, `difference`, `totalOrders` | Historial de cortes |
| `archived_orders` | `id`, `closingId` FK, datos del cliente, `createdAt`, `status`, `notes`, `deliveryTime` | Copia del pedido al cerrar caja |
| `archived_order_items` | `id` autoincremental, `archivedOrderId`, `productId`, `productName`, `productPrice`, `productEmoji`, `quantity`, `discount` | Copia del nombre, precio y emoji del producto |

Las migraciones (`_onUpgrade`) agregan caja en v2, categorías y `categoryId` en v3, `deliveryTime` en v4, tablas de archivado en v5 y usuarios en v6.

### Flujos y reglas

**Roles y arranque (`AppInitializer`)**

- Sin usuario local → `RoleSelectionView`. Al tocar un rol se guarda un `User` local (`admin` o `delivery`) y se navega según el caso:
  - `delivery` → `DeliveryHomeView` (sin caja).
  - `admin` → si hay caja abierta, `HomeView`; si no, `OpenCashRegisterView`.
- "Cambiar Rol" borra el registro de `users` y vuelve a la selección. **No hay autenticación, hash ni credenciales.**

**Caja**

- `openRegister(initialAmount)` crea un `CashRegister` abierto (monto inicial validado `>= 0`).
- Al cerrar: `sales = Σ total` de **todos** los pedidos activos (sin filtrar por estado) y `totalOrders = cantidad de pedidos`; `expectedAmount = initialAmount + sales`. La vista pasa `finalAmount = expectedAmount`, por lo que `difference = 0` siempre.
- El cierre guarda `cash_closings`, archiva los pedidos activos e ítems en `archived_orders` / `archived_order_items`, marca el registro como cerrado y llama a `clearAllOrders()` (borra `order_items` y `orders`, pero **no** `customers`).
- `CashHistoryView` lista todos los cortes (sin filtro de fechas en UI), permite entrar al detalle de ventas archivadas y eliminar un corte junto con sus pedidos archivados. No hay exportación ni impresión.

**Pedidos**

- `CreateOrderView`: nombre obligatorio; teléfono opcional de 10 dígitos; email con formato; dirección y notas opcionales; hora de entrega opcional hoy y en el futuro (selector AM/PM). Crea el cliente y un pedido en memoria.
- `SelectProductsView`: búsqueda por nombre, filtro por categoría, cantidad entera `> 0` y descuento `>= 0`; "Guardar Pedido" exige al menos un ítem. Si se agrega el mismo producto varias veces se crean líneas separadas.
- `OrderDetailView`: permite cambiar estado desde el menú, agregar producto (si ya existe suma cantidad; la operación reescribe los ítems y pierde descuentos) y quitar producto (si queda vacío, elimina el pedido). No permite editar cantidades, cliente, notas ni hora de entrega.
- `Order.total = Σ (precio × cantidad − descuento)`; `Order.subtotal` se calcula pero no se muestra. No hay impuestos ni pago.
- Reportes: `ReportsView` calcula "Ventas Totales" sumando todos los pedidos activos (incluye pendientes y cancelados), cuenta entregados/pendientes y desglosa por estado; no hay filtros de fecha ni gráficas.

**Transferencia por QR**

| Dato | Formato del QR | Reglas y límites |
|---|---|---|
| Categorías | `{"c":"nombre|#COLOR;..."}` | Máximo 10 (se recortan con aviso); sin descripción. Al importar omite categorías con el mismo nombre y crea las faltantes |
| Productos | `{"p":"emoji|nombre|precio|categoría;..."}` | Máximo 10; nombre recortado a 15 caracteres; precio convertido a entero (`toInt`), por lo que se pierden decimales. Omite productos con el mismo nombre; crea la categoría faltante con color `#FF5722`. Acepta también el formato antiguo de lista de objetos (`e`, `n`, `p`, `cn`) |
| Pedidos | `{"o":[{id, c, phone, address, items:[{name, qty, price}], t, s, date}], "t": total}` | Sin límite explícito de pedidos; no incluye email, notas, hora de entrega, descuentos ni IDs de producto |

- **Generar:** en Pedidos (todos o uno), Reportes (todos los activos), Repartidor (todos, solo entregados, pendientes/confirmados, cancelados o uno) y en las pestañas de Productos y Categorías.
- **Importar pedidos (`QRScannerView`):** lo usan Repartidor > Escanear y Reportes > Escanear. Omite pedidos cuyo `id` ya exista; crea el cliente; busca el producto por nombre y, si no existe, lo crea (si existe con otro precio, usa el precio del QR solo para calcular, sin actualizar el catálogo); guarda con nota `"Importado desde QR"`. Los pedidos importados no se asignan a un repartidor concreto.
- **Escanear reporte del repartidor (`AdminQRScannerView`):** se abre desde el icono de escáner en la barra de Pedidos del administrador. Actualiza el estado de los pedidos existentes por `id` y muestra `DeliveryReportView` con el resumen; los pedidos no encontrados se listan como no encontrados. "Guardar Reporte" solo muestra un mensaje de éxito sin persistir; "Importar Nuevos" inserta los pedidos del reporte, pero no da de alta a sus clientes (por lo que `getAllOrders` los oculta al recargar) y puede duplicar ítems de pedidos existentes porque `insertOrder` no limpia los ítems previos.

### Limitaciones técnicas y deuda técnica

- **Persistencia frágil en pedidos activos:** `order_items` referencia `productId`; `getAllOrders` lee el producto actual y descarta ítems cuyo producto ya no exista. Editar precio/nombre afecta pedidos pasados activos y eliminar un producto hace desaparecer sus líneas. No se habilitan `PRAGMA foreign_keys` ni se usan transacciones.
- **`updateOrder()` pierde descuentos:** al agregar o quitar productos elimina y reinscribe los ítems sin la columna `discount` (además de no ser atómico).
- **Borradores y datos huérfanos:** al abandonar la creación de un pedido, el cliente ya se insertó y el pedido queda en memoria; los clientes nunca se limpian al cerrar caja ni tienen CRUD (`updateCustomer`/`deleteCustomer` son no-ops).
- **Descuentos sin tope:** el validador solo exige `>= 0`; un descuento mayor al subtotal produce totales negativos.
- **Categorías sin integridad:** al eliminar una categoría los productos conservan su `categoryId` y la UI muestra "General"; no hay validación de nombres duplicados.
- **QR sin validación criptográfica:** el contenido JSON se acepta tal cual; no hay firma, cifrado ni control de tamaño en pedidos (un QR demasiado grande puede volverse ilegible).
- **Código sin uso:** `resetDatabase()` (además no borra `users`), `deleteAllImages()`, `getClosingsByDateRange()`, `updateItem`, `removeItem`, `updateOrderNotes`, `cancelCurrentOrder` y `ProductController.getCategories()` no se usan desde la interfaz.
- **Pruebas y CI:** `test/widget_test.dart` es la plantilla del contador de Flutter y no corresponde a la app; no hay pruebas unitarias, de integración ni workflows de CI. No hay archivo `LICENSE`.
- **Firma:** `FIRMAR_APP.md` menciona `com.example.app_productos`, pero el `applicationId` actual ya es `com.appsales.productos`; `android/.gitignore` excluye `key.properties`, `*.jks` y `*.keystore`, mientras que `android/generate_keystore.bat` contiene contraseñas y datos personales hardcodeados (deuda de seguridad).
- **Notas de tienda:** `NOTAS_VERSION_GOOGLE_PLAY.md` habla de "gestión de clientes" y "control de acceso por roles" que en el código son parciales o inexistentes; es texto comercial, no una descripción funcional exacta.

### Ejecución local

Requisitos: Flutter estable con Dart `>=3.9.0` (según `pubspec.lock`, Flutter `>=3.35.0`) y, para Android, Android SDK configurado.

```bash
flutter pub get
flutter run          # elige un emulador o dispositivo Android
```

- La base `app_productos.db` se crea vacía en el primer arranque. No hay datos de ejemplo ni migraciones de servidor.
- Para regenerar el icono (configurado en `pubspec.yaml` con `assets/venta.png`): `dart run flutter_launcher_icons`.

### Compilación y publicación

- APK de prueba: `flutter build apk --release`.
- Para Google Play: `flutter build appbundle --release` (genera `build/app/outputs/bundle/release/app-release.aab`).
- La firma release se carga desde `android/key.properties` si existe (`storeFile` relativo a `android/`, por ejemplo `../upload-keystore.jks`); si no existe, la configuración de firma queda incompleta. Pasos detallados en `FIRMAR_APP.md` y textos de tienda en `NOTAS_VERSION_GOOGLE_PLAY.md`.
- La versión actual es `1.0.0+1` (`pubspec.yaml`); hay que incrementar el `versionCode` después del `+` para cada actualización.
- No hay Dockerfile, configuración de backend ni despliegue automatizado: es una app local que se distribuye como APK/AAB.
