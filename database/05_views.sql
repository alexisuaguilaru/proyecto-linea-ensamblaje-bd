--------------------
-- ETAPA 05: Definición de vistas representativas de la Base de Datos.
--  Vistas empleadas para presentar los datos en una UI 
--  Configuración de los privilegios para que los roles representativos puedan SELECT sus respectivas vistas
--------------------

-- Resumes de ordenes del último mes
CREATE OR REPLACE 
    DEFINER = role_view__resumen_ordenes
VIEW view__resumen_ordenes AS
    SELECT 
        fecha_peticion, 
        estado,
        COUNT(total) AS `num_ventas`,
        SUM(total) AS `total`,
        AVG(total) AS `promedio`
    FROM Ordenes
    WHERE TIMESTAMPDIFF(MONTH, fecha_peticion, CURDATE()) < 1
    GROUP BY fecha_peticion, estado
    ORDER BY fecha_peticion;
GRANT SELECT ON view__resumen_ordenes TO role_ventas;

-- Materias primas disponibles
CREATE OR REPLACE 
    DEFINER = role_view__materias_disponibles
VIEW view__materias_disponibles AS
    SELECT
        nombre,
        cantidad
    FROM MateriasPrimas
    ORDER BY cantidad;
GRANT SELECT ON view__materias_disponibles TO role_almacen;
GRANT SELECT ON view__materias_disponibles TO role_produccion;

-- Lista de productos 
CREATE OR REPLACE 
    DEFINER = role_view__cantidad_producto
VIEW view__cantidad_producto AS
    SELECT 
        id_producto,
        nombre,
        precio_unidad,
        cantidad
    FROM Productos
    ORDER BY precio_unidad;
GRANT SELECT ON view__cantidad_producto TO role_ventas;
GRANT SELECT ON view__cantidad_producto TO role_almacen;
GRANT SELECT ON view__cantidad_producto TO role_produccion;

-- Lista de todas las ordenes
CREATE OR REPLACE 
    DEFINER = role_view__ordenes_pendientes
VIEW view__ordenes AS
    SELECT 
        id_orden,
        comprador,
        fecha_peticion,
        estado
    FROM Ordenes
    ORDER BY fecha_peticion;
GRANT SELECT ON view__ordenes TO role_ventas;
GRANT SELECT ON view__ordenes TO role_produccion;

-- Condición de cada estación de trabajo
CREATE OR REPLACE 
    DEFINER = role_view__condicion_estacion_trabajo
VIEW view__condicion_estacion_trabajo AS
    SELECT
        id_estacion_trabajo,
        nombre,
        condicion_funcionamiento 
    FROM EstacionesTrabajo
    ORDER BY condicion_funcionamiento DESC;
GRANT SELECT ON view__condicion_estacion_trabajo TO role_produccion;
GRANT SELECT ON view__condicion_estacion_trabajo TO role_mantenimiento;

-- Productos a ensamblar para completar ordenes pendientes o en proceso
CREATE OR REPLACE 
    DEFINER = role_view__productos_ensamblar_pendientes
VIEW view__productos_ensamblar_pendientes AS
    SELECT 
        OrdenesProductos.id_producto,
        Productos.nombre,
        SUM(OrdenesProductos.cantidad_unidades)-Productos.cantidad AS `cantidad_pendiente`
    FROM 
        OrdenesProductos
        LEFT JOIN Productos USING(id_producto)
    WHERE OrdenesProductos.estado = 'PENDIENTE' OR OrdenesProductos.estado = 'PROCESANDO'
    GROUP BY OrdenesProductos.id_producto
    HAVING 0 < `cantidad_pendiente`;
GRANT SELECT ON view__productos_ensamblar_pendientes TO role_almacen;
GRANT SELECT ON view__productos_ensamblar_pendientes TO role_produccion;
GRANT SELECT ON view__productos_ensamblar_pendientes TO role_view__carga_trabajo_estacion;

-- Productos por demanda
CREATE OR REPLACE 
    DEFINER = role_view__demanda_productos
VIEW view__demanda_productos AS
    SELECT 
        OrdenesProductos.id_producto,
        Productos.nombre,
        SUM(OrdenesProductos.cantidad_unidades) AS `demanda`
    FROM 
        OrdenesProductos
        LEFT JOIN Productos USING(id_producto)
    GROUP BY OrdenesProductos.id_producto
    ORDER BY demanda DESC;
GRANT SELECT ON view__demanda_productos TO role_ventas;
GRANT SELECT ON view__demanda_productos TO role_produccion;

-- Tiempo requerido para completar el ensamblaje de un producto
CREATE OR REPLACE 
    DEFINER = role_view__tiempo_ensamblaje
VIEW view__tiempo_ensamblaje AS
    SELECT
        EtapasProduccion.id_producto,
        Productos.nombre,
        SUM(EtapasProduccion.tiempo_completar_operacion) AS `tiempo_ensamblaje`
    FROM 
        EtapasProduccion
        LEFT JOIN Productos USING(id_producto)
    GROUP BY EtapasProduccion.id_producto
    ORDER BY `tiempo_ensamblaje`;
GRANT SELECT ON view__tiempo_ensamblaje TO role_almacen;
GRANT SELECT ON view__tiempo_ensamblaje TO role_produccion;

-- Productos que no se puede fabricar debido a que alguna de sus estaciones de trabajo no está funcionando
CREATE OR REPLACE 
    DEFINER = role_view__productos_sin_ensamblaje_posible
VIEW view__productos_sin_ensamblaje_posible AS
    SELECT 
        p.id_producto AS id_producto,
        e_t.id_estacion_trabajo AS id_estacion_trabajo,
        e_t.condicion_funcionamiento AS condicion_funcionamiento
    FROM 
        Productos AS p
        LEFT JOIN EtapasProduccion AS e_p USING(id_producto)
        LEFT JOIN EstacionesTrabajo AS e_t USING(id_estacion_trabajo)
    WHERE e_t.condicion_funcionamiento in ('FALLA', 'MANTENIMIENTO');
GRANT SELECT ON view__productos_sin_ensamblaje_posible TO role_ventas;
GRANT SELECT ON view__productos_sin_ensamblaje_posible TO role_produccion;
GRANT SELECT ON view__productos_sin_ensamblaje_posible TO role_mantenimiento;
GRANT SELECT ON view__productos_sin_ensamblaje_posible TO role_sp__producir_producto;

-- Carga de trabajo por estación
CREATE OR REPLACE 
    DEFINER = role_view__carga_trabajo_estacion
VIEW view__carga_trabajo_estacion AS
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
GRANT SELECT ON  view__carga_trabajo_estacion TO role_produccion;
GRANT SELECT ON  view__carga_trabajo_estacion TO role_mantenimiento;