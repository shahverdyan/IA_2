; SBC de ejercicio para mayores. Ejecutar en CLIPS 6.4.2.

; -----------------------------------------------------------------------------
; 1. Modelo de datos
; -----------------------------------------------------------------------------

; Los simbolos representan respuestas declaradas. Una lista explicitamente
; vacia indica "ninguno"; una respuesta omitida sigue siendo desconocida.
(defmodule MAIN (export ?ALL))

(deftemplate Persona
  ; Identificacion y situacion funcional.
  (slot id (type SYMBOL) (default ?NONE))
  (slot edad (type INTEGER) (range 65 120) (default ?NONE))
  (slot autonomia
    (allowed-symbols independiente ayuda_parcial dependiente desconocida)
    (default desconocida))
  (slot caidasRecientes
    (allowed-symbols si no desconocido)
    (default desconocido))
  (slot movilidad
    (allowed-symbols sin_limitacion limitada desconocida)
    (default desconocida))
  (slot supervisionDisponible
    (allowed-symbols si no desconocido)
    (default desconocido))
  (slot autorizacionMedica
    (allowed-symbols si no no_necesaria desconocida)
    (default desconocida))

  ; Actividad habitual y disponibilidad. El valor -1 indica que no se ha respondido.
  (slot diasActividadHabitual (type INTEGER) (range -1 7) (default -1))
  (slot minutosActividadHabitual (type INTEGER) (range -1 600) (default -1))
  (slot diasDisponibles (type INTEGER) (range -1 7) (default -1))
  (slot minutosDisponibles (type INTEGER) (range -1 240) (default -1))

  ; Tiempo total asumible, incluidas pausas. En perfiles clinicos recoger
  ; los limites de la pauta profesional, tambien para los dias disponibles.
  (slot minutosTolerados (type INTEGER) (range -1 240) (default -1))

  (slot experienciaPrograma
    (allowed-symbols sin_respuesta iniciando inicial_superado objetivo_alcanzado)
    (default sin_respuesta))
  (slot esfuerzoIndicado (allowed-symbols sin_dato suave conversacional) (default sin_dato))
  (multislot disponeMaterial (type SYMBOL) (default desconocido))
  (multislot tieneCondicion (type SYMBOL) (default desconocida))
  ; Actividades que permite la pauta, considerando TODAS las condiciones.
  ; Vacia si la pauta no las limita. En personas dependientes es obligatoria.
  (multislot actividadesIndicadas (type SYMBOL)))

; Perfil inferido por persona. Se consulta como objeto en la planificación.
(defclass PerfilDeEjercicio (is-a USER) (role concrete) (pattern-match reactive)
  (slot persona (type SYMBOL))
  (slot nivel (allowed-symbols inicial mejora mantenimiento habitual))
  (slot adaptacion (allowed-symbols ordinaria clinica supervisada))
  (slot esfuerzo (allowed-symbols suave conversacional habitual_tolerado segun_pauta)))

(deftemplate atendida (slot persona))
; Una opcion reune las actividades que pueden formar una sesion compatible.
(deftemplate opcion-sesion
  (slot persona) (slot aerobica) (slot complemento) (slot cierre)
  (slot familia) (slot prioritaria) (slot recomendaciones))
(deftemplate combinaciones (slot persona) (slot numero))
(deftemplate semana (slot persona) (slot dias))
(deftemplate calendario
  (slot persona) (slot numero) (slot inicio) (slot bloque) (slot final)
  (slot topeAerobico) (slot ejercicios) (slot esfuerzo) (slot indice (default 1)))

(deftemplate valoracion (slot persona) (slot perfil))
(deftemplate factor (slot persona) (slot tipo))
(deftemplate objetivo (slot persona) (slot tipo))
(deftemplate prioridad (slot persona) (slot tipo))
; Dias y forma de la sesion que aconseja la pauta de cada condicion.
(deftemplate frecuencia (slot persona) (slot condicion) (slot dias))
(deftemplate ajuste (slot persona) (slot tipo) (slot condicion))
(deftemplate aviso (slot persona) (slot mensaje))
(deftemplate bloqueo (slot persona) (slot motivo))

(deftemplate vocabulario (multislot materiales) (multislot condiciones))

(deftemplate actividad
  (slot id)
  (slot familia)
  (slot objetivo)
  (multislot material)
  (slot precisaAutonomia (default no))
  (slot precisaSupervision (default no))
  (multislot recomendada)
  (multislot evitar)
  (slot tecnica)
  (slot fuente))

(deftemplate pauta
  (slot condicion)
  (multislot objetivo)
  (slot dias (type INTEGER) (range 3 7))
  (slot cierreProlongado (default no))
  (slot porBloques (default no))
  (slot precaucion)
  (slot fuente))

(deftemplate exclusion (slot persona) (slot actividad) (slot motivo))

(deftemplate candidata (slot persona) (slot actividad) (slot familia))

(deftemplate recomendacion (slot persona) (slot actividad) (slot condicion))

; Limites de la sesion por nivel: duracion maxima, minutos aerobicos y numero
; de ejercicios complementarios. Los minutos los reparte PLANIFICACION.
(deftemplate volumen (slot nivel) (slot maximo) (slot aerobico) (slot ejercicios))
(deffacts volumenes
  (volumen (nivel inicial) (maximo 40) (aerobico 15) (ejercicios 2))
  (volumen (nivel habitual) (maximo 60) (aerobico 30) (ejercicios 2))
  (volumen (nivel mejora) (maximo 60) (aerobico 30) (ejercicios 3))
  (volumen (nivel mantenimiento) (maximo 90) (aerobico 45) (ejercicios 4)))

; Corresponde a ProgramaDeEjercicio. Cada dia enlaza con sesion(persona, dia).
(deftemplate programa
  (slot persona)
  (slot diasPorSemana (type INTEGER) (range 3 7))
  (multislot dias (type INTEGER) (range 1 7)))

(deftemplate sesion
  (slot persona)
  (slot dia)
  (multislot calentamiento)
  (slot aerobica)
  (multislot complemento)
  (slot familiaComplemento)
  (slot cierre)
  ; Minutos de calentamiento, aerobico, complementos y vuelta a la calma.
  (slot inicio)
  (slot principal)
  (slot funcional)
  (slot final)
  (slot esfuerzo)
  (slot total))

; -----------------------------------------------------------------------------
; 2. Catalogo de actividades y pautas de las guias
; -----------------------------------------------------------------------------

