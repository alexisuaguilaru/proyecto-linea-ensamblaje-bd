--------------------
-- ETAPA 05: Procedimiento almacenados de la Base de Datos.
--  Los procedimientos tienen el propósito de insertar datos de forma integra
--  Adicional, se le proporciona los privilegios de ejecución a roles y usuarios específicos
--------------------

-- Procedimiento para crear una nueva orden dada una lista de productos. 
-- Devuelve el ID de la orden creada
DELIMITER //
CREATE OR REPLACE 
    DEFINER = role_sp__crear_ordenes 
PROCEDURE sp__CrearOrden (
    IN _comprador VARCHAR(256),
    IN _fecha_peticion DATE,
    IN _productos JSON,
    OUT _id_orden UUID
)
BEGIN 
    DECLARE _total DECIMAL(16,2);

    IF _fecha_peticion IS NULL THEN
        SET _fecha_peticion = CURDATE();
    END IF;

    CREATE TEMPORARY TABLE IF NOT EXISTS temp_OrdenesProductos (
        id_orden UUID,
        id_producto INT,
        cantidad_unidades INT,
        subtotal DECIMAL(13,2)
    );

    INSERT INTO temp_OrdenesProductos (id_orden, id_producto, cantidad_unidades, subtotal)
    SELECT 
        _id_orden,
        _orden.id_producto,
        _orden.cantidad_unidades,
        _orden.cantidad_unidades*Productos.precio_unidad
    FROM JSON_TABLE(
        _productos,
        '$[*]' COLUMNS (
            id_producto INT PATH '$.id_producto',
            cantidad_unidades INT PATH '$.cantidad_unidades'
        )
    ) AS _orden
    LEFT JOIN Productos USING (id_producto);

    SELECT SUM(subtotal) INTO _total FROM temp_OrdenesProductos;
    
    IF _total IS NULL THEN
        SET _id_orden = NULL;
    ELSE 
        SET _id_orden = UUID_v7();

        INSERT INTO Ordenes (id_orden, fecha_peticion, comprador, total) 
        VALUES (_id_orden, _fecha_peticion, _comprador, _total);

        INSERT INTO OrdenesProductos (id_orden, id_producto, cantidad_unidades, subtotal)
        SELECT id_orden, id_producto, cantidad_unidades, subtotal FROM temp_OrdenesProductos;
    END IF;
    DROP TEMPORARY TABLE IF EXISTS temp_OrdenesProductos;
END //
DELIMITER ;
GRANT EXECUTE ON PROCEDURE sp__CrearOrden TO role_sp__crear_ordenes;
GRANT EXECUTE ON PROCEDURE sp__CrearOrden TO 'root'@'localhost';
GRANT EXECUTE ON PROCEDURE sp__CrearOrden TO role_ventas;


-- Procedimiento para buscar una orden y obtener el precio total y los productos que la componen
-- Devuelve el estado de la búsqueda donde:
-- -- 0: Búsqueda correcta
-- -- -1: No existe orden con tal ID
DELIMITER //
CREATE OR REPLACE
    DEFINER = role_sp__buscar_orden
PROCEDURE sp__BuscarOrden (
    IN _id_orden UUID,
    OUT _busqueda TINYINT 
)
BEGIN 
    DECLARE _existe_orden TINYINT;

    SELECT COUNT(id_orden) INTO _existe_orden
    FROM Ordenes
    WHERE id_orden = _id_orden;

    IF _existe_orden=1 THEN
        SET _busqueda = 0;

        SELECT total AS total_orden
        FROM Ordenes
        WHERE id_orden = _id_orden;

        SELECT 
            p.nombre AS nombre_producto,
            o_p.cantidad_unidades AS unidades_producto,
            o_p.subtotal AS subtotal_product
        FROM OrdenesProductos AS o_p
            LEFT JOIN Productos AS p USING (id_producto)
        WHERE o_p.id_orden = _id_orden;
    ELSE
        SET _busqueda = -1;
    END IF;
END // 
DELIMITER ;
GRANT EXECUTE ON PROCEDURE sp__BuscarOrden TO role_sp__buscar_orden;
GRANT EXECUTE ON PROCEDURE sp__BuscarOrden TO 'root'@'localhost';
GRANT EXECUTE ON PROCEDURE sp__BuscarOrden TO role_ventas;


-- Procedimiento para eliminar una orden dada su ID
-- Devuelve el estado de la eliminación donde:
-- -- 0: Eliminación correcta
-- -- -1: No existe orden con tal ID
DELIMITER //
CREATE OR REPLACE
    DEFINER = role_st__eliminar_orden
