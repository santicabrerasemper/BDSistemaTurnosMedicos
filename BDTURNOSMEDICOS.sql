CREATE DATABASE BD_SISTEMA_TURNOS_MEDICOS;
GO

USE BD_SISTEMA_TURNOS_MEDICOS;
GO

CREATE TABLE Provincias (
    cod_provincia  CHAR(4)      NOT NULL,
    desc_provincia VARCHAR(40)  NOT NULL,
    CONSTRAINT pk_provincias PRIMARY KEY (cod_provincia)
);
GO

CREATE TABLE Ciudades (
    codpostal_ciudad CHAR(4)     NOT NULL,
    cod_provincia    CHAR(4)     NOT NULL,
    desc_ciudad      VARCHAR(40) NOT NULL,
    CONSTRAINT pk_ciudades PRIMARY KEY (codpostal_ciudad),
    CONSTRAINT fk_ciudades_provincia FOREIGN KEY (cod_provincia)
        REFERENCES provincias (cod_provincia)
        ON DELETE NO ACTION,
    CONSTRAINT uq_ciudades_desc UNIQUE (cod_provincia, desc_ciudad)
);
GO

CREATE TABLE Administradores (
    legajo_admin     CHAR(8)     NOT NULL,
    contraseña_admin VARCHAR(30) NOT NULL,
    nombre_admin     VARCHAR(30) NOT NULL,
    apellido_admin   VARCHAR(50) NOT NULL,
    correo_admin     VARCHAR(80) NOT NULL,
    telefono_admin   VARCHAR(20) NULL,
    CONSTRAINT pk_administradores PRIMARY KEY (legajo_admin),
    CONSTRAINT uq_administradores_correo UNIQUE (correo_admin)
);
GO
 
CREATE TABLE Especialidades (
    cod_especialidad CHAR(6)      NOT NULL,
    especialidad     VARCHAR(30)  NOT NULL,
    desc_espec       VARCHAR(180) NULL,
    CONSTRAINT pk_especialidades PRIMARY KEY (cod_especialidad),
    CONSTRAINT uq_especialidades_nombre UNIQUE (especialidad)
);
GO

CREATE TABLE Medicos (
    legajo_medico            CHAR(8)     NOT NULL,
    dni_medico               CHAR(8)     NOT NULL,
    nombre_medico            VARCHAR(50) NOT NULL,
    apellido_medico          VARCHAR(50) NOT NULL,
    sexo_medico              VARCHAR(10) NOT NULL,
    cod_especialidad_medico  CHAR(6)     NOT NULL,
    nacionalidad_medico      VARCHAR(50) NOT NULL,
    fecha_nacimiento_medico  DATE        NOT NULL,
    direccion_medico         VARCHAR(50) NOT NULL,
    cod_ciudad_medico        CHAR(4)     NOT NULL,
    correo_medico            VARCHAR(80) NOT NULL,
    telefono_medico          VARCHAR(20) NULL,
    contraseña_medico        VARCHAR(30) NOT NULL,
    estado_medico            BIT         NOT NULL DEFAULT 1,
    CONSTRAINT pk_medicos PRIMARY KEY (legajo_medico),
    CONSTRAINT fk_medicos_especialidad FOREIGN KEY (cod_especialidad_medico)
        REFERENCES especialidades (cod_especialidad)
        ON DELETE NO ACTION,
    CONSTRAINT fk_medicos_ciudad FOREIGN KEY (cod_ciudad_medico)
        REFERENCES ciudades (codpostal_ciudad)
        ON DELETE NO ACTION,
    CONSTRAINT uq_medicos_correo UNIQUE (correo_medico),
    CONSTRAINT ck_medicos_sexo CHECK (sexo_medico IN ('Masculino','Femenino','Otro'))
);
GO

