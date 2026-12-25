USE PeopleAnalytics;
GO

EXEC sp_help 'dbo.vw_Asistencia_Diaria';

EXEC sp_helptext 'dbo.vw_Asistencia_Diaria';

-- Visualizar una muestra de los registros
SELECT TOP (20) *
FROM dbo.vw_Asistencia_Diaria;

-- Validación de granularidad
-- Validar volumen y cobertura temporal
-- Validación general de la vista de asistencia diaria
SELECT
    COUNT(*) AS Total_Registros,
    COUNT(DISTINCT ID_Turno) AS Turnos_Unicos,
    COUNT(DISTINCT ID_Contrato) AS Contratos_Unicos,
    COUNT(DISTINCT ID_Colaborador) AS Colaboradores_Unicos,
    MIN(Fecha) AS Fecha_Minima,
    MAX(Fecha) AS Fecha_Maxima
FROM dbo.vw_Asistencia_Diaria;

-- Detectar duplicidades por contrato y fecha
-- Validación de granularidad diaria
SELECT
    ID_Contrato,
    Fecha,
    COUNT(*) AS Cantidad_Registros
FROM dbo.vw_Asistencia_Diaria
GROUP BY
    ID_Contrato,
    Fecha
HAVING COUNT(*) > 1;

-- Conciliación de horas
-- Conciliación general
-- Validación general de horas
SELECT
    SUM(Horas_Programadas) AS Total_Horas_Programadas,
    SUM(Horas_Absentismo) AS Total_Horas_Absentismo,
    SUM(Horas_Presencia_Simulada) AS Total_Horas_Presencia,
    SUM(Horas_Programadas)
        - SUM(Horas_Absentismo)
        - SUM(Horas_Presencia_Simulada) AS Diferencia
FROM dbo.vw_Asistencia_Diaria;

-- Validar inconsistencias a nivel de registro
-- Detectar inconsistencias individuales de horas
SELECT *
FROM dbo.vw_Asistencia_Diaria
WHERE Horas_Absentismo > Horas_Programadas
   OR Horas_Absentismo < 0
   OR Horas_Presencia_Simulada < 0
   OR Horas_Absentismo IS NULL
   OR Horas_Presencia_Simulada IS NULL
   OR Horas_Programadas <>
      (Horas_Absentismo + Horas_Presencia_Simulada);

-- Delimitación temporal del proyecto
-- Distribución anual de los registros
-- Delimitación temporal del proyecto 2024-2026
SELECT
    YEAR(Fecha) AS Anio,
    COUNT(*) AS Total_Registros,
    COUNT(DISTINCT ID_Contrato) AS Contratos_Unicos,
    COUNT(DISTINCT ID_Colaborador) AS Colaboradores_Unicos,
    SUM(Horas_Programadas) AS Horas_Programadas,
    SUM(Horas_Absentismo) AS Horas_Absentismo,
    SUM(Horas_Presencia_Simulada) AS Horas_Presencia
FROM dbo.vw_Asistencia_Diaria
WHERE Fecha >= '20240101'
  AND Fecha < '20270101'
GROUP BY YEAR(Fecha)
ORDER BY Anio;

-- Validación de cobertura mensual
-- Validar cobertura mensual del período de análisis
SELECT
    YEAR(Fecha) AS Anio,
    COUNT(DISTINCT MONTH(Fecha)) AS Meses_Disponibles,
    COUNT(DISTINCT Fecha) AS Dias_Disponibles,
    MIN(Fecha) AS Fecha_Minima,
    MAX(Fecha) AS Fecha_Maxima
FROM dbo.vw_Asistencia_Diaria
WHERE Fecha >= '20240101'
  AND Fecha < '20270101'
GROUP BY YEAR(Fecha)
ORDER BY Anio;

-- Validación de los tipos de absentismo
-- Conciliación de horas por evento
-- Conciliar horas de absentismo por evento
WITH Horas_Por_Evento AS (
    SELECT
        ID_Absentismo,
        SUM(Horas_Absentismo) AS Horas_Calculadas
    FROM dbo.vw_Asistencia_Diaria
    WHERE ID_Absentismo IS NOT NULL
    GROUP BY ID_Absentismo
)
SELECT
    A.ID_Absentismo,
    A.Horas_Absentismo AS Horas_Registradas,
    H.Horas_Calculadas,
    A.Horas_Absentismo - H.Horas_Calculadas AS Diferencia
FROM dbo.Absentismos AS A
LEFT JOIN Horas_Por_Evento AS H
    ON A.ID_Absentismo = H.ID_Absentismo
WHERE H.ID_Absentismo IS NULL
   OR A.Horas_Absentismo IS NULL
   OR A.Horas_Absentismo <> H.Horas_Calculadas;

-- Distribución por tipo de absentismo (2024–2026)
-- Exploración de los tipos de absentismo
SELECT
    Codigo_Absentismo,
    COUNT(DISTINCT ID_Absentismo) AS Eventos,
    COUNT(DISTINCT ID_Colaborador) AS Colaboradores_Afectados,
    COUNT(*) AS Jornadas_Afectadas,
    SUM(Horas_Absentismo) AS Total_Horas_Absentismo
FROM dbo.vw_Asistencia_Diaria
WHERE Fecha >= '20240101'
  AND Fecha < '20270101'
  AND Horas_Absentismo > 0
GROUP BY Codigo_Absentismo
ORDER BY Total_Horas_Absentismo DESC;

-- Incorporación de dimensiones adicionales
-- Integrar la tabla Absentismos
-- Clasificación de absentismos por planificación
SELECT
    V.Codigo_Absentismo,
    CASE
        WHEN A.Es_Planificado = 1 THEN 'Planificado'
        WHEN A.Es_Planificado = 0 THEN 'No planificado'
        ELSE 'Sin clasificar'
    END AS Clasificacion_Planificacion,
    COUNT(DISTINCT V.ID_Absentismo) AS Eventos,
    COUNT(*) AS Jornadas_Afectadas,
    SUM(V.Horas_Absentismo) AS Horas_Absentismo