PROCEDURE st__EliminarOrden(
    IN _id_orden UUID,
    OUT _eliminacion TINYINT 
)
BEGIN
    DECLARE _existe_orden TINYINT;

    SELECT COUNT(id_orden) INTO _existe_orden
    FROM Ordenes
    WHERE id_orden = _id_orden;

    IF _existe_orden=1 THEN
        DELETE FROM Ordenes
        WHERE id_orden = _id_orden;
        SET _eliminacion = 0;
    ELSE
        SET _eliminacion = -1;
    END IF;
END //
DELIMITER ;
GRANT EXECUTE ON PROCEDURE st__EliminarOrden TO role_st__eliminar_orden;
GRANT EXECUTE ON PROCEDURE st__EliminarOrden TO 'root'@'localhost';
GRANT EXECUTE ON PROCEDURE st__EliminarOrden TO role_ventas;

-- Procedimiento para actualizar el estado de una orden realizando la actualización lógica y consumo de los productos disponibles
-- -- 0: Actualización correcta. Suficiente productos disponibles
-- -- -1: La ID de la orden no existe. Productos en inventario insuficientes
DELIMITER //
CREATE OR REPLACE 
    DEFINER = role_st__actualizar_orden
PROCEDURE st__ActualizarOrden(
    IN _id_orden UUID,
    IN _nuevo_estado ENUM('PENDIENTE', 'PROCESANDO', 'COMPLETADA'),
    OUT _actualizacion TINYINT 
)
BEGIN
    DECLARE _estado_actual VARCHAR(16);
    DECLARE _orden_productos_totales INT;
    DECLARE _orden_productos_procesando INT;
    DECLARE _orden_productos_completadas INT;

    SELECT estado INTO _estado_actual
    FROM Ordenes
    WHERE id_orden = _id_orden;

    IF _estado_actual IS NULL THEN 
        SET _actualizacion = -1;

    ELSEIF _estado_actual = 'PENDIENTE' AND _nuevo_estado = 'PROCESANDO' THEN
        SELECT COUNT(id_orden) INTO _orden_productos_procesando
        FROM OrdenesProductos
        WHERE id_orden = _id_orden AND estado = 'PROCESANDO';

        IF 0<_orden_productos_procesando THEN
            UPDATE Ordenes
            SET estado = 'PROCESANDO'
            WHERE id_orden = _id_orden;
            SET _actualizacion = 0;
        ELSE 
            SET _actualizacion = -1;
        END IF;

    ELSEIF _estado_actual = 'PROCESANDO' AND _nuevo_estado = 'COMPLETADA' THEN
        SELECT COUNT(id_orden) INTO _orden_productos_completadas
        FROM OrdenesProductos
        WHERE id_orden = _id_orden AND estado = 'COMPLETADA';

        SELECT COUNT(id_orden) INTO _orden_productos_totales
        FROM OrdenesProductos
        WHERE id_orden = _id_orden;

        IF _orden_productos_completadas=_orden_productos_totales THEN
            UPDATE Ordenes
            SET estado = 'COMPLETADA'
            WHERE id_orden = _id_orden;
            SET _actualizacion = 0;
        ELSE
            SET _actualizacion = -1;
        END IF;

    ELSE
        SET _actualizacion = -1;
    END IF;
END //
DELIMITER ; 
GRANT EXECUTE ON PROCEDURE st__ActualizarOrden TO role_st__actualizar_orden;
GRANT EXECUTE ON PROCEDURE st__ActualizarOrden TO 'root'@'localhost';
GRANT EXECUTE ON PROCEDURE st__ActualizarOrden TO role_ventas;
GRANT EXECUTE ON PROCEDURE st__ActualizarOrden TO role_produccion;


-- Procedimiento para actualizar el estado de los productos en una orden
-- Devuelve el estado de la actualización realizada donde: 
-- -- 0: Actualización correctamente
-- -- -1: ID de orden o producto no existentes. Actualización incorrecta. Productos insuficientes y se muestran cuántos
DELIMITER //
CREATE OR REPLACE
    DEFINER = role_sp__actualizar_productos_orden
