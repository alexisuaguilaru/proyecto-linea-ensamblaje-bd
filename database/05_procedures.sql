--------------------
-- ETAPA 05: Procedimiento almacenados de la Base de Datos.
--  Los procedimientos tienen el propósito de insertar datos de forma integra
--  Adicional, se le proporciona los privilegios de ejecución a roles y usuarios específicos
--------------------

DELIMITER //

CREATE OR REPLACE 
    DEFINER = crear_ordenes 
PROCEDURE CrearOrden (
    IN _comprador VARCHAR(256),
    IN _fecha_peticion DATE,
    IN _productos JSON
)
BEGIN 
    DECLARE _id_orden UUID;
    DECLARE _total DECIMAL(16,2);

    SET _id_orden = UUID_v7();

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

    INSERT INTO Ordenes (id_orden, fecha_peticion, comprador, total) 
    VALUES (_id_orden, _fecha_peticion, _comprador, _total);

    INSERT INTO OrdenesProductos (id_orden, id_producto, cantidad_unidades, subtotal)
    SELECT id_orden, id_producto, cantidad_unidades, subtotal FROM temp_OrdenesProductos;

    DROP TEMPORARY TABLE IF EXISTS temp_OrdenesProductos;

END //

DELIMITER ;

GRANT EXECUTE ON PROCEDURE LineaEnsamblaje.CrearOrden TO crear_ordenes;
GRANT EXECUTE ON PROCEDURE LineaEnsamblaje.CrearOrden TO 'root'@'localhost';