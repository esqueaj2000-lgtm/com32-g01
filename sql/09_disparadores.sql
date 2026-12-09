-- ============================================================================
-- SCRIPT: 09_disparadores.sql
-- PROYECTO: Inventario de Bisutería (Grupo 1)
-- DESCRIPCIÓN: Bitácora (D1), disparador de validación (D2), mantenimiento
--              (D3) y auditoría por fila con INSERTING/UPDATING/DELETING (D4)
-- ============================================================================

-- D1: Tabla de auditoría con operación, clave, datos antes/después, usuario y fecha con zona horaria
CREATE TABLE bitacora_ventas (
    bitacora_id   NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    operacion     VARCHAR2(10)  NOT NULL,
    clave_venta   NUMBER(12)    NOT NULL,
    datos_antes   VARCHAR2(400),
    datos_despues VARCHAR2(400),
    usuario_bd    VARCHAR2(128) NOT NULL,
    fecha_evento  TIMESTAMP WITH TIME ZONE NOT NULL
);

-- D2: Disparador BEFORE FOR EACH ROW de validación (compara :OLD con :NEW; impide reabrir venta COMPLETADA o tocar CANCELADA)
CREATE OR REPLACE TRIGGER trg_ventas_validar_estado
BEFORE UPDATE OF estado ON ventas
FOR EACH ROW
BEGIN
    IF :OLD.estado = 'CANCELADA' THEN
        RAISE_APPLICATION_ERROR(
            -20020,
            'Disparador de validación: la venta ' || :OLD.venta_id || ' está CANCELADA y no admite cambios de estado.'
        );
    END IF;

    IF :OLD.estado = 'COMPLETADA' AND :NEW.estado <> 'COMPLETADA' THEN
        RAISE_APPLICATION_ERROR(
            -20021,
            'Disparador de validación: no se puede cambiar el estado de una venta COMPLETADA (' || :OLD.venta_id || ').'
        );
    END IF;
END trg_ventas_validar_estado;
/

-- D3: Disparador BEFORE FOR EACH ROW de mantenimiento (normaliza estado a mayúsculas y corrige total negativo a 0)
CREATE OR REPLACE TRIGGER trg_ventas_mant_normalizar
BEFORE INSERT OR UPDATE OF estado, total ON ventas
FOR EACH ROW
BEGIN
    :NEW.estado := UPPER(TRIM(:NEW.estado));

    IF :NEW.total < 0 THEN
        :NEW.total := 0;
    END IF;
END trg_ventas_mant_normalizar;
/

-- D4: Disparador AFTER INSERT OR UPDATE OR DELETE FOR EACH ROW de auditoría sobre VENTAS
-- Nota: No consulta su propia tabla bitacora_ventas ni la tabla VENTAS.
CREATE OR REPLACE TRIGGER trg_ventas_auditoria_fila
AFTER INSERT OR UPDATE OR DELETE ON ventas
FOR EACH ROW
DECLARE
    v_tipo_op VARCHAR2(10);
    v_antes   VARCHAR2(400);
    v_despues VARCHAR2(400);
    v_clave   NUMBER(12);
BEGIN
    IF INSERTING THEN
        v_tipo_op := 'INSERT';
        v_clave   := :NEW.venta_id;
        v_antes   := NULL;
        v_despues := 'estado=' || :NEW.estado || '; total=' || :NEW.total;
    ELSIF UPDATING THEN
        v_tipo_op := 'UPDATE';
        v_clave   := :NEW.venta_id;
        v_antes   := 'estado=' || :OLD.estado || '; total=' || :OLD.total;
        v_despues := 'estado=' || :NEW.estado || '; total=' || :NEW.total;
    ELSIF DELETING THEN
        v_tipo_op := 'DELETE';
        v_clave   := :OLD.venta_id;
        v_antes   := 'estado=' || :OLD.estado || '; total=' || :OLD.total;
        v_despues := NULL;
    END IF;

    INSERT INTO bitacora_ventas (
        operacion, clave_venta, datos_antes, datos_despues, usuario_bd, fecha_evento
    ) VALUES (
        v_tipo_op, v_clave, v_antes, v_despues, USER, SYSTIMESTAMP AT TIME ZONE 'America/Bogota'
    );
END trg_ventas_auditoria_fila;
/