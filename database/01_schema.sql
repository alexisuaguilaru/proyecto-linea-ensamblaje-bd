--------------------
-- PROYECTO DE BASE DE DATOS AVANZADAS
-- ELABORADO POR: Aguilar Uribe Alexis Uriel
-- Linea de Ensamblaje
--------------------

--------------------
-- NOTAS SOBRE DOCKER
--  Todas las siguientes instrucciones se ejecutan como `root@localhost`. 
--  Por defecto, el hostname para root es `%`, el cual se debe definir como `localhost` con una variable de ambiente.
--  De igual forma, se tiene que definir el hostname para el usuario que se crea desde las variables de ambiente para evitar que sea `%`.
--------------------


--------------------
-- ETAPA 01: Esquema (DDL) de la Base de Datos.
--  Creación de la base de datos (DB)
--  Definición de las tablas y relaciones en la DB
--------------------

-- -- Creación y conexión inicial a la base de datos del proyecto (`LineaEnsamblaje`)
CREATE OR REPLACE DATABASE LineaEnsamblaje CHARACTER SET = utf8;
USE LineaEnsamblaje;

-- -- Definición de las diferentes tablas y relaciones presentadas en el diagrama lógico-relacional
-- -- Adicional a los campos que se muestran en el DLR, también se añaden restricciones (checks) sobre los valores que se ingresan
CREATE TABLE IF NOT EXISTS Proveedores (
    id_proveedor INT PRIMARY KEY CHECK (0 < id_proveedor),
    nombre VARCHAR(256) NOT NULL,
    categorias TEXT NOT NULL CHECK(categorias REGEXP '[A-Za-z,\s]+')
);

CREATE TABLE IF NOT EXISTS MateriasPrimas (
    id_materia_prima INT PRIMARY KEY,
    id_proveedor INT NOT NULL,
    nombre VARCHAR(256) NOT NULL,
    cantidad INT NOT NULL CHECK(0 <= cantidad),
    CONSTRAINT fk_id_materias_proveedor FOREIGN KEY (id_proveedor) REFERENCES Proveedores(id_proveedor) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS Productos (
    id_producto INT PRIMARY KEY,
    nombre VARCHAR(256) NOT NULL,
    descripcion TEXT NOT NULL,
    precio_unidad DECIMAL(10,2) NOT NULL CHECK(0 < precio_unidad),
    cantidad INT NOT NULL CHECK(0 <= cantidad)
);

CREATE TABLE IF NOT EXISTS Requerimientos (
    id_materia_prima INT NOT NULL,
    id_producto INT NOT NULL,
    cantidad INT NOT NULL CHECK(0 <= cantidad),
    CONSTRAINT fk_id_requerimientos_materia_prima FOREIGN KEY (id_materia_prima) REFERENCES MateriasPrimas(id_materia_prima) ON DELETE CASCADE,
    CONSTRAINT fk_id_requerimientos_producto FOREIGN KEY (id_producto) REFERENCES Productos(id_producto) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS EstacionesTrabajo (
    id_estacion_trabajo INT PRIMARY KEY,
    nombre VARCHAR(256) NOT NULL,
    condicion_funcionamiento ENUM('EXCELENTE', 'NORMAL', 'FALLA', 'MANTENIMIENTO') NOT NULL,
    ultimo_mantenimiento DATE NOT NULL,
    tiempo_evaluacion DECIMAL(3,2) NOT NULL CHECK(0 < tiempo_evaluacion)
);

CREATE TABLE IF NOT EXISTS HistorialMantenimientoEstacionesTrabajo(
    id_estacion_trabajo INT NOT NULL,
    fecha_mantenimiento DATE NOT NULL,
    CONSTRAINT fk_id_mantenimiento_estacion_trabajo FOREIGN KEY (id_estacion_trabajo) REFERENCES EstacionesTrabajo(id_estacion_trabajo) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS EtapasProduccion (
    id_producto INT NOT NULL,
    id_estacion_trabajo INT NOT NULL,
    tiempo_completar_operacion DECIMAL(8,4) NOT NULL,
    numero_secuencia INT NOT NULL CHECK(0 < numero_secuencia),
    CONSTRAINT fk_id_etapas_producto FOREIGN KEY (id_producto) REFERENCES Productos(id_producto) ON DELETE CASCADE,
    CONSTRAINT fk_id_etapas_estacion_trabajo FOREIGN KEY (id_estacion_trabajo) REFERENCES EstacionesTrabajo(id_estacion_trabajo) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS Ordenes (
    id_orden UUID DEFAULT UUID_v7() PRIMARY KEY,
    fecha_peticion DATE NOT NULL,
    fecha_completada DATE,
    estado ENUM('PENDIENTE', 'PROCESANDO', 'COMPLETADA') NOT NULL DEFAULT 'PENDIENTE',
    total DECIMAL(16,2) NOT NULL CHECK(0 < total),
    comprador VARCHAR(256) NOT NULL
);

CREATE TABLE IF NOT EXISTS OrdenesProductos (
    id_orden UUID NOT NULL,
    id_producto INT NOT NULL,
    cantidad_unidades INT NOT NULL CHECK(0 < cantidad_unidades),
    fecha_completada DATE,
    estado ENUM('PENDIENTE', 'PROCESANDO', 'COMPLETADA') NOT NULL DEFAULT 'PENDIENTE',
    subtotal DECIMAL(13,2) NOT NULL CHECK(0 < subtotal),
    CONSTRAINT fk_id_ordenes_orden FOREIGN KEY (id_orden) REFERENCES Ordenes(id_orden) ON DELETE CASCADE,
    CONSTRAINT fk_id_ordenes_producto FOREIGN KEY (id_producto) REFERENCES Productos(id_producto) ON DELETE CASCADE
);