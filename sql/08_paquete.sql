-- ============================================================================
-- SCRIPT: 08_paquete.sql
-- PROYECTO: Inventario de Bisutería (Grupo 1)
-- DESCRIPCIÓN: Paquete pkg_bisuteria (P1 a P6) y verificaciones V1 a V4
-- ============================================================================

CREATE OR REPLACE PACKAGE pkg_bisuteria AS
    c_iva_vigente CONSTANT NUMBER := 19;

    -- Regla: R06 · Tablas: EXISTENCIAS
    -- Resultado esperado (02_datos.sql): f_stock_neto(101) -> 23; f_stock_neto(999) -> NULL.
    FUNCTION f_stock_neto (
        p_id_prod IN existencias.producto_id%TYPE
    ) RETURN NUMBER;

    -- Regla: R07 · Tablas: PRODUCTOS
    -- Resultado esperado (02_datos.sql): f_precio_con_iva(101, 19) -> 53550; f_precio_con_iva(999, 19) -> NULL.
    FUNCTION f_precio_con_iva (
        p_id_prod IN productos.producto_id%TYPE,
        p_iva_pct IN NUMBER DEFAULT c_iva_vigente
    ) RETURN NUMBER;

    -- Regla: R14 (Sobrecarga 1 por ID) · Tablas: EXISTENCIAS
    -- Resultado esperado (02_datos.sql): p_disponibilidad(101, v_d, v_r) -> v_d=25, v_r=2.
    PROCEDURE p_disponibilidad (
        p_id_prod  IN  existencias.producto_id%TYPE,
        p_disp_out OUT existencias.cantidad_disponible%TYPE,
        p_res_out  OUT existencias.cantidad_reservada%TYPE
    );

    -- Regla: R14 (Sobrecarga 2 por SKU) · Tablas: EXISTENCIAS, PRODUCTOS
    -- Resultado esperado (02_datos.sql): p_disponibilidad('COL-PERLA-01', v_d, v_r) -> v_d=25, v_r=2.
    PROCEDURE p_disponibilidad (
        p_sku_cod  IN  productos.sku%TYPE,
        p_disp_out OUT existencias.cantidad_disponible%TYPE,
        p_res_out  OUT existencias.cantidad_reservada%TYPE
    );

    -- Regla: R10, R14 · Tablas: EXISTENCIAS
    -- Resultado esperado (02_datos.sql): p_ajustar_con_estado(105, -2, v_s, v_a) -> v_s=18, v_a=1.
    PROCEDURE p_ajustar_con_estado (
        p_id_prod    IN  existencias.producto_id%TYPE,
        p_delta_uds  IN  NUMBER,
        p_saldo_out  OUT existencias.cantidad_disponible%TYPE,
        p_acum_out   OUT NUMBER
    );
END pkg_bisuteria;
/