CREATE TABLE Pacientes (
    dni_paciente              CHAR(8)     NOT NULL,
    nombre_paciente           VARCHAR(50) NOT NULL,
    apellido_paciente         VARCHAR(50) NOT NULL,
    sexo_paciente             VARCHAR(10) NOT NULL,
    fecha_nacimiento_paciente DATE        NOT NULL,
    correo_paciente           VARCHAR(50) NOT NULL,
    telefono_paciente         VARCHAR(20) NULL,
    direccion_paciente        VARCHAR(50) NOT NULL,
    cod_ciudad_paciente       CHAR(4)     NOT NULL,
    estado_paciente           BIT         NOT NULL DEFAULT 1,
    CONSTRAINT pk_pacientes PRIMARY KEY (dni_paciente),
    CONSTRAINT fk_pacientes_ciudad FOREIGN KEY (cod_ciudad_paciente)
        REFERENCES ciudades (codpostal_ciudad)
        ON DELETE NO ACTION,
    CONSTRAINT uq_pacientes_correo UNIQUE (correo_paciente),
    CONSTRAINT ck_pacientes_sexo CHECK (sexo_paciente IN ('Masculino','Femenino','Otro'))
);
GO

CREATE TABLE Sedes (
    id_sede           INT          IDENTITY(1,1) NOT NULL,
    nombre            VARCHAR(40)  NOT NULL,
    direccion         VARCHAR(50) NOT NULL,
    codpostal_ciudad  CHAR(4)      NOT NULL,
    telefono          VARCHAR(20)  NULL,
    email             VARCHAR(80)  NULL,
    activa            BIT          NOT NULL DEFAULT 1,
    CONSTRAINT pk_sedes PRIMARY KEY (id_sede),
    CONSTRAINT fk_sedes_ciudad FOREIGN KEY (codpostal_ciudad)
        REFERENCES ciudades (codpostal_ciudad)
        ON DELETE NO ACTION
);
GO

CREATE TABLE Consultorios (
    id_consultorio  INT          IDENTITY(1,1) NOT NULL,
    id_sede         INT          NOT NULL,
    codigo          VARCHAR(10)  NOT NULL,
    descripcion     VARCHAR(30)  NULL,
    piso            SMALLINT     NULL,
    numero          VARCHAR(10)  NOT NULL,
    activo          BIT          NOT NULL DEFAULT 1,
    CONSTRAINT pk_consultorios PRIMARY KEY (id_consultorio),
    CONSTRAINT fk_consultorios_sede FOREIGN KEY (id_sede)
        REFERENCES sedes (id_sede)
        ON DELETE NO ACTION,
    CONSTRAINT uq_consultorios_codigo UNIQUE (id_sede, codigo)
);
GO

CREATE TABLE Medicos_consultorios (
    id_medico_consultorio INT      IDENTITY(1,1) NOT NULL,
    legajo_medico         CHAR(8)  NOT NULL,
    id_consultorio        INT      NOT NULL,
    dia_semana            SMALLINT  NOT NULL, 
    horario_inicio        TIME     NOT NULL,
    horario_fin           TIME     NOT NULL,
    CONSTRAINT pk_medicos_consultorios PRIMARY KEY (id_medico_consultorio),
    CONSTRAINT fk_mc_medico FOREIGN KEY (legajo_medico)
        REFERENCES medicos (legajo_medico)
        ON DELETE CASCADE,
    CONSTRAINT fk_mc_consultorio FOREIGN KEY (id_consultorio)
        REFERENCES consultorios (id_consultorio)
        ON DELETE CASCADE,
    CONSTRAINT ck_mc_horas CHECK (horario_inicio < horario_fin),
    CONSTRAINT ck_mc_dia CHECK (dia_semana BETWEEN 1 AND 7)
);
GO

CREATE TABLE Turnos (
    cod_turno            INT         IDENTITY(1,1) NOT NULL,
    legajo_medico_turnos CHAR(8)     NOT NULL,
    dni_paciente_turnos  CHAR(8)     NOT NULL,
    legajo_admin_turnos  CHAR(8)     NOT NULL,
    id_consultorio       INT         NOT NULL,
    dia_turnos           DATE        NOT NULL,
    horario_inicio       TIME        NOT NULL,
    horario_fin          TIME        NOT NULL,
    estado               VARCHAR(20) NOT NULL DEFAULT 'Pendiente',
    CONSTRAINT pk_turnos PRIMARY KEY (cod_turno),
    CONSTRAINT fk_turnos_medico FOREIGN KEY (legajo_medico_turnos)
        REFERENCES medicos (legajo_medico)
        ON DELETE NO ACTION,
    CONSTRAINT fk_turnos_paciente FOREIGN KEY (dni_paciente_turnos)
        REFERENCES pacientes (dni_paciente)
        ON DELETE NO ACTION,
    CONSTRAINT fk_turnos_admin FOREIGN KEY (legajo_admin_turnos)
        REFERENCES administradores (legajo_admin)
        ON DELETE NO ACTION,
    CONSTRAINT fk_turnos_consultorio FOREIGN KEY (id_consultorio)
        REFERENCES consultorios (id_consultorio)
        ON DELETE NO ACTION,
    CONSTRAINT ck_turnos_horario CHECK (horario_inicio < horario_fin)
);
GO

