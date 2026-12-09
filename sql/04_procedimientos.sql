-- ============================================================================
-- SCRIPT: 04_procedimientos.sql
-- PROYECTO: Inventario de Bisutería (Grupo 1)
-- DESCRIPCIÓN: Procedimientos almacenados con IN, OUT, IN OUT, DEFAULT,
--              ciclos, control de flujo y excepciones propias (P1 y P4)
-- ============================================================================

-- Regla: R08 · Tablas: VENTAS, DETALLE_VENTA, EXISTENCIAS, PRODUCTOS
-- Resultado esperado (02_datos.sql):
--   Con venta 5003 (PENDIENTE), producto 105 (stock neto 20, precio 22000),
--   cantidad 2 -> nuevo stock disponible = 18, nuevo total venta 5003 = 89000.
--   Si cantidad excede stock neto -> ORA-20001.
CREATE OR REPLACE PROCEDURE p_registrar_venta_item (
    p_venta_id    IN  ventas.venta_id%TYPE,
    p_producto_id IN  productos.producto_id%TYPE,
    p_cantidad    IN  detalle_venta.cantidad%TYPE DEFAULT 1,
    p_nuevo_stock OUT existencias.cantidad_disponible%TYPE
)
IS
    v_disponible  existencias.cantidad_disponible%TYPE;
    v_reservada   existencias.cantidad_reservada%TYPE;
    v_stock_neto  NUMBER;
    v_precio_prod productos.precio_unitario%TYPE;
    v_disp_actual existencias.cantidad_disponible%TYPE;
    v_existe_det  NUMBER;
BEGIN
    IF p_cantidad IS NULL OR p_cantidad <= 0 THEN
        RAISE_APPLICATION_ERROR(-20002, 'La cantidad a vender debe ser mayor que cero.');
    END IF;

    BEGIN
        SELECT cantidad_disponible, cantidad_reservada
          INTO v_disponible, v_reservada
          FROM existencias
         WHERE producto_id = p_producto_id;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20001, 'No existe registro de existencia para el producto ' || p_producto_id || '.');
    END;

    v_stock_neto := v_disponible - v_reservada;

    IF v_stock_neto < p_cantidad THEN
        RAISE_APPLICATION_ERROR(
            -20001,
            'Stock neto insuficiente para producto ' || p_producto_id ||
            ' (disponible neto: ' || v_stock_neto ||
            ', solicitado: ' || p_cantidad || ').'
        );
    END IF;

    SELECT precio_unitario
      INTO v_precio_prod
      FROM productos
     WHERE producto_id = p_producto_id;

    SELECT COUNT(*)
      INTO v_existe_det
      FROM detalle_venta
     WHERE venta_id = p_venta_id
       AND producto_id = p_producto_id;

    IF v_existe_det > 0 THEN
        UPDATE detalle_venta
           SET cantidad = cantidad + p_cantidad
         WHERE venta_id = p_venta_id
           AND producto_id = p_producto_id;
    ELSE
        INSERT INTO detalle_venta (venta_id, producto_id, cantidad, precio_unitario)
        VALUES (p_venta_id, p_producto_id, p_cantidad, v_precio_prod);
    END IF;

    UPDATE existencias
       SET cantidad_disponible = cantidad_disponible - p_cantidad,
           actualizado_en = TIMESTAMP '2026-10-21 12:00:00'
     WHERE producto_id = p_producto_id
    RETURNING cantidad_disponible INTO v_disp_actual;

    UPDATE ventas
       SET total = total + (v_precio_prod * p_cantidad)
     WHERE venta_id = p_venta_id;

    p_nuevo_stock := v_disp_actual;
END p_registrar_venta_item;
/

-- Regla: R09 · Tablas: MERMAS, EXISTENCIAS
-- Resultado esperado (02_datos.sql):
--   Con producto 105 (cantidad_disponible inicial 20), registrar merma de 1
--   con motivo por defecto deja cantidad_disponible en 19 y daño_id = 6.
CREATE OR REPLACE PROCEDURE p_registrar_merma (
    p_producto_id IN mermas.producto_id%TYPE,
    p_cantidad    IN mermas.cantidad%TYPE DEFAULT 1,
    p_motivo      IN mermas.motivo%TYPE DEFAULT 'Ajuste de inventario por daño'
)
IS
    v_disp_actual     existencias.cantidad_disponible%TYPE;
    v_nuevo_id        mermas.daño_id%TYPE;
    e_merma_sin_stock EXCEPTION;