FROM dbo.vw_Asistencia_Diaria AS V
LEFT JOIN dbo.Absentismos AS A
    ON V.ID_Absentismo = A.ID_Absentismo
WHERE V.Fecha >= '20240101'
  AND V.Fecha < '20270101'
  AND V.Horas_Absentismo > 0
GROUP BY
    V.Codigo_Absentismo,
    A.Es_Planificado
ORDER BY
    V.Codigo_Absentismo,
    A.Es_Planificado;

-- Incorporación del historial laboral
-- Revisar estructura del historial laboral
EXEC sp_help 'dbo.Historial_Laboral';

-- Validación del JOIN con el historial laboral
SELECT
    COUNT(*) AS Total_Registros,
    COUNT(DISTINCT V.ID_Turno) AS Turnos_Unicos,
    COUNT(CASE
        WHEN H.ID_Historial IS NULL THEN 1
    END) AS Registros_Sin_Historial,
    SUM(V.Horas_Programadas) AS Horas_Programadas,
    SUM(V.Horas_Absentismo) AS Horas_Absentismo
FROM dbo.vw_Asistencia_Diaria AS V
LEFT JOIN dbo.Historial_Laboral AS H
    ON V.ID_Historial = H.ID_Historial
WHERE V.Fecha >= '20240101'
  AND V.Fecha < '20270101';

-- Incorporación de la estructura organizacional
-- Validar la integración organizacional
-- Validación de dimensiones organizacionales
SELECT
    COUNT(*) AS Total_Registros,
    COUNT(DISTINCT V.ID_Turno) AS Turnos_Unicos,
    COUNT(CASE
        WHEN H.ID_Historial IS NULL
          OR H.ID_Contrato <> V.ID_Contrato
          OR V.Fecha < H.Fecha_Desde
          OR V.Fecha > H.Fecha_Hasta
        THEN 1
    END) AS Inconsistencias_Historial,
    COUNT(CASE
        WHEN I.ID_Instalacion IS NULL
          OR R.ID_Region IS NULL
          OR C.ID_Cargo IS NULL
          OR D.ID_Departamento IS NULL
        THEN 1
    END) AS Registros_Sin_Organizacion,
    SUM(V.Horas_Programadas) AS Horas_Programadas,
    SUM(V.Horas_Absentismo) AS Horas_Absentismo
FROM dbo.vw_Asistencia_Diaria AS V
LEFT JOIN dbo.Historial_Laboral AS H
    ON V.ID_Historial = H.ID_Historial
LEFT JOIN dbo.Instalaciones AS I
    ON H.ID_Instalacion = I.ID_Instalacion
LEFT JOIN dbo.Regiones AS R
    ON I.ID_Region = R.ID_Region
LEFT JOIN dbo.Cargos AS C
    ON H.ID_Cargo = C.ID_Cargo
LEFT JOIN dbo.Departamentos AS D
    ON C.ID_Departamento = D.ID_Departamento
WHERE V.Fecha >= '20240101'
  AND V.Fecha < '20270101';

-- Exploración del absentismo por región
-- Distribución del absentismo por región
SELECT
    R.Nombre_Region,
    COUNT(DISTINCT V.ID_Colaborador) AS Colaboradores,
    SUM(V.Horas_Programadas) AS Horas_Programadas,
    SUM(V.Horas_Absentismo) AS Horas_Absentismo,
    CAST(
        100.0 * SUM(V.Horas_Absentismo)
        / NULLIF(SUM(V.Horas_Programadas), 0)
        AS DECIMAL(7,2)
    ) AS Tasa_Ausencia_Total
FROM dbo.vw_Asistencia_Diaria AS V
INNER JOIN dbo.Historial_Laboral AS H
    ON V.ID_Historial = H.ID_Historial
INNER JOIN dbo.Instalaciones AS I
    ON H.ID_Instalacion = I.ID_Instalacion
INNER JOIN dbo.Regiones AS R
    ON I.ID_Region = R.ID_Region
WHERE V.Fecha >= '20240101'
  AND V.Fecha < '20270101'
GROUP BY R.ID_Region, R.Nombre_Region
ORDER BY Tasa_Ausencia_Total DESC;

-- Incorporación de la jornada laboral
-- Consultar modalidades de jornada laboral
SELECT *
FROM dbo.Jornadas
ORDER BY ID_Jornada;

-- Validar la integración de jornadas
-- Validación de la dimensión jornada laboral
SELECT
    COUNT(*) AS Total_Registros,
    COUNT(DISTINCT V.ID_Turno) AS Turnos_Unicos,
    COUNT(CASE
        WHEN J.ID_Jornada IS NULL THEN 1
    END) AS Registros_Sin_Jornada,
    COUNT(DISTINCT J.ID_Jornada) AS Jornadas_Distintas,
    SUM(V.Horas_Programadas) AS Horas_Programadas,
    SUM(V.Horas_Absentismo) AS Horas_Absentismo
FROM dbo.vw_Asistencia_Diaria AS V
LEFT JOIN dbo.Historial_Laboral AS H
    ON V.ID_Historial = H.ID_Historial
LEFT JOIN dbo.Jornadas AS J
    ON H.ID_Jornada = J.ID_Jornada
WHERE V.Fecha >= '20240101'
  AND V.Fecha < '20270101';

