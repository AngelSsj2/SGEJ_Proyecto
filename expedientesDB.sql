CREATE DATABASE gestionExpedientesDb;
GO

USE gestionExpedientesDb;
GO

--CATALOGOS

CREATE TABLE Materia(
    id_materia INT PRIMARY KEY IDENTITY(1,1),
    nombre VARCHAR(100) NOT NULL UNIQUE,
    activo BIT NOT NULL DEFAULT 1
);
GO

CREATE TABLE Grado(
    id_grado INT PRIMARY KEY IDENTITY(1,1),
    nombre VARCHAR(100) NOT NULL UNIQUE,
    activo BIT NOT NULL DEFAULT 1
);
GO

CREATE TABLE Estatus(
    id_estatus INT PRIMARY KEY IDENTITY(1,1),
    nombre VARCHAR(100) NOT NULL UNIQUE,
    activo BIT NOT NULL DEFAULT 1
);
GO

CREATE TABLE TipoJuicio(
    id_tipo_juicio INT PRIMARY KEY IDENTITY(1,1),
    nombre VARCHAR(100) NOT NULL UNIQUE,
    descripcion VARCHAR(255),
    activo BIT NOT NULL DEFAULT 1
);
GO

CREATE TABLE TipoAsunto(
    id_tipo_asunto INT PRIMARY KEY IDENTITY(1,1),
    nombre VARCHAR(100) NOT NULL UNIQUE,
    activo BIT NOT NULL DEFAULT 1
);
GO

CREATE TABLE RolPersona(
    id_rol_persona INT PRIMARY KEY IDENTITY(1,1),
    nombre VARCHAR(100) NOT NULL UNIQUE,
    activo BIT NOT NULL DEFAULT 1
);
GO

CREATE TABLE TipoActuacion(
    id_tipo_actuacion INT PRIMARY KEY IDENTITY(1,1),
    nombre VARCHAR(100) NOT NULL UNIQUE,
    activo BIT NOT NULL DEFAULT 1
);
GO

CREATE TABLE RolUsuario(
    id_rol_usuario INT PRIMARY KEY IDENTITY(1,1),
    nombre VARCHAR(50) NOT NULL UNIQUE,
    activo BIT NOT NULL DEFAULT 1
);
GO

CREATE TABLE EtapaProcesal(
    id_etapa_procesal INT PRIMARY KEY IDENTITY(1,1),
    nombre VARCHAR(100) NOT NULL UNIQUE,
    activo BIT NOT NULL DEFAULT 1
);
GO

CREATE TABLE RolAsuntoUsuario(
    id_rol_asunto_usuario INT PRIMARY KEY IDENTITY(1,1),
    nombre VARCHAR(100) NOT NULL UNIQUE,
    activo BIT NOT NULL DEFAULT 1
);
GO

-- PERSONAS

CREATE TABLE Persona(
    id_persona INT PRIMARY KEY IDENTITY(1,1),

    nombre VARCHAR(100) NOT NULL,

    apellido_paterno VARCHAR(100),

    apellido_materno VARCHAR(100),

    telefono VARCHAR(20),

    activo BIT NOT NULL DEFAULT 1
);
GO

-- USUARIOS

CREATE TABLE Usuario(
    id_usuario INT PRIMARY KEY IDENTITY(1,1),

    id_persona INT NOT NULL UNIQUE,

    password_user VARCHAR(255) NOT NULL,

    id_rol_usuario INT NOT NULL,

    fecha_creacion DATETIME NOT NULL DEFAULT GETDATE(),

    activo BIT NOT NULL DEFAULT 1,

    CONSTRAINT FK_Usuario_Persona
        FOREIGN KEY(id_persona)
        REFERENCES Persona(id_persona),

    CONSTRAINT FK_Usuario_Rol
        FOREIGN KEY(id_rol_usuario)
        REFERENCES RolUsuario(id_rol_usuario)
);
GO

-- CLIENTES

CREATE TABLE Cliente(
    id_cliente INT PRIMARY KEY IDENTITY(1,1),

    id_persona INT NOT NULL UNIQUE,

    fecha_registro DATETIME NOT NULL DEFAULT GETDATE(),

    activo BIT NOT NULL DEFAULT 1,

    CONSTRAINT FK_Cliente_Persona
        FOREIGN KEY(id_persona)
        REFERENCES Persona(id_persona)
);
GO

-- JUZGADOS

