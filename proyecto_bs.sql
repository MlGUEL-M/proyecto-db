-- Código fuente PostgreSQL

-- Integrantes de equipo -- 
-- David Antonio Gonzales Hernández --
-- José Francisco Jiménez Morales --
-- René Eduardo Córdova Hernández --

-- Database: sigavs_db

-- DROP DATABASE IF EXISTS sigavs_db;

CREATE DATABASE sigavs_db
    WITH
    OWNER = postgres
    ENCODING = 'UTF8'
    LC_COLLATE = 'Spanish_Spain.1252'
    LC_CTYPE = 'Spanish_Spain.1252'
    LOCALE_PROVIDER = 'libc'
    TABLESPACE = pg_default
    CONNECTION LIMIT = -1
    IS_TEMPLATE = False;


CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Tabla de Usuarios
CREATE TABLE IF NOT EXISTS usuarios (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    nombre_completo VARCHAR(150) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL CHECK (email ~* '^[A-Za-z0-9._+%-]+@[A-Za-z0-9.-]+[.][A-Za-z]+$'),
    password_hash VARCHAR(255) NOT NULL,
    rol VARCHAR(20) CHECK (rol IN ('admin', 'gestor', 'consulta')) DEFAULT 'gestor',
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabla de Solicitantes
CREATE TABLE IF NOT EXISTS solicitantes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    curp VARCHAR(18) UNIQUE NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    apellido_paterno VARCHAR(100) NOT NULL,
    apellido_materno VARCHAR(100),
    fecha_nacimiento DATE NOT NULL,
    direccion_actual TEXT NOT NULL,
    ingreso_mensual_aprox DECIMAL(10, 2) NOT NULL CHECK (ingreso_mensual_aprox >= 0),
    telefono VARCHAR(15),
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabla de Solicitudes
CREATE TABLE IF NOT EXISTS solicitudes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    solicitante_id UUID NOT NULL,
    estado VARCHAR(20) CHECK (estado IN ('pendiente', 'en_revision', 'aprobada', 'rechazada')) DEFAULT 'pendiente',
    prioridad_social VARCHAR(10) CHECK (prioridad_social IN ('alta', 'media', 'baja')),
    observaciones TEXT,
    fecha_solicitud TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ultima_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_solicitante FOREIGN KEY (solicitante_id) REFERENCES solicitantes(id) ON DELETE CASCADE
);

-- Tabla de Documentación
CREATE TABLE IF NOT EXISTS documentos (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    solicitud_id UUID NOT NULL,
    tipo_documento VARCHAR(50) NOT NULL, 
    url_archivo TEXT NOT NULL, 
    fecha_subida TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_solicitud FOREIGN KEY (solicitud_id) REFERENCES solicitudes(id) ON DELETE CASCADE
);


-- Tabla de Programas de Apoyo 
CREATE TABLE IF NOT EXISTS programas_apoyo (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    nombre_programa VARCHAR(150) NOT NULL,
    descripcion TEXT,
    fecha_apertura DATE DEFAULT CURRENT_DATE
);

-- Tabla de Evaluaciones Técnicas 
CREATE TABLE IF NOT EXISTS evaluaciones_tecnicas (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    solicitud_id UUID NOT NULL UNIQUE,
    dictamen VARCHAR(20) CHECK (dictamen IN ('viable', 'no_viable', 'pendiente')) DEFAULT 'pendiente',
    observaciones_tecnicas TEXT,
    fecha_evaluacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_solicitud_eval FOREIGN KEY (solicitud_id) REFERENCES solicitudes(id) ON DELETE CASCADE
);

-- Tabla de Asignaciones de Recursos 
CREATE TABLE IF NOT EXISTS asignaciones_recursos (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    solicitud_id UUID NOT NULL UNIQUE,
    monto_apoyo DECIMAL(10, 2) NOT NULL CHECK (monto_apoyo >= 0),
    tipo_recurso VARCHAR(100) NOT NULL, -- Ej: Efectivo, Material, Vale
    fecha_entrega TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_solicitud_asig FOREIGN KEY (solicitud_id) REFERENCES solicitudes(id) ON DELETE CASCADE
);




INSERT INTO usuarios (nombre_completo, email, password_hash, rol) VALUES
('Carlos Méndez', 'carlos.admin@sigavs.mx', 'hash123', 'admin'),
('Ana López', 'ana.gestor@sigavs.mx', 'hash123', 'gestor'),
('Luis Pérez', 'luis.gestor@sigavs.mx', 'hash123', 'gestor'),
('Marta Gómez', 'marta.consulta@sigavs.mx', 'hash123', 'consulta'),
('Jorge Ruiz', 'jorge.gestor@sigavs.mx', 'hash123', 'gestor'),
('Elena Torres', 'elena.admin@sigavs.mx', 'hash123', 'admin'),
('Raúl Silva', 'raul.consulta@sigavs.mx', 'hash123', 'consulta');


