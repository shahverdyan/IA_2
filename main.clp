; SBC de ejercicio para mayores. Ejecutar en CLIPS 6.4.2.

; -----------------------------------------------------------------------------
; 1. Modelo de datos
; -----------------------------------------------------------------------------

; Los simbolos representan respuestas declaradas. Una lista explicitamente
; vacia indica "ninguno"; una respuesta omitida sigue siendo desconocida.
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

  (multislot disponeMaterial (type SYMBOL) (default desconocido))
  (multislot tieneCondicion (type SYMBOL) (default desconocida))
  ; Actividades indicadas para esta persona considerando TODAS sus condiciones.
  (multislot actividadesIndicadas (type SYMBOL)))

(deftemplate valoracion (slot persona) (slot perfil))
(deftemplate factor (slot persona) (slot tipo))
(deftemplate objetivo (slot persona) (slot tipo))
(deftemplate prioridad (slot persona) (slot tipo))
(deftemplate aviso (slot persona) (slot mensaje))
(deftemplate bloqueo (slot persona) (slot motivo))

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
  (slot inicio)
  (slot principal)
  (slot funcional)
  (slot final)
  (slot total))

; -----------------------------------------------------------------------------
; 2. Catalogo de actividades y pautas de las guias
; -----------------------------------------------------------------------------

