# Práctica de SBC · Ejercicio físico para mayores

El sistema genera una semana de ejercicio para una persona de 65 años o más, o explica qué datos o restricciones impiden planificarla. El catálogo y las pautas proceden de las cinco guías de la práctica. Las fichas y los planes son ejemplos docentes.

## Ejecutar en CLIPS 6.4.2

Inicia CLIPSDOS o CLIPSIDE en la carpeta del proyecto. Si lo abres desde otra ubicación, usa `(chdir "ruta/a/IA_2")`.

**Para probarlo como usuario**, escribe:

```clips
(clear)
(load "main.clp")
(reset)
(entrevista)
(run)
```

La entrevista acepta números de menú, admite varias opciones donde se indica y se puede abandonar escribiendo `cancelar`. Muestra el identificador de la ficha. Puedes repetir `(entrevista)` y `(run)` con otra persona. También puedes introducir directamente un hecho `Persona` con `assert`. Usa un identificador distinto por ficha y empieza con `reset` antes de modificar respuestas de una valoración previa.

**Para ejecutar los 20 casos de regresión y los 30 de validación**, carga ambos ficheros antes de `reset`:

```clips
(clear)
(load "main.clp")
(load "casos_prueba.clp")
(load "casos_validacion.clp")
(reset)
(run)
(verificar-casos)
(verificar-validacion)
```

Ambas verificaciones deben devolver `TRUE`. La [salida de los 30 casos adicionales](docs/salida_validacion.txt) se obtuvo cargando únicamente `main.clp` y `casos_validacion.clp`, con `reset`, `run` y `(printout t "Validacion: " (verificar-validacion) crlf)`. Los otros ficheros CLIPS de la raíz, como `Persona.clp` y `ActividadProgramada.clp`, son borradores históricos. La entrada ejecutable es `main.clp`.

## Cómo se construye la semana

| Módulo | Entrada y decisión | Resultado |
|---|---|---|
| ENTRADA | Pregunta por capacidad funcional, hábitos, experiencia, disponibilidad, material, condiciones y pauta. | Un hecho `Persona`, compartido con el modo por fichero. |
| VALORACION | Valida la ficha, deriva factores y objetivos, recoge los días y la forma de sesión que aconseja cada pauta y distingue el nivel de forma de la necesidad de adaptación. | Un objeto COOL `PerfilDeEjercicio` por ficha evaluable, con nivel, adaptación y esfuerzo. Puede emitir avisos o bloqueos. |
| SELECCION | Contrasta cada actividad con las condiciones, la autonomía, la supervisión, el material y las indicaciones declaradas. Señala las que una guía aconseja para alguna condición de la persona. | Hechos `exclusion` con motivo, `candidata` con familia y `recomendacion` con la condición que la justifica. |
| PLANIFICACION | Combina las candidatas, decide días, minutos y número de ejercicios, y elige una sesión por día teniendo en cuenta las anteriores. | Hechos `sesion` y un `programa` que enlaza sus días, o un motivo de bloqueo. |
| SALIDA | Reúne las conclusiones de las fases anteriores. | Resumen por persona con nivel, esfuerzo, prioridades, exclusiones y la técnica y fuente de cada ejercicio. |

`MAIN` comparte plantillas y ordena las fases con `focus`. Dentro del planificador, reglas distintas generan combinaciones, evalúan viabilidad, construyen cada sesión y reúnen la semana. Los objetos de perfil pueden inspeccionarse con `(instances)`. Por ejemplo, después de cargar los juegos de prueba:

```clips
(find-all-facts ((?e exclusion)) (eq ?e:persona alternativa-bicicleta))
(find-all-facts ((?s sesion)) (eq ?s:persona inicio-85))
(find-all-facts ((?p programa)) (eq ?p:persona siete-dias))
```

### Datos que cambian el resultado