CREATE TABLE Juzgado(
    id_juzgado INT PRIMARY KEY IDENTITY(1,1),

    nombre VARCHAR(150) NOT NULL,

    municipio VARCHAR(100),

    id_grado INT NOT NULL,

    id_materia INT NOT NULL,

    activo BIT NOT NULL DEFAULT 1,

    CONSTRAINT FK_Juzgado_Grado
        FOREIGN KEY(id_grado)
        REFERENCES Grado(id_grado),

    CONSTRAINT FK_Juzgado_Materia
        FOREIGN KEY(id_materia)
        REFERENCES Materia(id_materia)
);
GO

-- MESAS

CREATE TABLE Mesa(
    id_mesa INT PRIMARY KEY IDENTITY(1,1),

    numero_mesa VARCHAR(50) NOT NULL,

    id_juzgado INT NOT NULL,

    activo BIT NOT NULL DEFAULT 1,

    CONSTRAINT UQ_Mesa
        UNIQUE(numero_mesa, id_juzgado),

    CONSTRAINT FK_Mesa_Juzgado
        FOREIGN KEY(id_juzgado)
        REFERENCES Juzgado(id_juzgado)
);
GO

-- ASUNTO PRINCIPAL

CREATE TABLE Asunto(
    id_asunto INT PRIMARY KEY IDENTITY(1,1),

    numero_expediente INT NOT NULL,

    anio_expediente INT NOT NULL,

    numero_completo AS (
        CONCAT(numero_expediente, '/', anio_expediente)
    ),

    descripcion VARCHAR(255),

    fecha_inicio DATE NOT NULL,

    observaciones VARCHAR(2000),

    es_foraneo BIT NOT NULL DEFAULT 0,

    estado_foraneo VARCHAR(100),

    ciudad_foranea VARCHAR(100),

    id_cliente INT NOT NULL,

    id_juzgado INT NULL,

    id_tipo_asunto INT NOT NULL,

    id_estatus INT NOT NULL,

    id_tipo_juicio INT NULL,

    fecha_creacion DATETIME NOT NULL DEFAULT GETDATE(),

    activo BIT NOT NULL DEFAULT 1,

    CONSTRAINT UQ_Asunto_Expediente
        UNIQUE(numero_expediente, anio_expediente),

    CONSTRAINT CHK_Asunto_Numero
        CHECK(numero_expediente > 0),

    CONSTRAINT CHK_Asunto_Anio
        CHECK(anio_expediente >= 2000),

    CONSTRAINT CHK_Asunto_Fecha
        CHECK(fecha_inicio <= GETDATE()),

    CONSTRAINT CHK_Asunto_Foraneo
        CHECK(
            (
                es_foraneo = 0
                AND estado_foraneo IS NULL
                AND ciudad_foranea IS NULL
            )
            OR
            (es_foraneo = 1)
        ),

    CONSTRAINT FK_Asunto_Cliente
        FOREIGN KEY(id_cliente)
        REFERENCES Cliente(id_cliente),

    CONSTRAINT FK_Asunto_Juzgado
        FOREIGN KEY(id_juzgado)
        REFERENCES Juzgado(id_juzgado),

    CONSTRAINT FK_Asunto_TipoAsunto
        FOREIGN KEY(id_tipo_asunto)
        REFERENCES TipoAsunto(id_tipo_asunto),

    CONSTRAINT FK_Asunto_Estatus
        FOREIGN KEY(id_estatus)
        REFERENCES Estatus(id_estatus),

    CONSTRAINT FK_Asunto_TipoJuicio
        FOREIGN KEY(id_tipo_juicio)
        REFERENCES TipoJuicio(id_tipo_juicio)
);
GO

-- PERSONAS RELACIONADAS EN ASUNTOS

CREATE TABLE AsuntoPersona(
    id_asunto_persona INT PRIMARY KEY IDENTITY(1,1),

    id_asunto INT NOT NULL,

    id_persona INT NOT NULL,

    id_rol_persona INT NOT NULL,

    observaciones VARCHAR(500),

    activo BIT NOT NULL DEFAULT 1,

    CONSTRAINT FK_AsuntoPersona_Asunto
        FOREIGN KEY(id_asunto)
        REFERENCES Asunto(id_asunto),

    CONSTRAINT FK_AsuntoPersona_Persona
        FOREIGN KEY(id_persona)
        REFERENCES Persona(id_persona),

    CONSTRAINT FK_AsuntoPersona_Rol
        FOREIGN KEY(id_rol_persona)
        REFERENCES RolPersona(id_rol_persona)
);
GO

-- ABOGADOS ASIGNADOS A ASUNTOS


