# Práctica de SBC · Ejercicio físico para mayores

El prototipo recibe una ficha de una persona de 65 años o más y produce una semana de ejercicio o explica qué impide planificarla. La entrada actual son hechos `Persona` escritos en CLIPS. Los casos son ficticios.

## Ejecutar en Windows

Abre CLIPS 6.4.2 (CLIPSIDE o CLIPSDOS). En el indicador `CLIPS>` escribe estas expresiones por orden. Cambia la ruta si mueves la carpeta.

```clips
(clear)
(chdir "C:/Users/alexs/Desktop/ia2 def/IA_2")
(load "main.clp")
(load "casos_prueba.clp")
(reset)
(run)
(verificar-casos)
```

Ambas cargas y la verificación deben devolver `TRUE`. `reset` introduce el catálogo y las fichas de prueba en la memoria. `run` dispara las reglas y muestra un resumen por persona. Para inspeccionar un caso, por ejemplo el que cambia de paseo a bicicleta, escribe:

```clips
(find-all-facts ((?e exclusion)) (eq ?e:persona alternativa-bicicleta))
(find-all-facts ((?s sesion)) (eq ?s:persona alternativa-bicicleta))
```

Para probar una sola persona, empieza con `(clear)`, carga únicamente `main.clp` y ejecuta `(reset)`. Copia una ficha de los casos dentro de `(assert ...)`, adapta los datos y ejecuta `(run)`. Usa un identificador distinto para cada persona. Empieza una nueva valoración con `(reset)` si vas a cambiar sus respuestas.

## Interpretar los datos y la salida

- Los días y minutos habituales describen la actividad que ya hace la persona. Los minutos habituales son por día activo. Los días y minutos disponibles son límites de agenda. Los minutos tolerados son un límite distinto, relativo a toda la sesión con descansos. Para perfiles con indicación profesional, introduce los límites que realmente permite esa pauta.
- `(tieneCondicion)` y `(disponeMaterial)` significan que explícitamente se declara ninguno. Una respuesta omitida queda pendiente. `neuropatia_pies` describe pérdida de sensibilidad declarada en los pies. `protesis_cadera_reciente` se refiere a la fase inicial descrita por la guía de la SEGG.
- Si existen condiciones declaradas o dependencia, el prototipo requiere autorización y los identificadores de las actividades admitidas para esa persona, incluidas las fases inicial y final. Se pueden consultar con `(find-all-facts ((?a actividad)) TRUE)` después del reset. Una condición desconocida, una indicación negativa o un veto aplicable pueden bloquear el plan aunque se hayan indicado actividades.
- Las reglas primero registran factores y motivos de bloqueo, luego relacionan condiciones con objetivos, excluyen actividades y forman el conjunto compatible. El generador usa ese conjunto en todas las fases. La selección rota alternativas y prioriza los objetivos declarados en las pautas. Si el catálogo compatible es insuficiente, el sistema explica la abstención.
- El horario es una decisión didáctica. Distribuye entre tres y siete sesiones según frecuencia habitual y disponibilidad. Reserva diez minutos de inicio, cinco para trabajo complementario con pausas y diez para vuelta a la calma con recuperación. La parte aeróbica va de cinco a treinta minutos, limitada por el volumen semanal habitual repartido entre las sesiones y por ambos límites de tiempo. El resultado actual son sesiones de 30 a 55 minutos dentro del intervalo de la práctica. La duración del bloque incluye pausas y transiciones. La fuente clínica no prescribe esta distribución exacta ni el incremento diario automático.
- Cada actividad y pauta incluye una fuente. Las páginas citadas corresponden al contador del PDF. El catálogo es una selección de ejemplos. Para neuropatía con pérdida de sensibilidad se prioriza el ciclismo y se omiten los paseos del catálogo como decisión conservadora. La guía no prohíbe universalmente caminar. Para prótesis reciente se omite el estiramiento posterior del muslo en banco, incluso cuando consta una autorización general.

## CLIPS y Protégé

`main.clp` reúne las plantillas, el catálogo y las reglas del prototipo. `casos_prueba.clp` contiene las entradas y la verificación. Los demás `.clp` son borradores en lenguaje CLIPS con plantillas, clases o ejemplos estáticos. Algunos están vacíos y otros definen variantes incompatibles de las plantillas.

