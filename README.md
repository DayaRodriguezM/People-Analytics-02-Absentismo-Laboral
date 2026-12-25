
# People Analytics | Análisis de Absentismo Laboral

![SQL Server](https://img.shields.io/badge/SQL%20Server-CC2927?style=flat&logo=microsoftsqlserver&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-F2C811?style=flat&logo=powerbi&logoColor=black)
![DAX](https://img.shields.io/badge/DAX-Data%20Analysis-blue)
![People Analytics](https://img.shields.io/badge/People%20Analytics-HR%20Analytics-teal)

## 📌 Contexto del proyecto

La gestión del absentismo laboral representa un desafío para las áreas de Recursos Humanos y Operaciones, especialmente en organizaciones con múltiples instalaciones, jornadas contractuales y necesidades de cobertura.

Contar con información consolidada y confiable permite comprender las causas de las ausencias, identificar patrones y anticipar necesidades de planificación.

Este proyecto desarrolla una solución de People Analytics mediante SQL Server y Power BI, utilizando datos sintéticos de una empresa ficticia del sector retail y servicios en Chile durante el período 2024–2026.

Corresponde a la segunda etapa de una suite de People Analytics, dando continuidad al proyecto de Dotación, Rotación y Antigüedad.

## 🎯 Objetivo

Analizar el comportamiento del absentismo laboral e identificar oportunidades de mejora en la gestión y planificación de los recursos humanos, mediante indicadores que faciliten la toma de decisiones.

### Preguntas de negocio

- ¿Cómo evoluciona el absentismo laboral a través del tiempo?
- ¿Qué diferencias existen entre las ausencias planificadas y no planificadas?
- ¿Cuáles son los principales motivos, frecuencia y duración de las ausencias?
- ¿Qué regiones, instalaciones y jornadas presentan mayores tasas de absentismo?
- ¿Qué patrones pueden apoyar la planificación y priorización de acciones?

## 📊 Alcance del análisis

| Característica | Descripción |
|---|---|
| Período | 2024–2026 |
| Colaboradores únicos | 749 |
| Regiones | 5 |
| Jornadas contractuales | FT, PT30 y PT20 |
| Horas programadas | 2.171.868,40 |
| Eventos de absentismo | 3.210 |
| Granularidad | Contrato y fecha |
| Fuente | Base de datos relacional SQL Server |

Los datos fueron generados mediante reglas de negocio que simulan diferentes escenarios laborales y operacionales. No corresponden a trabajadores ni empresas reales.

## 📈 Resultados principales

| Indicador | Resultado 2024–2026 |
|---|---:|
| Tasa de absentismo total | 6,46% |
| Tasa de absentismo sin vacaciones | 3,16% |
| Tasa de absentismo no planificado | 3,10% |
| Tasa de presencia simulada | 93,54% |
| Horas de absentismo | 140.309 |
| Horas de absentismo no planificado | 67.353,80 |
| Eventos de absentismo | 3.210 |
| Trabajadores afectados | 601 |
| Horas promedio por evento | 43,71 |
| Eventos por trabajador afectado | 5,34 |
| Participación de vacaciones | 52,71% |

## 🔍 Insights estratégicos y recomendaciones

### 1. Diferenciar las vacaciones mejora la interpretación del absentismo

**Hallazgo**

La tasa de absentismo general alcanzó un 6,46%, mientras que la tasa sin vacaciones fue del 3,16%. Las vacaciones representan el 52,71% de las horas de ausencia registradas.

**Interpretación**

El absentismo global, considerado de forma aislada, puede generar una percepción incompleta de la disponibilidad laboral, debido a que incluye períodos de descanso que forman parte de los derechos de los trabajadores.

**Recomendación**

Implementar indicadores diferenciados que permitan a Recursos Humanos distinguir las vacaciones de otras causas de absentismo, facilitando una interpretación más precisa de las necesidades de cobertura.

### 2. Mejorar la anticipación de las ausencias no planificadas

**Hallazgo**

El 48,00% de las horas de absentismo corresponde a ausencias no planificadas, equivalentes a 67.353,80 horas durante el período analizado.

Adicionalmente, el 21,92% de las horas correspondientes a la categoría Descanso fue clasificado como no planificado.

**Interpretación**

La proporción de ausencias no planificadas evidencia oportunidades para revisar los mecanismos de anticipación y planificación, considerando las reglas de negocio de la simulación.

**Recomendación**

Fortalecer el seguimiento de las solicitudes de vacaciones y la coordinación entre Recursos Humanos y Operaciones, con el propósito de anticipar necesidades de cobertura y facilitar la continuidad operativa.

### 3. Identificar períodos de mayor absentismo para apoyar la planificación

**Hallazgo**

| Año | Tasa de absentismo |
|---|---:|
| 2024 | 6,38% |
| 2025 | 6,25% |
| 2026 | 6,71% |

Durante 2026, la tasa de absentismo aumentó aproximadamente 0,46 puntos porcentuales respecto al año anterior.

Septiembre de 2026 presentó el máximo mensual del período, alcanzando una tasa del 10,58%.

**Interpretación**

Los indicadores anuales pueden ocultar variaciones significativas en determinados meses, dificultando la identificación de períodos que requieren mayor atención.

**Recomendación**

Incorporar el comportamiento histórico mensual en la planificación de la dotación y evaluar los motivos de los incrementos observados, con el fin de anticipar necesidades operacionales.

### 4. Priorizar acciones según la distribución organizacional

**Hallazgo**

Biobío presentó la mayor tasa regional de absentismo, con un 7,15%, mientras que Maule registró la menor, con un 4,91%.

Sucursal Puente Alto lideró el ranking general de instalaciones con una tasa del 7,90%.

También se identificaron diferencias según la jornada contractual:

| Jornada | Tasa total | No planificado |
|---|---:|---:|
| FT | 6,55% | 3,15% |
| PT30 | 6,29% | 3,04% |
| PT20 | 4,95% | 2,24% |

**Interpretación**

El absentismo presenta diferencias entre unidades organizacionales y modalidades de jornada. Sin embargo, estas diferencias no implican necesariamente una relación causal.

**Recomendación**

Priorizar la revisión de unidades con desviaciones recurrentes, considerando sus horas programadas, características laborales, frecuencia y motivos de ausencia, evitando comparaciones basadas exclusivamente en el volumen de horas perdidas.

## 🖥️ Dashboard interactivo

El dashboard fue desarrollado en Power BI y está compuesto por tres páginas complementarias que permiten pasar de una visión ejecutiva a un análisis detallado.

Las siguientes capturas corresponden al año 2026 como ejemplo de visualización.

### 1. Resumen ejecutivo

Permite monitorear los indicadores principales, analizar la evolución mensual y comprender la composición general del absentismo.

![Resumen ejecutivo](Imagenes/01_Resumen_Ejecutivo_2026.png)

### 2. Composición y características

Facilita la identificación de los principales motivos de ausencia, su frecuencia, duración y distribución según el nivel de planificación.

![Composición y características](Imagenes/02_Composicion_Absentismo_2026.png)

### 3. Distribución organizacional

Permite comparar regiones, jornadas e instalaciones, identificando unidades que requieren mayor seguimiento mediante rankings dinámicos y matrices jerárquicas.

![Distribución organizacional](Imagenes/03_Distribucion_Organizacional_2026.png)

El dashboard incorpora segmentadores, navegación interactiva, tooltips, títulos y subtítulos dinámicos para facilitar la exploración y comunicación de los resultados.

## ⚙️ Metodología y herramientas

### SQL Server

- Reutilización de la base de datos relacional PeopleAnalytics.
- Validación de calidad, granularidad y consistencia de los registros.
- Integración de información temporal, laboral, contractual y organizacional.
- Creación de la vista `vw_Absentismo_Analitico`.
- Análisis exploratorio de tendencias, composición y patrones recurrentes de absentismo.

### Power BI y DAX

- Construcción del modelo analítico.
- Desarrollo de indicadores y más de 40 medidas DAX.
- Cálculos temporales y comparaciones interanuales.
- Configuración de contextos de filtro e interacciones entre visualizaciones.
- Desarrollo de un dashboard orientado a la toma de decisiones.

La lógica técnica completa se encuentra disponible en los archivos SQL y PBIX del repositorio.

## 📐 Consideraciones metodológicas

La tasa general de absentismo se calculó dividiendo las horas de ausencia por las horas programadas.

Para la tasa sin vacaciones, se excluyeron las horas de vacaciones tanto del numerador como del denominador, permitiendo evaluar el absentismo sobre una base ajustada.

Las tasas organizacionales se calcularon proporcionalmente a las horas programadas para facilitar las comparaciones entre unidades de distintos tamaños y modalidades de jornada.

Los trabajadores afectados corresponden a colaboradores únicos que registraron al menos una ausencia, incluyendo vacaciones, durante el período seleccionado.

## ✅ Calidad y confiabilidad de los datos

Se incorporaron controles de validación en SQL Server y Power BI para garantizar la consistencia de los indicadores:

- Detección de duplicidades por contrato y fecha.
- Conciliación de horas programadas, presencia y absentismo.
- Validación de la clasificación de ausencias planificadas y no planificadas.
- Verificación de identificadores de eventos.
- Validación de contextos de filtro y tasas por categoría.

Los controles realizados permitieron comprobar la consistencia de los cálculos. Las páginas de validación técnica se conservan dentro del archivo PBIX.

## 💡 Resultados obtenidos e impacto potencial

| Resultado obtenido | Impacto potencial para el negocio |
|---|---|
| Centralización de indicadores de absentismo | Facilitar el seguimiento de la gestión laboral |
| Identificación de patrones temporales | Mejorar la anticipación de necesidades de dotación |
| Clasificación de ausencias | Apoyar la planificación de coberturas |
| Comparación de unidades organizacionales | Priorizar acciones y revisiones de RRHH |
| Implementación de controles de calidad | Fortalecer la confiabilidad de la información |

La solución demuestra cómo el análisis de datos puede apoyar decisiones relacionadas con la gestión de personas, transformando registros operacionales en información estructurada, comprensible y accionable.

## 📂 Estructura del repositorio

```text
People-Analytics-02-Absentismo-Laboral/
│
├── SQL/
│   └── PeopleAnalytics_Absentismo_Analytics.sql
│
├── PBIX/
│   └── PeopleAnalytics_Absentismo.pbix
│
├── Imagenes/
│   ├── 01_Resumen_Ejecutivo_2026.png
│   ├── 02_Composicion_Absentismo_2026.png
│   └── 03_Distribucion_Organizacional_2026.png
│
└── README.md
```

## 🔗 Origen de los datos y dependencias

Este proyecto forma parte de una suite de People Analytics construida sobre una misma base de datos relacional.

La creación de las tablas, simulación de los datos y reglas de negocio generales se encuentran documentadas en el proyecto anterior:

[People Analytics | Dotación, Rotación y Antigüedad](REEMPLAZAR_CON_ENLACE_PROYECTO_1)

El presente repositorio contiene las consultas específicas de absentismo y la construcción de la vista analítica utilizada en Power BI.

## 🚀 Cómo visualizar el proyecto

1. Descargar el archivo PBIX desde la carpeta `PBIX`.
2. Abrirlo con Power BI Desktop.
3. Explorar los indicadores mediante los segmentadores y la navegación del dashboard.

Para reproducir las consultas SQL o actualizar los datos, se requiere configurar previamente la base de datos PeopleAnalytics y sus dependencias, incluida la vista `dbo.vw_Asistencia_Diaria`, utilizando los scripts del proyecto anterior.

## ⚠️ Limitaciones del análisis

- Los datos son sintéticos y el proyecto tiene fines de portafolio profesional.
- Los resultados son descriptivos y no establecen relaciones causales.
- Las recomendaciones representan oportunidades de mejora e impacto potencial, no resultados implementados en una empresa real.
- Para las comparaciones temporales del dashboard se recomienda seleccionar un año específico, ya que, sin esta selección, los meses se agrupan entre años.
- La cuantificación del impacto económico y su relación con las horas extras quedan fuera del alcance actual.

## 👩‍💻 Autora

**Dayana Rodríguez**

Licenciada en Relaciones Industriales, con más de cuatro años de experiencia en remuneraciones y gestión de procesos, orientada al desarrollo de soluciones de People Analytics y Business Intelligence.

Mi enfoque combina el conocimiento de los procesos de Recursos Humanos con el análisis de datos, buscando transformar información operacional en insights que faciliten la toma de decisiones.

**Herramientas:** SQL Server | Python | Power BI | Tableau | Excel

[LinkedIn](https://www.linkedin.com/in/dayanarodriguezdatapeopleanalyst/)

---

*Proyecto de portafolio profesional | People Analytics | Business Intelligence | 2026*


