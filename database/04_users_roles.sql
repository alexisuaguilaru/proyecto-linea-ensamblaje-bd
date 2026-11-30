--------------------
-- ETAPA 04: Usuarios y roles de la Base de Datos.
--  Usuarios específicos para el acceso y consulta de la BD según su gerencia o área de trabajo
--  Roles para los DEFINERs en vistas, procedimientos y funciones
--------------------

-- Usuario especial con privilegios root
CREATE OR REPLACE USER 'admin_clo'@'localhost' IDENTIFIED BY 'admin_clo';
    GRANT ALL PRIVILEGES ON LineaEnsamblaje.* TO 'admin_clo'@'localhost' WITH GRANT OPTION;

-- Role y usuarios asociados al área de ventas
CREATE OR REPLACE ROLE role_ventas;
    GRANT 'role_ventas' TO 'admin_clo'@'localhost';
    
    CREATE USER 'gerente_ventas'@'localhost' IDENTIFIED BY 'ventas';
    GRANT 'role_ventas' TO 'gerente_ventas'@'localhost';
    GRANT SELECT ON Ordenes TO 'gerente_ventas'@'localhost';
    GRANT SELECT ON OrdenesProductos TO 'gerente_ventas'@'localhost';
    SET DEFAULT ROLE 'role_ventas' FOR 'gerente_ventas'@'localhost';

    CREATE USER 'empleado_ventas'@'localhost' IDENTIFIED BY 'ventas';
    GRANT 'role_ventas' TO 'empleado_ventas'@'localhost';
    SET DEFAULT ROLE 'role_ventas' FOR 'empleado_ventas'@'localhost';

-- Role y usuarios asociados al área de almacén
CREATE OR REPLACE ROLE role_almacen;
    GRANT 'role_almacen' TO 'admin_clo'@'localhost';

    CREATE USER 'gerente_almacen'@'localhost' IDENTIFIED BY 'almacen';
    GRANT 'role_almacen' TO 'gerente_almacen'@'localhost';
    GRANT SELECT ON MateriasPrimas TO 'gerente_almacen'@'localhost';
    GRANT SELECT ON Productos TO 'gerente_almacen'@'localhost';
    GRANT SELECT ON Proveedores TO 'gerente_almacen'@'localhost';
    GRANT SELECT ON Requerimientos TO 'gerente_almacen'@'localhost';
    SET DEFAULT ROLE 'role_almacen' FOR 'gerente_almacen'@'localhost';

    CREATE USER 'empleado_almacen'@'localhost' IDENTIFIED BY 'almacen';
    GRANT 'role_almacen' TO 'empleado_almacen'@'localhost';
    SET DEFAULT ROLE 'role_almacen' FOR 'empleado_almacen'@'localhost';

-- Role y usuarios asociados al área de producción 
CREATE OR REPLACE ROLE role_produccion;
    GRANT 'role_produccion' TO 'admin_clo'@'localhost';

    CREATE USER 'gerente_produccion'@'localhost' IDENTIFIED BY 'produccion';
    GRANT 'role_produccion' TO 'gerente_produccion'@'localhost';
    GRANT SELECT ON Productos TO 'gerente_produccion'@'localhost';
    GRANT SELECT ON OrdenesProductos TO 'gerente_produccion'@'localhost';
    GRANT SELECT ON EtapasProduccion TO 'gerente_produccion'@'localhost';
    GRANT SELECT ON EstacionesTrabajo TO 'gerente_produccion'@'localhost';
    SET DEFAULT ROLE 'role_produccion' FOR 'gerente_produccion'@'localhost';

    CREATE USER 'empleado_produccion'@'localhost' IDENTIFIED BY 'produccion';
    GRANT 'role_produccion' TO 'empleado_produccion'@'localhost';
    SET DEFAULT ROLE 'role_produccion' FOR 'empleado_produccion'@'localhost';

