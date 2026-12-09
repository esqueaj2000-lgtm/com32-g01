# COM32 · Programación en Base de Datos · 2026-III
**Proyecto · Entrega 3 · Manual técnico**  
**Docente:** Kevin Erney De Alba Pomárico · **Institución Universitaria de Barranquilla**

---

## Portada

| Campo | Detalle |
| :--- | :--- |
| **Grupo** | 1 |
| **Integrantes** | Esquea Mejia Jose Angel |
| **Negocio** | JHCristales productos de lujo — Venta de bisutería al por mayor y por menor. |
| **Workspace APEX** | `the_silly_cave` (`THESILLYCAVE`) · Esquema: `WKSP_THESILLYCAVE` |
| **Repositorio** | https://github.com/esqueaj2000-lgtm/com32-g01 |
| **Manual publicado** | https://esqueaj2000-lgtm.github.io/com32-g01/ |

---

## 7. Paquete del negocio (`pkg_bisuteria`)

### Componentes del paquete

| Elemento | Tipo | Visibilidad | Parámetros (modo y tipo) | Regla | Función en el negocio |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `c_iva_vigente` | constante | pública | `NUMBER (:= 19)` | R07 | Define la tasa de IVA por defecto (19 %) para el cálculo de precios. |
| `f_stock_neto` | función | pública | `p_id_prod IN existencias.producto_id%TYPE -> NUMBER` | R06 | Calcula existencias netas (`disponible - reservada`) o retorna `NULL` si no existe. |
| `f_precio_con_iva` | función | pública | `p_id_prod IN productos.producto_id%TYPE, p_iva_pct IN NUMBER DEFAULT c_iva_vigente -> NUMBER` | R07 | Calcula precio unitario con IVA redondeado a 2 decimales; retorna `NULL` si es inválido. |
| `f_existe_prod_interno` | función | privada | `p_id_prod IN productos.producto_id%TYPE -> BOOLEAN` | R14 | Verifica internamente si el `producto_id` existe en `PRODUCTOS` antes de operar. |
| `g_contador_sesion` | variable | privada | `NUMBER (:= 0)` | R14 | Acumula en memoria de sesión las operaciones de ajuste realizadas en el paquete. |
| `p_disponibilidad (1)` | procedimiento | pública | `p_id_prod IN existencias.producto_id%TYPE, p_disp_out OUT ..., p_res_out OUT ...` | R14 | Consulta disponibilidad y reserva por `producto_id`; lanza `ORA-20010` si no existe. |
| `p_disponibilidad (2)` | procedimiento | pública | `p_sku_cod IN productos.sku%TYPE, p_disp_out OUT ..., p_res_out OUT ...` | R14 | Consulta disponibilidad y reserva por `sku` mediante `JOIN`; lanza `ORA-20011` si no existe. |
| `p_ajustar_con_estado` | procedimiento | pública | `p_id_prod IN ..., p_delta_uds IN NUMBER, p_saldo_out OUT ..., p_acum_out OUT NUMBER` | R10, R14 | Ajusta existencias, bloquea saldos negativos con `ORA-20013` e incrementa el contador de sesión. |

### E2 · Salida de V1 y V2; debajo, el error de V3

```sql
-- V0:
SELECT USER, SYSTIMESTAMP AT TIME ZONE 'America/Bogota' FROM dual;
-- Resultado:
-- USER              SYSTIMESTAMPATTIMEZONE'AMERICA/BOGOTA'
-- APEX_PUBLIC_USER  06-DEC-26 07.02.46.052176 PM AMERICA/BOGOTA

-- V1:
SELECT object_type, status
  FROM user_objects
 WHERE object_name = 'PKG_BISUTERIA'
 ORDER BY 1;
-- Resultado:
-- OBJECT_TYPE   STATUS
-- PACKAGE       VALID
-- PACKAGE BODY  VALID

-- V2:
SELECT procedure_name, overload
  FROM user_procedures
 WHERE object_name = 'PKG_BISUTERIA'
   AND procedure_name IS NOT NULL
 ORDER BY 1, 2;
-- Resultado:
-- PROCEDURE_NAME        OVERLOAD
-- F_PRECIO_CON_IVA      -
-- F_STOCK_NETO          -
-- P_AJUSTAR_CON_ESTADO  -
-- P_DISPONIBILIDAD      1
-- P_DISPONIBILIDAD      2

-- V3:
DECLARE
    v_prueba BOOLEAN;
BEGIN
    v_prueba := pkg_bisuteria.f_existe_prod_interno(101);
END;
/
-- Resultado:
-- Error at line 4/31: ORA-06550: line 4, column 31:
-- PLS-00302: component 'F_EXISTE_PROD_INTERNO' must be declared
-- ORA-06512: at "SYS.WWV_DBMS_SQL_APEX_260200", line 859
-- ORA-06550: line 4, column 5:
-- PL/SQL: Statement ignored
```