; Las paginas son las del visor PDF (empezando por 1).
; Editar el catalogo en Protege y ejecutar sincronizar_catalogo.py.
; INICIO del catalogo generado desde OWL
(deffacts conocimiento

  (vocabulario (materiales banco banda_elastica bicicleta_estatica pared piscina silla) (condiciones cardiovascular colesterol diabetes dolor_precordial lesion_pie_diabetico musculoesqueletica neuropatia_pies obesidad osteoporosis protesis_cadera_reciente respiratoria))

  ; Actividades
  (actividad (id movilidad_hombros) (familia inicio) (objetivo movilidad)
    (tecnica "Movilidad suave de hombros, progresiva, con descansos y sin forzar.")
    (fuente "HRU Malaga PDF 9-11"))

  (actividad (id estirar_munecas) (familia cierre) (objetivo flexibilidad)
    (tecnica "Tras reducir el ritmo, estirar suavemente las munecas con pausas, sin mantener el gesto todo el bloque.")
    (fuente "SEGG/Caja Madrid PDF 25; HRU Malaga PDF 7"))

  (actividad (id paseo) (familia aerobica) (objetivo resistencia)
    (precisaAutonomia si)
    (recomendada cardiovascular colesterol diabetes musculoesqueletica obesidad osteoporosis respiratoria)
    (evitar neuropatia_pies)
    (tecnica "Caminar en llano a un ritmo tolerado.")
    (fuente "SEGG/Caja Madrid PDF 10; Ejercicio fisico es salud PDF 56"))

  (actividad (id paseo_asistido) (familia aerobica) (objetivo resistencia)
    (precisaSupervision si)
    (recomendada cardiovascular colesterol diabetes musculoesqueletica obesidad osteoporosis respiratoria)
    (evitar neuropatia_pies)
    (tecnica "Paseos cortos en llano con la ayuda necesaria y descansos.")
    (fuente "Ayuntamiento Madrid PDF 48-49; Ejercicio fisico es salud PDF 56"))

  (actividad (id bici_estatica) (familia aerobica) (objetivo resistencia)
    (material bicicleta_estatica)
    (recomendada cardiovascular colesterol diabetes musculoesqueletica neuropatia_pies obesidad respiratoria)
    (tecnica "Pedaleo en bicicleta estatica segun tolerancia.")
    (fuente "HRU Malaga PDF 8; Ejercicio fisico es salud PDF 56"))

  (actividad (id levantarse_silla) (familia fuerza) (objetivo fuerza)
    (material silla)
    (tecnica "Sentarse y levantarse de una silla estable, usando los brazos si precisa.")
    (fuente "Ayuntamiento Madrid PDF 31, 49"))

  (actividad (id equilibrio_apoyo) (familia equilibrio) (objetivo equilibrio)
    (material silla)
    (tecnica "Alternar el apoyo sobre cada pie con el respaldo de una silla estable.")
    (fuente "Ayuntamiento Madrid PDF 34"))

  (actividad (id estirar_muslo) (familia flexibilidad) (objetivo flexibilidad)
    (material banco)
    (evitar protesis_cadera_reciente)
    (tecnica "Estirar la parte posterior del muslo sentado en el banco, alternando piernas.")
    (fuente "SEGG/Caja Madrid PDF 23"))

  (actividad (id estirar_pantorrillas) (familia flexibilidad) (objetivo flexibilidad)
    (material pared)
    (tecnica "Estirar las pantorrillas alternando piernas con las manos en la pared.")
    (fuente "SEGG/Caja Madrid PDF 24"))

  (actividad (id movilidad_cuello) (familia inicio) (objetivo movilidad)
    (tecnica "Con hombros relajados, inclinar suavemente el cuello a un lado, volver al centro y alternar sin forzar.")
    (fuente "HRU Malaga PDF 10"))

  (actividad (id cierre_tobillos) (familia cierre) (objetivo flexibilidad)
    (material silla)
    (tecnica "Tras reducir el ritmo, sentado en una silla con los talones apoyados, movilizar los tobillos suavemente y descansar.")
    (fuente "SEGG/Caja Madrid PDF 24; HRU Malaga PDF 7"))

  (actividad (id natacion) (familia aerobica) (objetivo resistencia)
    (precisaAutonomia si)
    (material piscina)
    (recomendada colesterol diabetes musculoesqueletica neuropatia_pies obesidad)
    (evitar protesis_cadera_reciente)
    (tecnica "Nadar a un ritmo suave si ya se sabe nadar, descansando entre largos.")
    (fuente "SEGG/Caja Madrid PDF 10; Ejercicio fisico es salud PDF 45, 56"))

  (actividad (id baile) (familia aerobica) (objetivo resistencia)
    (precisaAutonomia si)
    (recomendada colesterol)
    (evitar neuropatia_pies protesis_cadera_reciente)
    (tecnica "Bailar con musica de ritmo moderado, sin giros bruscos.")
    (fuente "SEGG/Caja Madrid PDF 10; Ayuntamiento Madrid PDF 42"))

  (actividad (id giros_cintura) (familia inicio) (objetivo movilidad)
    (evitar protesis_cadera_reciente)
    (tecnica "De pie y con las manos en la cintura, dibujar circulos suaves hacia ambos lados.")
    (fuente "HRU Malaga PDF 14"))

  (actividad (id sentadilla_suave) (familia fuerza) (objetivo fuerza)
    (precisaAutonomia si)
    (evitar protesis_cadera_reciente)
    (tecnica "Con los pies a la anchura de las caderas, flexionar y extender las piernas como si fuera a sentarse.")
    (fuente "HRU Malaga PDF 17"))

  (actividad (id extension_rodilla) (familia fuerza) (objetivo fuerza)
    (material silla)
    (tecnica "Sentado con la espalda apoyada, extender una pierna despacio, bajarla y alternar.")
    (fuente "SEGG/Caja Madrid PDF 17"))

  (actividad (id ponerse_puntillas) (familia fuerza) (objetivo fuerza)
    (material silla)
    (tecnica "De pie y sujeto al respaldo de una silla, elevarse de puntillas y bajar despacio.")
    (fuente "SEGG/Caja Madrid PDF 16"))

  (actividad (id elevar_brazos_banda) (familia fuerza) (objetivo fuerza)
    (material banda_elastica)
    (tecnica "Elevar los brazos estirando la banda elastica, con control y sin contener la respiracion.")
    (fuente "SEGG/Caja Madrid PDF 12-13"))

  (actividad (id marcha_talon_punta) (familia equilibrio) (objetivo equilibrio)
    (material pared)
    (evitar neuropatia_pies)
    (tecnica "Caminar en linea recta junto a una pared, apoyando el talon justo delante de la punta del otro pie.")
    (fuente "SEGG/Caja Madrid PDF 21"))

  ; Pautas por condicion declarada
  (pauta (condicion cardiovascular) (objetivo resistencia) (dias 5) (cierreProlongado si)
    (precaucion "Respetar el esfuerzo y la frecuencia indicados; suspender ante dolor precordial.")
    (fuente "HRU Malaga PDF 5, 7-8; Guia Riesgo Cardiovascular PDF 42"))

  (pauta (condicion diabetes) (objetivo fuerza resistencia) (dias 4)
    (precaucion "Seguir el plan personal de control de glucemia y cuidado de los pies.")
    (fuente "Guia Riesgo Cardiovascular PDF 48-55; Ejercicio fisico es salud PDF 55"))

  (pauta (condicion neuropatia_pies) (objetivo resistencia) (dias 4)
    (precaucion "Neuropatia con perdida de sensibilidad declarada: se prioriza el pedaleo para reducir traumatismos en los pies.")
    (fuente "Ejercicio fisico es salud PDF 53, 56; Guia Riesgo Cardiovascular PDF 52, 54"))

  (pauta (condicion osteoporosis) (objetivo equilibrio fuerza) (dias 3)
    (precaucion "Evitar impacto excesivo y cuidar la postura durante el fortalecimiento.")
    (fuente "Ejercicio fisico es salud PDF 66-68"))

  (pauta (condicion protesis_cadera_reciente) (objetivo flexibilidad) (dias 3)
    (precaucion "No cruzar las piernas ni doblar la cadera mas de 90 grados; se omite el estiramiento del muslo en banco.")
    (fuente "SEGG/Caja Madrid PDF 12, 22-23"))

  (pauta (condicion colesterol) (objetivo resistencia) (dias 5)
    (precaucion "Dar prioridad al ejercicio aerobico frecuente, compatible con la pauta individual.")
    (fuente "Guia Riesgo Cardiovascular PDF 56; SEGG/Caja Madrid PDF 10"))

  (pauta (condicion obesidad) (objetivo resistencia) (dias 5)
    (precaucion "Elegir actividades de bajo impacto y aumentar el volumen poco a poco.")
    (fuente "Ejercicio fisico es salud PDF 41-45"))

  (pauta (condicion respiratoria) (objetivo resistencia) (dias 3) (porBloques si)
    (precaucion "Ejercicio aerobico en bloques cortos con descansos; aclarar el tipo de afeccion, la guia describe EPOC.")
    (fuente "Ejercicio fisico es salud PDF 59-62"))

  (pauta (condicion musculoesqueletica) (objetivo flexibilidad movilidad) (dias 3)
    (precaucion "Elegir movimientos que no causen dolor en la articulacion afectada.")
    (fuente "Ejercicio fisico es salud PDF 98; SEGG/Caja Madrid PDF 10; Ayuntamiento Madrid PDF 49")))