CREATE TABLE AsuntoUsuario(
    id_asunto_usuario INT PRIMARY KEY IDENTITY(1,1),

    id_asunto INT NOT NULL,

    id_usuario INT NOT NULL,

    id_rol_asunto_usuario INT NOT NULL,

    fecha_asignacion DATETIME NOT NULL DEFAULT GETDATE(),

    activo BIT NOT NULL DEFAULT 1,

    CONSTRAINT FK_AsuntoUsuario_Asunto
        FOREIGN KEY(id_asunto)
        REFERENCES Asunto(id_asunto),

    CONSTRAINT FK_AsuntoUsuario_Usuario
        FOREIGN KEY(id_usuario)
        REFERENCES Usuario(id_usuario),

    CONSTRAINT FK_AsuntoUsuario_Rol
        FOREIGN KEY(id_rol_asunto_usuario)
        REFERENCES RolAsuntoUsuario(id_rol_asunto_usuario)
);
GO

-- SEGUIMIENTO


CREATE TABLE SeguimientoAsunto(
    id_seguimiento INT PRIMARY KEY IDENTITY(1,1),

    id_asunto INT NOT NULL,

    fecha_seguimiento DATETIME NOT NULL DEFAULT GETDATE(),

    nota VARCHAR(2000) NOT NULL,

    proxima_fecha DATE,

    id_usuario INT NULL,

    activo BIT NOT NULL DEFAULT 1,

    CONSTRAINT CHK_Seguimiento_Fecha
        CHECK(fecha_seguimiento <= GETDATE()),

    CONSTRAINT FK_Seguimiento_Asunto
        FOREIGN KEY(id_asunto)
        REFERENCES Asunto(id_asunto),

    CONSTRAINT FK_Seguimiento_Usuario
        FOREIGN KEY(id_usuario)
        REFERENCES Usuario(id_usuario)
);
GO

-- ACTUACIONES
CREATE TABLE Actuacion(
    id_actuacion INT PRIMARY KEY IDENTITY(1,1),

    id_asunto INT NOT NULL,

    id_tipo_actuacion INT NOT NULL,

    fecha_actuacion DATETIME NOT NULL DEFAULT GETDATE(),

    descripcion VARCHAR(2000),

    proxima_fecha DATE,

    id_usuario INT NULL,

    activo BIT NOT NULL DEFAULT 1,

    CONSTRAINT CHK_Actuacion_Fecha
        CHECK(fecha_actuacion <= GETDATE()),

    CONSTRAINT FK_Actuacion_Asunto
        FOREIGN KEY(id_asunto)
        REFERENCES Asunto(id_asunto),

    CONSTRAINT FK_Actuacion_Tipo
        FOREIGN KEY(id_tipo_actuacion)
        REFERENCES TipoActuacion(id_tipo_actuacion),

    CONSTRAINT FK_Actuacion_Usuario
        FOREIGN KEY(id_usuario)
        REFERENCES Usuario(id_usuario)
);
GO

-- HISTORIAL

CREATE TABLE HistorialAsunto(
    id_historial INT PRIMARY KEY IDENTITY(1,1),

    id_asunto INT NOT NULL,

    campo_modificado VARCHAR(100),

    valor_anterior VARCHAR(2000),

    valor_nuevo VARCHAR(2000),

    fecha_modificacion DATETIME NOT NULL DEFAULT GETDATE(),

    id_usuario INT NULL,

    comentario VARCHAR(500),

    activo BIT NOT NULL DEFAULT 1,

    CONSTRAINT FK_Historial_Asunto
        FOREIGN KEY(id_asunto)
        REFERENCES Asunto(id_asunto),

    CONSTRAINT FK_Historial_Usuario
        FOREIGN KEY(id_usuario)
        REFERENCES Usuario(id_usuario)
);
GO

-- CARPETA DE INVESTIGACION

CREATE TABLE CarpetaInvestigacion(
    id_carpeta_investigacion INT PRIMARY KEY IDENTITY(1,1),

    id_asunto INT NOT NULL UNIQUE,

    distrito_judicial VARCHAR(20) NOT NULL,

    localidad VARCHAR(50) NOT NULL,

    anio_carpeta INT NOT NULL,

    numero_registro INT NOT NULL,

    nuc AS (
        CONCAT(
            distrito_judicial,
            '-',
            localidad,
            '-',
            anio_carpeta,
            '-',
            RIGHT('000000' + CAST(numero_registro AS VARCHAR), 6)
        )
    ),

    fecha_inicio DATE NOT NULL,

    delito VARCHAR(255),

    id_mesa INT NULL,

    id_estatus INT NULL,

    observaciones VARCHAR(1000),

    activo BIT NOT NULL DEFAULT 1,

    CONSTRAINT UQ_Carpeta
        UNIQUE(anio_carpeta, numero_registro),

    CONSTRAINT CHK_Carpeta_Anio
        CHECK(anio_carpeta >= 2000),

    CONSTRAINT CHK_Carpeta_Numero
        CHECK(numero_registro > 0),

    CONSTRAINT CHK_Carpeta_Fecha
        CHECK(fecha_inicio <= GETDATE()),

    CONSTRAINT FK_Carpeta_Asunto
        FOREIGN KEY(id_asunto)
        REFERENCES Asunto(id_asunto),

    CONSTRAINT FK_Carpeta_Mesa
        FOREIGN KEY(id_mesa)
        REFERENCES Mesa(id_mesa),

    CONSTRAINT FK_Carpeta_Estatus
        FOREIGN KEY(id_estatus)
        REFERENCES Estatus(id_estatus)
);
GO