### Diseño de encapsulamiento y recompilación
`f_existe_prod_interno` y `g_contador_sesion` son privados para ocultar la validación interna del catálogo y proteger el contador de sesión frente a manipulaciones externas directas desde bloques anónimos. Si se modifica la especificación (`CREATE OR REPLACE PACKAGE`), se recompila el contrato público y los objetos dependientes pueden quedar inválidos hasta recompilarlos; si solo se edita el cuerpo (`PACKAGE BODY`), las llamadas externas no cambian mientras no varíen las firmas públicas.

---

## 8. Disparadores (`trg_ventas_*`)

### Inventario de disparadores

| Disparador | Tabla | Momento | Nivel | Evento | Función y regla |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `trg_ventas_validar_estado` | `VENTAS` | `BEFORE` (`UPDATE`) | fila | `UPDATE` | **Validación (R15):** compara `:OLD.estado` con `:NEW.estado` y bloquea modificar ventas `CANCELADA` (`ORA-20020`) o revertir ventas `COMPLETADA` (`ORA-20021`). Un `CHECK` no basta porque solo evalúa el valor final de la fila en una expresión estática y no compara el estado previo con el nuevo ni impide transiciones inválidas entre estados. |
| `trg_ventas_mant_normalizar` | `VENTAS` | `BEFORE` (`INSERT OR UPDATE`) | fila | `INSERT OR UPDATE` | **Mantenimiento (R16):** normaliza `:NEW.estado` con `UPPER(TRIM(:NEW.estado))` y corrige `:NEW.total` a `0` si es negativo. |
| `trg_ventas_auditoria_fila` | `VENTAS` | `AFTER` (`INSERT OR UPDATE OR DELETE`) | fila | `INSERT OR UPDATE OR DELETE` | **Auditoría (R17):** registra cada cambio en `BITACORA_VENTAS` sin consultar su propia tabla ni `VENTAS`. |

### Mapeo de columnas de auditoría (`BITACORA_VENTAS`)

| Columna de auditoría | Origen en el disparador |
| :--- | :--- |
| `operacion` | `'INSERT'` / `'UPDATE'` / `'DELETE'` según `INSERTING` / `UPDATING` / `DELETING` |
| `clave` | `NVL(:NEW.venta_id, :OLD.venta_id)` |
| `datos_antes` · `datos_despues` | `datos_antes`: `NULL` en `INSERT`, `'estado=' \|\| :OLD.estado \|\| '; total=' \|\| :OLD.total` en `UPDATE`/`DELETE`. `datos_despues`: `'estado=' \|\| :NEW.estado \|\| '; total=' \|\| :NEW.total` en `INSERT`/`UPDATE`, `NULL` en `DELETE`. |
| `usuario` · `fecha` | `usuario`: `USER` · `fecha`: `SYSTIMESTAMP AT TIME ZONE 'America/Bogota'` |

### E5 · Salida de V8 (antes y después de `DISABLE` y `ENABLE`)

```sql
-- V8 - Paso 1 (Estado inicial de los disparadores antes de deshabilitar):
SELECT trigger_name, trigger_type, triggering_event, status
  FROM user_triggers
 WHERE trigger_name IN (
       'TRG_VENTAS_VALIDAR_ESTADO',
       'TRG_VENTAS_MANT_NORMALIZAR',
       'TRG_VENTAS_AUDITORIA_FILA'
   )
 ORDER BY trigger_name;
-- Resultado:
-- TRIGGER_NAME                TRIGGER_TYPE     TRIGGERING_EVENT           STATUS
-- TRG_VENTAS_AUDITORIA_FILA   AFTER EACH ROW   INSERT OR UPDATE OR DELETE ENABLED
-- TRG_VENTAS_MANT_NORMALIZAR  BEFORE EACH ROW  INSERT OR UPDATE           ENABLED
-- TRG_VENTAS_VALIDAR_ESTADO   BEFORE EACH ROW  UPDATE                     ENABLED

-- V8 - Paso 2 (Deshabilitar trg_ventas_validar_estado y probar el cambio en venta 5001):
ALTER TRIGGER trg_ventas_validar_estado DISABLE;
UPDATE ventas SET estado = 'PENDIENTE' WHERE venta_id = 5001;
-- Resultado:
-- Trigger altered.
-- 1 row(s) updated.

-- V8 - Paso 3 (Restaurar venta 5001, habilitar el disparador y repetir el cambio inválido):
UPDATE ventas SET estado = 'COMPLETADA' WHERE venta_id = 5001;
ALTER TRIGGER trg_ventas_validar_estado ENABLE;
BEGIN
    UPDATE ventas SET estado = 'PENDIENTE' WHERE venta_id = 5001;
END;
/
-- Resultado:
-- ORA-20021: Disparador de validación: no se puede cambiar el estado de una venta COMPLETADA (5001).
-- ORA-06512: at "WKSP_THESILLYCAVE.TRG_VENTAS_VALIDAR_ESTADO", line 10
-- ORA-04088: error during execution of trigger 'WKSP_THESILLYCAVE.TRG_VENTAS_VALIDAR_ESTADO'
-- ORA-06512: at line 2
```