-- Role y usuarios asociados al área de mantenimiento 
CREATE OR REPLACE ROLE role_mantenimiento;
    GRANT 'role_mantenimiento' TO 'admin_clo'@'localhost';

    CREATE USER 'gerente_mantenimiento'@'localhost' IDENTIFIED BY 'mantenimiento';
    GRANT 'role_mantenimiento' TO 'gerente_mantenimiento'@'localhost';
    GRANT SELECT ON EstacionesTrabajo TO 'gerente_produccion'@'localhost';
    GRANT SELECT ON EtapasProduccion TO 'gerente_produccion'@'localhost';
    SET DEFAULT ROLE 'role_mantenimiento' FOR 'gerente_mantenimiento'@'localhost';

    CREATE USER 'empleado_mantenimiento'@'localhost' IDENTIFIED BY 'mantenimiento';
    GRANT 'role_mantenimiento' TO 'empleado_mantenimiento'@'localhost';
    SET DEFAULT ROLE 'role_mantenimiento' FOR 'empleado_mantenimiento'@'localhost';


-- Roles asociados a procedimientos y funciones almacenados
CREATE OR REPLACE ROLE role_sp__crear_ordenes;
    GRANT INSERT ON Ordenes TO role_sp__crear_ordenes;
    GRANT INSERT ON OrdenesProductos TO role_sp__crear_ordenes;
    GRANT SELECT(id_producto, precio_unidad) ON Productos TO role_sp__crear_ordenes;
    GRANT CREATE TEMPORARY TABLES ON LineaEnsamblaje.* TO role_sp__crear_ordenes;

CREATE OR REPLACE ROLE role_sp__buscar_orden;
    GRANT SELECT(id_orden, total) ON Ordenes TO role_sp__buscar_orden;
    GRANT SELECT(id_orden, id_producto, cantidad_unidades, subtotal, estado) ON OrdenesProductos TO role_sp__buscar_orden;
    GRANT SELECT(id_producto, nombre) ON Productos TO role_sp__buscar_orden;

CREATE OR REPLACE ROLE role_st__eliminar_orden;
    GRANT SELECT(id_orden) ON Ordenes TO role_st__eliminar_orden;
    GRANT SELECT(id_orden) ON OrdenesProductos TO role_st__eliminar_orden;
    GRANT DELETE ON Ordenes TO role_st__eliminar_orden;
    GRANT DELETE ON OrdenesProductos TO role_st__eliminar_orden;

CREATE OR REPLACE ROLE role_st__actualizar_orden;
    GRANT SELECT(id_orden, estado) ON Ordenes TO role_st__actualizar_orden;
    GRANT SELECT(id_orden, estado) ON OrdenesProductos TO role_st__actualizar_orden;
    GRANT UPDATE(estado) ON Ordenes TO role_st__actualizar_orden;

CREATE OR REPLACE ROLE role_sp__actualizar_productos_orden;
    GRANT SELECT(id_orden, id_producto, estado, cantidad_unidades) ON OrdenesProductos TO role_sp__actualizar_productos_orden;
    GRANT SELECT(id_producto, cantidad) ON Productos TO role_sp__actualizar_productos_orden;
    GRANT UPDATE(estado, fecha_completada) ON OrdenesProductos TO role_sp__actualizar_productos_orden;
    GRANT UPDATE(cantidad) ON Productos TO role_sp__actualizar_productos_orden;

CREATE OR REPLACE ROLE role_sp__producir_producto;
    GRANT SELECT(id_materia_prima, id_producto, cantidad) ON Requerimientos TO role_sp__producir_producto;
    GRANT SELECT(id_materia_prima, nombre, cantidad) ON MateriasPrimas TO role_sp__producir_producto;
    GRANT SELECT(id_producto, cantidad) ON Productos TO role_sp__producir_producto;
    GRANT UPDATE(cantidad) ON MateriasPrimas TO role_sp__producir_producto;
    GRANT UPDATE(cantidad) ON Productos TO role_sp__producir_producto;
    GRANT CREATE TEMPORARY TABLES ON LineaEnsamblaje.* TO role_sp__producir_producto;