INSERT INTO solicitantes (curp, nombre, apellido_paterno, apellido_materno, fecha_nacimiento, direccion_actual, ingreso_mensual_aprox, telefono) VALUES
('ABCD900101HDFRXX01', 'Juan', 'Hernández', 'Díaz', '1990-01-01', 'Calle Falsa 123, Col. Centro', 6500.00, '5551234567'),
('EFGH850515MDFRXX02', 'María', 'García', 'López', '1985-05-15', 'Av. Siempre Viva 742', 4200.50, '5559876543'),
('IJKL921020HMCXXX03', 'Pedro', 'Martínez', 'Sánchez', '1992-10-20', 'Blvd. de los Sueños 55', 8000.00, '5551112233'),
('MNOP780312MDFRXX04', 'Laura', 'Gómez', 'Cruz', '1978-03-12', 'Privada del Sol 8', 3500.00, '5554445566'),
('QRST880707HDFRXX05', 'Ricardo', 'Flores', 'Reyes', '1988-07-07', 'Calle Luna 99, Col. Estrella', 9500.00, '5557778899'),
('UVWX951225MDFRXX06', 'Carmen', 'Morales', 'Ortiz', '1995-12-25', 'Av. Revolución 101', 5000.00, '5550001122'),
('YZAB820228HDFRXX07', 'Sergio', 'Romero', 'Vargas', '1982-02-28', 'Callejón del Beso 3', 7200.00, '5553339988');


INSERT INTO programas_apoyo (nombre_programa, descripcion) VALUES
('Piso Firme', 'Sustitución de pisos de tierra por concreto.'),
('Techo Seguro', 'Entrega de láminas y estructura para techado.'),
('Ampliación Cuarto Rosa', 'Construcción de un cuarto adicional para evitar hacinamiento.'),
('Subsidio Eléctrico', 'Kits de instalación eléctrica segura.'),
('Mejoramiento de Fachadas', 'Pintura y resanes para viviendas.'),
('Apoyo a Damnificados', 'Materiales para viviendas afectadas por desastres naturales.'),
('Autoconstrucción Asistida', 'Asesoría técnica y materiales básicos para cimentación.');


INSERT INTO solicitudes (solicitante_id, estado, prioridad_social, observaciones) VALUES
((SELECT id FROM solicitantes WHERE curp = 'ABCD900101HDFRXX01'), 'en_revision', 'media', 'Documentos completos, esperando validación.'),
((SELECT id FROM solicitantes WHERE curp = 'EFGH850515MDFRXX02'), 'aprobada', 'alta', 'Madre soltera, cumple todos los requisitos.'),
((SELECT id FROM solicitantes WHERE curp = 'IJKL921020HMCXXX03'), 'pendiente', 'baja', 'Falta comprobante de domicilio reciente.'),
((SELECT id FROM solicitantes WHERE curp = 'MNOP780312MDFRXX04'), 'aprobada', 'alta', 'Adulto mayor, prioridad máxima asignada.'),
((SELECT id FROM solicitantes WHERE curp = 'QRST880707HDFRXX05'), 'rechazada', 'baja', 'Ingresos superan el límite permitido para el programa.'),
((SELECT id FROM solicitantes WHERE curp = 'UVWX951225MDFRXX06'), 'en_revision', 'media', 'Verificando historial crediticio en buró.'),
((SELECT id FROM solicitantes WHERE curp = 'YZAB820228HDFRXX07'), 'pendiente', 'media', 'Recién ingresada al sistema.');


