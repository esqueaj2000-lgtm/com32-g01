-- ============================================================================
-- SCRIPT: 06_cursores.sql
-- PROYECTO: Inventario de Bisutería (Grupo 1)
-- DESCRIPCIÓN: Cursor explícito con parámetro y cursor FOR sobre JOIN de
--              múltiples tablas con reportes por DBMS_OUTPUT (P3)
-- ============================================================================

-- Regla: R12 · Tablas: VENTAS, DETALLE_VENTA, PRODUCTOS
-- Resultado esperado (02_datos.sql):
--   Para estado 'COMPLETADA': 4 filas (venta 5001 prod 101 cant 1, venta 5001 prod 102 cant 2,
--   venta 5002 prod 103 cant 3, venta 5004 prod 105 cant 2).
DECLARE
    CURSOR c_ventas_por_estado (
        p_estado IN ventas.estado%TYPE
    ) IS
        SELECT v.venta_id,
               v.cliente_nombre,
               p.nombre AS nombre_producto,
               dv.cantidad,
               dv.precio_unitario
          FROM ventas v
          JOIN detalle_venta dv ON dv.venta_id = v.venta_id
          JOIN productos p      ON p.producto_id = dv.producto_id
         WHERE v.estado = p_estado
         ORDER BY v.venta_id, p.producto_id;

    v_venta_id  ventas.venta_id%TYPE;
    v_cliente   ventas.cliente_nombre%TYPE;
    v_prod_nom  productos.nombre%TYPE;
    v_cant_dv   detalle_venta.cantidad%TYPE;
    v_precio_dv detalle_venta.precio_unitario%TYPE;
    v_filas_exp NUMBER := 0;
BEGIN
    DBMS_OUTPUT.PUT_LINE('=== REPORTE 1 (CURSOR EXPLICITO CON PARAMETRO): ESTADO COMPLETADA ===');
    DBMS_OUTPUT.PUT_LINE('Resultado esperado (02_datos.sql): 4 filas (ventas 5001 [2 items], 5002 [1 item], 5004 [1 item]).');

    OPEN c_ventas_por_estado('COMPLETADA');
    LOOP
        FETCH c_ventas_por_estado
         INTO v_venta_id, v_cliente, v_prod_nom, v_cant_dv, v_precio_dv;
        EXIT WHEN c_ventas_por_estado%NOTFOUND;

        v_filas_exp := v_filas_exp + 1;
        DBMS_OUTPUT.PUT_LINE(
            'Venta=' || v_venta_id ||
            ' | Cliente=' || v_cliente ||
            ' | Prod=' || v_prod_nom ||
            ' | Cant=' || v_cant_dv ||
            ' | Precio=' || v_precio_dv
        );
    END LOOP;

    IF c_ventas_por_estado%ROWCOUNT = 0 THEN
        DBMS_OUTPUT.PUT_LINE('Sin registros para el estado consultado.');
    END IF;

    CLOSE c_ventas_por_estado;
    DBMS_OUTPUT.PUT_LINE('Total filas cursor explicito: ' || v_filas_exp);
END;
/

-- Regla: R13 · Tablas: PRODUCTOS, CATEGORIAS, EXISTENCIAS, DETALLE_VENTA
-- Resultado esperado (02_datos.sql):
--   5 productos; total vendido por producto -> prod 103: 3, prod 102: 2, prod 105: 2,
--   prod 101: 1, prod 104: 1.
BEGIN
    DBMS_OUTPUT.PUT_LINE('=== REPORTE 2 (CURSOR FOR): ROTACION Y STOCK DE PRODUCTOS ===');
    DBMS_OUTPUT.PUT_LINE('Resultado esperado (02_datos.sql): 5 productos; vendidos -> 103:3, 102:2, 105:2, 101:1, 104:1.');

    FOR r_rot IN (
        SELECT p.producto_id,
               p.nombre AS nombre_prod,
               c.nombre AS nombre_cat,
               e.cantidad_disponible,
               p.nivel_reorden,
               NVL(SUM(dv.cantidad), 0) AS total_vendido
          FROM productos p
          JOIN categorias c           ON c.categoria_id = p.categoria_id
          JOIN existencias e          ON e.producto_id = p.producto_id
          LEFT JOIN detalle_venta dv ON dv.producto_id = p.producto_id
         GROUP BY p.producto_id, p.nombre, c.nombre, e.cantidad_disponible, p.nivel_reorden
         ORDER BY total_vendido DESC, p.producto_id ASC
    ) LOOP
        DBMS_OUTPUT.PUT_LINE(
            'ID=' || r_rot.producto_id ||
            ' | Cat=' || r_rot.nombre_cat ||
            ' | Prod=' || r_rot.nombre_prod ||
            ' | Vendido=' || r_rot.total_vendido ||
            ' | Disp=' || r_rot.cantidad_disponible ||
            ' | Reorden=' || r_rot.nivel_reorden
        );
    END LOOP;
END;
/