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
    TEXT categorias
}

MateriasPrimas {
    INT id_materia_prima
    INT id_proveedor
    VARCHAR nombre
    INT cantidad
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
    INT cantidad
}

EtapasProduccion {
    INT id_producto
    INT id_estacion_trabajo
    DECIMAL tiempo_completar_operacion
    INT numero_secuencia
}

EstacionesTrabajo {
    INT id_estacion_trabajo
    ENUM condicion_funcionamiento
    DATE ultimo_mantenimiento
    DECIMAL tiempo_evaluacion
}

OrdenesProductos {
    INT id_orden
    INT id_producto
    INT cantidad_unidades
    ENUM estado
    DECIMAL subtotal
}

Ordenes {
    INT id_orden
    DATE fecha_peticion
    ENUM estado
    DECIMAL total
    TEXT comprador
}

Proveedores ||--o{ MateriasPrimas :.
MateriasPrimas ||--o{ Requerimientos :.
Requerimientos }|--|| Productos :.
Productos ||--|{ EtapasProduccion :.
EtapasProduccion }o--|| EstacionesTrabajo :.
Productos ||--o{ OrdenesProductos :.
OrdenesProductos }|--|| Ordenes :.
```

## Usuarios y Roles 
* Almacén: MateriasPrimas, Productos
* Suministros: Proveedores, MateriasPrimas
* Producción: Productos, OrdenesProductos, Ordenes
* Mantenimiento: Requerimientos, Productos, EtapasProducción, EstacionesTrabajo
* Ventas: Ordenes, OrdenesProductos

* Usuarios específicos (Jefes y Supervisores)
* Roles para vistas

## Views
* Tabla de ventas resumidas de los últimos siete días
* Materias primas disponibles
* Productos en stock
* Ordenes pendientes
* Productos a ensamblar para completar ordenes pendientes
* Carga de trabajo por estación (tiempo que estará funcionando según los productos a ensamblar)
* Productos con mayor demanda
* Tiempo requerido para completar el ensamblaje de un producto

## Triggers
* ActivarMantenimientoEstacionTrabajo: Si una estación de trabajo entra en falla, cambiar su estado en mantenimiento después de la evaluación
* CambiarEstadoOrden: Conforme los productos individuales de cada orden vayan completando, cambiar el estado de la orden hasta que todos se haya realizado

## Transacciones / Funciones / Procesos Almacenados
* ProcesarOrden: Dada la ID de una orden, realizar el encargo con los productos y materias disponibles
* EnsamblarProductos: Dado un producto y la cantidad a producir, se realizan las operaciones para producirlo
* VerificarDisponibilidad: Dado un producto y una cantidad, se verifica su disponibilidad en stock
* CalcularCostoOrden: Dado la ID de una orden, calcular su costo con base a los productos que la conforman
* ActualizarOrden: Dada la ID de una orden, actualizar el estatus de procesamiento
* VerificarEnsamblarProducto: Según la secuencia de ensamblaje de un producto, verificar si se puede ensamblar o requerirá esperar hasta que una estación de trabajo funcione optimamente.