; FIN del catalogo generado desde OWL

; -----------------------------------------------------------------------------
; 3. Comprobacion de datos y disponibilidad
; -----------------------------------------------------------------------------

(defmodule ENTRADA (import MAIN ?ALL) (export deffunction recoger))
(defmodule VALORACION (import MAIN ?ALL))
(defmodule SELECCION (import MAIN ?ALL))
(defmodule PLANIFICACION (import MAIN ?ALL))
(defmodule SALIDA (import MAIN ?ALL))

; Una pasada valora todas las fichas pendientes antes de seleccionar y planificar.
(defrule MAIN::tramitar
  (Persona (id ?p))
  (not (atendida (persona ?p)))
  =>
  (focus VALORACION SELECCION PLANIFICACION SALIDA))

(defrule VALORACION::faltan-datos
  (Persona (id ?p) (autonomia ?a) (movilidad ?m) (caidasRecientes ?c)
    (diasActividadHabitual ?d) (minutosActividadHabitual ?h)
    (diasDisponibles ?n) (minutosDisponibles ?t) (minutosTolerados ?l)
    (tieneCondicion $?cond) (disponeMaterial $?mat))
  (test
    (or (eq ?a desconocida)
        (eq ?m desconocida)
        (eq ?c desconocido)
        (< (min ?d ?h ?n ?t ?l) 0)
        (member$ desconocida ?cond)
        (member$ desconocido ?mat)
        (neq (= ?d 0) (= ?h 0))))
  =>
  (assert
    (bloqueo (persona ?p)
      (motivo "Completar los datos funcionales, el tiempo tolerado y los recursos; revisar la coherencia de dias y minutos habituales."))))

(defrule VALORACION::disponibilidad-insuficiente
  (Persona (id ?p) (diasDisponibles ?d) (minutosDisponibles ?t) (minutosTolerados ?l))
  (test
    (or (and (>= ?d 0) (< ?d 3))
        (and (>= ?t 0) (< ?t 30))
        (and (>= ?l 0) (< ?l 30))))
  =>
  (assert
    (bloqueo (persona ?p)
      (motivo "La disponibilidad o tolerancia no permite tres sesiones de 30 minutos."))))

; -----------------------------------------------------------------------------
; 4. Factores, supervision y objetivos
; -----------------------------------------------------------------------------

(defrule VALORACION::registrar-condicion
  (Persona (id ?p) (tieneCondicion $? ?c $?))
  =>
  (assert (factor (persona ?p) (tipo ?c))))

(defrule VALORACION::registrar-caida
  (Persona (id ?p) (caidasRecientes si))
  =>
  (assert (factor (persona ?p) (tipo caidas))))

(defrule VALORACION::registrar-movilidad
  (Persona (id ?p) (movilidad limitada))
  =>
  (assert (factor (persona ?p) (tipo movilidad-limitada))))

(defrule VALORACION::registrar-ayuda
  (Persona (id ?p) (autonomia ?a&ayuda_parcial|dependiente))
  =>
  (assert (factor (persona ?p) (tipo ?a))))

(defrule VALORACION::registrar-inactividad
  (Persona (id ?p) (diasActividadHabitual 0))
  =>
  (assert (factor (persona ?p) (tipo sedentarismo))))

(defrule VALORACION::precaucion-funcional
  (factor (persona ?p) (tipo caidas|movilidad-limitada|ayuda_parcial|dependiente))
  =>
  (assert (factor (persona ?p) (tipo requiere-supervision))))

(defrule VALORACION::falta-supervision
  (factor (persona ?p) (tipo requiere-supervision))
  (Persona (id ?p) (supervisionDisponible ~si))
  =>
  (assert
    (bloqueo (persona ?p)
      (motivo "Falta la supervision requerida para este perfil."))))

(defrule VALORACION::aplicar-pauta
  (factor (persona ?p) (tipo ?c))
  (pauta (condicion ?c) (objetivo $? ?o $?) (precaucion ?a) (fuente ?f))
  =>
  (assert (prioridad (persona ?p) (tipo ?o)))
  (assert
    (aviso (persona ?p)
      (mensaje (str-cat ?a " [" ?f "]")))))

(defrule VALORACION::frecuencia-de-la-pauta
  (factor (persona ?p) (tipo ?c))
  (pauta (condicion ?c) (dias ?n))
  =>
  (assert (frecuencia (persona ?p) (condicion ?c) (dias ?n))))

; Con las dos condiciones la guia sube a cinco dias [Ejercicio fisico es salud PDF 55].
(defrule VALORACION::diabetes-con-obesidad
  (factor (persona ?p) (tipo diabetes))
  (factor (persona ?p) (tipo obesidad))
  ?f <- (frecuencia (persona ?p) (condicion diabetes) (dias ~5))
  =>
  (modify ?f (dias 5)))

(defrule VALORACION::alargar-cierre
  (factor (persona ?p) (tipo ?c))
  (pauta (condicion ?c) (cierreProlongado si))
  =>
  (assert (ajuste (persona ?p) (tipo cierre-prolongado) (condicion ?c))))

