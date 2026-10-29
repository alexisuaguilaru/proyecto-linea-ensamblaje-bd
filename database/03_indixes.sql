--------------------
-- ETAPA 03: Indices de la Base de Datos.
--  Los indices considerados son para optimizar consultas, vistas y funciones.
--------------------

CREATE OR REPLACE INDEX idx_requerimientos_id_materias ON Requerimientos (id_materia_prima);
CREATE OR REPLACE INDEX idx_estaciones_condicion_funcionamiento ON EstacionesTrabajo (condicion_funcionamiento);
CREATE OR REPLACE INDEX idx_estaciones_condicion_ultimo_mantenimiento ON EstacionesTrabajo (ultimo_mantenimiento);
CREATE OR REPLACE INDEX idx_etapas_id_producto ON EtapasProduccion (id_producto);
CREATE OR REPLACE INDEX idx_ordenes_fecha_peticion ON Ordenes (fecha_peticion);
CREATE OR REPLACE INDEX idx_ordenes_estado ON Ordenes (estado);
CREATE OR REPLACE INDEX idx_ordenes_productos_id_orden ON OrdenesProductos (id_orden);