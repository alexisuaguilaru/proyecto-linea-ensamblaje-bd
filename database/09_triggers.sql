--------------------
-- ETAPA 09: Definición de triggers de la Base de Datos.
--  Triggers para realizar operaciones y registros secundarios según eventos en la base de datos
--------------------

-- Trigger para actualizar el estado de una orden según las actualizaciones que se realicen a sus productos que la conforman
DELIMITER //
CREATE OR REPLACE TRIGGER trg__actualizar_estado_orden
AFTER UPDATE ON OrdenesProductos FOR EACH ROW
BEGIN 
    DECLARE _productos_orden_total INT;
    DECLARE _productos_orden_completadas INT;

    IF OLD.estado = 'PENDIENTE' AND NEW.estado = 'PROCESANDO' THEN 
        UPDATE Ordenes
        SET estado = 'PROCESANDO'
        WHERE id_orden = OLD.id_orden;
    ELSEIF OLD.estado = 'PROCESANDO' AND NEW.estado = 'COMPLETADA' THEN 
        SELECT COUNT(*) INTO _productos_orden_total
        FROM OrdenesProductos 
        WHERE id_orden = OLD.id_orden;

        SELECT COUNT(*) INTO _productos_orden_completadas
        FROM OrdenesProductos 
        WHERE id_orden = OLD.id_orden AND estado = 'COMPLETADA';

        IF _productos_orden_completadas = _productos_orden_total THEN 
            UPDATE Ordenes
            SET estado = 'COMPLETADA'
            WHERE id_orden = OLD.id_orden;

            UPDATE Ordenes
            SET fecha_completada = CURDATE()
            WHERE id_orden = OLD.id_orden;
        END IF;
    ELSEIF OLD.estado = 'COMPLETADA' AND NEW.estado IN ('PENDIENTE', 'PROCESANDO') THEN
        UPDATE Ordenes
        SET estado = 'PROCESANDO'
        WHERE id_orden = OLD.id_orden;

        UPDATE Ordenes
        SET fecha_completada = NULL
        WHERE id_orden = OLD.id_orden;
    END IF;
END //
DELIMITER ;


-- Trigger para hacer devolución o deshacer descuento de un producto marcado como completado en caso de ser eliminado
DELIMITER //
CREATE OR REPLACE TRIGGER trg__eliminar_orden_con_devolucion_productos_completados
AFTER DELETE ON OrdenesProductos FOR EACH ROW
BEGIN 
    IF OLD.estado = 'COMPLETADA' THEN
        UPDATE Productos
        SET cantidad = cantidad+OLD.cantidad_unidades
        WHERE id_producto = OLD.id_producto; 
    END IF;
END //
DELIMITER ;


-- Trigger para generar un historial de los mantenimientos aplicados a las estaciones de trabajo
DELIMITER //
CREATE OR REPLACE TRIGGER trg__actualizar_historial_mantenimiento
AFTER UPDATE ON EstacionesTrabajo FOR EACH ROW
BEGIN 
    IF OLD.condicion_funcionamiento = 'MANTENIMIENTO' AND NEW.condicion_funcionamiento = 'EXCELENTE' THEN
        INSERT INTO HistorialMantenimientoEstacionesTrabajo (id_estacion_trabajo, fecha_mantenimiento) 
        VALUES (NEW.id_estacion_trabajo, NEW.ultimo_mantenimiento);
    END IF;
END //
DELIMITER ;