INSERT INTO documentos (solicitud_id, tipo_documento, url_archivo) VALUES
((SELECT sol.id FROM solicitudes sol JOIN solicitantes s ON sol.solicitante_id = s.id WHERE s.curp = 'ABCD900101HDFRXX01'), 'Identificación Oficial', '/uploads/docs/ine_juan.pdf'),
((SELECT sol.id FROM solicitudes sol JOIN solicitantes s ON sol.solicitante_id = s.id WHERE s.curp = 'EFGH850515MDFRXX02'), 'Estudio Socioeconómico', '/uploads/docs/estudio_maria.pdf'),
((SELECT sol.id FROM solicitudes sol JOIN solicitantes s ON sol.solicitante_id = s.id WHERE s.curp = 'IJKL921020HMCXXX03'), 'Comprobante de Ingresos', '/uploads/docs/ingresos_pedro.pdf'),
((SELECT sol.id FROM solicitudes sol JOIN solicitantes s ON sol.solicitante_id = s.id WHERE s.curp = 'MNOP780312MDFRXX04'), 'Acta de Nacimiento', '/uploads/docs/acta_laura.pdf'),
((SELECT sol.id FROM solicitudes sol JOIN solicitantes s ON sol.solicitante_id = s.id WHERE s.curp = 'QRST880707HDFRXX05'), 'Identificación Oficial', '/uploads/docs/ine_ricardo.pdf'),
((SELECT sol.id FROM solicitudes sol JOIN solicitantes s ON sol.solicitante_id = s.id WHERE s.curp = 'UVWX951225MDFRXX06'), 'Comprobante de Domicilio', '/uploads/docs/domicilio_carmen.pdf'),
((SELECT sol.id FROM solicitudes sol JOIN solicitantes s ON sol.solicitante_id = s.id WHERE s.curp = 'YZAB820228HDFRXX07'), 'CURP', '/uploads/docs/curp_sergio.pdf');


INSERT INTO evaluaciones_tecnicas (solicitud_id, dictamen, observaciones_tecnicas) VALUES
((SELECT sol.id FROM solicitudes sol JOIN solicitantes s ON sol.solicitante_id = s.id WHERE s.curp = 'ABCD900101HDFRXX01'), 'pendiente', 'Visita programada para la próxima semana.'),
((SELECT sol.id FROM solicitudes sol JOIN solicitantes s ON sol.solicitante_id = s.id WHERE s.curp = 'EFGH850515MDFRXX02'), 'viable', 'La estructura de la casa permite la instalación del techo seguro.'),
((SELECT sol.id FROM solicitudes sol JOIN solicitantes s ON sol.solicitante_id = s.id WHERE s.curp = 'IJKL921020HMCXXX03'), 'pendiente', 'A la espera de documentos para agendar visita.'),
((SELECT sol.id FROM solicitudes sol JOIN solicitantes s ON sol.solicitante_id = s.id WHERE s.curp = 'MNOP780312MDFRXX04'), 'viable', 'Necesidad crítica de piso firme comprobada en sitio.'),
((SELECT sol.id FROM solicitudes sol JOIN solicitantes s ON sol.solicitante_id = s.id WHERE s.curp = 'QRST880707HDFRXX05'), 'no_viable', 'La vivienda actual ya cuenta con losas de concreto.'),
((SELECT sol.id FROM solicitudes sol JOIN solicitantes s ON sol.solicitante_id = s.id WHERE s.curp = 'UVWX951225MDFRXX06'), 'viable', 'Condiciones de hacinamiento comprobadas.'),
((SELECT sol.id FROM solicitudes sol JOIN solicitantes s ON sol.solicitante_id = s.id WHERE s.curp = 'YZAB820228HDFRXX07'), 'pendiente', 'Sin evaluar aún.');


INSERT INTO asignaciones_recursos (solicitud_id, monto_apoyo, tipo_recurso) VALUES
((SELECT sol.id FROM solicitudes sol JOIN solicitantes s ON sol.solicitante_id = s.id WHERE s.curp = 'ABCD900101HDFRXX01'), 0.00, 'En proceso de cálculo'),
((SELECT sol.id FROM solicitudes sol JOIN solicitantes s ON sol.solicitante_id = s.id WHERE s.curp = 'EFGH850515MDFRXX02'), 12500.00, 'Paquete de Láminas y Montenes'),
((SELECT sol.id FROM solicitudes sol JOIN solicitantes s ON sol.solicitante_id = s.id WHERE s.curp = 'IJKL921020HMCXXX03'), 0.00, 'Pendiente de aprobación'),
((SELECT sol.id FROM solicitudes sol JOIN solicitantes s ON sol.solicitante_id = s.id WHERE s.curp = 'MNOP780312MDFRXX04'), 8500.00, 'Materiales para Piso (Cemento, Arena, Grava)'),
((SELECT sol.id FROM solicitudes sol JOIN solicitantes s ON sol.solicitante_id = s.id WHERE s.curp = 'QRST880707HDFRXX05'), 0.00, 'Solicitud Rechazada - Sin asignación'),
((SELECT sol.id FROM solicitudes sol JOIN solicitantes s ON sol.solicitante_id = s.id WHERE s.curp = 'UVWX951225MDFRXX06'), 35000.00, 'Materiales Cuarto Rosa'),
((SELECT sol.id FROM solicitudes sol JOIN solicitantes s ON sol.solicitante_id = s.id WHERE s.curp = 'YZAB820228HDFRXX07'), 0.00, 'Trámite en fase inicial');

	