-- CAUSA PENAL


CREATE TABLE CausaPenal(
    id_causa_penal INT PRIMARY KEY IDENTITY(1,1),

    id_carpeta_investigacion INT NOT NULL,

    numero_causa INT NOT NULL,

    anio_causa INT NOT NULL,

    clave_causa AS (
        CONCAT(numero_causa, '/', anio_causa)
    ),

    fecha_inicio DATE NOT NULL,

    delito VARCHAR(255),

    id_juzgado INT NULL,

    id_estatus INT NULL,

    observaciones VARCHAR(1000),

    activo BIT NOT NULL DEFAULT 1,

    CONSTRAINT UQ_CausaPenal
        UNIQUE(numero_causa, anio_causa),

    CONSTRAINT CHK_Causa_Numero
        CHECK(numero_causa > 0),

    CONSTRAINT CHK_Causa_Anio
        CHECK(anio_causa >= 2000),

    CONSTRAINT CHK_Causa_Fecha
        CHECK(fecha_inicio <= GETDATE()),

    CONSTRAINT FK_Causa_Carpeta
        FOREIGN KEY(id_carpeta_investigacion)
        REFERENCES CarpetaInvestigacion(id_carpeta_investigacion),

    CONSTRAINT FK_Causa_Juzgado
        FOREIGN KEY(id_juzgado)
        REFERENCES Juzgado(id_juzgado),

    CONSTRAINT FK_Causa_Estatus
        FOREIGN KEY(id_estatus)
        REFERENCES Estatus(id_estatus)
);
GO

-- JUICIO PENAL

CREATE TABLE JuicioPenal(
    id_juicio_penal INT PRIMARY KEY IDENTITY(1,1),

    id_causa_penal INT NOT NULL,

    id_tipo_proceso_penal INT NOT NULL,

    id_etapa_procesal INT NOT NULL,

    fecha_inicio DATE NOT NULL,

    observaciones VARCHAR(1000),

    activo BIT NOT NULL DEFAULT 1,

    CONSTRAINT CHK_Juicio_Fecha
        CHECK(fecha_inicio <= GETDATE()),

    CONSTRAINT FK_Juicio_Causa
        FOREIGN KEY(id_causa_penal)
        REFERENCES CausaPenal(id_causa_penal),

    CONSTRAINT FK_Juicio_TipoProceso
        FOREIGN KEY(id_tipo_proceso_penal)
        REFERENCES TipoProcesoPenal(id_tipo_proceso_penal),

    CONSTRAINT FK_Juicio_Etapa
        FOREIGN KEY(id_etapa_procesal)
        REFERENCES EtapaProcesal(id_etapa_procesal)
);
GO

-- JUSTICIA ALTERNATIVA

CREATE TABLE JusticiaAlternativa(
    id_justicia_alternativa INT PRIMARY KEY IDENTITY(1,1),

    id_asunto INT NOT NULL,

    distrito_judicial VARCHAR(100),

    fecha_inicio DATE NOT NULL,

    observaciones VARCHAR(1000),

    activo BIT NOT NULL DEFAULT 1,

    CONSTRAINT CHK_Justicia_Fecha
        CHECK(fecha_inicio <= GETDATE()),

    CONSTRAINT FK_Justicia_Asunto
        FOREIGN KEY(id_asunto)
        REFERENCES Asunto(id_asunto)
);
GO

-- MODULO MERCANTIL

CREATE TABLE GrupoMercantil(
    id_grupo_mercantil INT PRIMARY KEY IDENTITY(1,1),

    nombre_grupo VARCHAR(100) NOT NULL,

    id_cliente INT NOT NULL,

    fecha_creacion DATE NOT NULL DEFAULT GETDATE(),

    activo BIT NOT NULL DEFAULT 1,

    CONSTRAINT CHK_Grupo_Fecha
        CHECK(fecha_creacion <= GETDATE()),

    CONSTRAINT FK_Grupo_Cliente
        FOREIGN KEY(id_cliente)
        REFERENCES Cliente(id_cliente)
);
GO