; Las paginas son las del visor PDF (empezando por 1).
; Editar el catalogo en Protege y ejecutar sincronizar_catalogo.py.
; INICIO del catalogo generado desde OWL
(deffacts conocimiento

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

(defrule faltan-datos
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

(defrule disponibilidad-insuficiente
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

(defrule registrar-condicion
  (Persona (id ?p) (tieneCondicion $? ?c $?))
  =>
  (assert (factor (persona ?p) (tipo ?c))))

(defrule registrar-caida
  (Persona (id ?p) (caidasRecientes si))
  =>
  (assert (factor (persona ?p) (tipo caidas))))

(defrule registrar-movilidad
  (Persona (id ?p) (movilidad limitada))
  =>
  (assert (factor (persona ?p) (tipo movilidad-limitada))))

(defrule registrar-ayuda
  (Persona (id ?p) (autonomia ?a&ayuda_parcial|dependiente))
  =>
  (assert (factor (persona ?p) (tipo ?a))))

(defrule registrar-inactividad
  (Persona (id ?p) (diasActividadHabitual 0))
  =>
  (assert (factor (persona ?p) (tipo sedentarismo))))

(defrule precaucion-funcional
  (factor (persona ?p) (tipo caidas|movilidad-limitada|ayuda_parcial|dependiente))
  =>
  (assert (factor (persona ?p) (tipo requiere-supervision))))

(defrule falta-supervision
  (factor (persona ?p) (tipo requiere-supervision))
  (Persona (id ?p) (supervisionDisponible ~si))
  =>
  (assert
    (bloqueo (persona ?p)
      (motivo "Falta la supervision requerida para este perfil."))))

(defrule aplicar-pauta
  (factor (persona ?p) (tipo ?c))
  (pauta (condicion ?c) (objetivo ?o) (precaucion ?a) (fuente ?f))
  =>
  (assert (objetivo (persona ?p) (tipo ?o)))
  (assert (prioridad (persona ?p) (tipo ?o)))
  (assert
    (aviso (persona ?p)
      (mensaje (str-cat ?a " [" ?f "]")))))

(defrule falta-pauta
  (Persona (id ?p) (autonomia ?a) (tieneCondicion $?c)
    (autorizacionMedica ?ok) (actividadesIndicadas $?permitidas))
  (test (or (eq ?ok no)
    (and (or (> (length$ ?c) 0) (eq ?a dependiente))
         (or (neq ?ok si) (= (length$ ?permitidas) 0)))))
  =>
  (assert
    (bloqueo (persona ?p)
      (motivo "Revisar la indicacion profesional y las actividades permitidas."))))

(defrule condicion-no-cubierta
  (Persona (id ?p) (tieneCondicion $? ?c&~desconocida&~lesion_pie_diabetico&~dolor_precordial $?))
  (not (pauta (condicion ?c)))
  =>
  (assert
    (bloqueo (persona ?p)
      (motivo (str-cat "Condicion sin pauta en el catalogo: " ?c)))))

(defrule suspension
  (factor (persona ?p) (tipo ?c&lesion_pie_diabetico|dolor_precordial))
  =>
  (assert
    (bloqueo (persona ?p)
      (motivo (str-cat "Suspender y revisar la situacion declarada: " ?c " [Riesgo Cardiovascular PDF 50; HRU Malaga PDF 7]")))))

(defrule objetivo-caidas
  (factor (persona ?p) (tipo caidas))
  =>
  (assert (prioridad (persona ?p) (tipo equilibrio))))

(defrule objetivo-sedentarismo
  (factor (persona ?p) (tipo sedentarismo))
  =>
  (assert (objetivo (persona ?p) (tipo progresion-gradual)))
  (assert
    (aviso (persona ?p)
      (mensaje "Inicio aerobico breve. Revisar la tolerancia antes de aumentar el volumen [Ayuntamiento Madrid PDF 32]."))))

(defrule objetivos-generales
  (Persona (id ?p))
  =>
  (foreach ?o (create$ resistencia equilibrio fuerza flexibilidad movilidad)
    (assert (objetivo (persona ?p) (tipo ?o)))))

; -----------------------------------------------------------------------------
; 5. Seleccion de actividades compatibles
; -----------------------------------------------------------------------------

; Todos los vetos se calculan antes de admitir candidatos. Una indicacion
; general nunca anula un veto de material, autonomia o condicion concurrente.
(defrule excluir-por-condicion
  (factor (persona ?p) (tipo ?c))
  (actividad (id ?a) (evitar $? ?c $?) (fuente ?f))
  =>
  (assert
    (exclusion (persona ?p) (actividad ?a)
      (motivo (str-cat ?c " [" ?f "]")))))

(defrule excluir-por-material
  (Persona (id ?p) (disponeMaterial $?m))
  (actividad (id ?a) (material $? ?f $?))
  (test (not (member$ ?f ?m)))
  =>
  (assert
    (exclusion (persona ?p) (actividad ?a)
      (motivo (str-cat "Falta " ?f)))))

(defrule excluir-por-autonomia
  (factor (persona ?p) (tipo requiere-supervision))
  (actividad (id ?a) (precisaAutonomia si))
  =>
  (assert
    (exclusion (persona ?p) (actividad ?a)
      (motivo "Requiere marcha autonoma."))))

(defrule excluir-por-supervision
  (Persona (id ?p) (supervisionDisponible ~si))
  (actividad (id ?a) (precisaSupervision si))
  =>
  (assert
    (exclusion (persona ?p) (actividad ?a)
      (motivo "Requiere acompanamiento."))))

(defrule excluir-fuera-de-indicacion
  (Persona (id ?p) (actividadesIndicadas $?lista) (tieneCondicion $?cond) (autonomia ?au))
  (actividad (id ?a))
  (test (and (or (> (length$ ?lista) 0) (> (length$ ?cond) 0) (eq ?au dependiente))
             (not (member$ ?a ?lista))))
  =>
  (assert
    (exclusion (persona ?p) (actividad ?a)
      (motivo "Fuera de las actividades indicadas."))))

(defrule admitir-actividad
  (declare (salience -10))
  (actividad (id ?a) (familia ?f) (objetivo ?o))
  (objetivo (persona ?p) (tipo ?o))
  (not (exclusion (persona ?p) (actividad ?a)))
  (not (bloqueo (persona ?p)))
  =>
  (assert (candidata (persona ?p) (actividad ?a) (familia ?f))))

; -----------------------------------------------------------------------------
; 6. Construccion de la semana
; -----------------------------------------------------------------------------

(deffunction >lex (?a ?b) (> (str-compare ?a ?b) 0))

(deffunction opciones (?p ?grupo)
  (bind ?lista (create$))
  (do-for-all-facts ((?c candidata))
    (and (eq ?c:persona ?p)
         (if (eq ?grupo otros)
           then (or (eq ?c:familia flexibilidad) (eq ?c:familia equilibrio))
           else (eq ?c:familia ?grupo)))
    (bind ?lista (create$ ?lista ?c:actividad)))

  ; Ante varias alternativas de la misma fase, situar primero las vinculadas
  ; a objetivos prioritarios. Conservar el resto para variar la semana.
  (bind ?preferidas (create$))
  (bind ?otras (create$))
  (foreach ?id (sort >lex ?lista)
    (if (any-factp ((?a actividad) (?pr prioridad))
          (and (eq ?a:id ?id) (eq ?pr:persona ?p) (eq ?a:objetivo ?pr:tipo)))
      then (bind ?preferidas (create$ ?preferidas ?id))
      else (bind ?otras (create$ ?otras ?id))))

  (return (create$ ?preferidas ?otras)))

(deffunction rotar (?indice $?lista)
  (return (nth$ (+ 1 (mod (- ?indice 1) (length$ ?lista))) ?lista)))

; La agenda separa filtros (0), candidatas (-10), semana (-20) y salida (-40).
; Las fases reservan tiempo de agenda, incluidas pausas y transiciones.
; No son una dosis de repeticiones ni minutos de estiramiento continuo.
(defrule construir-semana
  (declare (salience -20))
  (Persona (id ?p) (diasActividadHabitual ?d) (minutosActividadHabitual ?h)
    (diasDisponibles ?n) (minutosDisponibles ?t) (minutosTolerados ?l))
  (not (bloqueo (persona ?p)))
  (not (sesion (persona ?p)))
  =>
  ; Reunir las opciones compatibles de cada fase.
  (bind ?inicio (opciones ?p inicio))
  (bind ?cierre (opciones ?p cierre))
  (bind ?aer (opciones ?p aerobica))
  (bind ?fuerza (opciones ?p fuerza))
  (bind ?otros (opciones ?p otros))

  (if (or (= (length$ ?inicio) 0)
          (= (length$ ?cierre) 0)
          (= (length$ ?aer) 0)
          (= (length$ ?otros) 0)
          (and (= (length$ ?aer) 1)
               (= (+ (length$ ?otros) (length$ ?fuerza)) 1)))
    then
      (assert
        (bloqueo (persona ?p)
          (motivo "El catalogo compatible no permite una semana variada con todas las fases.")))
    else
      ; Politica didactica: conservar hasta 7 dias habituales, empezar por 3.
      ; Madrid PDF 32: inicio aerobico breve y progresion segun tolerancia.
      ; Riesgo Cardiovascular PDF 35-36: inicio y final progresivos (5-10 min).
      ; El volumen habitual limita el bloque central. Subirlo requiere una
      ; nueva valoracion de tolerancia, no solo el paso de un dia del calendario.
      (bind ?dias (min ?n (max 3 ?d)))
      (bind ?principal (min 30 (max 5 (div (* ?d ?h) ?dias)) (- (min ?t ?l) 25)))

      (loop-for-count (?i 1 ?dias)
        (bind ?a (rotar ?i ?aer))
        (if (and (> (length$ ?fuerza) 0) (= (mod ?i 2) 1)
                 ; Evitar fuerza en dias contiguos al repetir la semana.
                 (not (and (= ?dias 7) (= ?i 7))))
          then
            (bind ?b (rotar (div (+ ?i 1) 2) ?fuerza))
          else
            (bind ?indice ?i)
            (if (> (length$ ?fuerza) 0)
              then (bind ?indice (max 1 (div ?i 2))))
            (bind ?b (rotar ?indice ?otros)))

        ; Distribuir sesiones a lo largo de la semana (dias relativos 1..7).
        (bind ?dia (+ 1 (div (* (- ?i 1) 7) ?dias)))
        (assert
          (sesion
            (persona ?p)
            (dia ?dia)
            (calentamiento (nth$ 1 ?inicio))
            (cierre (nth$ 1 ?cierre))
            (aerobica ?a)
            (complemento ?b)
            (inicio 10)
            (principal ?principal)
            (funcional 5)
            (final 10)
            (total (+ 25 ?principal)))))))

; -----------------------------------------------------------------------------
; 7. Valoracion final y resumen por persona
; -----------------------------------------------------------------------------

; La regla construir-semana ya ha creado todas las sesiones de la persona.
(defrule reunir-programa
  (declare (salience -25))
  (sesion (persona ?p))
  (not (programa (persona ?p)))
  =>
  (bind ?dias (create$))
  (do-for-all-facts ((?s sesion)) (eq ?s:persona ?p)
    (bind ?dias (create$ ?dias ?s:dia)))
  (assert (programa (persona ?p) (diasPorSemana (length$ ?dias)) (dias ?dias))))

(defrule clasificar
  (declare (salience -30))
  (Persona (id ?p) (tieneCondicion $?cond))
  =>
  (bind ?perfil inicial)
  (if (> (length$ ?cond) 0) then (bind ?perfil adaptado))
  (if (any-factp ((?f factor)) (and (eq ?f:persona ?p) (eq ?f:tipo requiere-supervision)))
    then (bind ?perfil precaucion))
  (if (any-factp ((?b bloqueo)) (eq ?b:persona ?p)) then (bind ?perfil pendiente))
  (assert (valoracion (persona ?p) (perfil ?perfil))))

(deffunction explicar-actividad (?id)
  (do-for-fact ((?a actividad)) (eq ?a:id ?id)
    (printout t "    " ?id " (" ?a:objetivo "): " ?a:tecnica " [" ?a:fuente "]" crlf)))

(defrule mostrar-resumen
  (declare (salience -40))
  (valoracion (persona ?p) (perfil ?v))
  =>
  (printout t crlf "Persona: " ?p " | Perfil: " ?v crlf "Factores:")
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
          " min, " ?s:aerobica " a ritmo tolerado, reduciendolo al finalizar, " ?s:principal " min, "
          ?s:complemento " con pausas " ?s:funcional " min, "
          ?s:cierre " y recuperacion " ?s:final " min." crlf)
        (explicar-actividad ?s:calentamiento)
        (explicar-actividad ?s:aerobica)
        (explicar-actividad ?s:complemento)
        (explicar-actividad ?s:cierre))))