CREATE TABLE Consultas (
    codconsultas        INT         IDENTITY(1,1) NOT NULL,
    legajo_medico_cons  CHAR(8)     NOT NULL,
    dni_paciente_cons   CHAR(8)     NOT NULL,
    cod_turno           INT         NOT NULL,
    presencia_paciente  BIT         NOT NULL DEFAULT 0,
    observacion_cons    VARCHAR(150) NULL,
    CONSTRAINT pk_consultas PRIMARY KEY (codconsultas),
    CONSTRAINT fk_consultas_medico FOREIGN KEY (legajo_medico_cons)
        REFERENCES medicos (legajo_medico)
        ON DELETE NO ACTION,
    CONSTRAINT fk_consultas_paciente FOREIGN KEY (dni_paciente_cons)
        REFERENCES pacientes (dni_paciente)
        ON DELETE NO ACTION,
    CONSTRAINT fk_consultas_turno FOREIGN KEY (cod_turno)
        REFERENCES turnos (cod_turno)
        ON DELETE NO ACTION
);
GO

-- TRIGGERS -------------------------------------------------------------

-- Tras inserción en turnos: evita solapamientos y valida agenda
CREATE TRIGGER tr_turnos_no_solapados
ON turnos
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN turnos t
            ON t.legajo_medico_turnos = i.legajo_medico_turnos
            AND t.dia_turnos = i.dia_turnos
            AND t.cod_turno <> i.cod_turno
            AND i.horario_inicio < t.horario_fin
            AND t.horario_inicio < i.horario_fin
    )
    BEGIN
        RAISERROR('No se pueden crear turnos solapados para el mismo médico.',16,1);
        ROLLBACK TRANSACTION;
        RETURN;
    END;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        LEFT JOIN medicos_consultorios mc
            ON mc.legajo_medico = i.legajo_medico_turnos
            AND mc.id_consultorio = i.id_consultorio
            AND mc.dia_semana = ((DATEPART(WEEKDAY,i.dia_turnos)+5)%7)+1
            AND mc.horario_inicio <= i.horario_inicio
            AND mc.horario_fin >= i.horario_fin
        WHERE mc.id_medico_consultorio IS NULL
    )
    BEGIN
        RAISERROR('El turno insertado no corresponde a un horario asignado al médico/consultorio.',16,1);
        ROLLBACK TRANSACTION;
        RETURN;
    END;
END;
GO

-- Restaura estado turno
CREATE TRIGGER tr_consultas_delete_restaura_turno
ON consultas
AFTER DELETE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE t
        SET t.estado = 'Pendiente'
    FROM turnos t
    INNER JOIN deleted d
        ON d.cod_turno = t.cod_turno;
END;
GO

