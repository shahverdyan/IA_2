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
  (slot minutosActividadHabitual (type INTEGER) (range -1 1440) (default -1))
  (slot diasDisponibles (type INTEGER) (range -1 7) (default -1))
  (slot minutosDisponibles (type INTEGER) (range -1 1440) (default -1))

  ; Tiempo total asumible, incluidas pausas. En perfiles clinicos recoger
  ; los limites de la pauta profesional, tambien para los dias disponibles.
  (slot minutosTolerados (type INTEGER) (range -1 1440) (default -1))

  (slot experienciaPrograma
    (allowed-symbols sin_respuesta iniciando inicial_superado objetivo_alcanzado)
    (default sin_respuesta))
  (slot esfuerzoIndicado (allowed-symbols sin_dato suave conversacional) (default sin_dato))
  (slot alcancePauta (allowed-symbols individual catalogo_general) (default individual))
  (multislot disponeMaterial (type SYMBOL) (default desconocido))
  (multislot tieneCondicion (type SYMBOL) (default desconocida))
  ; Actividades indicadas para esta persona considerando TODAS sus condiciones.
  (multislot actividadesIndicadas (type SYMBOL)))

; Perfil inferido por persona. Se consulta como objeto en la planificación.
(defclass PerfilDeEjercicio (is-a USER) (role concrete) (pattern-match reactive)
  (slot persona (type SYMBOL))
  (slot nivel (allowed-symbols inicial mejora mantenimiento habitual))
  (slot adaptacion (allowed-symbols ordinaria clinica supervisada))
  (slot esfuerzo (allowed-symbols suave conversacional habitual_tolerado segun_pauta)))

(deftemplate atendida (slot persona))
(deftemplate opcion-sesion
  (slot persona) (slot inicio) (slot aerobica) (slot complemento) (slot cierre)
  (slot familia) (slot prioritaria))
(deftemplate calendario
  (slot persona) (slot numero) (slot principal) (slot esfuerzo)
  (slot indice (default 1)))

(deftemplate valoracion (slot persona) (slot perfil))
(deftemplate factor (slot persona) (slot tipo))
(deftemplate objetivo (slot persona) (slot tipo))
(deftemplate prioridad (slot persona) (slot tipo))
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
  (multislot evitar)
  (slot tecnica)
  (slot fuente))

(deftemplate pauta
  (slot condicion)
  (slot objetivo)
  (slot precaucion)
  (slot fuente))

(deftemplate exclusion (slot persona) (slot actividad) (slot motivo))

(deftemplate candidata (slot persona) (slot actividad) (slot familia))

; Corresponde a ProgramaDeEjercicio. Cada dia enlaza con sesion(persona, dia).
(deftemplate programa
  (slot persona)
  (slot diasPorSemana (type INTEGER) (range 3 7))
  (multislot dias (type INTEGER) (range 1 7)))

