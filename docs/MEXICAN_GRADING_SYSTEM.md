# Sistema de Calificaciones Universitario Mexicano (0.0 - 10.0)

Este documento detalla las especificaciones matemáticas, normativas y algoritmos de cálculo implementados en **NEXUS Academic / Gestor Escolar** para la educación superior en México (SEP, UAT, UNAM, IPN, Tecnológicos y Universidades Autónomas).

---

## 1. Escala Oficial y Rangos de Evaluación

En las universidades mexicanas, la escala de evaluación oficial es **decimal continua de 0.0 a 10.0**, con calificación mínima aprobatoria fija según el reglamento general de la institución:

| Rango de Calificación | Diagnóstico Académico | Interpretación Universitaria |
|---|---|---|
| **9.5 – 10.0** | **Excelente / Mención Honorífica** | Rendimiento sobresaliente, candidato a beca de excelencia académica. |
| **8.5 – 9.4** | **Muy Bueno** | Promedio sólido para titulación por promedio y programas de movilidad. |
| **7.0 – 8.4** | **Bueno / Regular Aprobatorio** | Aprobación estándar en licenciaturas e ingenierías. |
| **6.0 – 6.9** | **Suficiente / Mínimo Aprobatorio** | Nota mínima legal de pase en la mayoría de universidades mexicanas (SEP). |
| **0.0 – 5.9** | **No Acreditado / Reprobatorio** | Conduce a Examen Ordinario, Extraordinario, Regularización o Título de Suficiencia. |

> **Nota de Configuración:** Algunas instituciones (como los Institutos Tecnológicos del TecNM o programas de posgrado/maestría) establecen la nota mínima aprobatoria en **7.0 (70/100)** u **8.0 (80/100)**. La aplicación permite personalizar este umbral desde el [Simulador Matemático].

---

## 2. Estructura de Periodos Parciales y Rubros Ponderados

Las asignaturas universitarias se dividen en periodos de corte (típicamente 3 o 4 parciales semestrales) y rúbricas ponderadas:

### Modelo de Rubros Ponderados:
Cada parcial o semestre se compone de rubros con peso porcentual que suman 100%:
* **Exámenes Parciales Teórico/Prácticos:** 40% – 60%
* **Tareas, Ejercicios y Problemarios:** 20% – 30%
* **Proyectos Integradores / Laboratorio:** 20% – 30%
* **Asistencias y Participación:** 5% – 10%

$$\text{Promedio Materia} = \sum_{i=1}^{n} (\text{Calificación}_i \times \text{Peso}_i)$$

---

## 3. Algoritmo del Simulador "¿Qué necesito para aprobar?"

El simulador resuelve la ecuación de puntos faltantes para determinar con precisión qué nota debe obtener el alumno en los parciales pendientes:

$$\text{Puntos Acumulados} = \sum (\text{Calificación Obtenida}_i \times \text{Peso}_i)$$

$$\text{Puntos Faltantes} = \text{Nota Meta} - \text{Puntos Acumulados}$$

$$\text{Calificación Requerida} = \frac{\text{Puntos Faltantes}}{\text{Peso Pendiente}}$$

### Clasificación de Diagnóstico en UI:
1. **`alreadyPassed` ($\text{Requerida} \le 0.0$):** El estudiante ya alcanzó los puntos mínimos; aprobará la materia incluso obteniendo 0.0 en lo restante. (Color: Verde Neón `#00E676`).
2. **`safe` ($0.0 < \text{Requerida} \le 6.0$):** Exigencia baja o moderada.
3. **`moderateEffort` ($6.0 < \text{Requerida} \le 8.5$):** Requiere estudio constante para alcanzar la meta. (Color: Amarillo `#FFD600`).
4. **`highRisk` ($8.5 < \text{Requerida} \le 10.0$):** Zona crítica. Se necesita un examen casi perfecto para evitar extraordinario. (Color: Magenta Neón `#FF2E9A`).
5. **`failedNeedsExtra` ($\text{Requerida} > 10.0$):** Matemáticamente inalcanzable en periodo ordinario. El sistema alerta al estudiante para programar su preparación para el **Examen Extraordinario**.