CREATE OR REPLACE ROLE role_sp__ordenar_materias_primas;
    GRANT SELECT(id_materia_prima, cantidad) ON MateriasPrimas TO role_sp__ordenar_materias_primas;
    GRANT UPDATE(cantidad) ON MateriasPrimas TO role_sp__ordenar_materias_primas;

CREATE OR REPLACE ROLE role_sp__actualizar_condicion_estacion_trabajo;
    GRANT SELECT(id_estacion_trabajo, condicion_funcionamiento) ON EstacionesTrabajo TO role_sp__actualizar_condicion_estacion_trabajo;
    GRANT UPDATE(condicion_funcionamiento, ultimo_mantenimiento) ON EstacionesTrabajo TO role_sp__actualizar_condicion_estacion_trabajo;

-- Roles asociados a vistas
CREATE OR REPLACE ROLE role_view__resumen_ordenes;
    GRANT SELECT(fecha_peticion, total, estado) ON Ordenes TO role_view__resumen_ordenes;

CREATE OR REPLACE ROLE role_view__materias_disponibles;
    GRANT SELECT(nombre, cantidad) ON MateriasPrimas TO role_view__materias_disponibles;

CREATE OR REPLACE ROLE role_view__cantidad_producto;
    GRANT SELECT(id_producto, nombre, precio_unidad, cantidad) ON Productos TO role_view__cantidad_producto;

CREATE OR REPLACE ROLE role_view__ordenes_pendientes;
    GRANT SELECT(id_orden, comprador, fecha_peticion, estado) ON Ordenes TO role_view__ordenes_pendientes;

CREATE OR REPLACE ROLE role_view__condicion_estacion_trabajo;
    GRANT SELECT(id_estacion_trabajo, nombre, condicion_funcionamiento) ON EstacionesTrabajo TO role_view__condicion_estacion_trabajo;

CREATE OR REPLACE ROLE role_view__productos_ensamblar_pendientes;
    GRANT SELECT(id_producto, cantidad_unidades, estado) ON OrdenesProductos TO role_view__productos_ensamblar_pendientes;
    GRANT SELECT(id_producto, nombre, cantidad) ON Productos TO role_view__productos_ensamblar_pendientes;

CREATE OR REPLACE ROLE role_view__demanda_productos;
    GRANT SELECT(id_producto, cantidad_unidades) ON OrdenesProductos TO role_view__demanda_productos;
    GRANT SELECT(id_producto, nombre) ON Productos TO role_view__demanda_productos;

CREATE OR REPLACE ROLE role_view__tiempo_ensamblaje;
    GRANT SELECT(id_producto, tiempo_completar_operacion) ON EtapasProduccion TO role_view__tiempo_ensamblaje;
    GRANT SELECT(id_producto, nombre) ON Productos TO role_view__tiempo_ensamblaje;

CREATE OR REPLACE ROLE role_view__productos_sin_ensamblaje_posible;
    GRANT SELECT(id_producto) ON Productos TO role_view__productos_sin_ensamblaje_posible;
    GRANT SELECT(id_producto, id_estacion_trabajo) ON EtapasProduccion TO role_view__productos_sin_ensamblaje_posible;
    GRANT SELECT(id_estacion_trabajo, condicion_funcionamiento) ON EstacionesTrabajo TO role_view__productos_sin_ensamblaje_posible;

CREATE OR REPLACE ROLE role_view__carga_trabajo_estacion;
    GRANT SELECT(id_estacion_trabajo, id_producto, tiempo_completar_operacion) ON EtapasProduccion TO role_view__carga_trabajo_estacion;
    GRANT SELECT(id_estacion_trabajo, nombre) ON EstacionesTrabajo TO role_view__carga_trabajo_estacion;