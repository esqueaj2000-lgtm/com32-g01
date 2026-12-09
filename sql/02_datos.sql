-- ============================================================================
-- SCRIPT: 02_datos.sql
-- PROYECTO: Inventario de Bisutería (Grupo 1)
-- DESCRIPCIÓN: Inserción de datos iniciales del negocio de bisutería
-- ============================================================================

INSERT INTO CATEGORIAS (categoria_id, nombre, descripcion) 
VALUES (1, 'Collares y Gargantillas', 'Collares de diversos materiales, largos y estilos para cuello.');

INSERT INTO CATEGORIAS (categoria_id, nombre, descripcion) 
VALUES (2, 'Aretes y Pendientes', 'Zarcillos, topos y pendientes colgantes para orejas.');

INSERT INTO CATEGORIAS (categoria_id, nombre, descripcion) 
VALUES (3, 'Pulseras y Brazaletes', 'Accesorios de muñeca en metales, cueros y tejidos.');

INSERT INTO CATEGORIAS (categoria_id, nombre, descripcion) 
VALUES (4, 'Anillos y Sortijas', 'Anillos ajustables y de medidas fijas con piedras o dijes.');

INSERT INTO CATEGORIAS (categoria_id, nombre, descripcion) 
VALUES (5, 'Tobilleras', 'Cadenas y accesorios decorativos para los tobillos.');

INSERT INTO PROVEEDORES (proveedor_id, nombre, correo, telefono, activo) 
VALUES (1, 'Insumos Dorados S.A.S.', 'ventas@insumosdorados.com', '+573101234567', 1);

INSERT INTO PROVEEDORES (proveedor_id, nombre, correo, telefono, activo) 
VALUES (2, 'Abalorios y Cristales Colombia', 'contacto@abalorioscol.com', '+573209876543', 1);

INSERT INTO PROVEEDORES (proveedor_id, nombre, correo, telefono, activo) 
VALUES (3, 'Cadenas y Metales del Pacífico', 'pedidos@metalesdelpacifico.com', '+573004567890', 1);

INSERT INTO PROVEEDORES (proveedor_id, nombre, correo, telefono, activo) 
VALUES (4, 'Diseños Artesanales en Plata', 'info@artesanalenplata.com', '+573157890123', 1);

INSERT INTO PROVEEDORES (proveedor_id, nombre, correo, telefono, activo) 
VALUES (5, 'Importadora de Piedras Naturales', 'ventas@piedrasnaturales.co', '+573186543210', 1);

INSERT INTO VENTAS (venta_id, fecha_venta, cliente_nombre, total, estado) 
VALUES (5001, TIMESTAMP '2026-10-01 10:30:00', 'Sofía Gómez', 85000.00, 'COMPLETADA');

INSERT INTO VENTAS (venta_id, fecha_venta, cliente_nombre, total, estado) 
VALUES (5002, TIMESTAMP '2026-10-05 14:15:00', 'Camila Pérez', 120000.50, 'COMPLETADA');

INSERT INTO VENTAS (venta_id, fecha_venta, cliente_nombre, total, estado) 
VALUES (5003, TIMESTAMP '2026-10-10 16:45:00', 'Valentina Ruiz', 45000.00, 'PENDIENTE');

INSERT INTO VENTAS (venta_id, fecha_venta, cliente_nombre, total, estado) 
VALUES (5004, TIMESTAMP '2026-10-15 11:20:00', 'Mariana Torres', 98000.00, 'COMPLETADA');

INSERT INTO VENTAS (venta_id, fecha_venta, cliente_nombre, total, estado) 
VALUES (5005, TIMESTAMP '2026-10-20 09:10:00', 'Lucía Rojas', 62500.00, 'CANCELADA');

INSERT INTO PRODUCTOS (categoria_id, producto_id, sku, nombre, precio_unitario, nivel_reorden) 
VALUES (1, 101, 'COL-PERLA-01', 'Collar Perlas de Río con Cadena Dorada', 45000.00, 5);

INSERT INTO PRODUCTOS (categoria_id, producto_id, sku, nombre, precio_unitario, nivel_reorden) 
VALUES (2, 102, 'ARE-ARO-02', 'Aretes Aro Texturizado Acero Inoxidable', 25000.00, 10);

INSERT INTO PRODUCTOS (categoria_id, producto_id, sku, nombre, precio_unitario, nivel_reorden) 
VALUES (3, 103, 'PUL-BRAZ-03', 'Pulsera Tejida con Dijes de Corazón', 30000.50, 8);

INSERT INTO PRODUCTOS (categoria_id, producto_id, sku, nombre, precio_unitario, nivel_reorden) 
VALUES (4, 104, 'ANI-CIR-04', 'Anillo Ajustable Baño de Oro con Circonia', 35000.00, 6);

INSERT INTO PRODUCTOS (categoria_id, producto_id, sku, nombre, precio_unitario, nivel_reorden) 
VALUES (5, 105, 'TOB-EST-05', 'Tobillera Doble Cadena con Estrellas', 22000.00, 7);

INSERT INTO PROVEEDOR_PRODUCTOS (producto_id, proveedor_id, sku_proveedor, dias_entrega) 
VALUES (101, 2, 'AB-PERLA-10', 4);

INSERT INTO PROVEEDOR_PRODUCTOS (producto_id, proveedor_id, sku_proveedor, dias_entrega) 
VALUES (102, 1, 'INS-ARO-20', 3);