(deftemplate sesion
  (slot persona)
  (slot dia)
  (slot calentamiento)
  (slot cierre)
  (slot aerobica)
  (slot complemento)
  (slot familiaComplemento)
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

  (vocabulario (materiales banco banda_elastica bicicleta_estatica pared silla) (condiciones cardiovascular colesterol diabetes dolor_precordial lesion_pie_diabetico musculoesqueletica neuropatia_pies obesidad osteoporosis protesis_cadera_reciente respiratoria))

  ; Actividades
  (actividad (id movilidad_hombros) (familia inicio) (objetivo movilidad)
    (tecnica "Movilidad suave de hombros, progresiva, con descansos y sin forzar.")
    (fuente "HRU Malaga PDF 9-11"))

  (actividad (id estirar_munecas) (familia cierre) (objetivo flexibilidad)
    (tecnica "Tras reducir el ritmo, estirar suavemente las munecas con pausas, sin mantener el gesto todo el bloque.")
    (fuente "SEGG/Caja Madrid PDF 25; HRU Malaga PDF 7"))

  (actividad (id paseo) (familia aerobica) (objetivo resistencia)
    (precisaAutonomia si)
    (evitar neuropatia_pies)
    (tecnica "Caminar en llano a un ritmo tolerado.")
    (fuente "SEGG/Caja Madrid PDF 10; Ejercicio fisico es salud PDF 56"))

  (actividad (id paseo_asistido) (familia aerobica) (objetivo resistencia)
    (precisaSupervision si)
    (evitar neuropatia_pies)
    (tecnica "Paseos cortos en llano con la ayuda necesaria y descansos.")
    (fuente "Ayuntamiento Madrid PDF 48-49; Ejercicio fisico es salud PDF 56"))

  (actividad (id bici_estatica) (familia aerobica) (objetivo resistencia)
    (material bicicleta_estatica)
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

  ; Pautas por condicion declarada
  (pauta (condicion cardiovascular) (objetivo resistencia)
    (precaucion "Respetar el esfuerzo y la frecuencia indicados; suspender ante dolor precordial.")
    (fuente "HRU Malaga PDF 7-8"))

  (pauta (condicion diabetes) (objetivo resistencia)
    (precaucion "Seguir el plan personal de control de glucemia y cuidado de los pies.")
    (fuente "Guia Riesgo Cardiovascular PDF 48-53"))

  (pauta (condicion neuropatia_pies) (objetivo resistencia)
    (precaucion "Neuropatia con perdida de sensibilidad declarada: se prioriza el pedaleo para reducir traumatismos en los pies.")
    (fuente "Ejercicio fisico es salud PDF 53, 56"))

  (pauta (condicion osteoporosis) (objetivo fuerza)
    (precaucion "Evitar impacto excesivo y cuidar la postura durante el fortalecimiento.")
    (fuente "Ejercicio fisico es salud PDF 68"))

  (pauta (condicion protesis_cadera_reciente) (objetivo flexibilidad)
    (precaucion "Se omite el estiramiento posterior del muslo en banco en esta fase.")
    (fuente "SEGG/Caja Madrid PDF 23"))

  (pauta (condicion colesterol) (objetivo resistencia)
    (precaucion "Escoger actividad aerobica compatible con la pauta individual.")
    (fuente "SEGG/Caja Madrid PDF 10"))

  (pauta (condicion obesidad) (objetivo resistencia)
    (precaucion "Adaptar el ejercicio aerobico a la capacidad actual.")
    (fuente "Ejercicio fisico es salud cap. 5"))

  (pauta (condicion respiratoria) (objetivo resistencia)
    (precaucion "Aclarar tipo de afeccion y esfuerzo indicado; la guia describe EPOC.")
    (fuente "Ejercicio fisico es salud cap. 7"))

  (pauta (condicion musculoesqueletica) (objetivo movilidad)
    (precaucion "Elegir solo movimientos indicados para la articulacion afectada.")
    (fuente "Ayuntamiento Madrid PDF 49; Ejercicio fisico es salud cap. 11")))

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
  (pauta (condicion ?c) (objetivo ?o) (precaucion ?a) (fuente ?f))
  =>
  (assert (objetivo (persona ?p) (tipo ?o)))
  (assert (prioridad (persona ?p) (tipo ?o)))
  (assert
    (aviso (persona ?p)
      (mensaje (str-cat ?a " [" ?f "]")))))

(deffunction MAIN::requiere-lista (?autonomia ?alcance $?condiciones)
  ; Solo un permiso expreso de actividad general con colesterol aislado
  ; exime de enumerar actividades. Toda lista indicada sigue siendo vinculante.
  (return (or (eq ?autonomia dependiente)
              (and (> (length$ ?condiciones) 0)
                   (not (and (eq ?alcance catalogo_general)
                             (eq ?condiciones (create$ colesterol))))))))

