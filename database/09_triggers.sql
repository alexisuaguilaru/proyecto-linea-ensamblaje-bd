--------------------
-- ETAPA 09: Definición de triggers de la Base de Datos.
--  Triggers para realizar operaciones y registros secundarios según eventos en la base de datos
--------------------

-- Trigger para actualizar el estado de una orden según las actualizaciones que se realicen a sus productos que la conforman
DELIMITER //
CREATE OR REPLACE TRIGGER trg_actualizar_estado_orden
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
    END IF;
END //
DELIMITER ;