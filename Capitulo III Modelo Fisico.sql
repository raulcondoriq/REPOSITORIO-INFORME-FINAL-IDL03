-- Capítulo III. Diseño físico de la base de datos
-- Academia Preuniversitaria Ingeniería S.A.C. | MySQL 8.0.16 o superior
-- Esquema base. No contiene datos ni instrucciones DROP.
CREATE DATABASE IF NOT EXISTS academia_idl03_base CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE academia_idl03_base;

CREATE TABLE `apoderado` (
    `id_apoderado` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `nombres` VARCHAR(80) NOT NULL,
    `apellidos` VARCHAR(80) NOT NULL,
    `correo` VARCHAR(120) NULL,
    `celular` VARCHAR(15) NOT NULL,
    PRIMARY KEY (`id_apoderado`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `carrera` (
    `id_carrera` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `nombre` VARCHAR(100) NOT NULL,
    `universidad` VARCHAR(120) NOT NULL,
    `area` VARCHAR(60) NOT NULL,
    `puntaje_referencial` DECIMAL(8,2) NULL,
    PRIMARY KEY (`id_carrera`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `alumno` (
    `id_alumno` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `nombres` VARCHAR(80) NOT NULL,
    `apellidos` VARCHAR(80) NOT NULL,
    `correo` VARCHAR(120) NULL,
    `dni` CHAR(8) NOT NULL,
    `fecha_nacimiento` DATE NOT NULL,
    `id_apoderado` INT UNSIGNED NULL,
    `id_carrera` INT UNSIGNED NULL,
    `consentimiento_en` DATETIME NULL,
    PRIMARY KEY (`id_alumno`),
    CONSTRAINT uq_alumno_1 UNIQUE (`dni`),
    CONSTRAINT fk_alumno_1 FOREIGN KEY (`id_apoderado`) REFERENCES `apoderado` (`id_apoderado`),
    CONSTRAINT fk_alumno_2 FOREIGN KEY (`id_carrera`) REFERENCES `carrera` (`id_carrera`),
    CONSTRAINT ck_alumno_1 CHECK (CHAR_LENGTH(dni)=8)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `coordinador` (
    `id_coordinador` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `nombres` VARCHAR(80) NOT NULL,
    `apellidos` VARCHAR(80) NOT NULL,
    `correo` VARCHAR(120) NULL,
    PRIMARY KEY (`id_coordinador`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `docente` (
    `id_docente` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `nombres` VARCHAR(80) NOT NULL,
    `apellidos` VARCHAR(80) NOT NULL,
    `correo` VARCHAR(120) NULL,
    PRIMARY KEY (`id_docente`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `ciclo` (
    `id_ciclo` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `nombre` VARCHAR(80) NOT NULL,
    `fecha_inicio` DATE NOT NULL,
    `fecha_fin` DATE NOT NULL,
    `id_coordinador` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`id_ciclo`),
    CONSTRAINT fk_ciclo_1 FOREIGN KEY (`id_coordinador`) REFERENCES `coordinador` (`id_coordinador`),
    CONSTRAINT ck_ciclo_1 CHECK (fecha_fin >= fecha_inicio)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `aula` (
    `id_aula` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `nombre` VARCHAR(50) NOT NULL,
    `id_ciclo` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`id_aula`),
    CONSTRAINT uq_aula_1 UNIQUE (`id_ciclo`, `nombre`),
    CONSTRAINT fk_aula_1 FOREIGN KEY (`id_ciclo`) REFERENCES `ciclo` (`id_ciclo`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `curso` (
    `id_curso` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `nombre` VARCHAR(100) NOT NULL,
    PRIMARY KEY (`id_curso`),
    CONSTRAINT uq_curso_1 UNIQUE (`nombre`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `tema` (
    `id_tema` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `id_curso` INT UNSIGNED NOT NULL,
    `nombre` VARCHAR(120) NOT NULL,
    PRIMARY KEY (`id_tema`),
    CONSTRAINT uq_tema_1 UNIQUE (`id_curso`, `nombre`),
    CONSTRAINT fk_tema_1 FOREIGN KEY (`id_curso`) REFERENCES `curso` (`id_curso`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `matricula` (
    `id_matricula` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `id_alumno` INT UNSIGNED NOT NULL,
    `id_aula` INT UNSIGNED NOT NULL,
    `fecha` DATE NOT NULL,
    `modalidad` ENUM('PRESENCIAL','VIRTUAL') NOT NULL,
    `estado` ENUM('ACTIVA','RETIRADA','CULMINADA') NOT NULL,
    `resultado_ingreso` ENUM('INGRESO','NO_INGRESO','PENDIENTE') NULL,
    PRIMARY KEY (`id_matricula`),
    CONSTRAINT uq_matricula_1 UNIQUE (`id_alumno`, `id_aula`),
    CONSTRAINT fk_matricula_1 FOREIGN KEY (`id_alumno`) REFERENCES `alumno` (`id_alumno`),
    CONSTRAINT fk_matricula_2 FOREIGN KEY (`id_aula`) REFERENCES `aula` (`id_aula`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `clase` (
    `id_clase` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `id_aula` INT UNSIGNED NOT NULL,
    `id_docente` INT UNSIGNED NOT NULL,
    `id_curso` INT UNSIGNED NOT NULL,
    `fecha_hora` DATETIME NOT NULL,
    `modalidad` ENUM('PRESENCIAL','VIRTUAL') NOT NULL,
    PRIMARY KEY (`id_clase`),
    CONSTRAINT fk_clase_1 FOREIGN KEY (`id_aula`) REFERENCES `aula` (`id_aula`),
    CONSTRAINT fk_clase_2 FOREIGN KEY (`id_docente`) REFERENCES `docente` (`id_docente`),
    CONSTRAINT fk_clase_3 FOREIGN KEY (`id_curso`) REFERENCES `curso` (`id_curso`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `asistencia` (
    `id_asistencia` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `id_matricula` INT UNSIGNED NOT NULL,
    `id_clase` INT UNSIGNED NOT NULL,
    `estado` ENUM('ACTIVA','PRESENTE','AUSENTE','CONECTIVIDAD','JUSTIFICADA') NOT NULL,
    `medio` ENUM('QR','LISTA','CONEXION','GRABACION') NOT NULL,
    `participacion` SMALLINT UNSIGNED NULL,
    `justificacion` VARCHAR(250) NULL,
    PRIMARY KEY (`id_asistencia`),
    CONSTRAINT uq_asistencia_1 UNIQUE (`id_matricula`, `id_clase`),
    CONSTRAINT fk_asistencia_1 FOREIGN KEY (`id_matricula`) REFERENCES `matricula` (`id_matricula`),
    CONSTRAINT fk_asistencia_2 FOREIGN KEY (`id_clase`) REFERENCES `clase` (`id_clase`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `evaluacion` (
    `id_evaluacion` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `id_aula` INT UNSIGNED NOT NULL,
    `id_docente` INT UNSIGNED NOT NULL,
    `nombre` VARCHAR(100) NOT NULL,
    `tipo` ENUM('DIAGNOSTICO','FAST_TEST','ETA','SIMULACRO','MINI_QUIZ','PRACTICA') NOT NULL,
    `fecha` DATETIME NOT NULL,
    `modalidad` ENUM('PRESENCIAL','VIRTUAL') NOT NULL,
    PRIMARY KEY (`id_evaluacion`),
    CONSTRAINT fk_evaluacion_1 FOREIGN KEY (`id_aula`) REFERENCES `aula` (`id_aula`),
    CONSTRAINT fk_evaluacion_2 FOREIGN KEY (`id_docente`) REFERENCES `docente` (`id_docente`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `pregunta` (
    `id_pregunta` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `id_tema` INT UNSIGNED NOT NULL,
    `enunciado` TEXT NOT NULL,
    `dificultad` ENUM('BAJA','MEDIA','ALTA') NOT NULL,
    `fuente` VARCHAR(150) NOT NULL,
    `universidad_origen` VARCHAR(120) NULL,
    `validada` BOOLEAN NOT NULL DEFAULT FALSE,
    PRIMARY KEY (`id_pregunta`),
    CONSTRAINT fk_pregunta_1 FOREIGN KEY (`id_tema`) REFERENCES `tema` (`id_tema`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `opcion` (
    `id_opcion` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `id_pregunta` INT UNSIGNED NOT NULL,
    `letra` CHAR(1) NOT NULL,
    `texto` TEXT NOT NULL,
    `es_correcta` BOOLEAN NOT NULL,
    PRIMARY KEY (`id_opcion`),
    CONSTRAINT uq_opcion_1 UNIQUE (`id_pregunta`, `letra`),
    CONSTRAINT uq_opcion_2 UNIQUE (`id_pregunta`, `id_opcion`),
    CONSTRAINT fk_opcion_1 FOREIGN KEY (`id_pregunta`) REFERENCES `pregunta` (`id_pregunta`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `intento` (
    `id_intento` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `id_matricula` INT UNSIGNED NOT NULL,
    `id_evaluacion` INT UNSIGNED NOT NULL,
    `nro_intento` SMALLINT UNSIGNED NOT NULL,
    `fecha` DATETIME NOT NULL,
    `nota` DECIMAL(8,2) NULL,
    `estado` ENUM('EN_CURSO','FINALIZADO') NOT NULL,
    PRIMARY KEY (`id_intento`),
    CONSTRAINT uq_intento_1 UNIQUE (`id_matricula`, `id_evaluacion`, `nro_intento`),
    CONSTRAINT fk_intento_1 FOREIGN KEY (`id_matricula`) REFERENCES `matricula` (`id_matricula`),
    CONSTRAINT fk_intento_2 FOREIGN KEY (`id_evaluacion`) REFERENCES `evaluacion` (`id_evaluacion`),
    CONSTRAINT ck_intento_1 CHECK (nro_intento >= 1)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `respuesta` (
    `id_respuesta` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `id_intento` INT UNSIGNED NOT NULL,
    `id_pregunta` INT UNSIGNED NOT NULL,
    `id_opcion` INT UNSIGNED NULL,
    `orden` SMALLINT UNSIGNED NOT NULL,
    `tiempo_segundos` INT UNSIGNED NULL,
    `es_correcta` BOOLEAN NULL,
    PRIMARY KEY (`id_respuesta`),
    CONSTRAINT uq_respuesta_1 UNIQUE (`id_intento`, `orden`),
    CONSTRAINT uq_respuesta_2 UNIQUE (`id_intento`, `id_pregunta`),
    CONSTRAINT fk_respuesta_1 FOREIGN KEY (`id_intento`) REFERENCES `intento` (`id_intento`),
    CONSTRAINT fk_respuesta_2 FOREIGN KEY (`id_pregunta`) REFERENCES `pregunta` (`id_pregunta`),
    CONSTRAINT fk_respuesta_3 FOREIGN KEY (`id_pregunta`, `id_opcion`) REFERENCES `opcion` (`id_pregunta`, `id_opcion`),
    CONSTRAINT ck_respuesta_1 CHECK (orden >= 1)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `alerta` (
    `id_alerta` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `id_matricula` INT UNSIGNED NOT NULL,
    `id_docente` INT UNSIGNED NULL,
    `tipo` ENUM('RENDIMIENTO','RETIRO','ASISTENCIA','INTEGRIDAD') NOT NULL,
    `nivel_riesgo` ENUM('BAJO','MEDIO','ALTO') NOT NULL,
    `motivo` VARCHAR(250) NOT NULL,
    `fecha` DATETIME NOT NULL,
    `estado` ENUM('PENDIENTE','EN_ATENCION','CERRADA') NOT NULL,
    PRIMARY KEY (`id_alerta`),
    CONSTRAINT fk_alerta_1 FOREIGN KEY (`id_matricula`) REFERENCES `matricula` (`id_matricula`),
    CONSTRAINT fk_alerta_2 FOREIGN KEY (`id_docente`) REFERENCES `docente` (`id_docente`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `intervencion` (
    `id_intervencion` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `id_alerta` INT UNSIGNED NOT NULL,
    `id_docente` INT UNSIGNED NULL,
    `id_coordinador` INT UNSIGNED NULL,
    `fecha` DATETIME NOT NULL,
    `accion` TEXT NOT NULL,
    `resultado` TEXT NULL,
    `id_intento` INT UNSIGNED NULL,
    PRIMARY KEY (`id_intervencion`),
    CONSTRAINT fk_intervencion_1 FOREIGN KEY (`id_alerta`) REFERENCES `alerta` (`id_alerta`),
    CONSTRAINT fk_intervencion_2 FOREIGN KEY (`id_docente`) REFERENCES `docente` (`id_docente`),
    CONSTRAINT fk_intervencion_3 FOREIGN KEY (`id_coordinador`) REFERENCES `coordinador` (`id_coordinador`),
    CONSTRAINT fk_intervencion_4 FOREIGN KEY (`id_intento`) REFERENCES `intento` (`id_intento`),
    CONSTRAINT ck_intervencion_1 CHECK ((id_docente IS NULL) <> (id_coordinador IS NULL))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE `recomendacion` (
    `id_recomendacion` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `id_matricula` INT UNSIGNED NOT NULL,
    `id_tema` INT UNSIGNED NOT NULL,
    `fecha` DATETIME NOT NULL,
    `tipo` ENUM('PISTA','EXPLICACION','EJERCICIO','REPASO') NOT NULL,
    `descripcion` TEXT NOT NULL,
    `fecha_repaso` DATE NULL,
    `estado` ENUM('PENDIENTE','REALIZADA') NOT NULL,
    PRIMARY KEY (`id_recomendacion`),
    CONSTRAINT fk_recomendacion_1 FOREIGN KEY (`id_matricula`) REFERENCES `matricula` (`id_matricula`),
    CONSTRAINT fk_recomendacion_2 FOREIGN KEY (`id_tema`) REFERENCES `tema` (`id_tema`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Vista de avance por tema (no almacena nuevamente los resultados).
CREATE VIEW vw_avance_tema AS
SELECT i.id_matricula, p.id_tema, COUNT(*) AS respuestas_calificadas,
       ROUND(100 * AVG(r.es_correcta), 2) AS porcentaje_aciertos,
       ROUND(AVG(r.tiempo_segundos), 2) AS promedio_segundos
  FROM respuesta r JOIN intento i ON i.id_intento = r.id_intento
  JOIN pregunta p ON p.id_pregunta = r.id_pregunta
 WHERE i.estado = 'FINALIZADO' AND r.es_correcta IS NOT NULL
 GROUP BY i.id_matricula, p.id_tema;

-- Reglas de servicio: validar un tutor principal y consentimiento; acceso por rol.
-- Impedir matrículas simultáneas incompatibles en el mismo ciclo; registrar cambios
-- de aula conservando la matrícula anterior y sus datos. Verificar aula de clase/evaluación.
-- La práctica no lleva nota oficial. Una pregunta publicada debe tener una sola opción correcta.
-- En papel, tiempo_segundos puede ser NULL; no equivale a cero.
-- En pruebas adaptativas se registran las preguntas asignadas en RESPUESTA, incluso sin contestar.
-- Validar que la intervención y su intento de verificación correspondan al mismo alumno.
-- El coordinador del ciclo atiende alertas sin docente asignado; no hay sanciones automáticas.
-- Asistencia activa exige evidencia de aprendizaje, no solo conexión. La IA y avisos se implementan en la aplicación.