-- Exploración del absentismo por jornada
-- Análisis de absentismo por modalidad de jornada
SELECT
    J.Codigo_PHT,
    J.Tipo_Jornada,
    COUNT(DISTINCT CASE
        WHEN V.Horas_Programadas > 0
        THEN V.ID_Colaborador
    END) AS Colaboradores,
    SUM(V.Horas_Programadas) AS Horas_Programadas,
    SUM(V.Horas_Absentismo) AS Horas_Absentismo,
    CAST(
        100.0 * SUM(V.Horas_Absentismo)
        / NULLIF(SUM(V.Horas_Programadas), 0)
        AS DECIMAL(7,2)
    ) AS Tasa_Ausencia_Total,
    SUM(CASE
        WHEN V.Fecha < J.Fecha_Desde
          OR V.Fecha > J.Fecha_Hasta
        THEN 1 ELSE 0
    END) AS Inconsistencias_Vigencia
FROM dbo.vw_Asistencia_Diaria AS V
INNER JOIN dbo.Historial_Laboral AS H
    ON V.ID_Historial = H.ID_Historial
INNER JOIN dbo.Jornadas AS J
    ON H.ID_Jornada = J.ID_Jornada
WHERE V.Fecha >= '20240101'
  AND V.Fecha < '20270101'
GROUP BY
    J.Codigo_PHT,
    J.Tipo_Jornada
ORDER BY
    J.Codigo_PHT,
    J.Tipo_Jornada;

-- Incorporación de la dimensión contractual
-- Revisar estructura contractual
EXEC sp_help 'dbo.Contratos';

-- Revisar catálogo de tipos de contrato
SELECT *
FROM dbo.Tipos_Contrato;

-- Dimensión contractual
-- Validación de la dimensión contractual
SELECT
    COUNT(*) AS Total_Registros,
    COUNT(DISTINCT V.ID_Turno) AS Turnos_Unicos,
    COUNT(CASE
        WHEN C.ID_Contrato IS NULL
          OR C.ID_Colaborador <> V.ID_Colaborador
          OR V.Fecha < C.Fecha_Ingreso
          OR V.Fecha > C.Fecha_Termino_Efectivo
        THEN 1
    END) AS Inconsistencias_Contrato,
    COUNT(CASE
        WHEN TC.ID_Tipo_Contrato IS NULL THEN 1
    END) AS Registros_Sin_Tipo_Contrato,
    SUM(V.Horas_Programadas) AS Horas_Programadas,
    SUM(V.Horas_Absentismo) AS Horas_Absentismo
FROM dbo.vw_Asistencia_Diaria AS V
LEFT JOIN dbo.Contratos AS C
    ON V.ID_Contrato = C.ID_Contrato
LEFT JOIN dbo.Tipos_Contrato AS TC
    ON C.ID_Tipo_Contrato = TC.ID_Tipo_Contrato
WHERE V.Fecha >= '20240101'
  AND V.Fecha < '20270101';

-- Clasificación por antigüedad contractual
-- Clasificación de antigüedad a la fecha de la jornada
;WITH Antiguedad_Diaria AS (
    SELECT
        V.ID_Colaborador,
        V.Fecha,
        V.Horas_Programadas,
        V.Horas_Absentismo,
        CASE
            WHEN V.Fecha < DATEADD(YEAR, 1, C.Fecha_Ingreso)
                THEN '1. Menos de 1 año'
            WHEN V.Fecha < DATEADD(YEAR, 2, C.Fecha_Ingreso)
                THEN '2. De 1 a menos de 2 años'
            WHEN V.Fecha < DATEADD(YEAR, 3, C.Fecha_Ingreso)
                THEN '3. De 2 a menos de 3 años'
            WHEN V.Fecha < DATEADD(YEAR, 5, C.Fecha_Ingreso)
                THEN '4. De 3 a menos de 5 años'
            ELSE '5. 5 años o más'
        END AS Tramo_Antiguedad
    FROM dbo.vw_Asistencia_Diaria AS V
    INNER JOIN dbo.Contratos AS C
        ON V.ID_Contrato = C.ID_Contrato
    WHERE V.Fecha >= '20240101'
      AND V.Fecha < '20270101'
)
SELECT
    Tramo_Antiguedad,
    COUNT(DISTINCT CASE
        WHEN Horas_Programadas > 0
        THEN ID_Colaborador
    END) AS Colaboradores,
    SUM(Horas_Programadas) AS Horas_Programadas,
    SUM(Horas_Absentismo) AS Horas_Absentismo,
    CAST(
        100.0 * SUM(Horas_Absentismo)
        / NULLIF(SUM(Horas_Programadas), 0)
        AS DECIMAL(7,2)
    ) AS Tasa_Ausencia_Total
FROM Antiguedad_Diaria
GROUP BY Tramo_Antiguedad
ORDER BY Tramo_Antiguedad;

-- Construcción de la vista analítica
-- Creación de la vista analítica de absentismo
GO

CREATE VIEW dbo.vw_Absentismo_Analitico
AS