(defrule VALORACION::falta-pauta
  (Persona (id ?p) (autonomia ?a) (tieneCondicion $?c) (alcancePauta ?alcance)
    (autorizacionMedica ?ok) (actividadesIndicadas $?permitidas))
  (test (or (eq ?ok no)
            (and (or (> (length$ ?c) 0) (eq ?a dependiente)) (neq ?ok si))
            (and (requiere-lista ?a ?alcance ?c) (= (length$ ?permitidas) 0))))
  =>
  (assert (bloqueo (persona ?p)
    (motivo "Revisar la indicacion profesional y las actividades permitidas."))))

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
      (motivo "Requiere marcha autonoma."))))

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

; -----------------------------------------------------------------------------
; 6. Construccion de la semana
; -----------------------------------------------------------------------------

; Una opcion es una sesion completa y compatible. La variedad se mide sobre
; estas cuatro actividades, despues de todos los vetos y antes de emitir dias.
(defrule PLANIFICACION::combinar
  (candidata (persona ?p) (familia inicio) (actividad ?i))
  (candidata (persona ?p) (familia aerobica) (actividad ?a))
  (candidata (persona ?p) (familia ?f&fuerza|flexibilidad|equilibrio) (actividad ?b))
  (candidata (persona ?p) (familia cierre) (actividad ?c))
  (actividad (id ?b) (objetivo ?o))
  =>
  (assert (opcion-sesion (persona ?p) (inicio ?i) (aerobica ?a)
    (complemento ?b) (cierre ?c) (familia ?f)
    (prioritaria (any-factp ((?pr prioridad)) (and (eq ?pr:persona ?p) (eq ?pr:tipo ?o)))))))

(deffunction MAIN::hay-familia (?p ?familia)
  (return (any-factp ((?c candidata)) (and (eq ?c:persona ?p) (eq ?c:familia ?familia)))))

(defrule PLANIFICACION::falta-equilibrio
  (factor (persona ?p) (tipo caidas))
  (not (bloqueo (persona ?p)))
  (not (candidata (persona ?p) (familia equilibrio)))
  =>
  (assert (bloqueo (persona ?p)
    (motivo "Falta un ejercicio compatible para el objetivo de equilibrio por caidas."))))

(defrule PLANIFICACION::evaluar-calendario
  (declare (salience -10))
  (object (is-a PerfilDeEjercicio) (persona ?p) (nivel ?nivel) (esfuerzo ?esfuerzo))
  (Persona (id ?p) (diasActividadHabitual ?d) (minutosActividadHabitual ?h)
    (diasDisponibles ?n) (minutosDisponibles ?t) (minutosTolerados ?l))
  (not (bloqueo (persona ?p)))
  (not (calendario (persona ?p)))
  (not (programa (persona ?p)))
  =>
  (bind ?opciones (find-all-facts ((?o opcion-sesion)) (eq ?o:persona ?p)))
  (if (< (length$ ?opciones) 2)
    then
      (bind ?faltan (create$))
      (foreach ?fase (create$ inicio aerobica cierre)
        (if (not (hay-familia ?p ?fase)) then (bind ?faltan (create$ ?faltan ?fase))))
      (if (not (or (hay-familia ?p fuerza) (hay-familia ?p equilibrio) (hay-familia ?p flexibilidad)))
        then (bind ?faltan (create$ ?faltan complemento)))
      (bind ?motivo "Solo hay una combinacion compatible; no permite variar la semana.")
      (if (> (length$ ?faltan) 0) then
        (bind ?motivo (str-cat "Faltan actividades compatibles para: " (implode$ ?faltan) ".")))
      (assert (bloqueo (persona ?p) (motivo ?motivo)))
    else
      (bind ?dias (min ?n (max 3 ?d)))
      (if (eq ?nivel inicial) then (bind ?dias 3))
      ; Si todos los complementos son de fuerza, espaciar incluso al repetir la semana.
      (if (not (or (hay-familia ?p equilibrio) (hay-familia ?p flexibilidad)))
        then (bind ?dias 3))
      ; Limites didacticos del bloque central, incluyendo pausas.
      (bind ?tope 30)
      (if (eq ?nivel inicial) then (bind ?tope 15))
      (bind ?principal (min ?tope (max 5 (div (* ?d ?h) ?dias)) (- (min ?t ?l) 25)))
      (assert (calendario (persona ?p) (numero ?dias) (principal ?principal) (esfuerzo ?esfuerzo)))))