(defrule VALORACION::aerobico-por-bloques
  (factor (persona ?p) (tipo ?c))
  (pauta (condicion ?c) (porBloques si))
  =>
  (assert (ajuste (persona ?p) (tipo por-bloques) (condicion ?c))))

; Cualquier enfermedad declarada, o la dependencia, exige autorizacion medica.
(defrule VALORACION::falta-autorizacion
  (Persona (id ?p) (autonomia ?a) (tieneCondicion $?c) (autorizacionMedica ?ok))
  (test (or (eq ?ok no)
            (and (or (> (length$ ?c) 0) (eq ?a dependiente)) (neq ?ok si))))
  =>
  (assert (bloqueo (persona ?p)
    (motivo "Falta la autorizacion medica para realizar ejercicio."))))

(defrule VALORACION::falta-lista-en-dependencia
  (Persona (id ?p) (autonomia dependiente) (actividadesIndicadas))
  =>
  (assert (bloqueo (persona ?p)
    (motivo "Con dependencia, un profesional debe indicar las actividades permitidas."))))

(defrule VALORACION::condicion-no-cubierta
  (Persona (id ?p) (tieneCondicion $? ?c&~desconocida&~lesion_pie_diabetico&~dolor_precordial $?))
  (not (pauta (condicion ?c)))
  =>
  (assert
    (bloqueo (persona ?p)
      (motivo (str-cat "Condicion sin pauta en el catalogo: " ?c)))))

(defrule VALORACION::suspension
  (factor (persona ?p) (tipo ?c&lesion_pie_diabetico|dolor_precordial))
  =>
  (assert
    (bloqueo (persona ?p)
      (motivo (str-cat "Suspender y revisar la situacion declarada: " ?c " [Riesgo Cardiovascular PDF 50; HRU Malaga PDF 7]")))))

(defrule VALORACION::objetivo-caidas
  (factor (persona ?p) (tipo caidas))
  =>
  (assert (prioridad (persona ?p) (tipo equilibrio))))

(defrule VALORACION::objetivo-sedentarismo
  (factor (persona ?p) (tipo sedentarismo))
  =>
  (assert (objetivo (persona ?p) (tipo progresion-gradual)))
  (assert
    (aviso (persona ?p)
      (mensaje "Inicio aerobico breve. Revisar la tolerancia antes de aumentar el volumen [Ayuntamiento Madrid PDF 32]."))))

(defrule VALORACION::objetivos-generales
  (Persona (id ?p))
  =>
  (foreach ?o (create$ resistencia flexibilidad movilidad)
    (assert (objetivo (persona ?p) (tipo ?o)))))

; Conocimiento de valoracion. Las fichas anteriores sin experiencia declarada
; conservan su volumen habitual; no se presupone que hayan superado una fase.
(deffunction MAIN::nivel-de-forma (?dias ?minutos ?experiencia)
  (if (or (= ?dias 0) (eq ?experiencia iniciando)) then (return inicial))
  (if (eq ?experiencia objetivo_alcanzado) then (return mantenimiento))
  (if (eq ?experiencia inicial_superado) then (return mejora))
  (if (and (< ?dias 3) (< ?minutos 30)) then (return inicial))
  (return habitual))

(defrule VALORACION::experiencia-incoherente
  (Persona (id ?p) (diasActividadHabitual 0)
           (experienciaPrograma inicial_superado|objetivo_alcanzado))
  =>
  (assert (bloqueo (persona ?p)
    (motivo "Revisar el nivel declarado: no hay actividad habitual actual."))))

; El umbral de 80 es una convencion del prototipo: solo cambia la prioridad
; de equilibrio cuando ademas hay inactividad o limitacion (Madrid PDF 34, 41-44).
(defrule VALORACION::prioridad-preventiva
  (Persona (id ?p) (edad ?edad&:(>= ?edad 80)))
  (factor (persona ?p) (tipo sedentarismo|movilidad-limitada))
  =>
  (assert (prioridad (persona ?p) (tipo equilibrio)))
  (assert (aviso (persona ?p)
    (mensaje "Prioridad preventiva de equilibrio por edad y situacion funcional."))))

(defrule VALORACION::inferir-perfil
  (declare (salience -10))
  (Persona (id ?p) (diasActividadHabitual ?d) (minutosActividadHabitual ?h)
           (experienciaPrograma ?exp) (tieneCondicion $?cond) (esfuerzoIndicado ?limite))
  (not (bloqueo (persona ?p)))
  (not (object (is-a PerfilDeEjercicio) (persona ?p)))
  =>
  (bind ?nivel (nivel-de-forma ?d ?h ?exp))
  (bind ?adaptacion ordinaria)
  (bind ?esfuerzo conversacional)
  (if (eq ?nivel inicial) then (bind ?esfuerzo suave))
  (if (eq ?nivel mantenimiento) then (bind ?esfuerzo habitual_tolerado))
  (if (any-factp ((?f factor))
        (and (eq ?f:persona ?p) (eq ?f:tipo requiere-supervision)))
    then (bind ?adaptacion supervisada) (bind ?esfuerzo suave))
  (if (> (length$ ?cond) 0)
    then
      (if (eq ?adaptacion ordinaria) then (bind ?adaptacion clinica))
      (if (eq ?limite sin_dato) then (bind ?esfuerzo segun_pauta)))
  ; Si consta un techo de esfuerzo, aplicarlo tambien a las fichas sin enfermedad.
  (if (eq ?limite suave) then (bind ?esfuerzo suave))
  (if (and (eq ?limite conversacional) (neq ?esfuerzo suave))
    then (bind ?esfuerzo conversacional))
  (make-instance of PerfilDeEjercicio (persona ?p) (nivel ?nivel)
    (adaptacion ?adaptacion) (esfuerzo ?esfuerzo)))

(defrule VALORACION::objetivo-prioritario
  (prioridad (persona ?p) (tipo ?o))
  =>
  (assert (objetivo (persona ?p) (tipo ?o))))

(defrule VALORACION::fortalecimiento-en-mejora
  (object (is-a PerfilDeEjercicio) (persona ?p) (nivel mejora) (adaptacion ordinaria))
  =>
  (assert (prioridad (persona ?p) (tipo fuerza))))

; -----------------------------------------------------------------------------
; 5. Seleccion de actividades compatibles
; -----------------------------------------------------------------------------

; Todos los vetos se calculan antes de admitir candidatos. Una indicacion
; general nunca anula un veto de material, autonomia o condicion concurrente.
(defrule SELECCION::excluir-por-condicion
  (factor (persona ?p) (tipo ?c))
  (actividad (id ?a) (evitar $? ?c $?) (fuente ?f))
  =>
  (assert
    (exclusion (persona ?p) (actividad ?a)
      (motivo (str-cat ?c " [" ?f "]")))))

(defrule SELECCION::excluir-por-material
  (Persona (id ?p) (disponeMaterial $?m))
  (actividad (id ?a) (material $? ?f $?))
  (test (not (member$ ?f ?m)))
  =>
  (assert
    (exclusion (persona ?p) (actividad ?a)
      (motivo (str-cat "Falta " ?f)))))

