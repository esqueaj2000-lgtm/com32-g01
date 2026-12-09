-- ============================================================================
-- SCRIPT: 10_pruebas.sql
-- PROYECTO: Inventario de Bisutería (Grupo 1)
-- DESCRIPCIÓN: Pruebas mínimas T01 a T06 y verificaciones V4 a V7
--              calculadas con 02_datos.sql (sin SYSDATE en esperados)
-- ============================================================================

DECLARE
    v_neto_calc   NUMBER;
    v_iva_calc    NUMBER;
    v_disp_val    NUMBER;
    v_res_val     NUMBER;
    v_saldo_val   NUMBER;
    v_acum_val    NUMBER;
    v_aud_antes   NUMBER := 0;
    v_aud_despues NUMBER := 0;
    v_aud_t06     NUMBER := 0;
    v_filas_t04   NUMBER := 0;
BEGIN
    DBMS_OUTPUT.PUT_LINE('=== PRUEBAS T01 A T06 Y VERIFICACIONES V4 A V7 ===');

    -- T01: Subprogramas públicos en caso ordinario (02_datos.sql)
    -- Esperado: stock neto prod 101 = 23; precio IVA 19% prod 101 = 53550; disp/res prod 101 = 25/2
    v_neto_calc := pkg_bisuteria.f_stock_neto(101);
    v_iva_calc  := pkg_bisuteria.f_precio_con_iva(101, 19);
    pkg_bisuteria.p_disponibilidad(101, v_disp_val, v_res_val);
    DBMS_OUTPUT.PUT_LINE(
        'T01 | Esperado: neto=23, iva=53550, disp=25, res=2 | Obtenido: neto=' ||
        v_neto_calc || ', iva=' || v_iva_calc || ', disp=' || v_disp_val || ', res=' || v_res_val
    );

    -- T02: Subprogramas públicos en caso límite (producto inexistente 999 y ajuste negativo -25 en prod 105)
    -- Esperado: f_stock_neto(999) = NULL; p_ajustar_con_estado(105, -25) = ORA-20013
    v_neto_calc := pkg_bisuteria.f_stock_neto(999);
    DBMS_OUTPUT.PUT_LINE(
        'T02a | Esperado: neto(999)=NULL | Obtenido: ' || NVL(TO_CHAR(v_neto_calc), 'NULL')
    );

    BEGIN
        pkg_bisuteria.p_ajustar_con_estado(105, -25, v_saldo_val, v_acum_val);
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('T02b | Esperado: ORA-20013 | Obtenido: ' || SQLCODE);
    END;

    -- T03 y V4: Dos llamadas seguidas en la misma sesión al subprograma con variable de estado
    -- Esperado: llamada 1 -> saldo=18, acum=1; llamada 2 -> saldo=17, acum=2
    pkg_bisuteria.p_ajustar_con_estado(105, -2, v_saldo_val, v_acum_val);
    DBMS_OUTPUT.PUT_LINE('T03/V4 Llamada 1 | Esperado: saldo=18, acum=1 | Obtenido: saldo=' || v_saldo_val || ', acum=' || v_acum_val);

    pkg_bisuteria.p_ajustar_con_estado(105, -1, v_saldo_val, v_acum_val);
    DBMS_OUTPUT.PUT_LINE('T03/V4 Llamada 2 | Esperado: saldo=17, acum=2 | Obtenido: saldo=' || v_saldo_val || ', acum=' || v_acum_val);

    -- T04 y V5: Sentencia UPDATE válida sobre venta PENDIENTE 5003 (cumple D2) y conteo de auditoría antes/después
    -- Esperado: 1 fila afectada y +1 fila en bitacora_ventas
    SELECT COUNT(*) INTO v_aud_antes FROM bitacora_ventas;

    UPDATE ventas
       SET estado = 'completada'
     WHERE venta_id = 5003;
    v_filas_t04 := SQL%ROWCOUNT;

    SELECT COUNT(*) INTO v_aud_despues FROM bitacora_ventas;
    DBMS_OUTPUT.PUT_LINE(
        'T04/V5 | Esperado: afectadas=1, delta_aud=1 | Obtenido: afectadas=' ||
        v_filas_t04 || ', delta_aud=' || (v_aud_despues - v_aud_antes)
    );

    -- T05 y V6: Caso límite que viola D2 (intentar reabrir venta COMPLETADA 5001 a PENDIENTE)
    -- Esperado: ORA-20021; bitácora sin filas nuevas; fila 5001 sigue COMPLETADA
    SELECT COUNT(*) INTO v_aud_antes FROM bitacora_ventas;

    BEGIN
        UPDATE ventas
           SET estado = 'PENDIENTE'
         WHERE venta_id = 5001;
    EXCEPTION
        WHEN OTHERS THEN
            SELECT COUNT(*) INTO v_aud_despues FROM bitacora_ventas;
            DBMS_OUTPUT.PUT_LINE(
                'T05/V6 | Esperado: ORA-20021, delta_aud=0 | Obtenido: ' ||
                SQLCODE || ', delta_aud=' || (v_aud_despues - v_aud_antes)
            );
    END;

    -- T06 y V7: INSERT de 1 fila, UPDATE de 2 filas (ventas 5001 y 5002) y DELETE de 1 fila
    -- Esperado: 4 filas nuevas en bitacora_ventas (1 INSERT + 2 UPDATE + 1 DELETE)
    SELECT COUNT(*) INTO v_aud_antes FROM bitacora_ventas;

    INSERT INTO ventas (venta_id, fecha_venta, cliente_nombre, total, estado)
    VALUES (5090, TIMESTAMP '2026-12-01 10:00:00', 'Cliente Temporal', 15000, 'pendiente');

    UPDATE ventas
       SET total = total + 1000
     WHERE venta_id IN (5001, 5002);

    DELETE FROM ventas
     WHERE venta_id = 5090;

    SELECT COUNT(*) INTO v_aud_despues FROM bitacora_ventas;
    v_aud_t06 := v_aud_despues - v_aud_antes;
    DBMS_OUTPUT.PUT_LINE('T06/V7 | Esperado: 4 filas auditadas | Obtenido: ' || v_aud_t06);

    ROLLBACK;
    DBMS_OUTPUT.PUT_LINE('=== FIN DE PRUEBAS (ROLLBACK EJECUTADO) ===');
END;
/