; Evitar primero la repeticion inmediata y despues reutilizar una combinacion.
; Dentro de cada grupo se ponderan el objetivo y la rotacion de componentes.
; Los pesos separan las dos primeras decisiones en semanas de hasta siete dias.
(deffunction MAIN::elegir-sesion (?p ?dia ?anterior)
  (bind ?mejor FALSE)
  (bind ?minimo 10000000)
  (bind ?claveMejor "")
  (do-for-all-facts ((?o opcion-sesion)) (eq ?o:persona ?p)
    (bind ?coste 0)
    (bind ?admisible TRUE)
    (bind ?usosComplemento 0)
    (do-for-all-facts ((?s sesion)) (eq ?s:persona ?p)
      (if (and (eq ?o:familia fuerza) (eq ?s:familiaComplemento fuerza)
               (or (= (- ?dia ?s:dia) 1) (= (- ?dia ?s:dia) 6)))
        then (bind ?admisible FALSE))
      (if (eq ?s:complemento ?o:complemento) then
        (bind ?usosComplemento (+ ?usosComplemento 1)))
      (foreach ?igual (create$ (eq ?s:calentamiento ?o:inicio) (eq ?s:cierre ?o:cierre)
                               (eq ?s:aerobica ?o:aerobica) (eq ?s:complemento ?o:complemento))
        (if ?igual then (bind ?coste (+ ?coste 2))))
      (if (and (eq ?s:calentamiento ?o:inicio) (eq ?s:cierre ?o:cierre)
               (eq ?s:aerobica ?o:aerobica) (eq ?s:complemento ?o:complemento))
        then
          (bind ?coste (+ ?coste 1000))
          (if (= ?s:dia ?anterior) then (bind ?coste (+ ?coste 10000)))))
    ; Un complemento prioritario gana mas turnos, conservando alternativas.
    (bind ?coste (+ ?coste (* ?usosComplemento 12)))
    (if (eq ?o:prioritaria TRUE) then (bind ?coste (- ?coste 18)))
    ; En empate, reservar un turno para fortalecimiento funcional.
    (if (eq ?o:familia fuerza) then (bind ?coste (- ?coste 1)))
    (bind ?clave (str-cat ?o:complemento "/" ?o:aerobica "/" ?o:inicio "/" ?o:cierre))
    (if (and ?admisible (or (< ?coste ?minimo)
                            (and (= ?coste ?minimo) (< (str-compare ?clave ?claveMejor) 0))))
      then (bind ?mejor ?o) (bind ?minimo ?coste) (bind ?claveMejor ?clave)))
  (return ?mejor))

(deffunction MAIN::dia-relativo (?i ?n)
  (return (+ 1 (div (* (- ?i 1) 7) ?n))))

