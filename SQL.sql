CREATE DATABASE IF NOT EXISTS contapp;
USE contapp;

CREATE TABLE IF NOT EXISTS usuario (
    email VARCHAR(255) NOT NULL UNIQUE PRIMARY KEY,
    password VARCHAR(255) NOT NULL,
    nit VARCHAR(20),
    CONSTRAINT fk_usuario FOREIGN KEY (nit)
    REFERENCES empresa(nit)
);

DROP TABLE usuario;

INSERT INTO usuario (email, password) VALUES
('user1@example.com', 'hashed_password_1'),
('user2@example.com', 'hashed_password_2'),
('user3@example.com', 'hashed_password_3'),
('user4@example.com', 'hashed_password_4'),
('user5@example.com', 'hashed_password_5');


SELECT * FROM usuario;

DROP TABLE factura;

CREATE TABLE IF NOT EXISTS factura (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre_emisor VARCHAR(50) NOT NULL,
    nit_emisor VARCHAR(20) NOT NULL,
    descripcion TEXT,
    fecha_compra DATE NOT NULL,
    valor_total DECIMAL(10,2) NOT NULL,
    iva DECIMAL(10,2),
    ica DECIMAL(10,2),
    medio_pago VARCHAR(255),
    url VARCHAR(255),
    nit_receptor VARCHAR(20) NOT NULL
);


-- Elimina las tablas si ya existen (para pruebas)
DROP TABLE IF EXISTS representante_legal;
DROP TABLE IF EXISTS Empresa;

-- Tabla de Empresa
CREATE TABLE empresa (
  nit VARCHAR(20) NOT NULL,
  razon_social VARCHAR(100) NOT NULL,
  email_asociado VARCHAR(100) NOT NULL,
  digito_verificacion INT NULL,
  direccion VARCHAR(255) NULL,
  telefono VARCHAR(50) NULL,
  ciiu VARCHAR(10) NULL,
  ciudad_camara_comercio VARCHAR(100) NULL,
  numero_matricula VARCHAR(50) NULL,
  fecha_matricula DATE NULL,
  PRIMARY KEY (nit),
  UNIQUE KEY uq_email_asociado (email_asociado)
);

-- Tabla de representante_legal
CREATE TABLE representante_legal (
  id VARCHAR(20) NOT NULL,
  tipo_id VARCHAR(50),
  nombres VARCHAR(100),
  apellidos VARCHAR(100),
  email VARCHAR(100),
  numero_celular VARCHAR(20),
  suplente VARCHAR(20),
  nit VARCHAR(20) NOT NULL,
  PRIMARY KEY (id),
  CONSTRAINT fk_representante_legal FOREIGN KEY (nit)
    REFERENCES empresa(nit)
    ON DELETE CASCADE
    ON UPDATE CASCADE
);



SELECT * FROM representante_legal WHERE nit = 123123123;

SELECT * FROM factura;
SELECT * FROM empresa;
SELECT * FROM representante_legal;
SELECT * FROM usuario;


DELETE FROM empresa;
DELETE FROM representante_legal;


DROP TABLE empresa;
DROP TABLE representante_legal;
DROP TABLE responsabilidad_fiscal;



CREATE TABLE retencion_fuente (
  id SERIAL PRIMARY KEY,
  ultimo_digito INTEGER NOT NULL,
  enero INTEGER,
  febrero INTEGER,
  marzo INTEGER,
  abril INTEGER,
  mayo INTEGER,
  junio INTEGER,
  julio INTEGER,
  agosto INTEGER,
  septiembre INTEGER,
  octubre INTEGER,
  noviembre INTEGER,
  diciembre INTEGER
);


CREATE TABLE iva_bimestral (
  id SERIAL PRIMARY KEY,
  ultimo_digito INTEGER NOT NULL,
  bimestre1 INTEGER,
  bimestre2 INTEGER,
  bimestre3 INTEGER,
  bimestre4 INTEGER,
  bimestre5 INTEGER,
  bimestre6 INTEGER
);



CREATE TABLE iva_cuatrimestral (
  id SERIAL PRIMARY KEY,
  ultimo_digito INTEGER NOT NULL,
  cuatrimestre1 INTEGER,
  cuatrimestre2 INTEGER,
  cuatrimestre3 INTEGER
);



