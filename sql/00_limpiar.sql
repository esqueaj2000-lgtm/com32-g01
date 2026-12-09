-- ============================================================================
-- SCRIPT: 00_limpiar.sql
-- PROYECTO: Inventario de Bisutería (Grupo 1)
-- DESCRIPCIÓN: Eliminación ordenada de triggers, paquete, subprogramas y tablas
-- ============================================================================

DROP TRIGGER trg_ventas_auditoria_fila;
DROP TRIGGER trg_ventas_mant_normalizar;
DROP TRIGGER trg_ventas_validar_estado;

DROP PACKAGE pkg_bisuteria;

DROP PROCEDURE p_registrar_venta_item;
DROP PROCEDURE p_ajustar_existencia;
DROP PROCEDURE p_registrar_merma;
DROP PROCEDURE p_aplicar_descuento_prod;
DROP FUNCTION f_stock_neto;
DROP FUNCTION f_precio_con_iva;

DROP TABLE bitacora_ventas CASCADE CONSTRAINTS;
DROP TABLE devoluciones CASCADE CONSTRAINTS;
DROP TABLE detalle_venta CASCADE CONSTRAINTS;
DROP TABLE mermas CASCADE CONSTRAINTS;
DROP TABLE existencias CASCADE CONSTRAINTS;
DROP TABLE proveedor_productos CASCADE CONSTRAINTS;
DROP TABLE productos CASCADE CONSTRAINTS;
DROP TABLE ventas CASCADE CONSTRAINTS;
DROP TABLE proveedores CASCADE CONSTRAINTS;
DROP TABLE categorias CASCADE CONSTRAINTS;