PROCEDURE sp__ActualizarProductosEnOrden(
    IN _id_orden UUID,
    IN _id_producto INT, 
    IN _nuevo_estado ENUM('PENDIENTE', 'PROCESANDO', 'COMPLETADA'),
    OUT _actualizacion TINYINT
) 
BEGIN
    DECLARE _estado_actual VARCHAR(16);
    DECLARE _unidades_disponibles INT;
    DECLARE _unidades_orden INT;

    SELECT estado INTO _estado_actual
    FROM OrdenesProductos 
    WHERE id_orden = _id_orden AND id_producto = _id_producto;

    IF _estado_actual IS NULL THEN 
        SET _actualizacion = -1;

    ELSEIF _estado_actual = 'PENDIENTE' AND _nuevo_estado = 'PROCESANDO' THEN
        UPDATE OrdenesProductos
        SET estado = _nuevo_estado
        WHERE id_orden = _id_orden AND id_producto = _id_producto;

        SET _actualizacion = 0;

    ELSEIF _estado_actual = 'PROCESANDO' AND _nuevo_estado = 'COMPLETADA' THEN
        SELECT cantidad_unidades INTO _unidades_orden
        FROM OrdenesProductos 
        WHERE id_orden = _id_orden AND id_producto = _id_producto;

        SELECT cantidad INTO _unidades_disponibles
        FROM Productos
        WHERE id_producto = _id_producto;

        IF _unidades_orden <= _unidades_disponibles THEN
            UPDATE OrdenesProductos
            SET estado = _nuevo_estado
            WHERE id_orden = _id_orden AND id_producto = _id_producto;

            UPDATE Productos
            SET cantidad = cantidad-_unidades_orden
            WHERE id_producto = _id_producto;
            
            SET _actualizacion = 0;
        ELSE 
            SELECT _unidades_orden-_unidades_disponibles AS unidades_faltantes;
            SET _actualizacion = -1;
        END IF;

    ELSE
        SET _actualizacion = -1;
    END IF;
END //
DELIMITER ;
GRANT EXECUTE ON PROCEDURE sp__ActualizarProductosEnOrden TO role_sp__actualizar_productos_orden;
GRANT EXECUTE ON PROCEDURE sp__ActualizarProductosEnOrden TO 'root'@'localhost';
GRANT EXECUTE ON PROCEDURE sp__ActualizarProductosEnOrden TO role_ventas;
GRANT EXECUTE ON PROCEDURE sp__ActualizarProductosEnOrden TO role_produccion;


-- Procedimiento para producir (añadir) más cantidad de un cierto producto
-- Devuelve el estado de la actualización realizada donde: 
-- -- 0: Se realizó la actualización correctamente. No materias primas faltantes 
-- -- -1: Por al menos una de las materias primas para producir la cantidad solicitada es insuficiente o una de las máquinas involucradas está en falla o mantenimiento
DELIMITER //
CREATE OR REPLACE
    DEFINER = role_sp__producir_producto
PROCEDURE sp__ProducirProducto(
    IN _id_producto INT, 
    IN _cantidad_producir INT,
    OUT _produccion TINYINT
)
BEGIN 
    DECLARE _materias_insuficientes INT;
    DECLARE _es_producible INT;

    SET _materias_insuficientes = 0;
    SET _es_producible = 0;

    CREATE TEMPORARY TABLE IF NOT EXISTS temp_MateriasPrimasDisReq (
        nombre_materia VARCHAR(256),
        id_materia_prima INT,
        materia_prima_disponibles INT,
        materia_prima_requerida INT
    );

    INSERT INTO temp_MateriasPrimasDisReq (nombre_materia, id_materia_prima, materia_prima_disponibles, materia_prima_requerida)
    SELECT 
        m_p.nombre AS nombre_materia,
        m_p.id_materia_prima AS id_materia_prima, 
        m_p.cantidad AS materia_prima_disponibles,  
        r.cantidad*_cantidad_producir AS materia_prima_requerida
    FROM Requerimientos AS r
        INNER JOIN MateriasPrimas AS m_p USING(id_materia_prima)
    WHERE r.id_producto = _id_producto;

    SELECT COUNT(*) INTO _materias_insuficientes FROM temp_MateriasPrimasDisReq WHERE materia_prima_disponibles < materia_prima_requerida;
    SELECT COUNT(*) INTO _es_producible FROM view__productos_sin_ensamblaje_posible WHERE id_producto = _id_producto;

    IF (0 < _materias_insuficientes) OR (0 < _es_producible) THEN
        SELECT * FROM temp_MateriasPrimasDisReq WHERE materia_prima_disponibles < materia_prima_requerida;
        SELECT id_estacion_trabajo, condicion_funcionamiento FROM view__productos_sin_ensamblaje_posible WHERE id_producto = _id_producto;
        SET _produccion = -1;
    ELSE 
        FOR _materia_prima IN (SELECT id_materia_prima, materia_prima_requerida FROM temp_MateriasPrimasDisReq)
        DO 
            UPDATE MateriasPrimas
            SET cantidad = cantidad-_materia_prima.materia_prima_requerida
            WHERE id_materia_prima = _materia_prima.id_materia_prima;
        END FOR;

        UPDATE Productos
        SET cantidad = cantidad+_cantidad_producir
        WHERE id_producto = _id_producto;

        SET _produccion = 0;
    END IF; 

    DROP TEMPORARY TABLE IF EXISTS temp_MateriasPrimasDisReq;
END // 
DELIMITER ;
GRANT EXECUTE ON PROCEDURE sp__ProducirProducto TO role_sp__producir_producto;
GRANT EXECUTE ON PROCEDURE sp__ProducirProducto TO 'root'@'localhost';
GRANT EXECUTE ON PROCEDURE sp__ProducirProducto TO role_produccion;


