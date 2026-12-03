-- Esquema de base de datos para Deteccion_Neumonia_Covid
-- Motor: MySQL / MariaDB
-- Uso: mysql -u <usuario> -p < schema.sql

CREATE DATABASE IF NOT EXISTS deteccion_neumonia_covid
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE deteccion_neumonia_covid;

-- Usuarios (doctores) que inician sesion en la aplicacion.
-- NOTA: la app almacena la contrasena en texto plano; ver README (seguridad).
CREATE TABLE IF NOT EXISTS doctor (
  id_doctor INT AUTO_INCREMENT PRIMARY KEY,
  nombre_doctor VARCHAR(100) NOT NULL UNIQUE,
  email_doctor VARCHAR(150) NOT NULL,
  password_doctor VARCHAR(255) NOT NULL
) ENGINE=InnoDB;

-- Datos personales del paciente.
CREATE TABLE IF NOT EXISTS paciente (
  id_paciente INT AUTO_INCREMENT PRIMARY KEY,
  nombre_paciente VARCHAR(150) NOT NULL,
  edad INT,
  sexo VARCHAR(20),
  fecha_nacimiento DATE,
  estado_civil VARCHAR(30),
  situacion_laboral VARCHAR(30),
  antecedentes TEXT
) ENGINE=InnoDB;

-- Radiografia de torax y prediccion de neumonia (una por paciente).
CREATE TABLE IF NOT EXISTS radiografia_neumonia_paciente (
  id_paciente INT PRIMARY KEY,
  radiografia_img LONGBLOB NOT NULL,
  prediccion VARCHAR(100),
  CONSTRAINT fk_rad_neumonia_paciente
    FOREIGN KEY (id_paciente) REFERENCES paciente(id_paciente)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Tomografia CT y prediccion de covid (una por paciente).
CREATE TABLE IF NOT EXISTS scan_covid_paciente (
  id_paciente INT PRIMARY KEY,
  ct_scan_img LONGBLOB NOT NULL,
  prediccion VARCHAR(100),
  CONSTRAINT fk_scan_covid_paciente
    FOREIGN KEY (id_paciente) REFERENCES paciente(id_paciente)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Usuario semilla (cambiar la contrasena en produccion).
INSERT INTO doctor (nombre_doctor, email_doctor, password_doctor)
SELECT 'admin', 'admin@example.com', 'admin'
WHERE NOT EXISTS (
  SELECT 1 FROM doctor WHERE nombre_doctor = 'admin'
);