- **Forma y adaptación.** Con cero días activos o un reinicio declarado se asigna `inicial`. Con actividad actual, superar el programa inicial da `mejora` y haber alcanzado el objetivo da `mantenimiento`. En fichas antiguas sin experiencia declarada se infiere `inicial` si la frecuencia es inferior a tres días y la duración inferior a treinta minutos, y `habitual` en los demás casos activos. Una fase superada con cero actividad actual requiere aclaración. La adaptación puede ser ordinaria, clínica o supervisada. La supervisión requerida se comprueba por separado también cuando hay enfermedades.
- **Edad, caídas y objetivos.** Las caídas dan prioridad al equilibrio y requieren una alternativa compatible para ese objetivo. A partir de 80 años, si además hay sedentarismo o movilidad limitada, se favorece el equilibrio entre las opciones compatibles. El corte en 80 es una decisión didáctica. Las guías de Madrid (págs. PDF 34, 41–44) distinguen capacidad y fragilidad. Una mayor edad por sí sola puede dar el mismo plan. En mejora sin adaptación se favorece el fortalecimiento. Los ejercicios elegidos también aparecen entre los objetivos de la salida.
- **Esfuerzo.** El inicio y la supervisión orientan a esfuerzo suave. En mejora o práctica habitual se propone un ritmo que permita hablar y en mantenimiento se conserva el esfuerzo ya tolerado. Cuando hay condiciones, la pauta individual prevalece. Si consta un techo cualitativo se aplica el más conservador entre él y el esfuerzo del perfil. Si falta ese dato en una ficha clínica, la salida remite al esfuerzo prescrito. Madrid (32), HRU Málaga (7) y la guía de riesgo cardiovascular (34–36) fundamentan la distinción de nivel, esfuerzo y fases. El programa usa una escala cualitativa.
- **Autorización y condiciones.** Una indicación negativa bloquea. Con cualquier condición declarada o con dependencia se exige autorización médica positiva. La lista de actividades permitidas solo es obligatoria en personas dependientes. En los demás casos es opcional, pero si existe se respeta en todas las fases. Se conservan los vetos por lesión del pie diabético, dolor precordial, material o condición sin pauta. El prototipo aplica además exclusiones prudentes propias. Con pérdida de sensibilidad en los pies descarta los paseos, el baile y la marcha talón-punta. Con prótesis de cadera reciente descarta el estiramiento en banco, la natación, el baile, la sentadilla y los giros de cintura. La SEGG (23) contempla una autorización específica para el estiramiento en banco que aquí no se representa.
- **Efecto de cada condición.** La pauta aporta los días aconsejados, los objetivos prioritarios y, si procede, una vuelta a la calma más larga (cardiovascular) o el aeróbico en bloques cortos (respiratoria). Las actividades aconsejadas para la condición pasan por delante de las demás. Si la prioridad es la resistencia, parte del tiempo de complementos pasa al aeróbico. Si es la fuerza, el equilibrio o la flexibilidad, aumentan esos ejercicios. Con varias condiciones manda la que aconseja menos días. La excepción es la diabetes con obesidad, para la que la guía sube a cinco (*Ejercicio físico es salud*, 55).
- **Frecuencia y tiempo.** Se programan entre tres y siete sesiones según el hábito, la pauta y la agenda. El nivel inicial comienza con tres, o con las que aconseje la pauta, y en ese caso son sesiones de 30 minutos. La duración máxima es de 40 minutos en nivel inicial, 60 en mejora y habitual y 90 en mantenimiento, siempre dentro del tiempo disponible y tolerado. El calentamiento y la vuelta a la calma ocupan de 5 a 15 minutos cada uno. La parte principal reúne el aeróbico y de uno a cuatro ejercicios complementarios de cinco minutos, descansos incluidos. El aeróbico parte del volumen habitual repartido entre las sesiones, con un máximo de 15 minutos en nivel inicial, 30 en mejora y habitual y 45 en mantenimiento. Las guías no dan un reparto exacto por nivel. Estos valores combinan la entrevista al experto simulado con las duraciones de las guías. Si queda únicamente fuerza como complemento se programan tres días espaciados. Una ficha con menos de tres días o treinta minutos disponibles o tolerados queda pendiente.
- **Variedad.** Una sesión contiene calentamiento, aeróbica, complementos y cierre. Se necesitan al menos dos combinaciones compatibles. Al escoger una se evita repetir la sesión anterior si existe una alternativa admisible, se favorecen las poco usadas y se ponderan las recomendaciones de la pauta, el objetivo prioritario y la rotación de ejercicios. Se comprueba el descanso entre días de fuerza, incluido el límite entre semanas. Un bloqueo indica la fase ausente o la falta de variedad.

### Qué demuestran los casos adicionales

| Comparación | Resultado esperado |
|---|---|
| `inicio-65` / `inicio-85` | Cambia solo la edad. Con sedentarismo y silla disponible, la prioridad de equilibrio cambia el complemento del primer día. |
| `activo-65` / `activo-85` | Con actividad regular y sin los factores anteriores, coinciden días, ejercicios, esfuerzo y duración. |
| `fase-reinicio` / `fase-mejora` / `fase-mantenimiento` | Con el mismo hábito, la experiencia declarada cambia el nivel y la pauta. El reinicio limita frecuencia y duración. |
| `activo-65` / `techo-suave` | Un techo de esfuerzo explícito limita la intensidad con idéntico hábito. |
| `fuerza-dos-aerobicas` / `fuerza-una-aerobica` | Se mantiene la misma lista de actividades indicadas. Disponer de bicicleta permite alternarla con el paseo y programar tres días de fuerza espaciados. |
| `colesterol-general` / `colesterol-sin-autorizacion` | La misma ficha recibe cinco días con autorización positiva y queda pendiente si no consta. |
| `caidas-sin-equilibrio`, `pauta-negativa` | Se explica la falta de equilibrio compatible y la negativa profesional. |
| `condicion-adicional`, `corazon-y-diabetes` / `diabetes-y-obesidad` | Con dos condiciones manda la que aconseja menos días, salvo en diabetes con obesidad, que sube a cinco. |
| `obesidad-con-piscina`, `osteoporosis-en-casa`, `respiratoria-por-bloques` | La condición cambia la actividad aeróbica, los complementos o la forma de la sesión. |
| `sesion-de-noventa` | Una persona en mantenimiento con tiempo suficiente llega al máximo de 90 minutos. |
| `dependencia-sin-lista`, `condicion-fuera-de-catalogo`, `experiencia-incoherente` | Se explica por qué no se puede planificar. |

