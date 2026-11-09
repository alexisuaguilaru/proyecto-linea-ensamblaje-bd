--------------------
-- ETAPA 03: Indices de la Base de Datos.
--  Los indices considerados son para optimizar consultas, vistas y funciones.
--  No se crean indices en tablas transitivas con una alta actividad de escritura.
--------------------

-- -- Tabla de `Proveedores`
CREATE OR REPLACE INDEX idx_proveedores_nombre ON Proveedores (nombre);

-- -- Tabla de `MateriasPrimas`
CREATE OR REPLACE INDEX idx_materias_cantidad ON MateriasPrimas (cantidad);

-- -- Tabla de `Productos`
CREATE OR REPLACE INDEX idx_productos_precio_unidad ON Productos (precio_unidad);
CREATE OR REPLACE INDEX idx_productos_cantidad ON Productos (cantidad);

-- -- Tabla de `EstacionesTrabajo`
CREATE OR REPLACE INDEX idx_estaciones_condicion_condicion_funcionamiento ON EstacionesTrabajo (condicion_funcionamiento);
CREATE OR REPLACE INDEX idx_estaciones_condicion_ultimo_mantenimiento ON EstacionesTrabajo (ultimo_mantenimiento);

-- -- Tabla de `Ordenes`
CREATE OR REPLACE INDEX idx_ordenes_fecha_peticion ON Ordenes (fecha_peticion);
CREATE OR REPLACE INDEX idx_ordenes_estado ON Ordenes (estado);