-- Consulta turno inexistente
CREATE TRIGGER tr_consulta_turno_inexistente
ON Consultas
INSTEAD OF INSERT
AS
BEGIN
    IF EXISTS (
        SELECT 1
        FROM inserted i
        LEFT JOIN Turnos t ON t.cod_turno = i.cod_turno
        WHERE t.cod_turno IS NULL
    )
    BEGIN
        RAISERROR('El código de turno no existe. No se puede registrar la consulta.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END;

    INSERT INTO Consultas(
        legajo_medico_cons, 
        dni_paciente_cons, 
        cod_turno, 
        presencia_paciente, 
        observacion_cons
    )
    SELECT
        legajo_medico_cons,
        dni_paciente_cons,
        cod_turno,
        presencia_paciente,
        observacion_cons
    FROM inserted;
END;
GO

-- VISTAS ---------------------------------------------------------------

-- Agenda de turnos: médico, paciente, consultorio y sede
CREATE VIEW vw_agenda_medicos AS
SELECT
    t.cod_turno,
    t.dia_turnos AS fecha,
    t.horario_inicio,
    t.horario_fin,
    t.estado,
    m.legajo_medico,
    m.nombre_medico + ' ' + m.apellido_medico AS medico,
    e.especialidad,
    p.dni_paciente,
    p.nombre_paciente + ' ' + p.apellido_paciente AS paciente,
    c.codigo AS consultorio,
    s.nombre AS sede
FROM turnos t
INNER JOIN medicos m        ON m.legajo_medico          = t.legajo_medico_turnos
INNER JOIN especialidades e ON e.cod_especialidad       = m.cod_especialidad_medico
INNER JOIN pacientes p      ON p.dni_paciente           = t.dni_paciente_turnos
INNER JOIN consultorios c   ON c.id_consultorio         = t.id_consultorio
INNER JOIN sedes s          ON s.id_sede                = c.id_sede;
GO

-- Historial clínico por paciente (consultas con su turno)
CREATE VIEW vw_historial_pacientes AS
SELECT
    con.codconsultas,
    con.dni_paciente_cons AS dni_paciente,
    p.nombre_paciente + ' ' + p.apellido_paciente AS paciente,
    con.legajo_medico_cons AS legajo_medico,
    m.nombre_medico + ' ' + m.apellido_medico AS medico,
    t.dia_turnos,
    t.horario_inicio,
    t.horario_fin,
    con.presencia_paciente,
    con.observacion_cons
FROM consultas con
INNER JOIN pacientes p ON p.dni_paciente      = con.dni_paciente_cons
INNER JOIN medicos m   ON m.legajo_medico     = con.legajo_medico_cons
INNER JOIN turnos t    ON t.cod_turno         = con.cod_turno;
GO

-- Disponibilidad de médicos (agenda fija)
CREATE VIEW vw_disponibilidad_medicos AS
SELECT
    mc.legajo_medico,
    m.nombre_medico + ' ' + m.apellido_medico AS medico,
    s.nombre AS sede,
    c.codigo AS consultorio,
    mc.dia_semana,
    mc.horario_inicio,
    mc.horario_fin
FROM medicos_consultorios mc
INNER JOIN medicos m        ON m.legajo_medico   = mc.legajo_medico
INNER JOIN consultorios c   ON c.id_consultorio  = mc.id_consultorio
INNER JOIN sedes s          ON s.id_sede         = c.id_sede;
GO

-- PROCEDURES -----------------------------------------------------------

-- Reservar un turno (acción)
CREATE PROCEDURE sp_reservar_turno
  @legajo_medico    CHAR(8),
  @dni_paciente     CHAR(8),
  @legajo_admin     CHAR(8),
  @id_consultorio   INT,
  @fecha            DATE,
  @hora_inicio      TIME,
  @hora_fin         TIME
AS
BEGIN
  SET NOCOUNT ON;

  IF NOT EXISTS (SELECT 1 FROM medicos WHERE legajo_medico=@legajo_medico AND estado_medico=1)
    BEGIN RAISERROR('Médico inexistente o inactivo.',16,1); RETURN; END;
  IF NOT EXISTS (SELECT 1 FROM pacientes WHERE dni_paciente=@dni_paciente AND estado_paciente=1)
    BEGIN RAISERROR('Paciente inexistente o inactivo.',16,1); RETURN; END;
  IF NOT EXISTS (SELECT 1 FROM administradores WHERE legajo_admin=@legajo_admin)
    BEGIN RAISERROR('Administrador inexistente.',16,1); RETURN; END;
  IF NOT EXISTS (SELECT 1 FROM consultorios WHERE id_consultorio=@id_consultorio AND activo=1)
    BEGIN RAISERROR('Consultorio inexistente o inactivo.',16,1); RETURN; END;
  IF @hora_inicio >= @hora_fin
    BEGIN RAISERROR('Hora inicio debe ser < hora fin.',16,1); RETURN; END;

  DECLARE @dia_semana TINYINT = ((DATEPART(WEEKDAY,@fecha)+5)%7)+1;

  IF NOT EXISTS (
    SELECT 1
    FROM medicos_consultorios mc
    WHERE mc.legajo_medico = @legajo_medico
      AND mc.id_consultorio = @id_consultorio
      AND mc.dia_semana = @dia_semana
      AND mc.horario_inicio <= @hora_inicio
      AND mc.horario_fin >= @hora_fin
  )
    BEGIN RAISERROR('El médico no tiene horario asignado en esa franja y consultorio.',16,1); RETURN; END;

  IF EXISTS (
    SELECT 1 FROM turnos t
    WHERE t.legajo_medico_turnos=@legajo_medico
      AND t.dia_turnos=@fecha
      AND @hora_inicio < t.horario_fin
      AND t.horario_inicio < @hora_fin
  )
    BEGIN RAISERROR('El médico ya tiene un turno solapado.',16,1); RETURN; END;

  IF EXISTS (
    SELECT 1 FROM turnos t
    WHERE t.dni_paciente_turnos=@dni_paciente
      AND t.dia_turnos=@fecha
      AND @hora_inicio < t.horario_fin
      AND t.horario_inicio < @hora_fin
  )
    BEGIN RAISERROR('El paciente ya tiene un turno solapado.',16,1); RETURN; END;

  INSERT INTO turnos
    (legajo_medico_turnos, dni_paciente_turnos, legajo_admin_turnos,
     id_consultorio, dia_turnos, horario_inicio, horario_fin, estado)
  VALUES
    (@legajo_medico, @dni_paciente, @legajo_admin, @id_consultorio,
     @fecha, @hora_inicio, @hora_fin, 'Pendiente');
END;
GO

--Reporte parametrizado de turnos de un médico
CREATE PROCEDURE sp_reporte_turnos_medico
  @legajo_medico CHAR(8),
  @desde DATE,
  @hasta DATE,
  @estado VARCHAR(20) = NULL  
AS
BEGIN
  SET NOCOUNT ON;

  IF @desde > @hasta
    BEGIN RAISERROR('La fecha inicial debe ser menor o igual que la final.',16,1); RETURN; END;

  SELECT
    t.cod_turno,
    t.dia_turnos,
    t.horario_inicio,
    t.horario_fin,
    t.estado,
    p.dni_paciente,
    p.nombre_paciente + ' ' + p.apellido_paciente AS paciente,
    c.codigo AS consultorio,
    s.nombre AS sede
  FROM turnos t
    INNER JOIN pacientes p    ON p.dni_paciente    = t.dni_paciente_turnos
    INNER JOIN consultorios c ON c.id_consultorio  = t.id_consultorio
    INNER JOIN sedes s        ON s.id_sede         = c.id_sede
  WHERE t.legajo_medico_turnos = @legajo_medico
    AND t.dia_turnos BETWEEN @desde AND @hasta
    AND (@estado IS NULL OR t.estado=@estado)
  ORDER BY t.dia_turnos, t.horario_inicio;
END;
GO

--Registro consulta
CREATE PROCEDURE sp_registrar_consulta
  @cod_turno INT,
  @observacion VARCHAR(150) = NULL
AS
BEGIN
  SET NOCOUNT ON;

  DECLARE @medico CHAR(8);
  DECLARE @paciente CHAR(8);
  DECLARE @estado VARCHAR(20);

  IF NOT EXISTS (SELECT 1 FROM turnos WHERE cod_turno = @cod_turno)
  BEGIN
      RAISERROR('El código de turno no existe.', 16, 1);
      RETURN;
  END;

  SELECT 
      @medico = legajo_medico_turnos,
      @paciente = dni_paciente_turnos,
      @estado = estado
  FROM turnos
  WHERE cod_turno = @cod_turno;

  IF @estado = 'Realizado'
  BEGIN
      RAISERROR('El turno ya tiene una consulta registrada.', 16, 1);
      RETURN;
  END;

  IF @estado = 'Cancelado'
  BEGIN
      RAISERROR('No se puede registrar una consulta para un turno cancelado.', 16, 1);
      RETURN;
  END;

  INSERT INTO consultas(
      legajo_medico_cons, 
      dni_paciente_cons, 
      cod_turno, 
      presencia_paciente, 
      observacion_cons
  )
  VALUES(@medico, @paciente, @cod_turno, 1, @observacion);

  UPDATE turnos
  SET estado = 'Realizado'
  WHERE cod_turno = @cod_turno;
END;


-- Datos ficticios para la clínica

-- Provincias
INSERT INTO provincias (cod_provincia, desc_provincia) VALUES
('BUE','Buenos Aires'),
('CBA','Córdoba'),
('SFE','Santa Fe');

-- Ciudades
INSERT INTO ciudades (codpostal_ciudad, cod_provincia, desc_ciudad) VALUES
('0101','BUE','General Pacheco'),
('0102','BUE','La Plata'),
('0201','CBA','Córdoba Capital'),
('0301','SFE','Santa Fe Capital');

-- Administradores
INSERT INTO administradores (legajo_admin, contraseña_admin, nombre_admin, apellido_admin, correo_admin, telefono_admin) VALUES
('A0000001','adminpwd1','Carlos','Pérez','admin1@clinic.com','1144444444'),
('A0000002','adminpwd2','Ana','Gómez','admin2@clinic.com','1144445555');

-- Especialidades
INSERT INTO especialidades (cod_especialidad, especialidad, desc_espec) VALUES
('CARDIO','Cardiología','Tratamiento de enfermedades del corazón'),
('DERM','Dermatología','Especialidad de la piel'),
('PED','Pediatría','Atención médica de niños');

-- Médicos
INSERT INTO medicos (legajo_medico, dni_medico, nombre_medico, apellido_medico, sexo_medico, cod_especialidad_medico, nacionalidad_medico, fecha_nacimiento_medico, direccion_medico, cod_ciudad_medico, correo_medico, telefono_medico, contraseña_medico) VALUES
('M0000001','30555000','Juan','Pérez','Masculino','CARDIO','Argentina','1980-05-10','Calle 123','0101','juan@clinic.com','1123456789','pwd123'),
('M0000002','30555001','María','Gómez','Femenino','DERM','Argentina','1985-08-20','Av Libertador 456','0102','maria@clinic.com','1123456790','pwd456'),
('M0000003','30555002','Pedro','López','Masculino','PED','Argentina','1990-06-15','Calle 789','0201','pedro@clinic.com','1123456791','pwd789');

-- Pacientes
INSERT INTO pacientes (dni_paciente, nombre_paciente, apellido_paciente, sexo_paciente, fecha_nacimiento_paciente, correo_paciente, telefono_paciente, direccion_paciente, cod_ciudad_paciente) VALUES
('30555003','Lucas','Ramírez','Masculino','1995-02-14','lucas@example.com','1133334444','Calle Falsa 123','0101'),
('30555004','Ana','Fernández','Femenino','1990-09-25','ana@example.com','1133335555','Av Principal 789','0102'),
('30555005','Tomás','Rodríguez','Masculino','1988-11-05','tomas@example.com','1133336666','Calle Secundaria 456','0201');

-- Sedes
INSERT INTO sedes (nombre, direccion, codpostal_ciudad, telefono, email) VALUES
('Sede Central','Ruta 197 Km 24','0101','1144444444','central@clinic.com'),
('Sede Sur','Calle Sur 100','0102','1144445555','sur@clinic.com');

-- Consultorios
INSERT INTO consultorios (id_sede, codigo, descripcion, piso, numero) VALUES
(1,'C1','Cardiología',1,'101'),
(1,'C2','Dermatología',1,'102'),
(2,'C3','General',2,'201'),
(2,'C4','Pediatría',2,'202');

-- Agenda del médico en consultorios
INSERT INTO medicos_consultorios (legajo_medico, id_consultorio, dia_semana, horario_inicio, horario_fin) VALUES
('M0000001', 1, 1, '08:00','12:00'), -- Lunes
('M0000001', 1, 3, '14:00','18:00'), -- Miércoles
('M0000002', 2, 2, '09:00','13:00'), -- Martes
('M0000002', 2, 4, '15:00','19:00'), -- Jueves
('M0000003', 4, 2, '08:00','12:00'), -- Martes
('M0000003', 4, 3, '15:00','19:00'); -- Miércoles

-- Turnos iniciales (no solapados)
INSERT INTO turnos (legajo_medico_turnos, dni_paciente_turnos, legajo_admin_turnos, id_consultorio, dia_turnos, horario_inicio, horario_fin) VALUES
('M0000001','30555003','A0000001',1,'2025-11-10','08:00','08:30'),
('M0000002','30555004','A0000002',2,'2025-11-11','09:00','09:30'),
('M0000003','30555005','A0000001',4,'2025-11-12','15:00','15:30');

-- Consultas vinculadas a turnos
INSERT INTO consultas (legajo_medico_cons, dni_paciente_cons, cod_turno, presencia_paciente, observacion_cons) VALUES
('M0000001','30555003',1,1,'Paciente atendido con éxito'),
('M0000002','30555004',2,1,'Control de rutina');


















































































































































