-- Procedimiento para ordenar (añadir) más cantidad de una cierta materia prima
-- Devuelve el estado de la actualización realizada donde: 
-- -- 0: Se añadió (ordenó) correctamente más materia prima de la solicitada
-- -- -1: El ID de la materia prima no existe o es inválido
DELIMITER //
CREATE OR REPLACE
    DEFINER = role_sp__ordenar_materias_primas
PROCEDURE sp__OrdenarMateriasPrimas(
    IN _id_materia_prima INT,
    IN _cantidad_ordenar INT,
    OUT _actualizacion TINYINT
)
BEGIN
    DECLARE _existe_materia_prima TINYINT;

    SELECT COUNT(*) INTO _existe_materia_prima
    FROM MateriasPrimas
    WHERE id_materia_prima = _id_materia_prima;

    IF 0 < _existe_materia_prima THEN 
        UPDATE MateriasPrimas
        SET cantidad = cantidad+_cantidad_ordenar
        WHERE id_materia_prima = _id_materia_prima;

        SET _actualizacion = 0;
    ELSE
        SET _actualizacion = -1;
    END IF;
END //
DELIMITER ;
GRANT EXECUTE ON PROCEDURE sp__OrdenarMateriasPrimas TO role_sp__ordenar_materias_primas;
GRANT EXECUTE ON PROCEDURE sp__OrdenarMateriasPrimas TO 'root'@'localhost';
GRANT EXECUTE ON PROCEDURE sp__OrdenarMateriasPrimas TO role_almacen;
GRANT EXECUTE ON PROCEDURE sp__OrdenarMateriasPrimas TO role_produccion;


-- Procedimiento para actualizar la condición de funcionamiento de una estación de trabajo
-- Devuelve el estado de la actualización donde:
-- -- 0: Se realizó correctamente la actualización de la condición (transición a una condición valida)
-- -- -1: La ID de la estación de trabajo no existe o es invalida. Actualización de condición inválida
DELIMITER //
CREATE OR REPLACE 
    DEFINER = role_sp__actualizar_condicion_estacion_trabajo
PROCEDURE sp__ActualizarCondicionEstacionTrabajo(
    IN _id_estacion_trabajo INT,
    IN _nueva_condicion ENUM('EXCELENTE', 'NORMAL', 'FALLA', 'MANTENIMIENTO'),
    OUT _actualizacion TINYINT
)
BEGIN
    DECLARE _condicion_actual VARCHAR(16);

    SELECT condicion_funcionamiento INTO _condicion_actual
    FROM EstacionesTrabajo
    WHERE id_estacion_trabajo = _id_estacion_trabajo;

    IF _condicion_actual IS NULL THEN
        SET _actualizacion = -1;
    
    ELSEIF _condicion_actual = 'EXCELENTE' AND _nueva_condicion = 'NORMAL' THEN 
        UPDATE EstacionesTrabajo
        SET condicion_funcionamiento = _nueva_condicion
        WHERE id_estacion_trabajo = _id_estacion_trabajo;
        SET _actualizacion = 0;
    
    ELSEIF _condicion_actual = 'NORMAL' AND _nueva_condicion = 'FALLA' THEN 
        UPDATE EstacionesTrabajo
        SET condicion_funcionamiento = _nueva_condicion
        WHERE id_estacion_trabajo = _id_estacion_trabajo;
        SET _actualizacion = 0;
    
    ELSEIF _condicion_actual = 'FALLA' AND _nueva_condicion = 'MANTENIMIENTO' THEN 
        UPDATE EstacionesTrabajo
        SET condicion_funcionamiento = _nueva_condicion
        WHERE id_estacion_trabajo = _id_estacion_trabajo;
        SET _actualizacion = 0;
    
    ELSEIF _condicion_actual = 'MANTENIMIENTO' AND _nueva_condicion = 'EXCELENTE' THEN 
        UPDATE EstacionesTrabajo
        SET condicion_funcionamiento = _nueva_condicion
        WHERE id_estacion_trabajo = _id_estacion_trabajo;

        UPDATE EstacionesTrabajo
        SET ultimo_mantenimiento = CURDATE()
        WHERE id_estacion_trabajo = _id_estacion_trabajo;

        SET _actualizacion = 0;
    
    ELSE
        SET _actualizacion = -1;
    END IF;
END //
DELIMITER ;
GRANT EXECUTE ON PROCEDURE sp__ActualizarCondicionEstacionTrabajo TO role_sp__actualizar_condicion_estacion_trabajo;
GRANT EXECUTE ON PROCEDURE sp__ActualizarCondicionEstacionTrabajo TO 'root'@'localhost';
GRANT EXECUTE ON PROCEDURE sp__ActualizarCondicionEstacionTrabajo TO role_mantenimiento;