(defrule SELECCION::excluir-por-autonomia
  (factor (persona ?p) (tipo requiere-supervision))
  (actividad (id ?a) (precisaAutonomia si))
  =>
  (assert
    (exclusion (persona ?p) (actividad ?a)
      (motivo "Requiere moverse con autonomia."))))

(defrule SELECCION::excluir-por-supervision
  (Persona (id ?p) (supervisionDisponible ~si))
  (actividad (id ?a) (precisaSupervision si))
  =>
  (assert
    (exclusion (persona ?p) (actividad ?a)
      (motivo "Requiere acompanamiento."))))

(defrule SELECCION::excluir-fuera-de-indicacion
  (Persona (id ?p) (actividadesIndicadas $?lista))
  (actividad (id ?a))
  (test (and (> (length$ ?lista) 0)
             (not (member$ ?a ?lista))))
  =>
  (assert
    (exclusion (persona ?p) (actividad ?a)
      (motivo "Fuera de las actividades indicadas."))))

(defrule SELECCION::admitir-actividad
  (declare (salience -10))
  (actividad (id ?a) (familia ?f))
  (Persona (id ?p))
  (not (exclusion (persona ?p) (actividad ?a)))
  (not (bloqueo (persona ?p)))
  =>
  (assert (candidata (persona ?p) (actividad ?a) (familia ?f))))

; Las actividades que la guia aconseja para una condicion pasan por delante,
; siempre que hayan superado todos los vetos.
(defrule SELECCION::recomendar-por-condicion
  (declare (salience -20))
  (factor (persona ?p) (tipo ?c))
  (actividad (id ?a) (recomendada $? ?c $?))
  (candidata (persona ?p) (actividad ?a))
  =>
  (assert (recomendacion (persona ?p) (actividad ?a) (condicion ?c))))

; -----------------------------------------------------------------------------
; 6. Construccion de la semana
; -----------------------------------------------------------------------------

(deffunction MAIN::es-prioridad (?p ?objetivo)
  (return (any-factp ((?r prioridad)) (and (eq ?r:persona ?p) (eq ?r:tipo ?objetivo)))))

; Una opcion fija la actividad aerobica, el primer ejercicio complementario y
; el cierre. El calentamiento usa todos los movimientos compatibles.
(defrule PLANIFICACION::combinar
  (candidata (persona ?p) (familia aerobica) (actividad ?a))
  (exists (candidata (persona ?p) (familia inicio)))
  (candidata (persona ?p) (familia ?f&fuerza|flexibilidad|equilibrio) (actividad ?b))
  (candidata (persona ?p) (familia cierre) (actividad ?c))
  (actividad (id ?b) (objetivo ?o))
  =>
  (assert (opcion-sesion (persona ?p) (aerobica ?a) (complemento ?b) (cierre ?c) (familia ?f)
    (prioritaria (es-prioridad ?p ?o))
    (recomendaciones (length$ (find-all-facts ((?r recomendacion))
      (and (eq ?r:persona ?p) (eq ?r:actividad ?a))))))))

(deffunction MAIN::hay-familia (?p ?familia)
  (return (any-factp ((?c candidata)) (and (eq ?c:persona ?p) (eq ?c:familia ?familia)))))

(defrule PLANIFICACION::falta-equilibrio
  (factor (persona ?p) (tipo caidas))
  (not (bloqueo (persona ?p)))
  (not (candidata (persona ?p) (familia equilibrio)))
  =>
  (assert (bloqueo (persona ?p)
    (motivo "Falta un ejercicio compatible para el objetivo de equilibrio por caidas."))))

(defrule PLANIFICACION::contar-combinaciones
  (declare (salience -10))
  (object (is-a PerfilDeEjercicio) (persona ?p))
  (not (bloqueo (persona ?p)))
  (not (combinaciones (persona ?p)))
  =>
  (assert (combinaciones (persona ?p)
    (numero (length$ (find-all-facts ((?o opcion-sesion)) (eq ?o:persona ?p)))))))

(defrule PLANIFICACION::sin-variedad
  (combinaciones (persona ?p) (numero 0|1))
  =>
  (bind ?faltan (create$))
  (foreach ?fase (create$ inicio aerobica cierre)
    (if (not (hay-familia ?p ?fase)) then (bind ?faltan (create$ ?faltan ?fase))))
  (if (not (or (hay-familia ?p fuerza) (hay-familia ?p equilibrio) (hay-familia ?p flexibilidad)))
    then (bind ?faltan (create$ ?faltan complemento)))
  (bind ?motivo "Solo hay una combinacion compatible; no permite variar la semana.")
  (if (> (length$ ?faltan) 0) then
    (bind ?motivo (str-cat "Faltan actividades compatibles para: " (implode$ ?faltan) ".")))
  (assert (bloqueo (persona ?p) (motivo ?motivo))))

; Con varias condiciones manda la mas limitante: la que aconseja menos dias.
(deffunction MAIN::dias-de-la-pauta (?p)
  (bind ?dias 0)
  (do-for-all-facts ((?f frecuencia)) (eq ?f:persona ?p)
    (if (or (= ?dias 0) (< ?f:dias ?dias)) then (bind ?dias ?f:dias)))
  (return ?dias))

(deffunction MAIN::contar-familia (?p $?familias)
  (return (length$ (find-all-facts ((?c candidata))
    (and (eq ?c:persona ?p) (member$ ?c:familia ?familias))))))

; Dias: los habituales o los de la pauta, dentro de los disponibles. Quien
; empieza no parte de sus habitos, sino de tres dias o de los de la pauta.
(defrule PLANIFICACION::decidir-dias
  (combinaciones (persona ?p) (numero ?c&:(> ?c 1)))
  (object (is-a PerfilDeEjercicio) (persona ?p) (nivel ?nivel))
  (Persona (id ?p) (diasActividadHabitual ?d) (diasDisponibles ?n))
  =>
  (bind ?dias (max 3 (dias-de-la-pauta ?p)))
  (if (neq ?nivel inicial) then (bind ?dias (max ?dias ?d)))
  ; Si todos los complementos son de fuerza, espaciar incluso al repetir la semana.
  (if (= (contar-familia ?p equilibrio flexibilidad) 0) then (bind ?dias 3))
  (assert (semana (persona ?p) (dias (min ?n ?dias)))))