SELECT
    -- Identificadores
    V.ID_Turno,
    V.ID_Contrato,
    V.ID_Colaborador,
    V.ID_Historial,
    V.ID_Patron,

    -- Dimensión temporal
    V.Fecha,
    CAL.Anio,
    CAL.Mes,
    CAL.Nombre_Mes,
    CAL.Trimestre,
    CAL.Dia_Semana,
    CAL.Nombre_Dia,

    -- Dimensión organizacional
    R.ID_Region,
    R.Nombre_Region,
    I.ID_Instalacion,
    I.Nombre_Instalacion,
    D.ID_Departamento,
    D.Nombre_Departamento,
    CA.ID_Cargo,
    CA.Nombre_Cargo,
    CA.Nivel_Cargo,

    -- Dimensión jornada laboral
    J.ID_Jornada,
    J.Codigo_PHT,
    J.Tipo_Jornada,
    J.Horas_Semanales,

    -- Dimensión contractual
    C.ID_Tipo_Contrato,
    C.Fecha_Ingreso,

    DATEDIFF(DAY, C.Fecha_Ingreso, V.Fecha)
        AS Antiguedad_Dias,

    CASE
        WHEN V.Fecha < DATEADD(YEAR, 1, C.Fecha_Ingreso)
            THEN '1. Menos de 1 año'
        WHEN V.Fecha < DATEADD(YEAR, 2, C.Fecha_Ingreso)
            THEN '2. De 1 a menos de 2 años'
        WHEN V.Fecha < DATEADD(YEAR, 3, C.Fecha_Ingreso)
            THEN '3. De 2 a menos de 3 años'
        WHEN V.Fecha < DATEADD(YEAR, 5, C.Fecha_Ingreso)
            THEN '4. De 3 a menos de 5 años'
        ELSE '5. 5 años o más'
    END AS Tramo_Antiguedad,

    -- Dimensión absentismo
    V.ID_Absentismo,
    V.ID_Tipo_Absentismo,
    V.Codigo_Absentismo,
    TA.Nombre_Absentismo,
    TA.Categoria_Absentismo,
    A.Fecha_Inicio AS Fecha_Inicio_Absentismo,
    A.Fecha_Fin AS Fecha_Fin_Absentismo,
    A.ID_Solicitud_Vacaciones,
    A.ID_Tipo_Permiso_Legal,
    A.Es_Planificado,
    A.Origen_Registro,

    CASE
        WHEN V.ID_Absentismo IS NULL THEN 'Sin absentismo'
        WHEN A.Es_Planificado = 1 THEN 'Planificado'
        WHEN A.Es_Planificado = 0 THEN 'No planificado'
        ELSE 'Sin clasificar'
    END AS Clasificacion_Planificacion,

    -- Programación y asistencia
    V.Es_Descanso,
    V.Es_Feriado_No_Trabajado,
    V.Horas_Programadas,
    V.Horas_Absentismo,
    V.Horas_Presencia_Simulada,
    V.Estado_Asistencia,

    -- Variables analíticas adicionales
    CASE
        WHEN V.Horas_Programadas > 0 THEN 1
        ELSE 0
    END AS Jornada_Programada,

    CASE
        WHEN V.Horas_Absentismo > 0 THEN 1
        ELSE 0
    END AS Jornada_Afectada,

    CASE
        WHEN V.Codigo_Absentismo = 'VAC'
            THEN V.Horas_Absentismo
        ELSE 0
    END AS Horas_Vacaciones,

    CASE
        WHEN V.Codigo_Absentismo <> 'VAC'
            THEN V.Horas_Absentismo
        ELSE 0
    END AS Horas_Absentismo_Sin_Vacaciones,

    CASE
        WHEN A.Es_Planificado = 1
            THEN V.Horas_Absentismo
        ELSE 0
    END AS Horas_Absentismo_Planificado,

    CASE
        WHEN A.Es_Planificado = 0
            THEN V.Horas_Absentismo
        ELSE 0
    END AS Horas_Absentismo_No_Planificado

FROM dbo.vw_Asistencia_Diaria AS V

INNER JOIN dbo.Historial_Laboral AS H
    ON V.ID_Historial = H.ID_Historial

INNER JOIN dbo.Contratos AS C
    ON V.ID_Contrato = C.ID_Contrato

INNER JOIN dbo.Instalaciones AS I
    ON H.ID_Instalacion = I.ID_Instalacion

INNER JOIN dbo.Regiones AS R
    ON I.ID_Region = R.ID_Region

INNER JOIN dbo.Cargos AS CA
    ON H.ID_Cargo = CA.ID_Cargo

INNER JOIN dbo.Departamentos AS D
    ON CA.ID_Departamento = D.ID_Departamento

INNER JOIN dbo.Jornadas AS J
    ON H.ID_Jornada = J.ID_Jornada

INNER JOIN dbo.Calendario AS CAL
    ON V.Fecha = CAL.Fecha

LEFT JOIN dbo.Absentismos AS A
    ON V.ID_Absentismo = A.ID_Absentismo

LEFT JOIN dbo.Tipos_Absentismo AS TA
    ON V.ID_Tipo_Absentismo = TA.ID_Tipo_Absentismo

WHERE V.Fecha >= '20240101'
  AND V.Fecha < '20270101';

GO

-- Validación inicial de la vista analítica
SELECT
    COUNT(*) AS Total_Registros,
    COUNT(DISTINCT ID_Turno) AS Turnos_Unicos,
    SUM(Horas_Programadas) AS Horas_Programadas,
    SUM(Horas_Absentismo) AS Horas_Absentismo,
    SUM(Horas_Vacaciones) AS Horas_Vacaciones,
    SUM(Horas_Absentismo_Sin_Vacaciones)
        AS Horas_Sin_Vacaciones,
    SUM(Horas_Absentismo_Planificado)
        AS Horas_Planificadas,
    SUM(Horas_Absentismo_No_Planificado)
        AS Horas_No_Planificadas
FROM dbo.vw_Absentismo_Analitico;

-- Validación final de variables analíticas
SELECT *
FROM dbo.vw_Absentismo_Analitico
WHERE Horas_Absentismo <>
      (Horas_Vacaciones + Horas_Absentismo_Sin_Vacaciones)

   OR Horas_Absentismo <>
      (Horas_Absentismo_Planificado
       + Horas_Absentismo_No_Planificado)

   OR Jornada_Afectada > Jornada_Programada

   OR (
       Horas_Absentismo > 0
       AND (
           ID_Absentismo IS NULL
           OR Codigo_Absentismo IS NULL
           OR Es_Planificado IS NULL
       )
   );