CREATE TABLE declaracion_personas_naturales (
  id SERIAL PRIMARY KEY,
  digitos_rango VARCHAR(20) NOT NULL,
  fecha_limite INTEGER
);




CREATE TABLE declaracion_personas_juridicas (
  id SERIAL PRIMARY KEY,
  ultimo_digito INTEGER NOT NULL,
  fecha_limite_primer_pago INTEGER,
  fecha_limite_segundo_pago INTEGER
);



CREATE TABLE rub (
  id SERIAL PRIMARY KEY,
  fecha INTEGER NOT NULL
);



CREATE TABLE rst_bimestral (
  id SERIAL PRIMARY KEY,
  ultimo_digito INTEGER NOT NULL,
  bimestre1 INTEGER,
  bimestre2 INTEGER,
  bimestre3 INTEGER,
  bimestre4 INTEGER,
  bimestre5 INTEGER,
  bimestre6 INTEGER
);


CREATE TABLE rst_anual (
  id SERIAL PRIMARY KEY,
  digitos_rango VARCHAR(20) NOT NULL,
  consolidada_anual INTEGER,
  iva_anual INTEGER
);




SELECT * FROM declaracion_personas_juridicas;
SELECT * FROM declaracion_personas_naturales;
SELECT * FROM iva_bimestral;
SELECT * FROM iva_cuatrimestral;
SELECT * FROM retencion_fuente;
SELECT * FROM rub;
SELECT * FROM rst_bimestral;
SELECT * FROM rst_anual;

DELETE FROM declaracion_personas_juridicas;
DELETE FROM declaracion_personas_naturales;
DELETE FROM iva_bimestral;
DELETE FROM iva_cuatrimestral;
DELETE FROM retencion_fuente;
DELETE FROM rub;
DELETE FROM rst_bimestral;
DELETE FROM rst_anual;




CREATE TABLE analisis_financiero (
  nit VARCHAR(20) NOT NULL PRIMARY KEY,
  ingresosMes INT NOT NULL,
  ingresosCorte INT NOT NULL,
  gastosCostosMes INT NOT NULL,
  gastosCostosCorte INT NOT NULL,
  utilidadMes INT NOT NULL,
  utilidadCorte INT NOT NULL,
  saldoImpuestos INT NOT NULL,
  saldoIVA INT NOT NULL,
  totalCartera INT NOT NULL,
  totalProveedoresYOtras INT NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY (nit)  -- Opcional: para que cada empresa tenga un solo registro (o ajusta según tu modelo)
);


SELECT * FROM analisis_financiero;

DROP TABLE analisis_financiero;




SELECT * FROM factura;
SELECT * FROM empresa;
SELECT * FROM representante_legal;
SELECT * FROM usuario;
SELECT * FROM analisis_financiero;
SELECT * FROM responsabilidad_fiscal;
SELECT * FROM empresa WHERE nit = '123456789';

CREATE TABLE responsabilidad_fiscal (
  nit VARCHAR(20) NOT NULL PRIMARY KEY,
  responsable_exogena VARCHAR(25) NULL,
  registro_unico_beneficiario VARCHAR(25) NULL,
  fecha_registro_unico_beneficiario DATE NULL,
  otra_responsabilidad_fiscal VARCHAR(255) NULL,
  regimen_tributario VARCHAR(50) NULL,
  responsable_aduanero VARCHAR(25) NULL,
  responsabilidad_iva VARCHAR(255) NULL,
  periodicidad_iva VARCHAR(50) NULL,
  retefuente_agente_retenedor VARCHAR(25) NULL,
  reteica_agente_retenedor VARCHAR(25) NULL,
  periodicidad_reteica VARCHAR(50) NULL,
  responsable_industria_comercio VARCHAR(25) NULL,
  ciudad_industria_comercio VARCHAR(100) NULL,
  periodicidad_industria_comercio VARCHAR(50) NULL,
  FOREIGN KEY (nit) REFERENCES Empresa(nit) ON DELETE CASCADE
);

DROP TABLE responsabilidad_fiscal;

