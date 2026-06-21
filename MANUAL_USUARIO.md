# Manual de Usuario y Guía Metodológica del CMMS

Esta guía documenta la justificación metodológica basada en **Kendall y Kendall** y proporciona el manual de usuario enfocado en la toma de decisiones gerenciales y operativas.

---

## 1. Adaptación a la Metodología de Kendall y Kendall

El Ciclo de Vida del Desarrollo de Sistemas (SDLC) propuesto por Kendall y Kendall consta de 7 fases estructuradas que garantizan la calidad y adaptabilidad del sistema. A continuación se detalla cómo se integra nuestro CMMS:

### Fase 1: Identificación de problemas, oportunidades y objetivos
* **Diagnóstico:** Se evaluó a una muestra de 24 encuestados de una población total de 120 colaboradores. 
* **Resultado:** El **79%** reportó fallas inesperadas constantes en los equipos, lo que justifica la necesidad del sistema y define el objetivo principal: mitigar fallas críticas a través de alertas y reportes.

### Fase 2: Determinación de los requerimientos de información del factor humano
* **Análisis de roles:** Se definieron las necesidades operativas de los técnicos de mantenimiento y los requerimientos informativos de la gerencia (quienes solicitaban estadísticas claras y sencillas).

### Fase 3: Análisis de las necesidades del sistema
* **Matriz de Priorización y Pareto:** El análisis reveló que el **81% del esfuerzo** de mitigación de riesgos debe concentrarse en el desarrollo de alertas preventivas automáticas y reportes de costos para la toma de decisiones rápidas.

### Fase 4: Diseño del sistema recomendado
* **Arquitectura de Software:** Implementación del patrón de diseño **MVVM** bajo los principios de **Clean Architecture** (división en capas: data, domain, presentation) utilizando Flutter y Cloud Firestore como base de datos NoSQL reactiva.

### Fase 5: Desarrollo y documentación del software
* **Fase Técnica:** Desarrollo del código fuente en Flutter/Dart e integración de gráficos interactivos usando `fl_chart`. Esta fase incluye la redacción del presente Manual de Usuario.

### Fase 6: Pruebas y mantenimiento del sistema
* **Control de Calidad:** Pruebas de integración sobre el flujo de datos y simulaciones del motor de alertas preventivas para asegurar su correcto funcionamiento.

### Fase 7: Implementación y evaluación del sistema
* **Despliegue Planificado:** El cronograma de actividades contempla el despliegue final y la capacitación de colaboradores durante los meses de junio, agosto y septiembre.

---

## 2. Módulo de Supervisión Operativa (Alertas Automáticas)

El **Motor de Alertas Automáticas** está diseñado específicamente para prevenir paros inesperados en sistemas críticos como la cadena de frío y los servidores de facturación.

### ¿Cómo funciona el motor de alertas?
1. Cada vez que se inicia la aplicación, el motor consulta Firestore en busca de órdenes de tipo **Preventivo** que aún se encuentren en estado **Pendiente** o **En Proceso**.
2. **Evaluación de plazos:**
   * Si la fecha programada es **hoy**, se emite una alerta roja crítica: `¡Mantenimiento Hoy!`.
   * Si la fecha programada está a **3 días o menos** de vencer, se genera una alerta preventiva naranja: `Mantenimiento Próximo (X días)`.
3. **Ubicación:** Las alertas se visualizan en la tarjeta **"Alertas y Notificaciones de Mantenimiento"** dentro del menú de Dashboard.

### Acciones del Supervisor Operativo:
* Al ver una alerta roja, el supervisor debe programar de inmediato la ejecución física del mantenimiento para evitar fallas imprevistas.
* Al finalizar el mantenimiento, el estado de la Orden de Trabajo debe cambiarse a **Finalizado** para archivar la alerta y liberar el equipo.

---

## 3. Módulo Gerencial (Dashboard e Interpretación de Estadísticas)

Este módulo está destinado a gerentes y directores de operaciones para la aprobación de presupuestos de manera inteligente y análisis del rendimiento de la planta.

### Gráfico 1: Comparativa de Costos Mensuales (Preventivo vs. Correctivo)
* **Visualización:** Gráfico de barras interactivo que contrasta los costos acumulados mes a mes por categoría de mantenimiento.
* **Toma de decisiones:**
   * **Lectura Inteligente:** Si las barras de costo **Correctivo** (rojas) superan constantemente a las **Preventivas** (azules), significa que la estrategia de mantenimiento es puramente reactiva. Esto incrementa el tiempo de inactividad de la planta y los costos a largo plazo.
   * **Objetivo Gerencial:** Lograr que la barra azul sea dominante, lo cual indica que las intervenciones planificadas están mitigando con éxito las fallas caras (correctivas).

### Gráfico 2: Distribución de Estado de Equipos (Operativos vs. En Reparación)
* **Visualización:** Gráfico circular (Pie Chart) que muestra el porcentaje de equipos activos frente a los que se encuentran actualmente en mantenimiento.
* **Toma de decisiones:**
   * **MTTR e Inactividad:** Un porcentaje de equipos "En Reparación" superior al **15%** de manera sostenida indica cuellos de botella en la ejecución del servicio o repuestos faltantes.
   * **Presupuestos:** Permite al gerente decidir si se requiere comprar nuevos activos debido a la obsolescencia constante de los equipos actuales o si se debe cambiar de proveedor de servicio.