-- Análisis de las preguntas de negocio
-- P1. Evolución anual del absentismo
SELECT
    Anio,
    SUM(Horas_Programadas) AS Horas_Programadas,
    SUM(Horas_Absentismo) AS Horas_Absentismo,
    SUM(Horas_Vacaciones) AS Horas_Vacaciones,
    SUM(Horas_Absentismo_Sin_Vacaciones)
        AS Horas_Sin_Vacaciones,

    CAST(
        100.0 * SUM(Horas_Absentismo)
        / NULLIF(SUM(Horas_Programadas), 0)
        AS DECIMAL(7,2)
    ) AS Tasa_Ausencia_Total,

    CAST(
        100.0 * SUM(Horas_Absentismo_Sin_Vacaciones)
        / NULLIF(SUM(Horas_Programadas), 0)
        AS DECIMAL(7,2)
    ) AS Tasa_Absentismo_Sin_Vacaciones,

    CAST(
        100.0 * SUM(Horas_Absentismo_No_Planificado)
        / NULLIF(SUM(Horas_Programadas), 0)
        AS DECIMAL(7,2)
    ) AS Tasa_Ausencia_No_Planificada

FROM dbo.vw_Absentismo_Analitico
GROUP BY Anio
ORDER BY Anio;

-- Variación interanual mediante LAG()
-- P1. Variación interanual del absentismo
;WITH Tasas_Anuales AS (
    SELECT
        Anio,

        100.0 * SUM(Horas_Absentismo)
        / NULLIF(SUM(Horas_Programadas), 0)
            AS Tasa_Total,

        100.0 * SUM(Horas_Absentismo_Sin_Vacaciones)
        / NULLIF(SUM(Horas_Programadas), 0)
            AS Tasa_Sin_Vacaciones,

        100.0 * SUM(Horas_Absentismo_No_Planificado)
        / NULLIF(SUM(Horas_Programadas), 0)
            AS Tasa_No_Planificada

    FROM dbo.vw_Absentismo_Analitico
    GROUP BY Anio
),
Comparacion_Anual AS (
    SELECT
        *,
        LAG(Tasa_Total) OVER (ORDER BY Anio)
            AS Tasa_Total_Anterior,

        LAG(Tasa_Sin_Vacaciones) OVER (ORDER BY Anio)
            AS Tasa_Sin_Vacaciones_Anterior,

        LAG(Tasa_No_Planificada) OVER (ORDER BY Anio)
            AS Tasa_No_Planificada_Anterior

    FROM Tasas_Anuales
)
SELECT
    Anio,

    CAST(Tasa_Total AS DECIMAL(7,2))
        AS Tasa_Ausencia_Total,

    CAST(Tasa_Total - Tasa_Total_Anterior
        AS DECIMAL(7,2))
        AS Variacion_Total_PP,

    CAST(
        100.0 * (Tasa_Total - Tasa_Total_Anterior)
        / NULLIF(Tasa_Total_Anterior, 0)
        AS DECIMAL(7,2)
    ) AS Variacion_Interanual_Pct,

    CAST(Tasa_Sin_Vacaciones AS DECIMAL(7,2))
        AS Tasa_Sin_Vacaciones,

    CAST(Tasa_Sin_Vacaciones
        - Tasa_Sin_Vacaciones_Anterior
        AS DECIMAL(7,2))
        AS Variacion_Sin_Vacaciones_PP,

    CAST(Tasa_No_Planificada AS DECIMAL(7,2))
        AS Tasa_No_Planificada,

    CAST(Tasa_No_Planificada
        - Tasa_No_Planificada_Anterior
        AS DECIMAL(7,2))
        AS Variacion_No_Planificada_PP

FROM Comparacion_Anual
ORDER BY Anio;

-- Temporalidad y estacionalidad
-- P2. Evolución mensual del absentismo
SELECT
    Anio,
    Mes,
    Nombre_Mes,

    SUM(Horas_Programadas) AS Horas_Programadas,
    SUM(Horas_Absentismo) AS Horas_Absentismo,
    SUM(Jornada_Afectada) AS Jornadas_Afectadas,

    CAST(
        100.0 * SUM(Horas_Absentismo)
        / NULLIF(SUM(Horas_Programadas), 0)
        AS DECIMAL(7,2)
    ) AS Tasa_Total,

    CAST(
        100.0 * SUM(Horas_Vacaciones)
        / NULLIF(SUM(Horas_Programadas), 0)
        AS DECIMAL(7,2)
    ) AS Tasa_Vacaciones,

    CAST(
        100.0 * SUM(Horas_Absentismo_Sin_Vacaciones)
        / NULLIF(SUM(Horas_Programadas), 0)
        AS DECIMAL(7,2)
    ) AS Tasa_Sin_Vacaciones,

    CAST(
        100.0 * SUM(Horas_Absentismo_No_Planificado)
        / NULLIF(SUM(Horas_Programadas), 0)
        AS DECIMAL(7,2)
    ) AS Tasa_No_Planificada

FROM dbo.vw_Absentismo_Analitico
GROUP BY Anio, Mes, Nombre_Mes
ORDER BY Anio, Mes;

-- Identificación de patrones históricos mensuales
-- P2. Comparación histórica mensual
;WITH Tasas_Mensuales AS (
    SELECT
        Anio,
        Mes,
        Nombre_Mes,

        100.0 * SUM(Horas_Absentismo)
        / NULLIF(SUM(Horas_Programadas), 0)
            AS Tasa_Total,

        100.0 * SUM(Horas_Vacaciones)
        / NULLIF(SUM(Horas_Programadas), 0)
            AS Tasa_Vacaciones,

        100.0 * SUM(Horas_Absentismo_No_Planificado)
        / NULLIF(SUM(Horas_Programadas), 0)
            AS Tasa_No_Planificada

    FROM dbo.vw_Absentismo_Analitico
    GROUP BY Anio, Mes, Nombre_Mes
)
SELECT
    Mes,
    Nombre_Mes,

    CAST(MAX(CASE WHEN Anio = 2024
        THEN Tasa_No_Planificada END)
        AS DECIMAL(7,2)) AS Tasa_2024,

    CAST(MAX(CASE WHEN Anio = 2025
        THEN Tasa_No_Planificada END)
        AS DECIMAL(7,2)) AS Tasa_2025,

    CAST(MAX(CASE WHEN Anio = 2026
        THEN Tasa_No_Planificada END)
        AS DECIMAL(7,2)) AS Tasa_2026,

    CAST(AVG(Tasa_Total)
        AS DECIMAL(7,2)) AS Promedio_Total,

    CAST(AVG(Tasa_Vacaciones)
        AS DECIMAL(7,2)) AS Promedio_Vacaciones,

    CAST(AVG(Tasa_No_Planificada)
        AS DECIMAL(7,2)) AS Promedio_No_Planificado

