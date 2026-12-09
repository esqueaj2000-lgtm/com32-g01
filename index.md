# COM32 · Programación en Base de Datos · 2026-III

**Proyecto · Entrega 3 · Manual técnico (secciones 1 a 14)**  
**Docente:** Kevin Erney De Alba Pomárico · Institución Universitaria de Barranquilla  
**Título del proyecto:** Capa PL/SQL de gestión de inventario y ventas de bisutería (JHCristales)

---

## Portada e Información del Grupo

| Campo | Detalle |
| :--- | :--- |
| **Grupo** | 1 |
| **Integrante** | José Ángel Esquea Mejía (`1044615225` · `jaesquea@unibarranquilla.edu.co`) |
| **Negocio** | JHCristales productos de lujo — Venta de bisutería al por mayor y por menor |
| **Entorno** | Oracle APEX + Supabase |
| **Workspace APEX** | `the_silly_cave` (`THESILLYCAVE`) · Esquema: `WKSP_THESILLYCAVE` |
| **URL APEX** | [https://oracleapex.com](https://oracleapex.com) |
| **Repositorio** | [https://github.com/esqueaj2000-lgtm/com32-g01](https://github.com/esqueaj2000-lgtm/com32-g01) |
| **Manual publicado** | [https://esqueaj2000-lgtm.github.io/com32-g01/](https://esqueaj2000-lgtm.github.io/com32-g01/) |
| **Commit evaluado** | [`dc7029f`](https://github.com/esqueaj2000-lgtm/com32-g01/commit/dc7029f) (`Add files via upload`) |

### Control de versiones

| Entrega | Fecha | Secciones agregadas o modificadas | Responsable de revisión |
| :--- | :--- | :--- | :--- |
| E1 | 23/10/2026 | E1 (Negocio, Modelo de datos, Reglas y Validaciones) | Esquea |
| E2 | 22/11/2026 | E1 y E2 (Subprogramas, Cursores y Excepciones) | Esquea |
| Final | 08/12/2026 | E1, E2 y E3 (Paquete, Disparadores, Pruebas y Documentación) | Esquea |

---

## 1. El negocio (E1 · RA1)

### 1.1 Qué hace el negocio
El negocio se dedica a la venta de bisutería al por mayor y por menor a personas naturales. Actualmente toda la información de inventario se guarda como capturas de conversaciones de ventas a través de múltiples medios de comunicación, libros de contabilidad y registros hechos a mano.

### 1.2 Qué resuelve el sistema
Un inventario implementado sobre base de datos permite llevar un mayor control de los productos disponibles, identificar cuáles deben reabastecerse y detectar aquellos con baja rotación, todo de manera automatizada y reduciendo el error humano al centralizar la información en un único lugar.

### 1.3 Problema y justificación
El negocio de bisutería local no cuenta con un inventario automatizado; sus registros constan de libros físicos y capturas de pantalla dispersas. Esto provoca retrasos en las ventas por desconocimiento del stock real, agotamiento apresurado de productos de alta demanda y falta de control en el manejo de la mercancía. Centralizar la gestión mediante una base de datos relacional con lógica PL/SQL garantiza integridad referencial, trazabilidad y eficiencia operativa.

### Procesos del negocio

| Proceso del negocio | Datos que genera | Tablas donde se guardan |
| :--- | :--- | :--- |
| Compra de mercancía | Se agregan mercancías al inventario | `PRODUCTOS`, `EXISTENCIAS` |
| Venta de mercancía | Se restan mercancías al inventario | `VENTAS`, `DETALLE_VENTA`, `EXISTENCIAS` |
| Devoluciones | Se agregan mercancías al inventario | `DEVOLUCIONES`, `VENTAS` |
| Registro de pérdidas | Se restan mercancías del inventario | `MERMAS`, `EXISTENCIAS` |

### Objetivos

| Objetivo | Enunciado medible | Entrega en que se cumple |
| :--- | :--- | :--- |
| **General** | Crear un sistema de inventario y ventas automatizado | Inventario funcional |
| **Específico 1** | Ingresar información del inventario eficientemente | Obtención eficiente de datos |
| **Específico 2** | Conocer el stock disponible y establecer un nivel mínimo de reorden | Registros de stock y alertas |
| **Específico 3** | Analizar toda la información operativa desde un solo lugar | Análisis de datos y auditoría |

---

## 2. Modelo de datos (E1)

### 2.1 Relaciones y cardinalidad

| Relación | Tablas | Tipo | Cómo se implementa |
| :--- | :--- | :--- | :--- |
| `1:N` | `CATEGORIAS` y `PRODUCTOS` | Independiente, parcial | Se añade la PK `categoria_id` como FK en `PRODUCTOS` |
| `1:N` | `PRODUCTOS` y `EXISTENCIAS` | Dependiente, total | Se añade la PK `producto_id` como FK en `EXISTENCIAS` |
| `1:N` | `PRODUCTOS` y `MERMAS` | Dependiente, total | Se añade la PK `producto_id` como FK en `MERMAS` |
| `1:N` | `PRODUCTOS` y `DEVOLUCIONES` | Dependiente, total | Se añade la PK `producto_id` como FK en `DEVOLUCIONES` |
| `1:N` | `VENTAS` y `DEVOLUCIONES` | Dependiente, total | Se añade la PK `venta_id` como FK en `DEVOLUCIONES` |
| `1:N` | `VENTAS` y `DETALLE_VENTA` | Dependiente, total | Se añade la PK `venta_id` como FK en `DETALLE_VENTA` |
| `1:N` | `PRODUCTOS` y `DETALLE_VENTA` | Dependiente, total | Se añade la PK `producto_id` como FK en `DETALLE_VENTA` |
| `N:M` | `PRODUCTOS` y `PROVEEDOR_PRODUCTOS` | Asociativa, obligatoria | PK compuesta por las FK `producto_id` y `proveedor_id` |
| `N:M` | `VENTAS` y `PRODUCTOS` (`DETALLE_VENTA`) | Asociativa, obligatoria | PK compuesta por las FK `venta_id` y `producto_id` |
| Entidad débil | `DETALLE_VENTA`, `PROVEEDOR_PRODUCTOS`, `EXISTENCIAS`, `MERMAS`, `DEVOLUCIONES` | Dependiente, total / obligatoria | Dependen de sus entidades fuertes mediante claves foráneas (`FK`) y/o claves primarias compuestas |

### 2.2 Diccionario de datos

| Tabla | Columna | Tipo | Restricción | Para qué sirve |
| :--- | :--- | :--- | :--- | :--- |
| `CATEGORIAS` | `categoria_id` | `INT` | `PK, NOT NULL` | Identificador único de la categoría |
| `CATEGORIAS` | `nombre` | `VARCHAR(120)` | `AK, NOT NULL` | Nombre único de la categoría |
| `CATEGORIAS` | `descripcion` | `VARCHAR(500)` | Opcional | Descripción detallada de la categoría |
| `PRODUCTOS` | `producto_id` | `INT` | `PK, NOT NULL` | Identificador único del producto |
| `PRODUCTOS` | `categoria_id` | `INT` | `FK, NOT NULL` | Vincula el producto con su categoría |
| `PRODUCTOS` | `sku` | `VARCHAR(50)` | `AK, NOT NULL` | Código único de inventario (Stock Keeping Unit) |
| `PRODUCTOS` | `nombre` | `VARCHAR(180)` | `NOT NULL` | Nombre comercial del producto |
| `PRODUCTOS` | `precio_unitario` | `DECIMAL(12,2)` | `NOT NULL` | Precio de venta unitario |
| `PRODUCTOS` | `nivel_reorden` | `INT` | `NOT NULL` | Umbral mínimo de stock para reabastecimiento |
| `PROVEEDORES` | `proveedor_id` | `INT` | `PK, NOT NULL` | Identificador único del proveedor |
| `PROVEEDORES` | `nombre` | `VARCHAR(180)` | `NOT NULL` | Nombre o razón social del proveedor |
| `PROVEEDORES` | `correo` | `VARCHAR(255)` | Opcional | Correo electrónico de contacto |
| `PROVEEDORES` | `telefono` | `VARCHAR(40)` | Opcional | Teléfono de contacto |
| `PROVEEDORES` | `activo` | `BOOLEAN` | `NOT NULL` | Estado de actividad del proveedor |
| `PROVEEDOR_PRODUCTOS` | `producto_id` | `INT` | `PK, FK, NOT NULL` | Producto suministrado |
| `PROVEEDOR_PRODUCTOS` | `proveedor_id` | `INT` | `PK, FK, NOT NULL` | Proveedor que suministra el producto |
| `PROVEEDOR_PRODUCTOS` | `sku_proveedor` | `VARCHAR(80)` | Opcional | Código asignado por el proveedor |
| `PROVEEDOR_PRODUCTOS` | `dias_entrega` | `INT` | Opcional | Tiempo estimado de entrega en días |
| `VENTAS` | `venta_id` | `BIGINT` | `PK, NOT NULL` | Identificador único de la transacción de venta |
| `VENTAS` | `fecha_venta` | `TIMESTAMP` | `NOT NULL` | Fecha y hora de la venta |
| `VENTAS` | `cliente_nombre` | `VARCHAR(180)` | Opcional | Nombre del cliente |
| `VENTAS` | `total` | `DECIMAL(12,2)` | `NOT NULL` | Valor total acumulado de la transacción |
| `VENTAS` | `estado` | `VARCHAR(20)` | `NOT NULL` | Estado actual (`PENDIENTE`, `COMPLETADA`, `CANCELADA`) |
| `DETALLE_VENTA` | `venta_id` | `BIGINT` | `PK, FK, NOT NULL` | Venta a la que pertenece el ítem |
| `DETALLE_VENTA` | `producto_id` | `INT` | `PK, FK, NOT NULL` | Producto vendido |
| `DETALLE_VENTA` | `cantidad` | `INT` | `NOT NULL` | Unidades vendidas |
| `DETALLE_VENTA` | `precio_unitario` | `DECIMAL(12,2)` | `NOT NULL` | Precio unitario aplicado en la venta |
| `EXISTENCIAS` | `existencia_id` | `BIGINT` | `PK, NOT NULL` | Identificador único del registro de stock |
| `EXISTENCIAS` | `producto_id` | `INT` | `FK, NOT NULL` | Producto asociado al inventario |
| `EXISTENCIAS` | `cantidad_disponible` | `INT` | `NOT NULL` | Unidades disponibles para venta inmediata |
| `EXISTENCIAS` | `cantidad_reservada` | `INT` | `NOT NULL` | Unidades apartadas o en reserva |
| `EXISTENCIAS` | `actualizado_en` | `TIMESTAMP` | `NOT NULL` | Fecha y hora del último movimiento de stock |
| `MERMAS` | `daño_id` | `INT` | `PK, NOT NULL` | Identificador único del registro de merma |
| `MERMAS` | `producto_id` | `INT` | `FK, NOT NULL` | Producto afectado por daño o pérdida |
| `MERMAS` | `cantidad` | `INT` | Opcional | Unidades mermadas |
| `MERMAS` | `fecha_registro` | `TIMESTAMP` | Opcional | Fecha y hora del incidente |
| `MERMAS` | `motivo` | `VARCHAR(255)` | Opcional | Causa de la merma |
| `DEVOLUCIONES` | `devolucion_id` | `INT` | `PK, NOT NULL` | Identificador único de la devolución |
| `DEVOLUCIONES` | `producto_id` | `INT` | `FK, NOT NULL` | Producto devuelto |
| `DEVOLUCIONES` | `venta_id` | `INT` | `FK, NOT NULL` | Venta asociada a la devolución |
| `DEVOLUCIONES` | `cantidad` | `INT` | `NOT NULL` | Unidades devueltas |
| `DEVOLUCIONES` | `fecha_devolucion` | `TIMESTAMP` | `NOT NULL` | Fecha y hora de la devolución |
| `DEVOLUCIONES` | `estado_producto` | `VARCHAR(30)` | Opcional | Condición física del producto devuelto |
| `DEVOLUCIONES` | `motivo` | `VARCHAR(255)` | Opcional | Razón de la devolución |

### 2.3 Normalización
* **Forma normal:** El esquema se encuentra en **Tercera Forma Normal (3NF)**, cumpliendo **1NF** (valores atómicos sin grupos repetitivos), **2NF** (dependencia funcional completa respecto a claves primarias compuestas en `DETALLE_VENTA` y `PROVEEDOR_PRODUCTOS`) y **3NF** (ausencia de dependencias transitivas entre atributos no clave).
* **Desnormalización deliberada:** La columna `total` en `VENTAS` almacena el valor acumulado de la transacción (derivable de `DETALLE_VENTA`). Se mantiene explícitamente para optimizar el rendimiento de consultas de caja, historial y reportes sin requerir agregaciones (`SUM`) ni uniones (`JOIN`) constantes.

---

## 3. Catálogo de reglas de negocio

| Regla | Enunciado | Tablas | Implementada en | Script | Entrega | Responsable |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `R01` | Validar que todos los productos tengan `precio_unitario > 0` y `nivel_reorden >= 0` | `PRODUCTOS` | Bloque anónimo | `03_validaciones.sql` | E2 | Esquea |
| `R02` | Validar que existencias disponibles y reservadas no sean negativas y bloquear stock negativo con `CHECK` | `EXISTENCIAS` | Bloque anónimo + `CHECK` | `03_validaciones.sql` | E2 | Esquea |
| `R03` | Validar estados permitidos en ventas (`COMPLETADA`, `PENDIENTE`, `CANCELADA`) y consistencia de conteo | `VENTAS` | Bloque anónimo | `03_validaciones.sql` | E2 | Esquea |
| `R04` | Validar que mermas y devoluciones tengan cantidades positivas (`> 0`) | `MERMAS`, `DEVOLUCIONES` | Bloque anónimo | `03_validaciones.sql` | E2 | Esquea |
| `R05` | Validar integridad referencial entre productos y categorías (`JOIN`) | `PRODUCTOS`, `CATEGORIAS` | Bloque anónimo | `03_validaciones.sql` | E2 | Esquea |
| `R06` | Calcular stock neto disponible (`cantidad_disponible - cantidad_reservada`) y retornar `NULL` si no existe | `EXISTENCIAS` | `f_stock_neto` | `05_funciones.sql` | E2 | Esquea |
| `R07` | Calcular precio final con IVA (`DEFAULT 19%`) redondeado a 2 decimales y retornar `NULL` si es inválido | `PRODUCTOS` | `f_precio_con_iva` | `05_funciones.sql` | E2 | Esquea |
| `R08` | Registrar ítem en venta validando `cantidad > 0` (`ORA-20002`) y stock neto suficiente (`ORA-20001`), actualizando tablas | `VENTAS`, `DETALLE_VENTA`, `EXISTENCIAS` | `p_registrar_venta_item` | `04_procedimientos.sql` | E2 | Esquea |
| `R09` | Registrar merma validando `cantidad > 0` (`ORA-20003`) y existencia suficiente (`ORA-20004` / `e_merma_sin_stock`) | `MERMAS`, `EXISTENCIAS` | `p_registrar_merma` | `04_procedimientos.sql` | E2 | Esquea |
| `R10` | Ajustar existencias con `p_delta` (`DEFAULT 0`) usando `CASE`, bloqueando saldos negativos (`ORA-20005`) | `EXISTENCIAS` | `p_ajustar_existencia` | `04_procedimientos.sql` | E2 | Esquea |
| `R11` | Aplicar descuento porcentual (`DEFAULT 10%`) con ciclo `FOR` a productos de una categoría con `precio >= umbral` | `PRODUCTOS` | `p_aplicar_descuento_prod` | `04_procedimientos.sql` | E2 | Esquea |
| `R12` | Consultar detalle de ventas filtradas por estado (`p_estado`) mediante cursor explícito | `VENTAS`, `DETALLE_VENTA`, `PRODUCTOS` | `c_ventas_por_estado` | `06_cursores.sql` | E2 | Esquea |
| `R13` | Consultar rotación de productos mediante cursor `FOR` sobre `JOIN` de tablas | `PRODUCTOS`, `CATEGORIAS`, `EXISTENCIAS`, `DETALLE_VENTA` | `r_rot` (Cursor `FOR`) | `06_cursores.sql` | E2 | Esquea |
| `R14` | Encapsular operaciones de inventario y consulta sobrecargada (`product_id` / `sku`) con estado de sesión | `PRODUCTOS`, `EXISTENCIAS` | `pkg_bisuteria` | `08_paquete.sql` | E3 | Esquea |
| `R15` | Bloquear modificación de ventas `CANCELADA` (`ORA-20020`) y reversión de ventas `COMPLETADA` (`ORA-20021`) | `VENTAS` | `trg_ventas_validar_estado` | `09_disparadores.sql` | E3 | Esquea |
| `R16` | Normalizar `estado` (`UPPER(TRIM(...))`) y evitar `total < 0` antes de guardar en `VENTAS` | `VENTAS` | `trg_ventas_mant_normalizar` | `09_disparadores.sql` | E3 | Esquea |
| `R17` | Registrar bitácora completa (`INSERT`, `UPDATE`, `DELETE`) de `VENTAS` con valores antes y después | `VENTAS`, `BITACORA_VENTAS` | `trg_ventas_auditoria_fila` | `09_disparadores.sql` | E3 | Esquea |

---

## 4. Bloques de validación (E1 · RA1 · `03_validaciones.sql`)

| Regla | Técnicas PL/SQL usadas | Resultado esperado | Resultado obtenido |
| :--- | :--- | :--- | :--- |
| `R01` | Bloque anónimo, `SELECT ... INTO (COUNT(*))`, `IF ... ELSE` y `DBMS_OUTPUT.PUT_LINE` | `0` productos inválidos; 5 productos con `precio_unitario > 0` y `nivel_reorden >= 0` | `R01 OK: Los 5 productos tienen precio > 0 y nivel_reorden >= 0.` |
| `R02` | Bloque anónimo con sub-bloque anidado, `UPDATE`, `EXCEPTION WHEN OTHERS`, `SQLCODE` y `ROLLBACK` | Producto `101` (`disp=25, res=2`); bloqueo de stock negativo (`-5`) y reversión | `R02 OK: Producto 101 disponible=25, reservada=2.` / `R02 CHECK OK: Bloqueó stock negativo (-2290).` |
| `R03` | Bloque anónimo, múltiples `SELECT ... INTO (COUNT(*))` y concatenación | `COMPLETADA=3`, `PENDIENTE=1`, `CANCELADA=1` | `R03 OK: Ventas -> COMPLETADA=3, PENDIENTE=1, CANCELADA=1.` |
| `R04` | Bloque anónimo y funciones de grupo `SUM(cantidad)` en `SELECT ... INTO` | Total unidades mermadas = `7`, total unidades devueltas = `5` | `R04 OK: Unidades mermadas=7, unidades devueltas=5.` |
| `R05` | Bloque anónimo y `COUNT(*)` sobre `INNER JOIN` (`PRODUCTOS` y `CATEGORIAS`) | `5` productos clasificados con categoría válida (`101` a `105`) | `R05 OK: Total productos con categoría válida=5.` |

### 4.1 Salida obtenida (`03_validaciones.sql`)

```text
R01 OK: Los 5 productos tienen precio > 0 y nivel_reorden >= 0.
R02 OK: Producto 101 disponible=25, reservada=2.
R02 CHECK OK: Bloqueó stock negativo (-2290).
R03 OK: Ventas -> COMPLETADA=3, PENDIENTE=1, CANCELADA=1.
R04 OK: Unidades mermadas=7, unidades devueltas=5.
R05 OK: Total productos con categoría válida=5.
```

---

## 5. Subprogramas (E2 · RA2 · RA3 · `04_procedimientos.sql` y `05_funciones.sql`)

| Nombre | Tipo | Parámetros | Devuelve | Excepciones | Ejemplo de invocación |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `p_registrar_venta_item` | Procedimiento | `p_venta_id IN`, `p_producto_id IN`, `p_cantidad IN DEFAULT 1`, `p_nuevo_stock OUT` | `OUT p_nuevo_stock` | `ORA-20002` (`cantidad <= 0`), `ORA-20001` (sin stock o sin registro); maneja `NO_DATA_FOUND` | `p_registrar_venta_item(5003, 105, 2, v_stock);` |
| `p_registrar_merma` | Procedimiento | `p_producto_id IN`, `p_cantidad IN DEFAULT 1`, `p_motivo IN DEFAULT '...'` | No devuelve valor | `ORA-20003` (`cantidad <= 0`); excepción propia `e_merma_sin_stock` $\rightarrow$ `ORA-20004` | `p_registrar_merma(p_producto_id => 105, p_cantidad => 1, p_motivo => 'Prueba merma');` |
| `p_ajustar_existencia` | Procedimiento | `p_producto_id IN`, `p_delta IN DEFAULT 0`, `p_cantidad_out IN OUT` | `IN OUT p_cantidad_out` | `ORA-20005` (saldo resultante negativo evaluado con `CASE`) | `p_ajustar_existencia(105, -2, v_saldo);` |
| `p_aplicar_descuento_prod` | Procedimiento | `p_categoria_id IN`, `p_umbral_precio IN DEFAULT 30000`, `p_pct_descuento IN DEFAULT 10`, `p_actualizados OUT` | `OUT p_actualizados` | Sin excepciones propias (itera con ciclo `FOR` e `IF` sobre la categoría) | `p_aplicar_descuento_prod(1, 30000, 10, v_cnt);` |
| `f_stock_neto` | Función | `p_producto_id IN existencias.producto_id%TYPE` | `NUMBER` | Captura `NO_DATA_FOUND` y retorna `NULL` | `SELECT f_stock_neto(101) FROM dual;` |
| `f_precio_con_iva` | Función | `p_producto_id IN`, `p_iva_pct IN NUMBER DEFAULT 19` | `NUMBER` | Retorna `NULL` si parámetros son nulos, `p_iva_pct < 0` o `NO_DATA_FOUND` | `SELECT f_precio_con_iva(101, 19) FROM dual;` |

---

## 6. Cursores y manejo de excepciones (E2 · RA2 · `06_cursores.sql`)

| Cursor | Tipo | Qué recorre | Reporte que produce |
| :--- | :--- | :--- | :--- |
| `c_ventas_por_estado` | Explícito con parámetro (`p_estado IN`) | Filas del `JOIN` entre `VENTAS`, `DETALLE_VENTA` y `PRODUCTOS` filtradas por estado (`OPEN`, `FETCH`, `%NOTFOUND`, `%ROWCOUNT`, `CLOSE`) | Imprime cada línea de venta completada (`4` filas con `02_datos.sql`: ventas `5001`, `5002` y `5004`) y el total procesado |
| `r_rot` | Implícito (`Cursor FOR`) | Filas agrupadas del `JOIN` / `LEFT JOIN` entre `PRODUCTOS`, `CATEGORIAS`, `EXISTENCIAS` y `DETALLE_VENTA` ordenadas por ventas descendentes | Imprime la rotación y stock de los 5 productos del catálogo (`103: 3`, `102: 2`, `105: 2`, `101: 1`, `104: 1`) |

| Excepción | Clasificación | Dónde se lanza | Mensaje o comportamiento para el usuario |
| :--- | :--- | :--- | :--- |
| `e_merma_sin_stock` (`ORA-20004`) | Definida por el usuario | En `p_registrar_merma` (`04_procedimientos.sql`) cuando `v_disp_actual < p_cantidad` | `'No hay existencia disponible suficiente para merma en producto ...'` |
| `NO_DATA_FOUND` | Predefinida de PL/SQL | En `f_stock_neto`, `f_precio_con_iva` y `p_registrar_venta_item` al consultar producto inexistente | En funciones retorna `NULL`; en `p_registrar_venta_item` lanza `ORA-20001`: `'No existe registro de existencia para el producto ...'` |

---

## 7. Paquete del negocio (`pkg_bisuteria` · C2 · RA4 CE1 · CE3)

| Elemento | Tipo | Visibilidad | Parámetros (modo y tipo) | Regla | Función en el negocio |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `c_iva_vigente` | Constante | Pública | `NUMBER := 19` | `R07` | Define la tasa de IVA por defecto ($19\%$) para el cálculo de precios |
| `f_stock_neto` | Función | Pública | `p_id_prod IN existencias.producto_id%TYPE -> NUMBER` | `R06` | Calcula existencias netas (`disponible - reservada`) o retorna `NULL` si no existe |
| `f_precio_con_iva` | Función | Pública | `p_id_prod IN productos.producto_id%TYPE, p_iva_pct IN NUMBER DEFAULT c_iva_vigente -> NUMBER` | `R07` | Calcula precio unitario con IVA redondeado a 2 decimales; retorna `NULL` si es inválido |
| `f_existe_prod_interno` | Función | Privada | `p_id_prod IN productos.producto_id%TYPE -> BOOLEAN` | `R14` | Verifica internamente si el `producto_id` existe en `PRODUCTOS` antes de operar |
| `g_contador_sesion` | Variable | Privada | `NUMBER := 0` | `R14` | Acumula en memoria de sesión las operaciones de ajuste realizadas en el paquete |
| `p_disponibilidad` (1) | Procedimiento | Pública | `p_id_prod IN existencias.producto_id%TYPE, p_disp_out OUT NUMBER, p_res_out OUT NUMBER` | `R14` | Consulta disponibilidad y reserva por `producto_id`; lanza `ORA-20010` si no existe |
| `p_disponibilidad` (2) | Procedimiento | Pública | `p_sku_cod IN productos.sku%TYPE, p_disp_out OUT NUMBER, p_res_out OUT NUMBER` | `R14` | Consulta disponibilidad y reserva por `sku` mediante `JOIN`; lanza `ORA-20011` si no existe |
| `p_ajustar_con_estado` | Procedimiento | Pública | `p_id_prod IN NUMBER, p_delta_uds IN NUMBER, p_saldo_out OUT NUMBER, p_acum_out OUT NUMBER` | `R10`, `R14` | Ajusta existencias, bloquea saldos negativos (`ORA-20013`) e incrementa `g_contador_sesion` |

### Encapsulamiento y recompilación
`f_existe_prod_interno` y `g_contador_sesion` son privados para ocultar la validación interna del catálogo y proteger el contador de sesión frente a manipulaciones externas directas desde bloques anónimos. Si se modifica la especificación (`CREATE OR REPLACE PACKAGE`), se recompila el contrato público y los objetos dependientes pueden quedar inválidos hasta recompilarlos; si solo se edita el cuerpo (`PACKAGE BODY`), las llamadas externas no cambian mientras no varíen las firmas públicas.

### E2 · Salidas de verificación del paquete (`V0`, `V1`, `V2` y error de encapsulamiento `V3`)

```sql
-- V0: Usuario y hora de Colombia
SELECT USER, SYSTIMESTAMP AT TIME ZONE 'America/Bogota' FROM dual;
-- Resultado:
-- USER              SYSTIMESTAMPATIMEZONE'AMERICA/BOGOTA'
-- APEX_PUBLIC_USER  06-DEC-26 07.02.46.052176 PM AMERICA/BOGOTA

-- V1: Estado de compilación en diccionario de datos
SELECT object_type, status
  FROM user_objects
 WHERE object_name = 'PKG_BISUTERIA'
 ORDER BY 1;
-- Resultado:
-- OBJECT_TYPE   STATUS
-- PACKAGE       VALID
-- PACKAGE BODY  VALID

-- V2: Sobrecarga de p_disponibilidad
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

-- V3: Intento de acceso a función privada desde bloque externo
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

---

## 8. Disparadores (`09_disparadores.sql` · C3 · RA4 CE1 · CE2 · CE3)

| Disparador | Tabla | Momento | Nivel | Evento | Función y regla |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `trg_ventas_validar_estado` | `VENTAS` | `BEFORE` | Fila (`EACH ROW`) | `UPDATE` | **Validación (`R15`):** compara `:OLD.estado` con `:NEW.estado` y bloquea modificar ventas `CANCELADA` (`ORA-20020`) o revertir ventas `COMPLETADA` (`ORA-20021`). Un `CHECK` no basta porque solo evalúa el valor final de la fila en una expresión estática y no compara el estado previo con el nuevo ni impide transiciones inválidas. |
| `trg_ventas_mant_normalizar` | `VENTAS` | `BEFORE` | Fila (`EACH ROW`) | `INSERT OR UPDATE` | **Mantenimiento (`R16`):** normaliza `:NEW.estado` con `UPPER(TRIM(:NEW.estado))` y corrige `:NEW.total` a `0` si es negativo. |
| `trg_ventas_auditoria_fila` | `VENTAS` | `AFTER` | Fila (`EACH ROW`) | `INSERT OR UPDATE OR DELETE` | **Auditoría (`R17`):** registra cada cambio en `BITACORA_VENTAS` sin consultar su propia tabla ni `VENTAS`. |

### Estructura de auditoría (`BITACORA_VENTAS`)

| Columna de auditoría | Origen en el disparador |
| :--- | :--- |
| `operacion` | `'INSERT'` / `'UPDATE'` / `'DELETE'` según predicados `INSERTING` / `UPDATING` / `DELETING` |
| `clave_venta` | `NVL(:NEW.venta_id, :OLD.venta_id)` |
| `datos_antes` | `NULL` en `INSERT`; `'estado=' \|\| :OLD.estado \|\| '; total=' \|\| :OLD.total` en `UPDATE`/`DELETE` |
| `datos_despues` | `'estado=' \|\| :NEW.estado \|\| '; total=' \|\| :NEW.total` en `INSERT`/`UPDATE`; `NULL` en `DELETE` |
| `usuario_bd` | `USER` |
| `fecha_col` | `SYSTIMESTAMP AT TIME ZONE 'America/Bogota'` |

### E5 · Salida de `V8` (Antes y después de `DISABLE` y `ENABLE`)

```sql
-- V0 (Usuario y hora de Colombia):
SELECT USER, SYSTIMESTAMP AT TIME ZONE 'America/Bogota' FROM dual;
-- Resultado:
-- USER              SYSTIMESTAMPATIMEZONE'AMERICA/BOGOTA'
-- APEX_PUBLIC_USER  08-DEC-26 10.32.15.457963 PM AMERICA/BOGOTA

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
-- TRIGGER_NAME                TRIGGER_TYPE     TRIGGERING_EVENT            STATUS
-- TRG_VENTAS_AUDITORIA_FILA   AFTER EACH ROW   INSERT OR UPDATE OR DELETE  ENABLED
-- TRG_VENTAS_MANT_NORMALIZAR  BEFORE EACH ROW  INSERT OR UPDATE            ENABLED
-- TRG_VENTAS_VALIDAR_ESTADO   BEFORE EACH ROW  UPDATE                      ENABLED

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

## 9. Pruebas integrales (`10_pruebas.sql` · C4 · RA4 CE2)

### Matriz de pruebas

| Caso | Objeto probado | Entrada | Resultado esperado | Resultado observado | Coincide |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `T01` | `pkg_bisuteria.f_stock_neto`, `f_precio_con_iva`, `p_disponibilidad` | `id_prod = 101`, `iva = 19` | `neto = 23`, `iva = 53550`, `disp = 25`, `res = 2` | `T01 -> neto=23, iva=53550, disp=25, res=2` | Sí |
| `T02` | `pkg_bisuteria.f_stock_neto` y `p_ajustar_con_estado` | `id_prod = 999`; luego `id_prod = 105`, `delta = -25` | `NULL` para `999`; `ORA-20013` para `delta = -25` | `(999) -> NULL` / `ORA-20013: El ajuste deja existencia negativa para producto 105.` | Sí |
| `T03` | `pkg_bisuteria.p_ajustar_con_estado` (`g_contador_sesion`) | 1.ª: `(105, -2)` · 2.ª: `(105, -1)` en misma sesión | 1.ª: `saldo=18, acum=1` · 2.ª: `saldo=17, acum=2` | `1ra -> saldo=18, acum=1` · `2da -> saldo=17, acum=2` | Sí |
| `T04` | `trg_ventas_mant_normalizar` y `trg_ventas_auditoria_fila` | `UPDATE ventas SET estado = 'completada' WHERE venta_id = 5003` | 1 fila afectada y `+1` fila en `BITACORA_VENTAS` | `filas actualizadas en VENTAS = 1`, `estado normalizado = COMPLETADA`, `nuevas filas BITACORA_VENTAS = 1` | Sí |
| `T05` | `trg_ventas_validar_estado` | `UPDATE ventas SET estado = 'PENDIENTE' WHERE venta_id = 5001` | `ORA-20021`, sin cambios en venta `5001` y `0` filas nuevas en auditoría | `ORA-20021: Disparador de validación: no se puede cambiar el estado de una venta COMPLETADA (5001).` · `T05 filas nuevas en BITACORA_VENTAS = 0` | Sí |
| `T06` | `trg_ventas_auditoria_fila` | `INSERT (5090)`, `UPDATE (5001, 5002)`, `DELETE (5090)` | `4` filas nuevas (`1 INSERT + 2 UPDATE + 1 DELETE`); `DELETE` con `datos_despues` en `NULL` | `T06 filas nuevas en BITACORA_VENTAS = 4` | Sí |

### E3 · Salida de pruebas (`V4` a `V7`)

```sql
-- V0:
SELECT USER, SYSTIMESTAMP AT TIME ZONE 'America/Bogota' FROM dual;
-- Resultado:
-- USER              SYSTIMESTAMPATIMEZONE'AMERICA/BOGOTA'
-- APEX_PUBLIC_USER  06-DEC-26 08.18.52.570707 PM AMERICA/BOGOTA

-- V4: Pruebas del paquete (funciones, sobrecarga y estado de sesión)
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

-- V5: Bloqueo de transición inválida en venta COMPLETADA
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

-- V6 y V7: Normalización y auditoría sobre INSERT, UPDATE y DELETE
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

### E4 · Auditoría después de `T04` a `T06` (`BITACORA_VENTAS`)

```text
OPERACION  CLAVE_VENTA  DATOS_ANTES                        DATOS_DESPUES                      USUARIO_BD        FECHA_COL
UPDATE     5001         estado=COMPLETADA; total=85000     estado=COMPLETADA; total=86000     APEX_PUBLIC_USER  06-DEC-26 08.47.52.253771 PM AMERICA/BOGOTA
UPDATE     5002         estado=COMPLETADA; total=120000.5  estado=COMPLETADA; total=121000.5  APEX_PUBLIC_USER  06-DEC-26 08.47.52.256729 PM AMERICA/BOGOTA
UPDATE     5003         estado=PENDIENTE; total=45000      estado=COMPLETADA; total=45000     APEX_PUBLIC_USER  06-DEC-26 08.47.36.252967 PM AMERICA/BOGOTA
INSERT     5090         -                                  estado=PENDIENTE; total=15000      APEX_PUBLIC_USER  06-DEC-26 08.47.43.470904 PM AMERICA/BOGOTA
DELETE     5090         estado=PENDIENTE; total=15000      -                                  APEX_PUBLIC_USER  06-DEC-26 08.48.01.247373 PM AMERICA/BOGOTA
```

---

## 10. Instalación y ejecución en limpio (C1)

| Script | Objetos que crea o borra | Resultado en SQL Scripts |
| :--- | :--- | :--- |
| `00_limpiar.sql` | Borra disparadores (`trg_ventas_*`), paquete (`pkg_bisuteria`), funciones, procedimientos, vistas y las 10 tablas del esquema con `CASCADE CONSTRAINTS` | `Complete` · 0 errores (en ejecución repetida) / `ORA-00942`, `ORA-04043` y `ORA-04080` esperados la primera vez |
| `01` a `06` | Crea las 9 tablas base (`01`), inserta los datos semilla (`02`), ejecuta validaciones (`03`), crea los 4 procedimientos (`04`), las 2 funciones (`05`) y los cursores (`06`) | `Complete` · 0 errores en todos los scripts (`01_esquema` a `06_cursores`) |
| `08_paquete.sql` | Crea la especificación (`PACKAGE pkg_bisuteria`) y el cuerpo (`PACKAGE BODY pkg_bisuteria`) con constantes, variables de sesión, funciones y procedimientos sobrecargados | `Complete` · 2 sentencias procesadas, 0 errores (`Package created`, `Package Body created`) |
| `09_disparadores.sql` | Crea la tabla `bitacora_ventas` y los 3 disparadores sobre `VENTAS`: `trg_ventas_validar_estado`, `trg_ventas_mant_normalizar` y `trg_ventas_auditoria_fila` | `Complete` · 4 sentencias procesadas, 0 errores (`Table created`, `3 Triggers created`) |
| `10_pruebas.sql` | Ejecuta el bloque integral de verificación de negocio sobre el paquete y los disparadores sin dejar datos inconsistentes | `Complete` · 1 bloque procesado, 0 errores |

### Ajustes realizados respecto a la Entrega 2

| Observación de la Entrega 2 | Corrección o justificación | Script |
| :--- | :--- | :--- |
| Limpieza incompleta al ejecutar la instalación desde cero tras agregar nuevos objetos | Se incluyó el borrado ordenado de los disparadores (`trg_ventas_*`), el paquete (`pkg_bisuteria`) y la tabla `bitacora_ventas` antes de eliminar las tablas base con `CASCADE CONSTRAINTS` | `00_limpiar.sql` |
| Posibles inconsistencias en estados o saldos iniciales de prueba en `VENTAS` y `EXISTENCIAS` al probar reglas de transición y stock neto | Se verificó y ajustó el juego de datos semilla (incluyendo ventas `5001` a `5003` en estados `COMPLETADA`/`PENDIENTE` y existencias para productos `101` y `105`) para garantizar repetibilidad en las pruebas | `02_datos.sql` |

---

## 11. Participación y fuentes (C5)

| Integrante | Usuario GitHub | Scripts y secciones a cargo | Enlace de commits |
| :--- | :--- | :--- | :--- |
| José Ángel Esquea Mejía | `esqueaj2000-lgtm` | Scripts `00` a `06`, `08_paquete.sql`, `09_disparadores.sql`, `10_pruebas.sql` y redacción completa del manual técnico (secciones 1 a 14) | [`dc7029f` — Add files via upload](https://github.com/esqueaj2000-lgtm/com32-g01/commit/dc7029f) |

### Fuentes oficiales consultadas
* **Oracle Database PL/SQL Language Reference (23ai / 26ai)** — *PL/SQL Packages* y *PL/SQL Triggers*: [https://docs.oracle.com/en/database/oracle/oracle-database/23/lnpls/](https://docs.oracle.com/en/database/oracle/oracle-database/23/lnpls/)
* **Oracle APEX SQL Workshop Guide** — *Using SQL Scripts and SQL Commands*: [https://docs.oracle.com/en/database/oracle/apex/](https://docs.oracle.com/en/database/oracle/apex/)

---

## 12. Limitaciones y trabajo futuro

En este entorno de Oracle APEX no se ejecutó el script `07_permisos.sql` debido a que el workspace asignado opera sobre un único esquema (`WKSP_THESILLYCAVE`) sin privilegios administrativos para crear roles o usuarios adicionales. Asimismo, las pruebas de transacción en *SQL Commands* aplican `autocommit` por sentencia, requiriendo restauración explícita de registros. Como siguiente paso, se plantea desplegar el modelo en una instancia multiusuario de Oracle Database y completar el porte de los disparadores a PostgreSQL para validar interoperabilidad.

---

*Institución Universitaria de Barranquilla · COM32 Programación en Base de Datos · Proyecto integrador · Entrega 3 · 2026-III*