---

## 10. Pruebas integrales

### Matriz de pruebas (`T01` a `T06`)

| Caso | Objeto probado | Entrada | Resultado esperado | Resultado observado | Coincide |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **T01** | `pkg_bisuteria.f_stock_neto`, `f_precio_con_iva`, `p_disponibilidad` | `id_prod = 101, iva = 19` | `neto = 23, iva = 53550, disp = 25, res = 2` | `T01 -> neto=23, iva=53550, disp=25, res=2` | Sí |
| **T02** | `pkg_bisuteria.f_stock_neto` y `p_ajustar_con_estado` | `id_prod = 999`; luego `id_prod = 105, delta = -25` | `NULL` para 999; `ORA-20013` para `delta = -25` | `(999) -> NULL` / `ORA-20013: El ajuste deja existencia negativa para producto 105.` | Sí |
| **T03** | `pkg_bisuteria.p_ajustar_con_estado` (`g_contador_sesion`) | 1.ª: `(105, -2)` · 2.ª: `(105, -1)` en misma sesión | 1.ª: `saldo=18, acum=1` · 2.ª: `saldo=17, acum=2` | `1ra -> saldo=18, acum=1` · `2da -> saldo=17, acum=2` | Sí |
| **T04** | `trg_ventas_mant_normalizar` y `trg_ventas_auditoria_fila` | `UPDATE ventas SET estado = 'completada' WHERE venta_id = 5003` | 1 fila afectada y +1 fila en `BITACORA_VENTAS` | Filas actualizadas en `VENTAS` = 1; estado normalizado = `COMPLETADA`; nuevas filas `BITACORA_VENTAS` = 1 | Sí |
| **T05** | `trg_ventas_validar_estado` | `UPDATE ventas SET estado = 'PENDIENTE' WHERE venta_id = 5001` | `ORA-20021`, sin cambios en venta 5001 y 0 filas nuevas en auditoría | Capturado: `ORA-20021: Disparador de validación: no se puede cambiar el estado de una venta COMPLETADA (5001).` · Filas nuevas en `BITACORA_VENTAS` = 0 | Sí |
| **T06** | `trg_ventas_auditoria_fila` | `INSERT (5090)`, `UPDATE (5001, 5002)`, `DELETE (5090)` | 4 filas nuevas (1 INSERT + 2 UPDATE + 1 DELETE); `DELETE` con `datos_despues` en `NULL` | `T06 filas nuevas en BITACORA_VENTAS = 4` (1 INSERT + 2 UPDATE + 1 DELETE con `datos_despues` en `NULL`) | Sí |

### E3 · Salida (V4 a V7)

