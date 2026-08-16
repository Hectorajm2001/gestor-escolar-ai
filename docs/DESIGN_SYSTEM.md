# Sistema de Diseño: Neo-Academic Maximalism

Especificación de interfaz y guía visual para **NEXUS Academic**, basada en el proyecto de Stitch `Neo-Academic Maximalism`.

---

## 1. Filosofía Visual: Brutalismo & Neo-Futurismo

El sistema combina el **brutalismo funcional** (bordes rígidos de 2px, esquinas afiladas con radio 0px y sombras sólidas sin difuminar) con elementos **neo-futuristas** (blobs metálicos tridimensionales, shaders orgánicos y un grid retro-tech de fondo).

### Pilares de Identidad:
* **Maximalismo:** Alta densidad de datos organizada en tarjetas de alto contraste.
* **Tensión Geométrica:** Contraste deliberado entre la rigidez institucional de las cards (0px radius) y las formas orgánicas de la IA (blobs 3D y FAB esférico).
* **Profundidad Táctil:** Sombras duras offset 4x4 tipo calcomanía/sticker.

---

## 2. Tokens de Color

| Token | HEX | Uso Principal |
|---|---|---|
| `deep-void` | `#0A0A0F` / `#131318` | Fondo inmersivo oscuro de la aplicación. |
| `electric-blue` | `#1E3FE8` | Lógica, navegación activa, promedio institucional. |
| `magenta-pink` | `#FF2E9A` | Tareas de alta prioridad, alertas críticas y grid decorativo. |
| `cyber-purple` | `#7B1FA2` | Transición intermedia para gradientes metálicos 3D. |
| `grid-pink` | `rgba(255, 46, 154, 0.15)` | Grid de fondo estático a intervalos de 32px. |
| `grade-safe` | `#00E676` | Promedios de excelencia y materias aprobadas ($\ge 8.0$). |
| `grade-warning` | `#FFD600` | Promedios regulares ($6.0 - 7.9$). |
| `grade-danger` | `#FF2E9A` | Promedios reprobatorios o en zona de riesgo ($< 6.0$). |

---

## 3. Tipografía

* **Headlines & Display (Anton):** Tipografía bold condensada en mayúsculas para títulos, números de GPA y botones primarios.
* **Body Text (Hanken Grotesk):** Lectura limpia y geométrica para descripciones de tareas, nombres de asignaturas y formularios.
* **Metadata & Logs (JetBrains Mono):** Tipografía monoespaciada para claves de materias, horas, estatus y registros de herramientas de IA.

---

## 4. Componentes Clave

1. **`NeoCard`:** Contenedor con borde negro de 2px y sombra sólida offset 4x4 en Magenta o Azul Eléctrico.
2. **`NeoButton`:** Botón rectangular de 0px radius con microanimación de presión (shift del offset de 4px a 1px).
3. **`NeoLiquidProgressBar`:** Barra de progreso con gradiente metálico simulando líquido dentro de un contenedor rígido.
4. **`MetallicBlobWidget`:** Widget procedural con CustomPainter que renderiza ondas 3D y reflejo especular.
5. **`NeoStar8`:** Estrella de 8 puntas característica de la identidad Stitch.
