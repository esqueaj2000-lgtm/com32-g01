-- ============================================================================
-- SCRIPT: 05_funciones.sql
-- PROYECTO: Inventario de Bisutería (Grupo 1)
-- DESCRIPCIÓN: Funciones almacenadas sin DML invocables desde SQL (P2 y P4)
-- ============================================================================

-- Regla: R06 · Tablas: EXISTENCIAS · Resultado esperado (02_datos.sql):
--   f_stock_neto(101) -> 23 (25 - 2); f_stock_neto(999) -> NULL (NO_DATA_FOUND).
CREATE OR REPLACE FUNCTION f_stock_neto (
    p_producto_id IN existencias.producto_id%TYPE
) RETURN NUMBER
IS
    v_disponible existencias.cantidad_disponible%TYPE;
    v_reservada  existencias.cantidad_reservada%TYPE;
BEGIN
    SELECT cantidad_disponible, cantidad_reservada
      INTO v_disponible, v_reservada
      FROM existencias
     WHERE producto_id = p_producto_id;

    RETURN v_disponible - v_reservada;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN NULL;
END f_stock_neto;
/

-- Regla: R07 · Tablas: PRODUCTOS · Resultado esperado (02_datos.sql):
--   f_precio_con_iva(101, 19) -> 53550 (45000 * 1.19); f_precio_con_iva(999, 19) -> NULL.
CREATE OR REPLACE FUNCTION f_precio_con_iva (
    p_producto_id IN productos.producto_id%TYPE,
    p_iva_pct     IN NUMBER DEFAULT 19
) RETURN NUMBER
IS
    v_precio productos.precio_unitario%TYPE;
BEGIN
    IF p_producto_id IS NULL OR p_iva_pct IS NULL OR p_iva_pct < 0 THEN
        RETURN NULL;
    END IF;

    SELECT precio_unitario
      INTO v_precio
      FROM productos
     WHERE producto_id = p_producto_id;

    RETURN ROUND(v_precio * (1 + (p_iva_pct / 100)), 2);
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN NULL;
END f_precio_con_iva;
/

-- Prueba en SELECT y WHERE con los datos de 02_datos.sql:
-- Productos con stock neto >= 20: 101 (23), 102 (35), 104 (27), 105 (20) -> 4 filas.
SELECT p.producto_id,
       p.nombre,
       f_stock_neto(p.producto_id) AS stock_neto,
       f_precio_con_iva(p.producto_id) AS precio_iva_19
  FROM productos p
 WHERE f_stock_neto(p.producto_id) >= 20
   AND f_precio_con_iva(p.producto_id) > 25000
 ORDER BY p.producto_id;
/