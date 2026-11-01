--------------------
-- ETAPA 07: Definición de vistas representativas de la Base de Datos.
--  
--------------------

-- Ventas resumidas del último mes
CREATE OR REPLACE VIEW view__resumen_ventas AS
    SELECT 
        fecha_peticion, 
        COUNT(total) AS `num_ventas`,
        SUM(total) AS `total`,
        AVG(total) AS `promedio`
    FROM Ordenes
    WHERE estado = 'PENDIENTE' AND TIMESTAMPDIFF(MONTH, fecha_peticion, CURDATE()) < 1
    GROUP BY fecha_peticion
    ORDER BY fecha_peticion;

-- Materias primas no disponibles
CREATE OR REPLACE VIEW view__materias_no_disponibles AS
    SELECT
        nombre,
        cantidad
    FROM MateriasPrimas
    WHERE cantidad = 0
    ORDER BY cantidad;

-- Productos con stock
CREATE OR REPLACE VIEW view__cantidad_producto AS
    SELECT 
        id_producto,
        nombre,
        precio_unidad,
        cantidad
    FROM Productos
    WHERE 0 < cantidad
    ORDER BY precio_unidad;

-- Ordenes pendientes
CREATE OR REPLACE VIEW view__ordenes_pendientes AS
    SELECT 
        id_orden,
        fecha_peticion
    FROM Ordenes
    WHERE estado = 'PENDIENTE'
    ORDER BY fecha_peticion;

-- Condición de cada estación de trabajo
CREATE OR REPLACE VIEW view__condicion_estacion_trabajo AS
    SELECT
        id_estacion_trabajo,
        nombre,
        condicion_funcionamiento 
    FROM EstacionesTrabajo
    ORDER BY condicion_funcionamiento DESC;

-- Productos a ensamblar para completar ordenes pendientes
CREATE OR REPLACE VIEW view__productos_ensamblar_pendientes AS
    SELECT 
        OrdenesProductos.id_producto,
        Productos.nombre,
        SUM(OrdenesProductos.cantidad_unidades)-Productos.cantidad AS `cantidad_pendiente`
    FROM 
        OrdenesProductos
        LEFT JOIN Productos USING(id_producto)
    WHERE OrdenesProductos.estado = 'PENDIENTE'
    GROUP BY OrdenesProductos.id_producto
    HAVING 0 < `cantidad_pendiente`;

-- Productos por demanda
CREATE OR REPLACE VIEW view__demanda_productos AS
    SELECT 
        OrdenesProductos.id_producto,
        Productos.nombre,
        SUM(OrdenesProductos.cantidad_unidades) AS `demanda`
    FROM 
        OrdenesProductos
        LEFT JOIN Productos USING(id_producto)
    GROUP BY OrdenesProductos.id_producto
    ORDER BY demanda DESC;

-- Tiempo requerido para completar el ensamblaje de un producto
CREATE OR REPLACE VIEW view__tiempo_ensamblaje AS
    SELECT
        EtapasProduccion.id_producto,
        Productos.nombre,
        SUM(tiempo_completar_operacion) AS `tiempo_ensamblaje`
    FROM 
        EtapasProduccion
        LEFT JOIN Productos USING(id_producto)
    GROUP BY EtapasProduccion.id_producto
    ORDER BY `tiempo_ensamblaje`;

-- Productos que no se puede fabricar debido a que alguna de sus estaciones de trabajo no está funcionando
CREATE OR REPLACE VIEW view__productos_sin_ensamblaje_posible AS
    SELECT 
        Productos.id_producto
    FROM 
        Productos
        LEFT JOIN EtapasProduccion USING(id_producto)
        LEFT JOIN EstacionesTrabajo USING(id_estacion_trabajo)
    WHERE EstacionesTrabajo.condicion_funcionamiento in ('FALLA', 'MANTENIMIENTO') 
    GROUP BY Productos.id_producto;

-- Carga de trabajo por estación
CREATE OR REPLACE VIEW view__carga_trabajo_estacion AS
    SELECT 
        EtapasProduccion.id_estacion_trabajo,
        EstacionesTrabajo.nombre,
        SUM(EtapasProduccion.tiempo_completar_operacion*productos_pendientes.cantidad_pendiente) AS `carga_trabajo`
    FROM 
        view__productos_ensamblar_pendientes AS productos_pendientes
        LEFT JOIN EtapasProduccion USING(id_producto)
        LEFT JOIN EstacionesTrabajo USING(id_estacion_trabajo)
    GROUP BY EtapasProduccion.id_estacion_trabajo
    ORDER BY `carga_trabajo` DESC;