(defrule PLANIFICACION::programar-dia
  ?cal <- (calendario (persona ?p) (indice ?i) (numero ?n&:(<= ?i ?n))
                       (principal ?min) (esfuerzo ?esfuerzo))
  =>
  (bind ?dia (dia-relativo ?i ?n))
  (bind ?e (elegir-sesion ?p ?dia (dia-relativo (- ?i 1) ?n)))
  (assert (sesion (persona ?p) (dia ?dia)
    (calentamiento (fact-slot-value ?e inicio)) (aerobica (fact-slot-value ?e aerobica))
    (complemento (fact-slot-value ?e complemento)) (familiaComplemento (fact-slot-value ?e familia))
    (cierre (fact-slot-value ?e cierre)) (esfuerzo ?esfuerzo)
    (inicio 10) (principal ?min) (funcional 5) (final 10) (total (+ ?min 25))))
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
  (sesion (persona ?p) (complemento ?id))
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
    (printout t "    " ?id " (" ?a:objetivo "): " ?a:tecnica " [" ?a:fuente "]" crlf)))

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

  (printout t "Actividades excluidas:" crlf)
  (do-for-all-facts ((?e exclusion)) (eq ?e:persona ?p)
    (printout t "  " ?e:actividad ": " ?e:motivo crlf))

  (printout t "Sesiones:" crlf)
  (if (eq ?v pendiente)
    then
      (printout t "  Sin programa." crlf)
    else
      (printout t "  Los bloques incluyen pausas; ajustar el esfuerzo a la tolerancia y a la pauta declarada." crlf)
      (do-for-all-facts ((?s sesion)) (eq ?s:persona ?p)
        (printout t "  Dia " ?s:dia " (" ?s:total " min): " ?s:calentamiento " " ?s:inicio
          " min, " ?s:aerobica " (" (descripcion-esfuerzo ?s:esfuerzo) "), reduciendo el ritmo al finalizar, " ?s:principal " min, "
          ?s:complemento " con pausas " ?s:funcional " min, "
          ?s:cierre " y recuperacion " ?s:final " min." crlf)
        (explicar-actividad ?s:calentamiento)
        (explicar-actividad ?s:aerobica)
        (explicar-actividad ?s:complemento)
        (explicar-actividad ?s:cierre))))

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
    (bind ?h (entero "Minutos habituales por dia activo" 1 1440))
    (if (eq ?h FALSE) then (return FALSE))
    (bind ?exp (menu "En que fase del programa se encuentra?" FALSE iniciando inicial_superado objetivo_alcanzado sin_respuesta))
    (if (eq ?exp FALSE) then (return FALSE)))
  (bind ?dias (entero "Dias disponibles por semana" 0 7))
  (if (eq ?dias FALSE) then (return FALSE))
  (bind ?agenda (entero "Minutos disponibles por sesion" 0 1440))
  (if (eq ?agenda FALSE) then (return FALSE))
  (bind ?tolerados (entero "Minutos tolerados en total, con descansos y dentro de su pauta" 0 1440))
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
  (bind ?alcance individual)
  (bind ?indicadas (create$))
  (if (and (eq ?ok si) (eq ?cond (create$ colesterol)) (neq ?aut dependiente)) then
    (bind ?alcance (menu "La indicacion enumera actividades o permite expresamente actividad general?" FALSE individual catalogo_general))
    (if (eq ?alcance FALSE) then (return FALSE)))
  (if (and (eq ?ok si) (neq ?alcance catalogo_general)) then
    (bind ?catalogo (create$))
    (do-for-all-facts ((?a actividad)) TRUE (bind ?catalogo (create$ ?catalogo ?a:id)))
    (bind ?indicadas (menu "Que actividades incluye expresamente la pauta, contando inicio y cierre?" TRUE ?catalogo))
    (if (eq ?indicadas FALSE) then (return FALSE)))
  (bind ?id (gensym*))
  (while (any-factp ((?p Persona)) (eq ?p:id ?id)) do (bind ?id (gensym*)))
  (assert (Persona (id ?id) (edad ?edad) (autonomia ?aut) (movilidad ?mov)
    (caidasRecientes ?caidas) (supervisionDisponible ?sup) (autorizacionMedica ?ok)
    (diasActividadHabitual ?d) (minutosActividadHabitual ?h) (experienciaPrograma ?exp)
    (diasDisponibles ?dias) (minutosDisponibles ?agenda) (minutosTolerados ?tolerados)
    (disponeMaterial ?mat) (tieneCondicion ?cond) (alcancePauta ?alcance)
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