FROM Tasas_Mensuales
GROUP BY Mes, Nombre_Mes
ORDER BY Mes;

-- Análisis por día de la semana
-- P2. Análisis por día de la semana
SELECT
    Dia_Semana,
    Nombre_Dia,

    SUM(Jornada_Programada) AS Jornadas_Programadas,
    SUM(Jornada_Afectada) AS Jornadas_Afectadas,
    SUM(Horas_Programadas) AS Horas_Programadas,
    SUM(Horas_Absentismo) AS Horas_Absentismo,

    CAST(
        100.0 * SUM(Horas_Absentismo)
        / NULLIF(SUM(Horas_Programadas), 0)
        AS DECIMAL(7,2)
    ) AS Tasa_Total,

    CAST(
        100.0 * SUM(Horas_Absentismo_No_Planificado)
        / NULLIF(SUM(Horas_Programadas), 0)
        AS DECIMAL(7,2)
    ) AS Tasa_No_Planificada,

    CAST(
        100.0 * SUM(CASE
            WHEN Codigo_Absentismo = 'AI'
                THEN Horas_Absentismo
            ELSE 0
        END)
        / NULLIF(SUM(Horas_Programadas), 0)
        AS DECIMAL(7,2)
    ) AS Tasa_Ausencia_Injustificada

FROM dbo.vw_Absentismo_Analitico
GROUP BY Dia_Semana, Nombre_Dia
ORDER BY Dia_Semana;

-- Análisis por temporadas operativas
-- P2. Análisis por temporada operativa
;WITH Temporadas AS (
    SELECT
        Anio,
        Horas_Programadas,
        Horas_Absentismo,
        Horas_Absentismo_No_Planificado,

        CASE
            WHEN Mes IN (1, 2, 9, 11, 12)
                THEN 'Alta demanda'
            WHEN Mes IN (7, 8)
                THEN 'Transición'
            ELSE 'Baja demanda'
        END AS Temporada

    FROM dbo.vw_Absentismo_Analitico
)
SELECT
    Temporada,
    SUM(Horas_Programadas) AS Horas_Programadas,
    SUM(Horas_Absentismo) AS Horas_Absentismo,

    CAST(
        100.0 * SUM(Horas_Absentismo)
        / NULLIF(SUM(Horas_Programadas), 0)
        AS DECIMAL(7,2)
    ) AS Tasa_Total,

    CAST(
        100.0 * SUM(Horas_Absentismo_No_Planificado)
        / NULLIF(SUM(Horas_Programadas), 0)
        AS DECIMAL(7,2)
    ) AS Tasa_No_Planificada

FROM Temporadas
GROUP BY Temporada
ORDER BY Tasa_Total DESC;

-- Distribución organizacional
-- Análisis organizacional multinivel
-- P3. Distribución organizacional multinivel
SELECT
    CASE
        WHEN GROUPING(ID_Instalacion) = 0
            THEN 'Instalacion'
        WHEN GROUPING(ID_Region) = 0
            THEN 'Region'
        ELSE 'Departamento'
    END AS Nivel_Analisis,

    CASE
        WHEN GROUPING(ID_Instalacion) = 0
            THEN Nombre_Instalacion
        WHEN GROUPING(ID_Region) = 0
            THEN Nombre_Region
        ELSE Nombre_Departamento
    END AS Unidad_Analisis,

    Nombre_Region,

    COUNT(DISTINCT CASE
        WHEN Horas_Programadas > 0
        THEN ID_Colaborador
    END) AS Colaboradores,

    SUM(Horas_Programadas) AS Horas_Programadas,
    SUM(Horas_Absentismo) AS Horas_Absentismo,

    CAST(
        100.0 * SUM(Horas_Absentismo)
        / NULLIF(SUM(Horas_Programadas), 0)
        AS DECIMAL(7,2)
    ) AS Tasa_Total,

    CAST(
        100.0 * SUM(Horas_Absentismo_Sin_Vacaciones)
        / NULLIF(SUM(Horas_Programadas), 0)
        AS DECIMAL(7,2)
    ) AS Tasa_Sin_Vacaciones,

    CAST(
        100.0 * SUM(Horas_Absentismo_No_Planificado)
        / NULLIF(SUM(Horas_Programadas), 0)
        AS DECIMAL(7,2)
    ) AS Tasa_No_Planificada

FROM dbo.vw_Absentismo_Analitico

GROUP BY GROUPING SETS (
    (ID_Region, Nombre_Region),
    (ID_Region, Nombre_Region,
     ID_Instalacion, Nombre_Instalacion),
    (ID_Departamento, Nombre_Departamento)
)

ORDER BY Nivel_Analisis, Tasa_No_Planificada DESC;

