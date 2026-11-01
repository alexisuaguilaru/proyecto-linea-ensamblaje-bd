--------------------
-- ETAPA 04: Usuarios y roles de la Base de Datos.
--  Usuarios específicos para el acceso y consulta de la BD
--  Roles para los DEFINERs en vistas, procedimientos y funciones
--------------------

CREATE OR REPLACE ROLE crear_ordenes;
GRANT INSERT, SELECT(id_orden) ON Ordenes TO crear_ordenes;
GRANT INSERT, SELECT(id_orden, subtotal) ON OrdenesProductos TO crear_ordenes;
GRANT SELECT(id_producto, precio_unidad) ON Productos TO crear_ordenes;
GRANT CREATE TEMPORARY TABLES ON LineaEnsamblaje.* TO crear_ordenes;

CREATE USER 'ventas'@'%' IDENTIFIED BY 'ventas';
GRANT 'crear_ordenes' TO 'ventas'@'%';
SET DEFAULT ROLE 'crear_ordenes' FOR 'ventas'@'%';