```sql
-- V0:
SELECT USER, SYSTIMESTAMP AT TIME ZONE 'America/Bogota' FROM dual;
-- Resultado:
-- USER              SYSTIMESTAMPATTIMEZONE'AMERICA/BOGOTA'
-- APEX_PUBLIC_USER  06-DEC-26 08.18.52.570707 PM AMERICA/BOGOTA

-- V4:
DECLARE
    v_neto    NUMBER;
    v_iva     NUMBER;
    v_disp_id NUMBER;
    v_res_id  NUMBER;
    v_disp_sk NUMBER;
    v_res_sk  NUMBER;
    v_saldo_1 NUMBER;
    v_acum_1  NUMBER;
    v_saldo_2 NUMBER;
    v_acum_2  NUMBER;
BEGIN
    v_neto := pkg_bisuteria.f_stock_neto(101);
    v_iva  := pkg_bisuteria.f_precio_con_iva(101, 19);
    pkg_bisuteria.p_disponibilidad(101, v_disp_id, v_res_id);
    pkg_bisuteria.p_disponibilidad('COL-PERLA-01', v_disp_sk, v_res_sk);
    DBMS_OUTPUT.PUT_LINE('V4-ID: neto=' || v_neto || ' | iva=' || v_iva || ' | disp=' || v_disp_id || ' | res=' || v_res_id);
    DBMS_OUTPUT.PUT_LINE('V4-SKU: disp=' || v_disp_sk || ' | res=' || v_res_sk);
    pkg_bisuteria.p_ajustar_con_estado(105, -2, v_saldo_1, v_acum_1);
    pkg_bisuteria.p_ajustar_con_estado(105, -1, v_saldo_2, v_acum_2);
    DBMS_OUTPUT.PUT_LINE('V4-SESION: 1ra(saldo=' || v_saldo_1 || ',acum=' || v_acum_1 || ') | 2da(saldo=' || v_saldo_2 || ',acum=' || v_acum_2 || ')');
    ROLLBACK;
END;
/
-- Resultado:
-- V4-ID: neto=23 | iva=53550 | disp=25 | res=2
-- V4-SKU: disp=25 | res=2
-- V4-SESION: 1ra(saldo=18,acum=1) | 2da(saldo=17,acum=2)
-- Statement processed.

-- V5:
BEGIN
    UPDATE ventas
       SET estado = 'PENDIENTE'
     WHERE venta_id = 5001;
END;
/
-- Resultado:
-- ORA-20021: Disparador de validación: no se puede cambiar el estado de una venta COMPLETADA (5001).
-- ORA-06512: at "WKSP_THESILLYCAVE.TRG_VENTAS_VALIDAR_ESTADO", line 10
-- ORA-04088: error during execution of trigger 'WKSP_THESILLYCAVE.TRG_VENTAS_VALIDAR_ESTADO'
-- ORA-06512: at line 2

-- V6 y V7:
DECLARE
    v_antes_aud NUMBER;
    v_desp_aud  NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_antes_aud FROM bitacora_ventas;
    UPDATE ventas SET estado = 'completada' WHERE venta_id = 5003;
    INSERT INTO ventas (venta_id, fecha_venta, cliente_nombre, total, estado)
    VALUES (5090, TIMESTAMP '2026-12-01 10:00:00', 'Cliente Prueba', 15000, 'pendiente');
    UPDATE ventas SET total = total + 1000 WHERE venta_id IN (5001, 5002);
    DELETE FROM ventas WHERE venta_id = 5090;
    SELECT COUNT(*) INTO v_desp_aud FROM bitacora_ventas;
    DBMS_OUTPUT.PUT_LINE('V6/V7: filas nuevas en bitacora_ventas = ' || (v_desp_aud - v_antes_aud));
    ROLLBACK;
END;
/
-- Resultado:
-- V6/V7: filas nuevas en bitacora_ventas = 5
```

### E4 · Auditoría después de T04 a T06

```text
OPERACION  CLAVE_VENTA  DATOS_ANTES                        DATOS_DESPUES                      USUARIO_BD        FECHA_COL
UPDATE     5001         estado=COMPLETADA; total=85000     estado=COMPLETADA; total=86000     APEX_PUBLIC_USER  06-DEC-26 08.47.52.253771 PM AMERICA/BOGOTA
UPDATE     5002         estado=COMPLETADA; total=120000.5  estado=COMPLETADA; total=121000.5  APEX_PUBLIC_USER  06-DEC-26 08.47.52.256729 PM AMERICA/BOGOTA
UPDATE     5003         estado=PENDIENTE; total=45000      estado=COMPLETADA; total=45000     APEX_PUBLIC_USER  06-DEC-26 08.47.36.252967 PM AMERICA/BOGOTA
INSERT     5090         -                                  estado=PENDIENTE; total=15000      APEX_PUBLIC_USER  06-DEC-26 08.47.43.470904 PM AMERICA/BOGOTA
DELETE     5090         estado=PENDIENTE; total=15000      -                                  APEX_PUBLIC_USER  06-DEC-26 08.48.01.247373 PM AMERICA/BOGOTA
```

---

## 11. Instalación y ejecución en limpio

### Orden de ejecución de scripts

