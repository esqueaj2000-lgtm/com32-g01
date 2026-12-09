-- ============================================================================
-- SCRIPT: 01_esquema.sql
-- PROYECTO: Inventario de Bisutería (Grupo 1)
-- DESCRIPCIÓN: Creación de tablas, llaves y restricciones del esquema
-- ============================================================================

CREATE TABLE categorias (
    categoria_id NUMBER(10)     NOT NULL,
    nombre       VARCHAR2(120)  NOT NULL,
    descripcion  VARCHAR2(500),
    CONSTRAINT pk_categorias PRIMARY KEY (categoria_id),
    CONSTRAINT uq_categorias_nombre UNIQUE (nombre)
);

CREATE TABLE proveedores (
    proveedor_id NUMBER(10)     NOT NULL,
    nombre       VARCHAR2(180)  NOT NULL,
    correo       VARCHAR2(255),
    telefono     VARCHAR2(40),
    activo       NUMBER(1)      DEFAULT 1 NOT NULL,
    CONSTRAINT pk_proveedores PRIMARY KEY (proveedor_id),
    CONSTRAINT ck_proveedores_activo CHECK (activo IN (0, 1))
);

CREATE TABLE ventas (
    venta_id       NUMBER(12)     NOT NULL,
    fecha_venta    TIMESTAMP      NOT NULL,
    cliente_nombre VARCHAR2(180),
    total          NUMBER(12, 2)  DEFAULT 0 NOT NULL,
    estado         VARCHAR2(20)   NOT NULL,
    CONSTRAINT pk_ventas PRIMARY KEY (venta_id),
    CONSTRAINT ck_ventas_total CHECK (total >= 0),
    CONSTRAINT ck_ventas_estado CHECK (estado IN ('COMPLETADA', 'PENDIENTE', 'CANCELADA'))
);

CREATE TABLE productos (
    producto_id     NUMBER(10)     NOT NULL,
    categoria_id    NUMBER(10)     NOT NULL,
    sku             VARCHAR2(50)   NOT NULL,
    nombre          VARCHAR2(180)  NOT NULL,
    precio_unitario NUMBER(12, 2)  NOT NULL,
    nivel_reorden   NUMBER(10)     NOT NULL,
    CONSTRAINT pk_productos PRIMARY KEY (producto_id),
    CONSTRAINT uq_productos_sku UNIQUE (sku),
    CONSTRAINT fk_productos_categoria FOREIGN KEY (categoria_id)
        REFERENCES categorias (categoria_id),
    CONSTRAINT ck_productos_precio CHECK (precio_unitario > 0),
    CONSTRAINT ck_productos_reorden CHECK (nivel_reorden >= 0)
);

CREATE TABLE proveedor_productos (
    producto_id   NUMBER(10)    NOT NULL,
    proveedor_id  NUMBER(10)    NOT NULL,
    sku_proveedor VARCHAR2(80),
    dias_entrega  NUMBER(10),
    CONSTRAINT pk_prov_prod PRIMARY KEY (producto_id, proveedor_id),
    CONSTRAINT fk_pp_producto FOREIGN KEY (producto_id)
        REFERENCES productos (producto_id),
    CONSTRAINT fk_pp_proveedor FOREIGN KEY (proveedor_id)
        REFERENCES proveedores (proveedor_id),
    CONSTRAINT ck_pp_dias CHECK (dias_entrega IS NULL OR dias_entrega >= 0)
);

CREATE TABLE existencias (
    existencia_id       NUMBER(12) NOT NULL,
    producto_id         NUMBER(10) NOT NULL,
    cantidad_disponible NUMBER(10) NOT NULL,
    cantidad_reservada  NUMBER(10) NOT NULL,
    actualizado_en      TIMESTAMP  NOT NULL,
    CONSTRAINT pk_existencias PRIMARY KEY (existencia_id),
    CONSTRAINT uq_existencias_producto UNIQUE (producto_id),
    CONSTRAINT fk_existencias_producto FOREIGN KEY (producto_id)
        REFERENCES productos (producto_id),
    CONSTRAINT ck_existencias_disp CHECK (cantidad_disponible >= 0),
    CONSTRAINT ck_existencias_res CHECK (cantidad_reservada >= 0)
);

CREATE TABLE mermas (
    daño_id        NUMBER(10)    NOT NULL,
    producto_id    NUMBER(10)    NOT NULL,
    cantidad       NUMBER(10)    NOT NULL,
    fecha_registro TIMESTAMP     NOT NULL,
    motivo         VARCHAR2(255),
    CONSTRAINT pk_mermas PRIMARY KEY (daño_id),
    CONSTRAINT fk_mermas_producto FOREIGN KEY (producto_id)
        REFERENCES productos (producto_id),
    CONSTRAINT ck_mermas_cantidad CHECK (cantidad > 0)
);

CREATE TABLE detalle_venta (
    venta_id        NUMBER(12)    NOT NULL,
    producto_id     NUMBER(10)    NOT NULL,
    cantidad        NUMBER(10)    NOT NULL,
    precio_unitario NUMBER(12, 2) NOT NULL,
    CONSTRAINT pk_detalle_venta PRIMARY KEY (venta_id, producto_id),
    CONSTRAINT fk_dv_venta FOREIGN KEY (venta_id)
        REFERENCES ventas (venta_id),
    CONSTRAINT fk_dv_producto FOREIGN KEY (producto_id)
        REFERENCES productos (producto_id),
    CONSTRAINT ck_dv_cantidad CHECK (cantidad > 0),
    CONSTRAINT ck_dv_precio CHECK (precio_unitario >= 0)
);

CREATE TABLE devoluciones (
    devolucion_id    NUMBER(10)    NOT NULL,
    producto_id      NUMBER(10)    NOT NULL,
    venta_id         NUMBER(12)    NOT NULL,
    cantidad         NUMBER(10)    NOT NULL,
    fecha_devolucion TIMESTAMP     NOT NULL,
    estado_producto  VARCHAR2(30),
    motivo           VARCHAR2(255),
    CONSTRAINT pk_devoluciones PRIMARY KEY (devolucion_id),
    CONSTRAINT fk_dev_producto FOREIGN KEY (producto_id)
        REFERENCES productos (producto_id),
    CONSTRAINT fk_dev_venta FOREIGN KEY (venta_id)
        REFERENCES ventas (venta_id),
    CONSTRAINT ck_dev_cantidad CHECK (cantidad > 0)
);