# Sistema de Administración de Línea de Ensamblaje
Sistema integral de base de datos y aplicación web para la administración de una línea de ensamblaje. Gestiona el flujo completo desde proveedores y materias primas hasta la producción, el mantenimiento de estaciones de trabajo y las órdenes de compra.

---
## Objetivo del Proyecto

**Objetivo General:**  
Diseñar e implementar un sistema para la administración de una línea de ensamblaje que centralice las operaciones y presente información relevante para los diferentes departamentos y empleados.

**Objetivos Particulares:**
- Diseñar el esquema relacional de la base de datos (tablas y relaciones).
- Implementar scripts en Python para poblar la base de datos con datos sintéticos.
- Definir roles y usuarios con permisos específicos por área.
- Crear procedimientos almacenados y triggers para automatizar las reglas de negocio.
- Definir vistas SQL y una interfaz web en Streamlit para consultar y gestionar operaciones.

---
## Tecnologías Utilizadas
- **Base de datos:** MariaDB 11.8
- **Frontend:** Streamlit (Python 3.13, `uv`)
- **Generación de datos:** Python (`uv`, `mimesis`, `pandas`)
- **Infraestructura:** Docker y Docker Compose
- **Documentación:** LaTeX

---
## Estructura del Proyecto
```text
.
├── database/              # Scripts SQL: esquema, DML, índices, roles, vistas, procedimientos y triggers
├── frontend/              # Aplicación web en Streamlit (páginas, componentes y conexión a MariaDB)
├── data/                  # Generador de datos sintéticos (escribe los SQL de database/)
├── documentation/         # Documentación técnica en LaTeX, PDF compilado y recursos gráficos
├── .env.example           # Plantilla de variables de entorno
└── docker-compose.yml     # Orquestación de los servicios MariaDB y Streamlit
```

Los scripts de `database/` se montan en `/docker-entrypoint-initdb.d` y MariaDB los ejecuta en orden al inicializar el volumen:
| Archivo | Contenido |
|---|---|
| `01_schema.sql` | Base de datos, tablas y relaciones |
| `02_dml.sql` | Datos iniciales (generado) |
| `03_indixes.sql` | Índices |
| `04_users_roles.sql` | Usuarios y roles |
| `05_views.sql` | Vistas |
| `06_procedures.sql` | Procedimientos almacenados |
| `07_triggers.sql` | Triggers |
| `08_orders.sql` | Órdenes (generado) |

---
## Instalación y Uso