-- Características laborales
-- Análisis multidimensional de características laborales
-- P4. Absentismo según características laborales
SELECT
    CASE
        WHEN GROUPING(Codigo_PHT) = 0
            THEN 'Jornada laboral'
        WHEN GROUPING(Nivel_Cargo) = 0
            THEN 'Nivel de cargo'
        WHEN GROUPING(ID_Tipo_Contrato) = 0
            THEN 'Tipo de contrato'
        ELSE 'Antiguedad'
    END AS Dimension,

    CASE
        WHEN GROUPING(Codigo_PHT) = 0
            THEN CONCAT(Codigo_PHT, ' - ', Tipo_Jornada)
        WHEN GROUPING(Nivel_Cargo) = 0
            THEN Nivel_Cargo
        WHEN GROUPING(ID_Tipo_Contrato) = 0
            THEN CONCAT('Contrato ID ', ID_Tipo_Contrato)
        ELSE Tramo_Antiguedad
    END AS Segmento,

    COUNT(DISTINCT CASE
        WHEN Jornada_Programada = 1
        THEN ID_Colaborador
    END) AS Colaboradores,

    COUNT(DISTINCT CASE
        WHEN Jornada_Afectada = 1
        THEN ID_Colaborador
    END) AS Colaboradores_Afectados,

    SUM(Horas_Programadas) AS Horas_Programadas,

    CAST(
        100.0 * SUM(Horas_Absentismo)
        / NULLIF(SUM(Horas_Programadas), 0)
        AS DECIMAL(7,2)
    ) AS Tasa_Total,

    CAST(
        100.0 * SUM(Horas_Absentismo_Sin_Vacaciones)
        / NULLIF(SUM(Horas_Programadas), 0)
        AS DECIMAL(7,2)
    ) AS Tasa_Sin_Vacaciones,

    CAST(
        100.0 * SUM(Horas_Absentismo_No_Planificado)
        / NULLIF(SUM(Horas_Programadas), 0)
        AS DECIMAL(7,2)
    ) AS Tasa_No_Planificada,

    CAST(
        100.0 * COUNT(DISTINCT CASE
            WHEN Jornada_Afectada = 1
            THEN ID_Colaborador
        END)
        / NULLIF(COUNT(DISTINCT CASE
            WHEN Jornada_Programada = 1
            THEN ID_Colaborador
        END), 0)
        AS DECIMAL(7,2)
    ) AS Incidencia_Absentismo

FROM dbo.vw_Absentismo_Analitico

GROUP BY GROUPING SETS (
    (Codigo_PHT, Tipo_Jornada),
    (Nivel_Cargo),
    (ID_Tipo_Contrato),
    (Tramo_Antiguedad)
)

ORDER BY Dimension, Segmento;

SELECT *
FROM dbo.Tipos_Contrato;

-- Características laborales
-- P4. Comparación según tipo de contrato
SELECT
    TC.Nombre_Tipo_Contrato,
    COUNT(DISTINCT V.ID_Colaborador) AS Colaboradores,
    SUM(V.Horas_Programadas) AS Horas_Programadas,

    CAST(
        100.0 * SUM(V.Horas_Absentismo)
        / NULLIF(SUM(V.Horas_Programadas), 0)
        AS DECIMAL(7,2)
    ) AS Tasa_Total,

    CAST(
        100.0 * SUM(V.Horas_Absentismo_Sin_Vacaciones)
        / NULLIF(SUM(V.Horas_Programadas), 0)
        AS DECIMAL(7,2)
    ) AS Tasa_Sin_Vacaciones,

    CAST(
        100.0 * SUM(V.Horas_Absentismo_No_Planificado)
        / NULLIF(SUM(V.Horas_Programadas), 0)
        AS DECIMAL(7,2)
    ) AS Tasa_No_Planificada

FROM dbo.vw_Absentismo_Analitico AS V
INNER JOIN dbo.Tipos_Contrato AS TC
    ON V.ID_Tipo_Contrato = TC.ID_Tipo_Contrato
GROUP BY
    TC.ID_Tipo_Contrato,
    TC.Nombre_Tipo_Contrato;

-- Composición del absentismo
-- P5. Composición, frecuencia y duración
;WITH Composicion AS (
    SELECT
        ID_Tipo_Absentismo,
        Codigo_Absentismo,
        Nombre_Absentismo,
        COUNT(DISTINCT ID_Absentismo) AS Eventos_Observados,
        COUNT(DISTINCT ID_Colaborador) AS Colaboradores_Afectados,
        SUM(Jornada_Afectada) AS Jornadas_Afectadas,
        SUM(Horas_Absentismo) AS Horas_Absentismo
    FROM dbo.vw_Absentismo_Analitico
    WHERE Horas_Absentismo > 0
    GROUP BY
        ID_Tipo_Absentismo,
        Codigo_Absentismo,
        Nombre_Absentismo
),
Eventos_Iniciados AS (
    SELECT
        ID_Tipo_Absentismo,
        COUNT(*) AS Eventos_Iniciados
    FROM dbo.Absentismos
    WHERE Fecha_Inicio >= '20240101'
      AND Fecha_Inicio < '20270101'
    GROUP BY ID_Tipo_Absentismo
),
Poblacion AS (
    SELECT
        COUNT(DISTINCT ID_Colaborador) AS Poblacion_Total
    FROM dbo.vw_Absentismo_Analitico
    WHERE Jornada_Programada = 1
)
SELECT
    C.Codigo_Absentismo,
    C.Nombre_Absentismo,
    C.Eventos_Observados,
    COALESCE(E.Eventos_Iniciados, 0) AS Eventos_Iniciados,
    C.Colaboradores_Afectados,
    C.Jornadas_Afectadas,
    C.Horas_Absentismo,

    CAST(
        100.0 * COALESCE(E.Eventos_Iniciados, 0)
        / NULLIF(P.Poblacion_Total, 0)
        AS DECIMAL(10,2)
    ) AS Frecuencia_Por_100,

    CAST(
        1.0 * C.Jornadas_Afectadas
        / NULLIF(C.Eventos_Observados, 0)
        AS DECIMAL(10,2)
    ) AS Duracion_Promedio_Jornadas,

    CAST(
        100.0 * C.Horas_Absentismo
        / NULLIF(SUM(C.Horas_Absentismo) OVER (), 0)
        AS DECIMAL(7,2)
    ) AS Participacion_Horas_Pct

