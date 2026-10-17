## Diagrama Lógico Relacional

```mermaid
---
title: Línea de Ensamblaje
---
erDiagram
direction LR

Proveedores {
    INT id_proveedor
    VARCHAR nombre
}

MateriasPrimas {
    INT id_materia_prima
    VARCHAR id_proveedor
    VARCHAR nombre
    INT stock
}

Requerimientos {
    INT id_materia_prima
    INT id_producto
    INT cantidad
}

Productos {
    INT id_producto
    VARCHAR nombre
    TEXT descripcion
    DECIMAL precio_unidad
    INT stock
}

EtapasProducción {
    INT id_producto
    INT id_estacion_trabajo
    DECIMAL tiempo_completar_operacion
    INT numero_secuencia
}

EstacionesTrabajo {
    INT id_estacion_trabajo
    ENUM condicion_funcionamiento
    DATE ultimo_mantenimiento
}

OrdenesProductos {
    INT id_orden
    INT id_producto
    INT cantidad_unidades
    DECIMAL subtotal
}

Ordenes {
    INT id_orden
    DATE fecha_peticion
    ENUM estado 
    DECIMAL total
}

Proveedores ||--o{ MateriasPrimas :.
MateriasPrimas ||--o{ Requerimientos :.
Requerimientos }|--|| Productos :.
Productos ||--|{ EtapasProducción :.
EtapasProducción }o--|| EstacionesTrabajo :.
Productos ||--o{ OrdenesProductos :.
OrdenesProductos }|--|| Ordenes :.
```

## Usuarios y Roles 
* Almacén: MateriasPrimas, Productos
* Suministros: Proveedores, MateriasPrimas
* Producción: Productos, OrdenesProductos, Ordenes
* Mantenimiento: Requerimientos, Productos, EtapasProducción, EstacionesTrabajo
* Ventas: Ordenes, OrdenesProductos

* Personas específicas
* Roles para vistas

## Views / Tablas temporales
* Tabla de ventas resumidas de los últimos siete días
* Materias primas disponibles
* Productos en stock
* Ordenes pendientes

## Triggers
* EncargarMásMateriasPrimas: Dado un umbral en el stock de materias primas, generar un orden de compra de materias primas con proveedores

## Transacciones / Funciones / Procesos Almacenados
* ProcesarOrden: Dada la ID de una orden, realizar el encargo con los productos y materias disponibles
* EnsamblarProductos: Dado un producto y la cantidad a producir, se realizan las operaciones para producirlo
* VerificarDisponibilidad: Dado un producto y una cantidad, se verifica su disponibilidad en stock
* CalcularCostoOrden: Dado la ID de una orden, calcular su costo con base a los productos que la conforman