INSERT INTO PROVEEDOR_PRODUCTOS (producto_id, proveedor_id, sku_proveedor, dias_entrega) 
VALUES (103, 3, 'MET-PUL-30', 5);

INSERT INTO PROVEEDOR_PRODUCTOS (producto_id, proveedor_id, sku_proveedor, dias_entrega) 
VALUES (104, 4, 'ART-ANI-40', 7);

INSERT INTO PROVEEDOR_PRODUCTOS (producto_id, proveedor_id, sku_proveedor, dias_entrega) 
VALUES (105, 3, 'MET-TOB-50', 3);

INSERT INTO EXISTENCIAS (existencia_id, producto_id, cantidad_disponible, cantidad_reservada, actualizado_en) 
VALUES (1, 101, 25, 2, TIMESTAMP '2026-10-21 08:00:00');

INSERT INTO EXISTENCIAS (existencia_id, producto_id, cantidad_disponible, cantidad_reservada, actualizado_en) 
VALUES (2, 102, 40, 5, TIMESTAMP '2026-10-21 08:00:00');

INSERT INTO EXISTENCIAS (existencia_id, producto_id, cantidad_disponible, cantidad_reservada, actualizado_en) 
VALUES (3, 103, 15, 1, TIMESTAMP '2026-10-21 08:00:00');

INSERT INTO EXISTENCIAS (existencia_id, producto_id, cantidad_disponible, cantidad_reservada, actualizado_en) 
VALUES (4, 104, 30, 3, TIMESTAMP '2026-10-21 08:00:00');

INSERT INTO EXISTENCIAS (existencia_id, producto_id, cantidad_disponible, cantidad_reservada, actualizado_en) 
VALUES (5, 105, 20, 0, TIMESTAMP '2026-10-21 08:00:00');

INSERT INTO MERMAS (daño_id, producto_id, cantidad, fecha_registro, motivo) 
VALUES (1, 101, 1, TIMESTAMP '2026-10-03 10:00:00', 'Broche roto de fábrica');

INSERT INTO MERMAS (daño_id, producto_id, cantidad, fecha_registro, motivo) 
VALUES (2, 102, 2, TIMESTAMP '2026-10-06 11:30:00', 'Rayones superficiales en exhibición');

INSERT INTO MERMAS (daño_id, producto_id, cantidad, fecha_registro, motivo) 
VALUES (3, 103, 1, TIMESTAMP '2026-10-12 15:45:00', 'Hilo descosido en el tejido');

INSERT INTO MERMAS (daño_id, producto_id, cantidad, fecha_registro, motivo) 
VALUES (4, 104, 1, TIMESTAMP '2026-10-16 09:20:00', 'Pérdida de piedra circonia');

INSERT INTO MERMAS (daño_id, producto_id, cantidad, fecha_registro, motivo) 
VALUES (5, 105, 2, TIMESTAMP '2026-10-18 14:00:00', 'Eslabón defectuoso');

INSERT INTO DETALLE_VENTA (venta_id, producto_id, cantidad, precio_unitario) 
VALUES (5001, 101, 1, 45000.00);

INSERT INTO DETALLE_VENTA (venta_id, producto_id, cantidad, precio_unitario) 
VALUES (5001, 102, 2, 20000.00);

INSERT INTO DETALLE_VENTA (venta_id, producto_id, cantidad, precio_unitario) 
VALUES (5002, 103, 3, 30000.50);

INSERT INTO DETALLE_VENTA (venta_id, producto_id, cantidad, precio_unitario) 
VALUES (5003, 104, 1, 35000.00);

INSERT INTO DETALLE_VENTA (venta_id, producto_id, cantidad, precio_unitario) 
VALUES (5004, 105, 2, 22000.00);

INSERT INTO DEVOLUCIONES (devolucion_id, producto_id, venta_id, cantidad, fecha_devolucion, estado_producto, motivo) 
VALUES (1, 102, 5001, 1, TIMESTAMP '2026-10-02 11:00:00', 'DEFECTUOSO', 'El broche no ajustaba correctamente');

INSERT INTO DEVOLUCIONES (devolucion_id, producto_id, venta_id, cantidad, fecha_devolucion, estado_producto, motivo) 
VALUES (2, 103, 5002, 1, TIMESTAMP '2026-10-07 16:00:00', 'NUEVO', 'Cliente cambió de opinión sobre el color');

INSERT INTO DEVOLUCIONES (devolucion_id, producto_id, venta_id, cantidad, fecha_devolucion, estado_producto, motivo) 
VALUES (3, 101, 5001, 1, TIMESTAMP '2026-10-04 12:30:00', 'DAÑADO', 'Llegó con la perla desprendida');

INSERT INTO DEVOLUCIONES (devolucion_id, producto_id, venta_id, cantidad, fecha_devolucion, estado_producto, motivo) 
VALUES (4, 105, 5004, 1, TIMESTAMP '2026-10-16 10:15:00', 'NUEVO', 'Talla incorrecta para el tobillo');

INSERT INTO DEVOLUCIONES (devolucion_id, producto_id, venta_id, cantidad, fecha_devolucion, estado_producto, motivo) 
VALUES (5, 104, 5003, 1, TIMESTAMP '2026-10-11 13:40:00', 'DEFECTUOSO', 'El baño de oro presentó manchas');

COMMIT;