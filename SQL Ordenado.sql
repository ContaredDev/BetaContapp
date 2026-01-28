-- ========================================
-- 1. CREACIÓN DE BASE DE DATOS Y USO
-- ========================================
CREATE DATABASE IF NOT EXISTS contapp;
USE contapp;

-- ========================================
-- 2. ELIMINACIÓN DE TABLAS SI EXISTEN (PARA PRUEBAS)
-- ========================================
DROP TABLE IF EXISTS usuario;
DROP TABLE IF EXISTS pago;
DROP TABLE IF EXISTS representante_legal;
DROP TABLE IF EXISTS empresa;
DROP TABLE IF EXISTS responsabilidad_fiscal;
DROP TABLE IF EXISTS analisis_financiero;
DROP TABLE IF EXISTS venta;
DROP TABLE IF EXISTS retencion_fuente;
DROP TABLE IF EXISTS iva_bimestral;
DROP TABLE IF EXISTS iva_cuatrimestral;
DROP TABLE IF EXISTS declaracion_personas_naturales;
DROP TABLE IF EXISTS declaracion_personas_juridicas;
DROP TABLE IF EXISTS rub;
DROP TABLE IF EXISTS rst_bimestral;
DROP TABLE IF EXISTS rst_anual;

-- ========================================
-- 3. CREACIÓN DE TABLAS PRINCIPALES
-- ========================================

-- Tabla Empresa
CREATE TABLE empresa (
  nit VARCHAR(20) NOT NULL PRIMARY KEY,
  razon_social VARCHAR(100) NOT NULL,
  email_asociado VARCHAR(100) NOT NULL UNIQUE,
  digito_verificacion INT NULL,
  direccion VARCHAR(255) NULL,
  ciiu VARCHAR(10) NULL,
  ciudad_camara_comercio VARCHAR(100) NULL,
  numero_matricula VARCHAR(50) NULL,
  fecha_matricula DATE NULL
);


-- Tabla Usuario
CREATE TABLE usuario (
  email VARCHAR(255) NOT NULL PRIMARY KEY,
  password VARCHAR(255) NOT NULL,
  nit VARCHAR(20),
  CONSTRAINT fk_usuario FOREIGN KEY (nit) REFERENCES empresa(nit)
);

-- Tabla Representante Legal
CREATE TABLE representante_legal (
  id VARCHAR(20) NOT NULL PRIMARY KEY,
  tipo_id VARCHAR(50),
  nombres VARCHAR(100),
  apellidos VARCHAR(100),
  email VARCHAR(100),
  numero_celular VARCHAR(20),
  suplente VARCHAR(20),
  nit VARCHAR(20) NOT NULL,
  CONSTRAINT fk_representante_legal FOREIGN KEY (nit)
    REFERENCES empresa(nit)
    ON DELETE CASCADE
    ON UPDATE CASCADE
);

-- Tabla Pagos
CREATE TABLE pago (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre_tercero VARCHAR(20) NOT NULL,
    fecha DATE NOT NULL,
    categoria VARCHAR(50) NOT NULL,
    forma_pago VARCHAR(50) NOT NULL,
    valor DECIMAL(10, 2) NOT NULL,
    descripcion VARCHAR(500) NULL,
    nit_receptor VARCHAR(20) NOT NULL
);


-- Tabla Responsabilidad Fiscal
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
  FOREIGN KEY (nit) REFERENCES empresa(nit) ON DELETE CASCADE
);

-- Tabla Análisis Financiero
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
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabla Ventas
CREATE TABLE venta (
  nit VARCHAR(20) PRIMARY KEY NOT NULL,
  semana1 INT NOT NULL,
  semana2 INT NOT NULL,
  semana3 INT NOT NULL,
  semana4 INT NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


-- ========================================
-- 4. CREACIÓN DE TABLAS AUXILIARES DE IMPUESTOS
-- ========================================

-- Tabla Retención en la Fuente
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

-- Tabla IVA Bimestral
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

-- Tabla IVA Cuatrimestral
CREATE TABLE iva_cuatrimestral (
  id SERIAL PRIMARY KEY,
  ultimo_digito INTEGER NOT NULL,
  cuatrimestre1 INTEGER,
  cuatrimestre2 INTEGER,
  cuatrimestre3 INTEGER
);

-- Tabla Declaración Personas Naturales
CREATE TABLE declaracion_personas_naturales (
  id SERIAL PRIMARY KEY,
  digitos_rango VARCHAR(20) NOT NULL,
  fecha_limite INTEGER
);

-- Tabla Declaración Personas Jurídicas
CREATE TABLE declaracion_personas_juridicas (
  id SERIAL PRIMARY KEY,
  ultimo_digito INTEGER NOT NULL,
  fecha_limite_primer_pago INTEGER,
  fecha_limite_segundo_pago INTEGER
);

-- Tabla Renta Única Beneficiaria (RUB)
CREATE TABLE rub (
  id SERIAL PRIMARY KEY,
  fecha INTEGER NOT NULL
);

-- Tabla RST Bimestral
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

-- Tabla RST Anual
CREATE TABLE rst_anual (
  id SERIAL PRIMARY KEY,
  digitos_rango VARCHAR(20) NOT NULL,
  consolidada_anual INTEGER,
  iva_anual INTEGER
);

-- ========================================
-- 5. INSERCIÓN DE DATOS
-- ========================================

-- Usuarios
INSERT INTO usuario (email, password) VALUES
('user1@example.com', 'hashed_password_1'),
('user2@example.com', 'hashed_password_2'),
('user3@example.com', 'hashed_password_3'),
('user4@example.com', 'hashed_password_4'),
('user5@example.com', 'hashed_password_5');

-- ========================================
-- 6. CONSULTAS DE DATOS
-- ========================================

SELECT * FROM usuario;
SELECT * FROM empresa;
SELECT * FROM representante_legal;
SELECT * FROM pago;
SELECT * FROM responsabilidad_fiscal;
SELECT * FROM analisis_financiero;
SELECT * FROM venta;
SELECT * FROM declaracion_personas_juridicas;
SELECT * FROM declaracion_personas_naturales;
SELECT * FROM iva_bimestral;
SELECT * FROM iva_cuatrimestral;
SELECT * FROM retencion_fuente;
SELECT * FROM rub;
SELECT * FROM rst_bimestral;
SELECT * FROM rst_anual;

SELECT * FROM representante_legal WHERE nit = "999999999" AND suplente = "0" LIMIT 1;
UPDATE representante_legal SET suplente = null WHERE nit = "111111111";

UPDATE empresa
SET 
  digito_verificacion = NULL,
  direccion = NULL,
  telefono = NULL,
  ciiu = NULL,
  ciudad_camara_comercio = NULL,
  numero_matricula = NULL,
  fecha_matricula = NULL
WHERE nit = '111111111';


-- ========================================
-- 7. ELIMINACIÓN DE DATOS Y TABLAS (PARA PRUEBAS)
-- ========================================

DELETE FROM empresa;
DELETE FROM representante_legal;
DELETE FROM pago;
DELETE FROM analisis_financiero;
DELETE FROM venta;
DELETE FROM declaracion_personas_juridicas;
DELETE FROM declaracion_personas_naturales;
DELETE FROM iva_bimestral;
DELETE FROM iva_cuatrimestral;
DELETE FROM retencion_fuente;
DELETE FROM rub;
DELETE FROM rst_bimestral;
DELETE FROM rst_anual;


DROP TABLE empresa;
DROP TABLE representante_legal;
DROP TABLE responsabilidad_fiscal;
DROP TABLE analisis_financiero;
DROP TABLE venta;
DROP TABLE usuario;