BEGIN
    IF p_cantidad IS NULL OR p_cantidad <= 0 THEN
        RAISE_APPLICATION_ERROR(-20003, 'La cantidad de merma debe ser mayor que cero.');
    END IF;

    SELECT cantidad_disponible
      INTO v_disp_actual
      FROM existencias
     WHERE producto_id = p_producto_id;

    IF v_disp_actual < p_cantidad THEN
        RAISE e_merma_sin_stock;
    END IF;

    SELECT NVL(MAX(daño_id), 0) + 1
      INTO v_nuevo_id
      FROM mermas;

    INSERT INTO mermas (daño_id, producto_id, cantidad, fecha_registro, motivo)
    VALUES (v_nuevo_id, p_producto_id, p_cantidad, TIMESTAMP '2026-10-21 12:00:00', p_motivo);

    UPDATE existencias
       SET cantidad_disponible = cantidad_disponible - p_cantidad,
           actualizado_en = TIMESTAMP '2026-10-21 12:00:00'
     WHERE producto_id = p_producto_id;
EXCEPTION
    WHEN e_merma_sin_stock THEN
        RAISE_APPLICATION_ERROR(
            -20004,
            'No hay existencia disponible suficiente para merma en producto ' || p_producto_id || '.'
        );
END p_registrar_merma;
/

-- Regla: R10 · Tablas: EXISTENCIAS
-- Resultado esperado (02_datos.sql):
--   Con producto 105 (cantidad_disponible inicial 20) y delta -3 -> saldo final = 17.
CREATE OR REPLACE PROCEDURE p_ajustar_existencia (
    p_producto_id  IN     existencias.producto_id%TYPE,
    p_delta        IN     NUMBER DEFAULT 0,
    p_cantidad_out IN OUT existencias.cantidad_disponible%TYPE
)
IS
    v_actual existencias.cantidad_disponible%TYPE;
    v_final  NUMBER;
BEGIN
    SELECT cantidad_disponible
      INTO v_actual
      FROM existencias
     WHERE producto_id = p_producto_id;

    v_final := v_actual + NVL(p_delta, 0);

    CASE
        WHEN v_final < 0 THEN
            RAISE_APPLICATION_ERROR(-20005, 'El ajuste dejaría en negativo la existencia del producto ' || p_producto_id || '.');
        ELSE
            UPDATE existencias
               SET cantidad_disponible = v_final,
                   actualizado_en = TIMESTAMP '2026-10-21 12:00:00'
             WHERE producto_id = p_producto_id;
            p_cantidad_out := v_final;
    END CASE;
END p_ajustar_existencia;
/

-- Regla: R11 · Tablas: PRODUCTOS
-- Resultado esperado (02_datos.sql):
--   En categoría 1 (Collar 45000) con umbral 30000 y descuento 10% -> precio pasa a 40500, 1 actualizado.
CREATE OR REPLACE PROCEDURE p_aplicar_descuento_prod (
    p_categoria_id  IN  productos.categoria_id%TYPE,
    p_umbral_precio IN  productos.precio_unitario%TYPE DEFAULT 30000,
    p_pct_descuento IN  NUMBER DEFAULT 10,
    p_actualizados  OUT NUMBER
)
IS
    v_cnt NUMBER := 0;
BEGIN
    FOR r_prod IN (
        SELECT producto_id, precio_unitario
          FROM productos
         WHERE categoria_id = p_categoria_id
    ) LOOP
        IF r_prod.precio_unitario >= p_umbral_precio THEN
            UPDATE productos
               SET precio_unitario = ROUND(r_prod.precio_unitario * (1 - (p_pct_descuento / 100)), 2)
             WHERE producto_id = r_prod.producto_id;
            v_cnt := v_cnt + 1;
        END IF;
    END LOOP;

    p_actualizados := v_cnt;
END p_aplicar_descuento_prod;
/

-- Regla: R08, R09, R10, R11 · Tablas: VENTAS, DETALLE_VENTA, EXISTENCIAS, PRODUCTOS, MERMAS
-- Resultado esperado (02_datos.sql):
--   Ejecución de los 4 procedimientos y reversión con ROLLBACK sin alterar datos base.
DECLARE
    v_stock_res NUMBER;
    v_ajuste_io NUMBER := 0;
    v_desc_cnt  NUMBER;
BEGIN
    p_registrar_venta_item(5003, 105, 2, v_stock_res);
    DBMS_OUTPUT.PUT_LINE('Venta item OK · nuevo disponible prod 105: ' || v_stock_res);

    p_registrar_merma(p_producto_id => 105, p_cantidad => 1, p_motivo => 'Prueba merma');
    DBMS_OUTPUT.PUT_LINE('Merma OK en prod 105.');

    p_ajustar_existencia(105, -2, v_ajuste_io);
    DBMS_OUTPUT.PUT_LINE('Ajuste IN OUT prod 105 · saldo: ' || v_ajuste_io);

    p_aplicar_descuento_prod(1, 30000, 10, v_desc_cnt);
    DBMS_OUTPUT.PUT_LINE('Descuento cat 1 · productos actualizados: ' || v_desc_cnt);

    ROLLBACK;
END;
/