### Requisitos previos
- [Docker](https://www.docker.com/) y [Docker Compose](https://docs.docker.com/compose/) instalados.

### Pasos de instalación
1. Clona el proyecto en su equipo:
```bash
git clone https://github.com/alexisuaguilaru/proyecto-linea-ensamblaje-bd.git
```

2. Configura las variables de entorno. Copia el archivo `.env` y ajusta las credenciales:
```bash
cp .env.example .env
```
```env
MARIADB_ROOT_PASSWORD=password_ceo
MARIADB_USER=admin_clo
MARIADB_PASSWORD=password_clo
```

3. Levanta los servicios (contenedores) con Docker:
```bash
docker compose up -d --build
```
Este comando construye el contenedor de Streamlit, inicia MariaDB y ejecuta los scripts de `database/` en el primer arranque.

4. Acceda a la aplicación (frontend) en [`http://localhost:8501`](http://localhost:8501). El inicio de sesión se valida abriendo una conexión a MariaDB con el usuario y contraseña ingresados y previamente creados en el script SQL.

### Reinicializar la base de datos
Los scripts de inicialización solo se ejecutan cuando el volumen está vacío. Para recrearlo desde cero:
```bash
docker compose down -v
docker compose up -d --build
```

---
## Arquitectura de la Base de Datos

### Diagrama Lógico Relacional
![Diagrama de Base de Datos](documentation/resources/diagram_db.jpeg)

### Tablas
| Tabla | Columnas principales |
|---|---|
| `Proveedores` | `id_proveedor INT PK`, `nombre VARCHAR(256)`, `categorias TEXT` |
| `MateriasPrimas` | `id_materia_prima INT PK`, `id_proveedor INT FK`, `nombre VARCHAR(256)`, `cantidad INT` |
| `Productos` | `id_producto INT PK`, `nombre VARCHAR(256)`, `descripcion TEXT`, `precio_unidad DECIMAL(10,2)`, `cantidad INT` |
| `Requerimientos` | `id_materia_prima INT FK`, `id_producto INT FK`, `cantidad INT` |
| `EstacionesTrabajo` | `id_estacion_trabajo INT PK`, `nombre VARCHAR(256)`, `condicion_funcionamiento ENUM('EXCELENTE','NORMAL','FALLA','MANTENIMIENTO')`, `ultimo_mantenimiento DATE`, `tiempo_evaluacion DECIMAL(3,2)` |
| `HistorialMantenimientoEstacionesTrabajo` | `id_estacion_trabajo INT FK`, `fecha_mantenimiento DATE` |
| `EtapasProduccion` | `id_producto INT FK`, `id_estacion_trabajo INT FK`, `tiempo_completar_operacion DECIMAL(8,4)`, `numero_secuencia INT` |
| `Ordenes` | `id_orden UUID PK (UUIDv7)`, `fecha_peticion DATE`, `fecha_completada DATE`, `estado ENUM('PENDIENTE','PROCESANDO','COMPLETADA')`, `total DECIMAL(16,2)`, `comprador VARCHAR(256)` |
| `OrdenesProductos` | `id_orden UUID FK`, `id_producto INT FK`, `cantidad_unidades INT`, `fecha_completada DATE`, `estado ENUM('PENDIENTE','PROCESANDO','COMPLETADA')`, `subtotal DECIMAL(13,2)` |

### Índices
- `idx_materias_cantidad` --> `MateriasPrimas(cantidad)`
- `idx_productos_cantidad` --> `Productos(cantidad)`
- `idx_estaciones_condicion_condicion_funcionamiento` --> `EstacionesTrabajo(condicion_funcionamiento)`
- `idx_estaciones_condicion_ultimo_mantenimiento` --> `EstacionesTrabajo(ultimo_mantenimiento)`
- `idx_ordenes_fecha_peticion` --> `Ordenes(fecha_peticion)`
- `idx_ordenes_estado` --> `Ordenes(estado)`

### Usuarios y Roles
La base de datos usa roles por área y roles para los `DEFINER` de vistas y procedimientos.
| Rol | Usuarios | Acceso principal |
|---|---|---|
| `role_ventas` | `gerente_ventas`, `empleado_ventas` | `Ordenes`, `OrdenesProductos`; ejecución de `sp__CrearOrden`, `sp__BuscarOrden`, `sp__EliminarOrden`, `sp__ActualizarProductosEnOrden` |
| `role_almacen` | `gerente_almacen`, `empleado_almacen` | `MateriasPrimas`, `Productos`, `Proveedores`, `Requerimientos`; ejecución de `sp__OrdenarMateriasPrimas` |
| `role_produccion` | `gerente_produccion`, `empleado_produccion` | `Productos`, `OrdenesProductos`, `EtapasProduccion`, `EstacionesTrabajo`; ejecución de `sp__ActualizarProductosEnOrden`, `sp__ProducirProducto`, `sp__OrdenarMateriasPrimas` |
| `role_mantenimiento` | `gerente_mantenimiento`, `empleado_mantenimiento` | `EstacionesTrabajo`, `EtapasProduccion`, `HistorialMantenimientoEstacionesTrabajo`; vistas de estaciones y productos; ejecución de `sp__ActualizarCondicionEstacionTrabajo` |
| `admin_clo` | — | Privilegios totales sobre `LineaEnsamblaje` |

Roles para los `DEFINER`:
- **`role_sp__*`**: privilegios mínimos requeridos por cada procedimiento almacenado como `DEFINER`.
- **`role_view__*`**: privilegios de lectura requeridos por cada vista como `DEFINER`.

### Vistas
| Vista | Descripción |
|---|---|
| `view__resumen_ordenes` | Resumen de órdenes del último mes por fecha y estado (número de ventas, total y promedio) |
| `view__materias_disponibles` | Nombre y cantidad disponible de cada materia prima |
| `view__cantidad_producto` | Lista de productos con precio unitario y cantidad en stock |
| `view__ordenes` | Todas las órdenes con comprador, fecha de petición y estado |
| `view__condicion_estacion_trabajo` | Condición de funcionamiento de cada estación de trabajo |
| `view__productos_ensamblar_pendientes` | Unidades faltantes por producto para cubrir órdenes pendientes o en proceso |
| `view__demanda_productos` | Demanda acumulada por producto |
| `view__tiempo_ensamblaje` | Tiempo total de ensamblaje por producto (suma de sus etapas) |
| `view__productos_sin_ensamblaje_posible` | Productos bloqueados por estaciones en `FALLA` o `MANTENIMIENTO` |
| `view__carga_trabajo_estacion` | Carga de trabajo estimada por estación según los productos pendientes |

### Triggers
| Trigger | Evento | Comportamiento |
|---|---|---|
| `trg__actualizar_estado_orden` | `AFTER UPDATE ON OrdenesProductos` | Actualiza el estado de la orden: pasa a `PROCESANDO` al iniciar un producto y a `COMPLETADA` (con `fecha_completada`) cuando todos sus productos terminan; reabre la orden si un producto completado retrocede |
| `trg__eliminar_orden_con_devolucion_productos_completados` | `AFTER DELETE ON OrdenesProductos` | Devuelve al stock las unidades de un producto cuya línea estaba `COMPLETADA` |
| `trg__actualizar_historial_mantenimiento` | `AFTER UPDATE ON EstacionesTrabajo` | Registra en `HistorialMantenimientoEstacionesTrabajo` cuando una estación pasa de `MANTENIMIENTO` a `EXCELENTE` |

### Procedimientos Almacenados
| Procedimiento | Descripción |
|---|---|
| `sp__CrearOrden(_comprador, _fecha_peticion, _productos JSON, INOUT _id_orden UUID)` | Crea una orden a partir de una lista JSON de productos, calcula subtotales y total, e inserta la orden y sus líneas de forma transaccional |
| `sp__BuscarOrden(_id_orden UUID, OUT _busqueda TINYINT)` | Devuelve el total de la orden y sus productos; `0` si existe, `-1` si no |
| `sp__EliminarOrden(_id_orden UUID, OUT _eliminacion TINYINT)` | Elimina una orden y sus líneas; `0` si se eliminó, `-1` si no existe |
| `sp__ActualizarProductosEnOrden(_id_orden, _id_producto, _nuevo_estado, OUT _actualizacion)` | Cambia el estado de un producto dentro de una orden, valida stock, descuenta o devuelve unidades y reporta faltantes |
| `sp__ProducirProducto(_id_producto, _cantidad_producir, OUT _produccion TINYINT)` | Verifica materias primas y estaciones de trabajo; si es viable, descuenta materias primas y aumenta el stock del producto |
| `sp__OrdenarMateriasPrimas(_id_materia_prima, _cantidad_ordenar, OUT _actualizacion TINYINT)` | Aumenta la cantidad disponible de una materia prima |
| `sp__ActualizarCondicionEstacionTrabajo(_id_estacion_trabajo, _nueva_condicion, OUT _actualizacion TINYINT)` | Valida las transiciones de condición (`EXCELENTE -> NORMAL -> FALLA -> MANTENIMIENTO -> EXCELENTE`) y actualiza `ultimo_mantenimiento` |

---
## Frontend
Aplicación Streamlit con dos vistas:
- **`pages/login.py`**: inicio de sesión validado contra MariaDB.
- **`pages/orders.py`**: listado, búsqueda, creación y eliminación de órdenes, usando los procedimientos almacenados.

La lógica se apoya en:
- `src/config.py`: configuración de conexión (`MARIADB_HOST`, `MARIADB_PORT`, `MARIADB_DATABASE`).
- `src/database.py`: creación de conexiones.
- `src/login.py`, `src/orders.py`, `src/products.py`: operaciones de autenticación y consulta.
- `components/base_layout.py`, `components/orders.py`: componentes de interfaz.

Para ejecutarlo fuera de Docker:
```bash
cd frontend
uv run streamlit run app.py
```

---
## Generación de Datos Sintéticos
El generador crea datos para proveedores, materias primas, productos, requerimientos, estaciones de trabajo, etapas de producción y órdenes. Reescribe los siguientes archivos:

- `database/02_dml.sql`
- `database/08_orders.sql`
- `documentation/PF_AguilarUribeAlexisUriel_LineaEnsamblaje.sql` (script consolidado)

Para ejecutarlo:
```bash
cd data
uv run main.py
```

---
## Documentación
La documentación completa del diseño, implementación y decisiones técnicas se encuentra en [`documentation/PF_AguilarUribeAlexisUriel_LineaEnsamblaje.pdf`](documentation/PF_AguilarUribeAlexisUriel_LineaEnsamblaje.pdf) (fuente LaTeX en `documentation/`).