FROM Composicion AS C
LEFT JOIN Eventos_Iniciados AS E
    ON C.ID_Tipo_Absentismo = E.ID_Tipo_Absentismo
CROSS JOIN Poblacion AS P
ORDER BY C.Horas_Absentismo DESC;

-- Planificación del absentismo
-- P6. Evolución anual de ausencias planificadas
SELECT
    Anio,

    SUM(Horas_Absentismo) AS Horas_Absentismo,

    SUM(Horas_Absentismo_Planificado)
        AS Horas_Planificadas,

    SUM(Horas_Absentismo_No_Planificado)
        AS Horas_No_Planificadas,

    CAST(
        100.0 * SUM(Horas_Absentismo_Planificado)
        / NULLIF(SUM(Horas_Absentismo), 0)
        AS DECIMAL(7,2)
    ) AS Participacion_Planificada,

    CAST(
        100.0 * SUM(Horas_Absentismo_No_Planificado)
        / NULLIF(SUM(Horas_Absentismo), 0)
        AS DECIMAL(7,2)
    ) AS Participacion_No_Planificada,

    CAST(
        100.0 * SUM(Horas_Absentismo_No_Planificado)
        / NULLIF(SUM(Horas_Programadas), 0)
        AS DECIMAL(7,2)
    ) AS Tasa_No_Planificada

FROM dbo.vw_Absentismo_Analitico
GROUP BY Anio
ORDER BY Anio;

-- Planificación de las solicitudes de vacaciones
-- P6. Planificación de solicitudes de vacaciones
SELECT
    YEAR(Fecha_Inicio) AS Anio,
    COUNT(*) AS Total_Solicitudes,

    SUM(CASE
        WHEN Es_Planificado = 1 THEN 1
        ELSE 0
    END) AS Solicitudes_Planificadas,

    SUM(CASE
        WHEN Es_Planificado = 0 THEN 1
        ELSE 0
    END) AS Solicitudes_No_Planificadas,

    SUM(Dias_Habiles_Solicitados)
        AS Dias_Habiles_Solicitados,

    CAST(
        100.0 * SUM(CASE
            WHEN Es_Planificado = 1 THEN 1
            ELSE 0
        END)
        / NULLIF(COUNT(*), 0)
        AS DECIMAL(7,2)
    ) AS Porcentaje_Planificadas,

    CAST(
        100.0 * SUM(CASE
            WHEN Es_Planificado = 0 THEN 1
            ELSE 0
        END)
        / NULLIF(COUNT(*), 0)
        AS DECIMAL(7,2)
    ) AS Porcentaje_No_Planificadas

FROM dbo.Solicitudes_Vacaciones
WHERE Fecha_Inicio >= '20240101'
  AND Fecha_Inicio < '20270101'
GROUP BY YEAR(Fecha_Inicio)
ORDER BY Anio;

-- Anticipación y priorización
-- P7. Identificación de patrones recurrentes
;WITH Mensual_Instalacion AS (
    SELECT
        Anio,
        Mes,
        Nombre_Mes,
        ID_Instalacion,
        Nombre_Instalacion,
        Nombre_Region,

        SUM(Horas_Programadas)
            AS Horas_Programadas,

        SUM(Horas_Absentismo_No_Planificado)
            AS Horas_No_Planificadas,

        100.0 * SUM(Horas_Absentismo_No_Planificado)
        / NULLIF(SUM(Horas_Programadas), 0)
            AS Tasa_Instalacion

    FROM dbo.vw_Absentismo_Analitico
    GROUP BY
        Anio,
        Mes,
        Nombre_Mes,
        ID_Instalacion,
        Nombre_Instalacion,
        Nombre_Region
    HAVING SUM(Horas_Programadas) > 0
),
Referencia_Mensual AS (
    SELECT
        Anio,
        Mes,

        100.0 * SUM(Horas_No_Planificadas)
        / NULLIF(SUM(Horas_Programadas), 0)
            AS Tasa_Empresa

    FROM Mensual_Instalacion
    GROUP BY Anio, Mes
),
Comparacion AS (
    SELECT
        M.*,
        R.Tasa_Empresa,

        M.Tasa_Instalacion - R.Tasa_Empresa
            AS Brecha_PP,

        CASE
            WHEN M.Tasa_Instalacion > R.Tasa_Empresa
                THEN 1
            ELSE 0
        END AS Sobre_Referencia

    FROM Mensual_Instalacion AS M
    INNER JOIN Referencia_Mensual AS R
        ON M.Anio = R.Anio
       AND M.Mes = R.Mes
)
SELECT TOP (15)
    Nombre_Region,
    Nombre_Instalacion,
    Mes,
    Nombre_Mes,

    COUNT(*) AS Anios_Analizados,
    SUM(Sobre_Referencia) AS Anios_Sobre_Referencia,

    SUM(Horas_Programadas) AS Horas_Programadas,
    SUM(Horas_No_Planificadas) AS Horas_No_Planificadas,

    CAST(AVG(Tasa_Instalacion)
        AS DECIMAL(7,2)) AS Tasa_Promedio_Instalacion,

    CAST(AVG(Tasa_Empresa)
        AS DECIMAL(7,2)) AS Tasa_Promedio_Empresa,

    CAST(AVG(Brecha_PP)
        AS DECIMAL(7,2)) AS Brecha_Promedio_PP

FROM Comparacion

GROUP BY
    ID_Instalacion,
    Nombre_Instalacion,
    Nombre_Region,
    Mes,
    Nombre_Mes

HAVING COUNT(*) = 3
   AND SUM(Sobre_Referencia) >= 2

ORDER BY
    Anios_Sobre_Referencia DESC,
    Brecha_Promedio_PP DESC,
    Horas_No_Planificadas DESC;