Abre [OntologiaEjercicioMayores.owl](OntologiaEjercicioMayores.owl) mediante **File → Open** en Protégé. Conserva la jerarquía y los identificadores de la versión de `origin/master`. En **Entities → Classes** puedes recorrer el modelo. En **Individuals** busca `bici_estatica`: verás el tipo de ejercicio, el objetivo, el material, la técnica y la referencia que usa CLIPS.

| En la ontología | En CLIPS |
|---|---|
| `PersonaMayor` y su `PerfilDeSalud` | La ficha `Persona` reúne las respuestas. `codigoCLIPS` identifica a la persona, `edadAnios` corresponde a `edad` y el recorrido `tienePerfilDeSalud → presentaCondicion` se guarda en `tieneCondicion`. Los materiales y las actividades indicadas se guardan por código. |
| `ActividadDeCatalogo`, `Material`, `TipoDeEjercicio`, `ObjetivoDeEjercicio` | Cada ejercicio exporta un hecho `actividad`. Por ejemplo, `bici_estatica` persigue el objetivo `resistencia` y requiere el material `bicicleta_estatica`. |
| `PautaDeEjercicio` | Cada pauta exporta un hecho `pauta` con condición, objetivo, precaución y fuente. Las exclusiones propias del catálogo usan `excluirEnCatalogoPara`. |
| `objetivoPersonal`, `objetivoPrioritario`, valoración, factores, avisos y bloqueos | Son conclusiones por persona. Las reglas crean los hechos `objetivo`, `prioridad`, `valoracion`, `factor`, `aviso` y `bloqueo` durante la ejecución. |
| `ActividadCandidata` y `ExclusionDeActividad` | `candidata` y `exclusion` vinculan a la persona con la actividad evaluada. Una exclusión conserva su motivo. |
| `Persona → recibePrograma → ProgramaDeEjercicio → incluyeSesion → SesiónDeEjercicio` | CLIPS genera un hecho `programa` por persona con plan. Cada día de `programa.dias` identifica la sesión con el mismo par `(persona, dia)`. `diasPorSemana` cuenta las sesiones. |
| `SesiónDeEjercicio → incluyeActividad` | Las cuatro subpropiedades de `incluyeActividad` indican qué actividad ocupa cada bloque. En `sesion` son `calentamiento`, `aerobica`, `complemento` y `cierre`. Sus tiempos respectivos son `inicio`, `principal`, `funcional` y `final`. |

La anotación `representacionCLIPS` permite consultar estas correspondencias en Protégé. Las fichas de prueba y las sesiones concretas viven en la memoria de CLIPS. Por ejemplo, después de ejecutar los casos, puedes seguir un programa hasta sus sesiones con estas dos consultas:

```clips
(find-all-facts ((?p programa)) (eq ?p:persona alternativa-bicicleta))
(find-all-facts ((?s sesion)) (eq ?s:persona alternativa-bicicleta))
```

La ontología conserva conceptos del diseño inicial, como la escala de Borg y los niveles de mejora y mantenimiento, para los que aún no hay reglas. Los valores desconocidos y el centinela `-1` pertenecen al formulario CLIPS. En OWL, una propiedad ausente deja el valor abierto.

### Actualizar el catálogo después de editarlo en Protégé

El OWL es la fuente de las actividades y pautas. El bloque generado está incluido en `main.clp` para poder ejecutar la práctica directamente en CLIPS. Para actualizarlo, guarda la ontología en formato **RDF/XML**, ejecuta estos comandos desde la carpeta del proyecto y vuelve a cargar los archivos en CLIPS:

```powershell
python -m pip install "rdflib>=7,<8"
python sincronizar_catalogo.py
python sincronizar_catalogo.py --comprobar
```

Solo la sincronización necesita Python y RDFLib. Para añadir un ejercicio en Protégé, toma una actividad existente como ejemplo. Dale un `codigoCLIPS` único, un `ordenCatalogo` entero distinto dentro de las actividades, un tipo y un objetivo del vocabulario, los indicadores de autonomía y supervisión, una técnica y una referencia. Añade los materiales, exclusiones y enlaces documentales que correspondan. Para una pauta, sigue el ejemplo de `pauta_diabetes`. El comando `--comprobar` detecta diferencias sin escribir. Los cambios en plantillas, relaciones nuevas o reglas de razonamiento requieren actualizar su correspondencia en código.