; Tiempos: reparte la sesion en inicio, parte principal y final, y fija cuantos
; ejercicios complementarios caben junto al trabajo aerobico.
(defrule PLANIFICACION::decidir-tiempos
  (semana (persona ?p) (dias ?dias))
  (object (is-a PerfilDeEjercicio) (persona ?p) (nivel ?nivel) (esfuerzo ?esfuerzo))
  (volumen (nivel ?nivel) (maximo ?maximo) (aerobico ?tope) (ejercicios ?ejercicios))
  (Persona (id ?p) (diasActividadHabitual ?d) (minutosActividadHabitual ?h)
    (minutosDisponibles ?t) (minutosTolerados ?l))
  (not (calendario (persona ?p)))
  (not (programa (persona ?p)))
  =>
  ; Duracion: la que permiten el nivel, la agenda y la tolerancia, de cinco en cinco.
  (bind ?total (* 5 (div (min ?t ?l ?maximo) 5)))
  ; Quien empieza y debe practicar a menudo hace sesiones cortas.
  (if (and (eq ?nivel inicial) (> ?dias 3)) then (bind ?total 30))
  (bind ?inicio 5)
  (if (>= ?total 40) then (bind ?inicio 10))
  (if (>= ?total 75) then (bind ?inicio 15))
  (bind ?final ?inicio)
  (if (any-factp ((?a ajuste)) (and (eq ?a:persona ?p) (eq ?a:tipo cierre-prolongado)))
    then (bind ?final (+ ?final 5)))
  (bind ?bloque (- ?total ?inicio ?final))

  ; El volumen aerobico parte del habitual, redondeado a cinco minutos.
  (if (neq ?nivel inicial) then
    (bind ?habitual (max 10 (* 5 (div (+ 2 (div (* ?d ?h) ?dias)) 5))))
    (if (es-prioridad ?p resistencia) then (bind ?habitual (+ ?habitual 5)))
    (bind ?tope (min ?tope ?habitual)))
  ; Si lo prioritario es la resistencia, parte del complemento pasa al aerobico.
  (if (and (es-prioridad ?p resistencia)
           (not (or (es-prioridad ?p fuerza) (es-prioridad ?p equilibrio) (es-prioridad ?p flexibilidad))))
    then (bind ?ejercicios (- ?ejercicios 1)))
  ; Reservar al menos diez minutos de aerobico; cada ejercicio ocupa cinco.
  (bind ?ejercicios (max 1 (min ?ejercicios (div (- ?bloque 10) 5))))
  ; Con una sola aerobica y un solo cierre, la variedad depende del complemento.
  (if (= 1 (* (contar-familia ?p aerobica) (contar-familia ?p cierre))) then
    (bind ?ejercicios (min ?ejercicios (- (contar-familia ?p fuerza equilibrio flexibilidad) 1))))
  (assert (calendario (persona ?p) (numero ?dias) (inicio ?inicio) (bloque ?bloque) (final ?final)
    (topeAerobico ?tope) (ejercicios ?ejercicios) (esfuerzo ?esfuerzo))))

(deffunction MAIN::veces-usada (?p ?actividad)
  (return (length$ (find-all-facts ((?s sesion))
    (and (eq ?s:persona ?p) (member$ ?actividad ?s:complemento))))))

; Anade al primer ejercicio otros de la misma familia hasta llegar a ?n. Si no
; hay bastantes, sigue con equilibrio o flexibilidad, nunca con mas fuerza.
(deffunction MAIN::completar-ejercicios (?p ?primero ?familia ?n)
  (bind ?bloque (create$ ?primero))
  (foreach ?f (create$ ?familia equilibrio flexibilidad)
    (do-for-all-facts ((?c candidata)) (and (eq ?c:persona ?p) (eq ?c:familia ?f))
      (if (and (< (length$ ?bloque) ?n) (not (member$ ?c:actividad ?bloque)))
        then (bind ?bloque (create$ ?bloque ?c:actividad)))))
  (return ?bloque))

; Evitar primero la repeticion inmediata y despues reutilizar una sesion.
; Dentro de cada grupo se ponderan las recomendaciones de la pauta, el objetivo
; prioritario y la rotacion de actividades. Gana la opcion de menor coste.
(deffunction MAIN::elegir-sesion (?p ?dia ?anterior ?n)
  (bind ?mejor FALSE)
  (bind ?minimo 10000000)
  (bind ?claveMejor "")
  (do-for-all-facts ((?o opcion-sesion)) (eq ?o:persona ?p)
    (bind ?bloque (completar-ejercicios ?p ?o:complemento ?o:familia ?n))
    (bind ?coste (* 12 (veces-usada ?p ?o:complemento)))
    (bind ?admisible TRUE)
    (do-for-all-facts ((?s sesion)) (eq ?s:persona ?p)
      ; La fuerza necesita un dia de descanso, tambien entre semanas.
      (if (and (eq ?o:familia fuerza) (eq ?s:familiaComplemento fuerza)
               (or (= (- ?dia ?s:dia) 1) (= (- ?dia ?s:dia) 6)))
        then (bind ?admisible FALSE))
      (if (eq ?s:aerobica ?o:aerobica) then (bind ?coste (+ ?coste 2)))
      (if (eq ?s:cierre ?o:cierre) then (bind ?coste (+ ?coste 2)))
      (if (and (eq ?s:aerobica ?o:aerobica)
               (subsetp ?s:complemento ?bloque) (subsetp ?bloque ?s:complemento))
        then
          ; Cambiar solo el cierre respecto al dia anterior tambien es poca variedad.
          (if (= ?s:dia ?anterior) then (bind ?coste (+ ?coste 8)))
          (if (eq ?s:cierre ?o:cierre) then
            (bind ?coste (+ ?coste 1000))
            (if (= ?s:dia ?anterior) then (bind ?coste (+ ?coste 10000))))))
    (bind ?coste (- ?coste (* 15 ?o:recomendaciones)))
    (if (eq ?o:prioritaria TRUE) then (bind ?coste (- ?coste 18)))
    ; En empate, reservar un turno para fortalecimiento funcional.
    (if (eq ?o:familia fuerza) then (bind ?coste (- ?coste 1)))
    (bind ?clave (str-cat ?o:complemento "/" ?o:aerobica "/" ?o:cierre))
    (if (and ?admisible (or (< ?coste ?minimo)
                            (and (= ?coste ?minimo) (< (str-compare ?clave ?claveMejor) 0))))
      then (bind ?mejor ?o) (bind ?minimo ?coste) (bind ?claveMejor ?clave)))
  (return ?mejor))

(deffunction MAIN::dia-relativo (?i ?n)
  (return (+ 1 (div (* (- ?i 1) 7) ?n))))

(defrule PLANIFICACION::programar-dia
  ?cal <- (calendario (persona ?p) (indice ?i) (numero ?n&:(<= ?i ?n)) (inicio ?inicio)
            (bloque ?bloque) (final ?final) (topeAerobico ?tope) (ejercicios ?max) (esfuerzo ?esfuerzo))
  =>
  (bind ?dia (dia-relativo ?i ?n))
  (bind ?e (elegir-sesion ?p ?dia (dia-relativo (- ?i 1) ?n) ?max))
  (bind ?ejercicios (completar-ejercicios ?p (fact-slot-value ?e complemento) (fact-slot-value ?e familia) ?max))
  (bind ?funcional (* 5 (length$ ?ejercicios)))
  ; El limite aerobico puede acortar la sesion, pero nunca por debajo de 30 minutos.
  (bind ?principal (max (min ?tope (- ?bloque ?funcional)) (- 30 ?inicio ?funcional ?final)))
  (bind ?movilidad (create$))
  (do-for-all-facts ((?c candidata)) (and (eq ?c:persona ?p) (eq ?c:familia inicio))
    (bind ?movilidad (create$ ?movilidad ?c:actividad)))
  (assert (sesion (persona ?p) (dia ?dia) (calentamiento ?movilidad)
    (aerobica (fact-slot-value ?e aerobica)) (complemento ?ejercicios)
    (familiaComplemento (fact-slot-value ?e familia)) (cierre (fact-slot-value ?e cierre))
    (esfuerzo ?esfuerzo) (inicio ?inicio) (principal ?principal) (funcional ?funcional)
    (final ?final) (total (+ ?inicio ?principal ?funcional ?final))))
  (modify ?cal (indice (+ ?i 1))))