| Script | Objetos que crea o borra | Resultado en SQL Scripts |
| :--- | :--- | :--- |
| `00_limpiar.sql` | Borra disparadores (`trg_ventas_*`), paquete (`pkg_bisuteria`), funciones, procedimientos, vistas y las 10 tablas del esquema con `CASCADE CONSTRAINTS`. | Complete · 0 errores (en ejecución repetida) / `ORA-00942`, `ORA-04043` y `ORA-04080` esperados la primera vez. |
| `01 a 06` | Crea las 9 tablas base (`01`), inserta los datos semilla (`02`), ejecuta validaciones (`03`), crea los 4 procedimientos (`04`), las 2 funciones (`05`) y los cursores (`06`). | Complete · 0 errores en todos los scripts (`01_esquema` a `06_cursores`). |
| `08_paquete.sql` | Crea la especificación (`PACKAGE pkg_bisuteria`) y el cuerpo (`PACKAGE BODY pkg_bisuteria`) con constantes, variables de sesión, funciones y procedimientos sobrecargados. | Complete · 2 sentencias procesadas, 0 errores (`Package created`, `Package Body created`). |
| `09_disparadores.sql` | Crea la tabla `bitacora_ventas` y los 3 disparadores sobre `VENTAS`: `trg_ventas_validar_estado`, `trg_ventas_mant_normalizar` y `trg_ventas_auditoria_fila`. | Complete · 4 sentencias procesadas, 0 errores (`Table created`, `3 Triggers created`). |
| `10_pruebas.sql` | Ejecuta el bloque integral de verificación de negocio sobre el paquete y los disparadores sin dejar datos inconsistentes. | Complete · 1 bloque procesado, 0 errores. |

### Correcciones aplicadas sobre la Entrega 2

| Observación de la Entrega 2 | Corrección o justificación | Script |
| :--- | :--- | :--- |
| Limpieza incompleta al reejecutar la instalación desde cero tras agregar nuevos objetos. | Se incluyó el borrado ordenado de los disparadores (`trg_ventas_*`), el paquete (`pkg_bisuteria`) y la tabla `bitacora_ventas` antes de eliminar las tablas base con `CASCADE CONSTRAINTS`. | `00_limpiar.sql` |
| Posibles inconsistencias en estados o saldos iniciales de prueba en `VENTAS` y `EXISTENCIAS` al probar reglas de transición y stock neto. | Se verificó y ajustó el juego de datos semilla (incluyendo ventas `5001` a `5003` en estados `COMPLETADA`/`PENDIENTE` y existencias para productos `101` y `105`) para garantizar repetibilidad en las pruebas. | `02_datos.sql` |
| Ausencia de `07_permisos.sql` en el flujo de ejecución. | Se justifica su omisión porque el entorno asignado en Oracle APEX (`WKSP_THESILLYCAVE`) opera sobre un único esquema sin privilegios administrativos para crear roles ni otorgar permisos entre usuarios. | `01 a 06` |

---

## 13. Participación y fuentes

| Integrante | Usuario GitHub | Scripts y secciones a cargo | Enlace al repositorio |
| :--- | :--- | :--- | :--- |
| Esquea Mejia Jose Angel | `esqueaj2000-lgtm` | Scripts `00` a `06`, `08_paquete.sql`, `09_disparadores.sql`, `10_pruebas.sql` y redacción completa del manual técnico (secciones 1 a 14). | https://github.com/esqueaj2000-lgtm/com32-g01 |

### Fuentes oficiales consultadas
* Oracle Database PL/SQL Language Reference (23ai / 26ai) — *PL/SQL Packages* y *PL/SQL Triggers*: https://docs.oracle.com/en/database/oracle/oracle-database/23/lnpls/
* Oracle APEX SQL Workshop Guide — *Using SQL Scripts and SQL Commands*: https://docs.oracle.com/en/database/oracle/apex/

---

## 14. Limitaciones y trabajo futuro

En este entorno de Oracle APEX no se ejecutó el script `07_permisos.sql` debido a que el workspace asignado opera sobre un único esquema (`WKSP_THESILLYCAVE`) sin privilegios administrativos para crear roles o usuarios adicionales. Asimismo, las pruebas de transacción en SQL Commands aplican autocommit por sentencia, requiriendo restauración explícita de registros. Como siguiente paso, se plantea desplegar el modelo en una instancia multiusuario de Oracle Database y completar el porte de los disparadores a PostgreSQL para validar interoperabilidad.

---
*Institución Universitaria de Barranquilla · COM32 Programación en Base de Datos · Proyecto integrador · Entrega 3 · 2026-III*