CREATE TABLE RegistroMercantil(
    id_registro_mercantil INT PRIMARY KEY IDENTITY(1,1),

    id_grupo_mercantil INT NOT NULL,

    id_asunto INT NOT NULL,

    id_persona INT NULL,

    numero_registro VARCHAR(100),

    fase VARCHAR(100),

    fecha_registro DATE,

    notas VARCHAR(2000),

    activo BIT NOT NULL DEFAULT 1,

    CONSTRAINT FK_Registro_Grupo
        FOREIGN KEY(id_grupo_mercantil)
        REFERENCES GrupoMercantil(id_grupo_mercantil),

    CONSTRAINT FK_Registro_Asunto
        FOREIGN KEY(id_asunto)
        REFERENCES Asunto(id_asunto),

    CONSTRAINT FK_Registro_Persona
        FOREIGN KEY(id_persona)
        REFERENCES Persona(id_persona)
);
GO

CREATE TABLE TipoMesa(
    id_tipo_mesa INT IDENTITY(1,1) PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL UNIQUE,
    descripcion VARCHAR(255) NULL,
    activo BIT NOT NULL DEFAULT 1
);
GO

ALTER TABLE Mesa
ADD id_tipo_mesa INT NULL;
GO

ALTER TABLE Mesa
ADD CONSTRAINT FK_Mesa_TipoMesa
FOREIGN KEY(id_tipo_mesa)
REFERENCES TipoMesa(id_tipo_mesa);
GO

SELECT * FROM TipoMesa

INSERT INTO TipoMesa(nombre, descripcion)
VALUES
('CAVIF', 'Delitos Familiares y Sexuales'),
('Robo de Vehiculos', 'Robo de Vehiculos'),
('Mixta', 'Varios');
GO

INSERT INTO Estatus(nombre)
VALUES
('En proceso'),
('Archivado'),
('Cancelado'),
('Pendiente');
GO

INSERT INTO EtapaProcesal (nombre)
VALUES
('Investigación Complementaria'),
('Etapa Intermedia'),
('Etapa de Juicio Oral'),
('Ejecución');

INSERT INTO TipoAsunto (nombre)
VALUES
('Expediente'),
('Carpeta de Investigacion'),
('Causa Penal'),
('Averiguacion Previa'),
('Foraneo'),
('Toca'),
('Amparo');

INSERT INTO TipoJuicio (nombre, descripcion)
VALUES
('Oral', 'Desahogo de pruebas'),
('Tradicional', 'Manera escrita'),
('Amparo', 'Ultima Instancia'),
('Apelacion', 'En contra de resoluciones dentro del proceso penal'),
('Incidental', 'Debido a incidentes'),
('Toca', 'Apelacion');

INSERT INTO RolPersona(nombre)
VALUES
('Demandado'),
('Actor'),
('Imputado'),
('Victima'),
('Testigo'),
('Tercero'),
('Otro');

INSERT INTO RolUsuario(nombre)
VALUES
('Administrador'),
('Abogado'),
('Auxiliar'),
('Secretario'),
('Recepcionista');

INSERT INTO RolAsuntoUsuario(nombre)
VALUES
('Responsable'),
('Auxiliar'),
('Consultor'),
('Capturista');

INSERT INTO Materia(nombre)
VALUES
('Civil'),
('Familiar'),
('Mercantil'),
('Penal');

INSERT INTO Grado(nombre)
VALUES
('Primero'),
('Segundo'),
('Tercero');

INSERT INTO Grado(nombre)
VALUES
('En proceso'),
('Archivado'),
('Cancelado'),
('Pendiente');






-- INDICES

CREATE INDEX IX_Asunto_Expediente
ON Asunto(numero_expediente, anio_expediente);
GO

CREATE INDEX IX_Carpeta_NUC
ON CarpetaInvestigacion(anio_carpeta, numero_registro);
GO

CREATE INDEX IX_CausaPenal
ON CausaPenal(numero_causa, anio_causa);
GO

CREATE INDEX IX_Seguimiento
ON SeguimientoAsunto(id_asunto, fecha_seguimiento);
GO

CREATE INDEX IX_Actuacion
ON Actuacion(id_asunto, fecha_actuacion);
GO

CREATE INDEX IX_Historial
ON HistorialAsunto(id_asunto, fecha_modificacion);
GO
