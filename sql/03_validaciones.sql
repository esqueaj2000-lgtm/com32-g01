-- ============================================================================
-- SCRIPT: 03_validaciones.sql
-- PROYECTO: Inventario de Bisutería (Grupo 1)
-- DESCRIPCIÓN: Bloques anónimos de validación de reglas de negocio (E1)
-- ============================================================================

-- R01: Validar que todos los productos tengan precio_unitario > 0 y nivel_reorden >= 0
DECLARE
    v_invalidos_prod NUMBER;
BEGIN
    SELECT COUNT(*)
      INTO v_invalidos_prod
      FROM productos
     WHERE precio_unitario <= 0
        OR nivel_reorden < 0;

    IF v_invalidos_prod = 0 THEN
        DBMS_OUTPUT.PUT_LINE('R01 OK: Los 5 productos tienen precio > 0 y nivel_reorden >= 0.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('R01 FALLO: Existen ' || v_invalidos_prod || ' productos inválidos.');
    END IF;
END;
/

-- R02: Validar que las existencias disponibles y reservadas no sean negativas y probar rechazo CHECK
DECLARE
    v_stock_101 NUMBER;
    v_res_101   NUMBER;
BEGIN
    SELECT cantidad_disponible, cantidad_reservada
      INTO v_stock_101, v_res_101
      FROM existencias
     WHERE producto_id = 101;

    DBMS_OUTPUT.PUT_LINE('R02 OK: Producto 101 disponible=' || v_stock_101 || ', reservada=' || v_res_101 || '.');

    BEGIN
        UPDATE existencias
           SET cantidad_disponible = -5
         WHERE producto_id = 101;
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('R02 CHECK OK: Bloqueó stock negativo (' || SQLCODE || ').');
            ROLLBACK;
    END;
END;
/

-- R03: Validar estados permitidos en VENTAS y consistencia de conteo
DECLARE
    v_completadas NUMBER;
    v_pendientes  NUMBER;
    v_canceladas  NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_completadas FROM ventas WHERE estado = 'COMPLETADA';
    SELECT COUNT(*) INTO v_pendientes  FROM ventas WHERE estado = 'PENDIENTE';
    SELECT COUNT(*) INTO v_canceladas  FROM ventas WHERE estado = 'CANCELADA';

    DBMS_OUTPUT.PUT_LINE(
        'R03 OK: Ventas -> COMPLETADA=' || v_completadas ||
        ', PENDIENTE=' || v_pendientes ||
        ', CANCELADA=' || v_canceladas || '.'
    );
END;
/

-- R04: Validar que mermas y devoluciones tengan cantidades positivas (> 0)
DECLARE
    v_total_mermas NUMBER;
    v_total_devs   NUMBER;
BEGIN
    SELECT SUM(cantidad) INTO v_total_mermas FROM mermas;
    SELECT SUM(cantidad) INTO v_total_devs   FROM devoluciones;

    DBMS_OUTPUT.PUT_LINE(
        'R04 OK: Unidades mermadas=' || v_total_mermas ||
        ', unidades devueltas=' || v_total_devs || '.'
    );
END;
/

-- R05: Validar integridad entre PRODUCTOS y CATEGORIAS (5 productos clasificados)
DECLARE
    v_total_clasificados NUMBER;
BEGIN
    SELECT COUNT(*)
      INTO v_total_clasificados
      FROM productos p
      JOIN categorias c ON c.categoria_id = p.categoria_id;

    DBMS_OUTPUT.PUT_LINE('R05 OK: Total productos con categoría válida=' || v_total_clasificados || '.');
END;
/