CREATE OR REPLACE PACKAGE BODY pkg_bisuteria AS
    g_contador_sesion NUMBER := 0;

    -- Regla: R14 (Privado) · Tablas: PRODUCTOS
    -- Resultado esperado (02_datos.sql): TRUE para producto 101, FALSE para 999.
    FUNCTION f_existe_prod_interno (
        p_id_prod IN productos.producto_id%TYPE
    ) RETURN BOOLEAN IS
        v_hallados NUMBER := 0;
    BEGIN
        SELECT COUNT(*)
          INTO v_hallados
          FROM productos
         WHERE producto_id = p_id_prod;

        RETURN (v_hallados > 0);
    END f_existe_prod_interno;

    -- Regla: R06 · Tablas: EXISTENCIAS
    -- Resultado esperado (02_datos.sql): f_stock_neto(101) -> 23; f_stock_neto(999) -> NULL.
    FUNCTION f_stock_neto (
        p_id_prod IN existencias.producto_id%TYPE
    ) RETURN NUMBER IS
        v_disp existencias.cantidad_disponible%TYPE;
        v_res  existencias.cantidad_reservada%TYPE;
    BEGIN
        IF NOT f_existe_prod_interno(p_id_prod) THEN
            RETURN NULL;
        END IF;

        SELECT cantidad_disponible, cantidad_reservada
          INTO v_disp, v_res
          FROM existencias
         WHERE producto_id = p_id_prod;

        RETURN v_disp - v_res;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN NULL;
    END f_stock_neto;

    -- Regla: R07 · Tablas: PRODUCTOS
    -- Resultado esperado (02_datos.sql): f_precio_con_iva(101, 19) -> 53550; f_precio_con_iva(999, 19) -> NULL.
    FUNCTION f_precio_con_iva (
        p_id_prod IN productos.producto_id%TYPE,
        p_iva_pct IN NUMBER DEFAULT c_iva_vigente
    ) RETURN NUMBER IS
        v_base_precio productos.precio_unitario%TYPE;
    BEGIN
        IF p_id_prod IS NULL OR p_iva_pct IS NULL OR p_iva_pct < 0 THEN
            RETURN NULL;
        END IF;

        IF NOT f_existe_prod_interno(p_id_prod) THEN
            RETURN NULL;
        END IF;

        SELECT precio_unitario
          INTO v_base_precio
          FROM productos
         WHERE producto_id = p_id_prod;

        RETURN ROUND(v_base_precio * (1 + (p_iva_pct / 100)), 2);
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN NULL;
    END f_precio_con_iva;

    -- Regla: R14 (Sobrecarga 1 por ID) · Tablas: EXISTENCIAS
    -- Resultado esperado (02_datos.sql): p_disponibilidad(101, v_d, v_r) -> v_d=25, v_r=2.
    PROCEDURE p_disponibilidad (
        p_id_prod  IN  existencias.producto_id%TYPE,
        p_disp_out OUT existencias.cantidad_disponible%TYPE,
        p_res_out  OUT existencias.cantidad_reservada%TYPE
    ) IS
    BEGIN
        SELECT cantidad_disponible, cantidad_reservada
          INTO p_disp_out, p_res_out
          FROM existencias
         WHERE producto_id = p_id_prod;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20010, 'No existe existencia para producto_id ' || p_id_prod || '.');
    END p_disponibilidad;

    -- Regla: R14 (Sobrecarga 2 por SKU) · Tablas: EXISTENCIAS, PRODUCTOS
    -- Resultado esperado (02_datos.sql): p_disponibilidad('COL-PERLA-01', v_d, v_r) -> v_d=25, v_r=2.
    PROCEDURE p_disponibilidad (
        p_sku_cod  IN  productos.sku%TYPE,
        p_disp_out OUT existencias.cantidad_disponible%TYPE,
        p_res_out  OUT existencias.cantidad_reservada%TYPE
    ) IS
    BEGIN
        SELECT e.cantidad_disponible, e.cantidad_reservada
          INTO p_disp_out, p_res_out
          FROM existencias e
          JOIN productos p ON p.producto_id = e.producto_id
         WHERE p.sku = p_sku_cod;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20011, 'No existe existencia para SKU ' || p_sku_cod || '.');
    END p_disponibilidad;

    -- Regla: R10, R14 · Tablas: EXISTENCIAS
    -- Resultado esperado (02_datos.sql): p_ajustar_con_estado(105, -25) -> ORA-20013; (105, -2) -> saldo=18, acum=1.
    PROCEDURE p_ajustar_con_estado (
        p_id_prod    IN  existencias.producto_id%TYPE,
        p_delta_uds  IN  NUMBER,
        p_saldo_out  OUT existencias.cantidad_disponible%TYPE,
        p_acum_out   OUT NUMBER
    ) IS
        v_disp_prev  existencias.cantidad_disponible%TYPE;
        v_saldo_calc NUMBER;
        e_stock_insuficiente EXCEPTION;
    BEGIN
        IF NOT f_existe_prod_interno(p_id_prod) THEN
            RAISE_APPLICATION_ERROR(-20012, 'Producto inexistente: ' || p_id_prod || '.');
        END IF;

        SELECT cantidad_disponible
          INTO v_disp_prev
          FROM existencias
         WHERE producto_id = p_id_prod;

        v_saldo_calc := v_disp_prev + NVL(p_delta_uds, 0);

        IF v_saldo_calc < 0 THEN
            RAISE e_stock_insuficiente;
        END IF;

        UPDATE existencias
           SET cantidad_disponible = v_saldo_calc,
               actualizado_en = SYSTIMESTAMP
         WHERE producto_id = p_id_prod;

        g_contador_sesion := g_contador_sesion + 1;
        p_saldo_out := v_saldo_calc;
        p_acum_out  := g_contador_sesion;
    EXCEPTION
        WHEN e_stock_insuficiente THEN
            RAISE_APPLICATION_ERROR(-20013, 'El ajuste deja existencia negativa para producto ' || p_id_prod || '.');
    END p_ajustar_con_estado;
END pkg_bisuteria;
/