(defrule PLANIFICACION::reunir-programa
  ?cal <- (calendario (persona ?p) (indice ?i) (numero ?n&:(> ?i ?n)))
  =>
  (bind ?dias (create$))
  (loop-for-count (?indice 1 ?n) (bind ?dias (create$ ?dias (dia-relativo ?indice ?n))))
  (assert (programa (persona ?p) (diasPorSemana ?n) (dias ?dias)))
  (retract ?cal))

; -----------------------------------------------------------------------------
; 7. Explicacion del programa o de la abstencion
; -----------------------------------------------------------------------------

; Añadir a los objetivos explicados el trabajo complementario realmente elegido.
(defrule SALIDA::objetivo-programado
  (sesion (persona ?p) (complemento $? ?id $?))
  (actividad (id ?id) (objetivo ?o))
  =>
  (assert (objetivo (persona ?p) (tipo ?o))))

(defrule SALIDA::valoracion-pendiente
  (bloqueo (persona ?p))
  =>
  (assert (valoracion (persona ?p) (perfil pendiente))))

(defrule SALIDA::valoracion-con-programa
  (programa (persona ?p))
  (object (is-a PerfilDeEjercicio) (persona ?p) (adaptacion ?adaptacion))
  =>
  (assert (valoracion (persona ?p) (perfil ?adaptacion))))

(deffunction MAIN::descripcion-esfuerzo (?esfuerzo)
  (switch ?esfuerzo
    (case suave then (return "suave, con pausas"))
    (case conversacional then (return "a un ritmo que permita hablar"))
    (case habitual_tolerado then (return "al ritmo habitual ya tolerado"))
    (default (return "dentro del esfuerzo indicado por el profesional"))))

(deffunction MAIN::explicar-actividad (?id)
  (do-for-fact ((?a actividad)) (eq ?a:id ?id)
    (printout t "  " ?id " (" ?a:objetivo "): " ?a:tecnica " [" ?a:fuente "]" crlf)))

(deffunction MAIN::mostrar-sesion (?s)
  (bind ?p (fact-slot-value ?s persona))
  (printout t "  Dia " (fact-slot-value ?s dia) " (" (fact-slot-value ?s total) " min)" crlf
    "    Inicio " (fact-slot-value ?s inicio) " min: empezar muy suave y mover las articulaciones ("
    (implode$ (fact-slot-value ?s calentamiento)) ")." crlf
    "    Aerobico " (fact-slot-value ?s principal) " min: " (fact-slot-value ?s aerobica) ", "
    (descripcion-esfuerzo (fact-slot-value ?s esfuerzo)))
  (if (any-factp ((?a ajuste)) (and (eq ?a:persona ?p) (eq ?a:tipo por-bloques)))
    then (printout t ", en bloques de 8-10 min con descansos de 2-3 min"))
  (printout t "." crlf
    "    Complemento " (fact-slot-value ?s funcional) " min: "
    (implode$ (fact-slot-value ?s complemento)) " (5 min por ejercicio, con descansos)." crlf
    "    Final " (fact-slot-value ?s final) " min: bajar el ritmo poco a poco y acabar con "
    (fact-slot-value ?s cierre) "." crlf))

(defrule SALIDA::mostrar-resumen
  (declare (salience -40))
  (valoracion (persona ?p) (perfil ?v))
  (not (atendida (persona ?p)))
  =>
  (assert (atendida (persona ?p)))
  (printout t crlf "Persona: " ?p " | Perfil: " ?v crlf)
  (do-for-instance ((?perfil PerfilDeEjercicio)) (eq ?perfil:persona ?p)
    (printout t "Nivel: " ?perfil:nivel " | Adaptacion: " ?perfil:adaptacion
                " | Esfuerzo central: " (descripcion-esfuerzo ?perfil:esfuerzo) crlf))
  (printout t "Factores:")
  (do-for-all-facts ((?f factor)) (eq ?f:persona ?p)
    (printout t " " ?f:tipo))

  (printout t crlf "Objetivos:")
  (do-for-all-facts ((?o objetivo)) (eq ?o:persona ?p)
    (printout t " " ?o:tipo))

  (printout t crlf "Objetivos prioritarios:")
  (do-for-all-facts ((?r prioridad)) (eq ?r:persona ?p)
    (printout t " " ?r:tipo))

  (printout t crlf "Avisos:" crlf)
  (do-for-all-facts ((?a aviso)) (eq ?a:persona ?p)
    (printout t "  " ?a:mensaje crlf))
  (do-for-all-facts ((?b bloqueo)) (eq ?b:persona ?p)
    (printout t "  " ?b:motivo crlf))

  (printout t "Actividades preferentes:" crlf)
  (do-for-all-facts ((?r recomendacion)) (eq ?r:persona ?p)
    (printout t "  " ?r:actividad ": aconsejada por la guia para " ?r:condicion crlf))

  (printout t "Actividades excluidas:" crlf)
  (do-for-all-facts ((?e exclusion)) (eq ?e:persona ?p)
    (printout t "  " ?e:actividad ": " ?e:motivo crlf))

  (printout t "Sesiones:" crlf)
  (if (eq ?v pendiente)
    then
      (printout t "  Sin programa." crlf)
    else
      (do-for-all-facts ((?f frecuencia)) (eq ?f:persona ?p)
        (printout t "  Dias aconsejados por " ?f:condicion ": " ?f:dias crlf))
      (printout t "  Los tiempos incluyen pausas; ajustar el esfuerzo a la tolerancia y a la pauta declarada." crlf)
      (bind ?usadas (create$))
      (do-for-all-facts ((?s sesion)) (eq ?s:persona ?p)
        (mostrar-sesion ?s)
        (foreach ?a (create$ ?s:calentamiento ?s:aerobica ?s:complemento ?s:cierre)
          (if (not (member$ ?a ?usadas)) then (bind ?usadas (create$ ?usadas ?a)))))
      (printout t "Como se hace cada ejercicio:" crlf)
      (printout t "  Movilidad: 5 o 6 repeticiones lentas. Fuerza: 2 series de 8 a 15, sin aguantar la respiracion. Estiramientos: de 10 a 30 segundos, sin dolor." crlf)
      (foreach ?a ?usadas (explicar-actividad ?a))))

; -----------------------------------------------------------------------------
; 8. Entrevista
; -----------------------------------------------------------------------------