Seis casos, de `agenda-seis` a `pauta-respiratoria-limitada`, se reservaron hasta cerrar las reglas de la tercera versión. Comprueban una semana de seis días, dos fichas que solo difieren en tolerar 30 o 29 minutos, una suspensión por dolor precordial a pesar del permiso, una persona en mantenimiento que necesita paseo asistido y una pauta respiratoria individual con techo suave y bicicleta. Los nueve últimos casos comprueban las reglas incorporadas en la cuarta versión.

## Ontología y catálogo

La [ontología RDF/XML](OntologiaEjercicioMayores.owl) se abre en Protégé. La [jerarquía de clases](docs/jerarquia.md) muestra las subclases nominales. En Individuals, `bici_estatica` enlaza familia, objetivo, material, técnica y fuente. El OWL contiene diecinueve actividades y nueve pautas. El calentamiento de cuello procede de HRU Málaga (pág. PDF 10) y el cierre de tobillos con silla de la SEGG (24). La revisión previa al cambio de rama documenta el catálogo anterior de nueve actividades.

| En el OWL | En CLIPS |
|---|---|
| PersonaMayor, PerfilDeSalud y presentaCondicion | Ficha Persona. Los símbolos de material, condiciones y actividades son los códigos de los individuos. Las respuestas omitidas y las listas explícitamente vacías tienen significados distintos para material y condiciones. |
| tieneNivelDeForma, NivelInicial, NivelDeMejora, NivelDeMantenimiento y NivelHabitual | PerfilDeEjercicio.nivel. La experiencia declarada y el volumen habitual permiten inferir el nivel antes de planificar. |
| esfuerzoIndicado y nivelEsfuerzo | Persona.esfuerzoIndicado es un dato de entrada. PerfilDeEjercicio.esfuerzo y sesion.esfuerzo son conclusiones. |
| ActividadDeCatalogo, PautaDeEjercicio, Material, TipoDeEjercicio y ObjetivoDeEjercicio | Hechos actividad y pauta, y vocabulario de la entrevista. excluirEnCatalogoPara identifica las exclusiones propias del prototipo. recomendadaPara enlaza cada actividad con las condiciones para las que una guía la aconseja. diasRecomendados, cierreProlongado y aerobicoPorBloques describen cada pauta. |
| ActividadCandidata, ExclusionDeActividad, objetivos y valoración | Hechos candidata, exclusion, objetivo, prioridad y valoracion. Los factores, avisos y bloqueos conservan las conclusiones intermedias. |
| Persona → recibePrograma → ProgramaDeEjercicio → incluyeSesion → SesiónDeEjercicio | programa.persona y programa.dias enlazan las sesiones por el par (persona, día). Las subpropiedades de incluyeActividad identifican los ejercicios de las cuatro fases. |

Las anotaciones `representacionCLIPS` describen correspondencias consultables en Protégé. Los datos ausentes en OWL quedan abiertos. Los centinelas del formulario, los objetos inferidos para las fichas y las sesiones concretas viven en CLIPS.

### Sincronizar cambios de Protégé

Guarda el OWL como RDF/XML y ejecuta desde la carpeta del proyecto:

```powershell
python -m pip install "rdflib>=7,<8"
python sincronizar_catalogo.py
python sincronizar_catalogo.py --comprobar
```

El sincronizador valida códigos, tipos, propiedades obligatorias y orden del catálogo. Genera en `main.clp` las actividades, las pautas y los vocabularios de material y condiciones que muestra la entrevista. `--comprobar` comprueba la coincidencia sin escribir. Para añadir un ejercicio, toma un individuo existente como ejemplo y asigna código y orden únicos, familia, objetivo, indicadores de autonomía y supervisión, técnica y fuente. Los cambios de lógica o de esquema requieren modificar las reglas o plantillas correspondientes. Para ejecutar el SBC basta CLIPS.