; Entrada por consola. Los numeros seleccionan valores del mismo vocabulario
; que usan las fichas y el catalogo OWL. Cancelar descarta la ficha completa.
(deffunction ENTRADA::linea (?pregunta)
  (printout t ?pregunta " > ")
  (bind ?respuesta (readline))
  (if (or (eq ?respuesta EOF) (eq ?respuesta "cancelar")) then (return FALSE))
  (return (explode$ ?respuesta)))

(deffunction ENTRADA::entero (?pregunta ?min ?max)
  (while TRUE do
    (bind ?datos (linea (str-cat ?pregunta " (" ?min "-" ?max ")")))
    (if (eq ?datos FALSE) then (return FALSE))
    (if (= (length$ ?datos) 1) then
      (bind ?n (nth$ 1 ?datos))
      (if (and (integerp ?n) (>= ?n ?min) (<= ?n ?max)) then (return ?n)))
    (printout t "Introduce un entero dentro del intervalo." crlf)))

(deffunction ENTRADA::menu (?pregunta ?multiple $?opciones)
  (printout t crlf ?pregunta crlf)
  (loop-for-count (?i 1 (length$ ?opciones))
    (printout t "  " ?i ". " (nth$ ?i ?opciones) crlf))
  (if ?multiple then (printout t "  0. Ninguno. Puedes elegir varios numeros separados por espacios." crlf))
  (while TRUE do
    (bind ?datos (linea "Seleccion"))
    (if (eq ?datos FALSE) then (return FALSE))
    (if (and ?multiple (eq ?datos (create$ 0))) then (return (create$)))
    (bind ?ok (and (> (length$ ?datos) 0) (or ?multiple (= (length$ ?datos) 1))))
    (bind ?elegidos (create$))
    (foreach ?n ?datos
      (if (and (integerp ?n) (>= ?n 1) (<= ?n (length$ ?opciones))) then
        (bind ?valor (nth$ ?n ?opciones))
        (if (not (member$ ?valor ?elegidos)) then (bind ?elegidos (create$ ?elegidos ?valor)))
        else (bind ?ok FALSE)))
    (if (and (> (length$ ?elegidos) 1)
             (or (member$ desconocida ?elegidos) (member$ desconocido ?elegidos)))
      then (bind ?ok FALSE))
    (if ?ok then
      (if ?multiple then (return ?elegidos) else (return (nth$ 1 ?elegidos))))
    (printout t "Seleccion no valida. Revisa los numeros del menu." crlf)))

(deffunction ENTRADA::recoger ()
  (printout t "Entrevista de ejercicio. Escribe cancelar para salir." crlf)
  (bind ?edad (entero "Edad en anos" 65 120))
  (if (eq ?edad FALSE) then (return FALSE))
  (bind ?aut (menu "Autonomia en las actividades cotidianas" FALSE independiente ayuda_parcial dependiente desconocida))
  (if (eq ?aut FALSE) then (return FALSE))
  (bind ?mov (menu "Movilidad actual" FALSE sin_limitacion limitada desconocida))
  (if (eq ?mov FALSE) then (return FALSE))
  (bind ?caidas (menu "Ha tenido caidas recientes?" FALSE si no desconocido))
  (if (eq ?caidas FALSE) then (return FALSE))
  (bind ?sup (menu "Hay alguien disponible para supervisar?" FALSE si no desconocido))
  (if (eq ?sup FALSE) then (return FALSE))
  (bind ?d (entero "Dias activos por semana habitualmente" 0 7))
  (if (eq ?d FALSE) then (return FALSE))
  (bind ?h 0)
  (bind ?exp iniciando)
  (if (> ?d 0) then
    (bind ?h (entero "Minutos habituales por dia activo" 1 600))
    (if (eq ?h FALSE) then (return FALSE))
    (bind ?exp (menu "En que fase del programa se encuentra?" FALSE iniciando inicial_superado objetivo_alcanzado sin_respuesta))
    (if (eq ?exp FALSE) then (return FALSE)))
  (bind ?dias (entero "Dias disponibles por semana" 0 7))
  (if (eq ?dias FALSE) then (return FALSE))
  (bind ?agenda (entero "Minutos disponibles por sesion" 0 240))
  (if (eq ?agenda FALSE) then (return FALSE))
  (bind ?tolerados (entero "Minutos tolerados en total, con descansos y dentro de su pauta" 0 240))
  (if (eq ?tolerados FALSE) then (return FALSE))
  (bind ?v (nth$ 1 (find-all-facts ((?v vocabulario)) TRUE)))
  (bind ?mat (menu "De que material dispone?" TRUE (fact-slot-value ?v materiales) desconocido))
  (if (eq ?mat FALSE) then (return FALSE))
  (bind ?cond (menu "Condiciones declaradas" TRUE (fact-slot-value ?v condiciones) otra desconocida))
  (if (eq ?cond FALSE) then (return FALSE))
  (bind ?ok (menu "Que autorizacion para realizar ejercicio consta?" FALSE si no no_necesaria desconocida))
  (if (eq ?ok FALSE) then (return FALSE))
  (bind ?limite sin_dato)
  (if (eq ?ok si) then
    (bind ?limite (menu "Que techo de esfuerzo cualitativo consta en su pauta?" FALSE sin_dato suave conversacional))
    (if (eq ?limite FALSE) then (return FALSE)))
  (bind ?indicadas (create$))
  (if (eq ?ok si) then
    (bind ?catalogo (create$))
    (do-for-all-facts ((?a actividad)) TRUE (bind ?catalogo (create$ ?catalogo ?a:id)))
    (bind ?indicadas (menu "Si la pauta solo permite algunas actividades, indicalas, contando inicio y cierre. Si no las limita, escribe 0." TRUE ?catalogo))
    (if (eq ?indicadas FALSE) then (return FALSE)))
  (bind ?id (gensym*))
  (while (any-factp ((?p Persona)) (eq ?p:id ?id)) do (bind ?id (gensym*)))
  (assert (Persona (id ?id) (edad ?edad) (autonomia ?aut) (movilidad ?mov)
    (caidasRecientes ?caidas) (supervisionDisponible ?sup) (autorizacionMedica ?ok)
    (diasActividadHabitual ?d) (minutosActividadHabitual ?h) (experienciaPrograma ?exp)
    (diasDisponibles ?dias) (minutosDisponibles ?agenda) (minutosTolerados ?tolerados)
    (disponeMaterial ?mat) (tieneCondicion ?cond)
    (actividadesIndicadas ?indicadas) (esfuerzoIndicado ?limite)))
  (return ?id))

(deffunction MAIN::entrevista ()
  (if (not (any-factp ((?v vocabulario)) TRUE)) then
    (printout t "Ejecuta (reset) para cargar el catalogo." crlf)
    (return FALSE))
  (bind ?id (ENTRADA::recoger))
  (if (neq ?id FALSE) then
    (printout t "Ficha " ?id " registrada. Ejecuta (run) para ver el resultado." crlf))
  (return ?id))
