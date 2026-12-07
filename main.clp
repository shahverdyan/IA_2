; Punto de entrada autonomo del prototipo SBC.
; Cargar solo este archivo en CLIPS para evitar redefinir las plantillas
; de los modulos aun incompletos.
; La salida es una clasificacion funcional para orientar ejercicio,
; nunca un diagnostico clinico.

(deftemplate Persona
  (slot id (type SYMBOL))
  (slot edad (type INTEGER) (range 65 120))
  (slot autonomia (type SYMBOL)
    (allowed-values independiente ayuda_parcial dependiente desconocida))
  (slot caidasRecientes (type SYMBOL)
    (allowed-values si no desconocido))
  (slot diasActividadHabitual (type INTEGER) (range 0 7))
  (slot diasDisponibles (type INTEGER) (range 0 7))
  (slot minutosActividadHabitual (type INTEGER) (range 0 1440))
  (slot minutosDisponibles (type INTEGER) (range 0 1440))
  (slot movilidad (type SYMBOL)
    (allowed-values sin_limitacion limitada desconocida))
  (slot supervisionDisponible (type SYMBOL)
    (allowed-values si no desconocido))
  (slot autorizacionMedica (type SYMBOL)
    (allowed-values si no no_necesaria desconocida))
  ; Valores declarados: cardiovascular, respiratoria, diabetes,
  ; obesidad, osteoporosis, colesterol, musculoesqueletica.
  (multislot tieneCondicion (type SYMBOL))
  (multislot disponeMaterial (type SYMBOL))
)

(deftemplate valoracion
  (slot persona)
  (slot perfil)
  (slot supervision)
  (slot motivo)
)
(deftemplate objetivo
  (slot persona)
  (slot tipo)
  (slot descripcion (type STRING))
)
(deftemplate aviso
  (slot persona)
  (slot tipo)
  (slot mensaje (type STRING))
)

; SUBPROBLEMA 1: datos imprescindibles desconocidos
(defrule revisar-autonomia-desconocida
  (declare (salience 100))
  (Persona (id ?id) (autonomia desconocida))
  (not (valoracion (persona ?id)))
  =>
  (assert (valoracion (persona ?id) (perfil incompleto)
                     (supervision pendiente) (motivo falta-autonomia)))
  (assert (aviso (persona ?id) (tipo completar-datos)
                 (mensaje "Indicar el nivel de autonomia antes de planificar.")))
)
(defrule revisar-movilidad-desconocida
  (declare (salience 100))
  (Persona (id ?id) (movilidad desconocida))
  (not (valoracion (persona ?id)))
  =>
  (assert (valoracion (persona ?id) (perfil incompleto)
                     (supervision pendiente) (motivo falta-movilidad)))
  (assert (aviso (persona ?id) (tipo completar-datos)
                 (mensaje "Indicar la situacion de movilidad antes de planificar.")))
)
(defrule revisar-caidas-desconocidas
  (declare (salience 100))
  (Persona (id ?id) (caidasRecientes desconocido))
  (not (valoracion (persona ?id)))
  =>
  (assert (valoracion (persona ?id) (perfil incompleto)
                     (supervision pendiente) (motivo falta-dato-caidas)))
  (assert (aviso (persona ?id) (tipo completar-datos)
                 (mensaje "Aclarar si ha habido caidas recientes.")))
)

; SUBPROBLEMA 2: seguridad funcional
(defrule perfil-precaucion-caidas
  (declare (salience 90))
  (Persona (id ?id) (caidasRecientes si))
  (not (valoracion (persona ?id)))
  =>
  (assert (valoracion (persona ?id) (perfil precaucion)
                     (supervision requerida) (motivo caidas-recientes)))
  (assert (objetivo (persona ?id) (tipo equilibrio)
    (descripcion "Priorizar equilibrio y coordinacion; usar apoyo o supervision si hay inestabilidad o caidas recientes.")))
)
(defrule perfil-precaucion-movilidad
  (declare (salience 90))
  (Persona (id ?id) (movilidad limitada))
  (not (valoracion (persona ?id)))
  =>
  (assert (valoracion (persona ?id) (perfil precaucion)
                     (supervision requerida) (motivo movilidad-limitada)))
  (assert (objetivo (persona ?id) (tipo movilidad-funcional)
    (descripcion "Elegir actividades funcionales que se puedan realizar con la movilidad actual, sin dolor y con el apoyo necesario.")))
)
(defrule perfil-precaucion-dependencia
  (declare (salience 90))
  (Persona (id ?id) (autonomia dependiente))
  (not (valoracion (persona ?id)))
  =>
  (assert (valoracion (persona ?id) (perfil precaucion)
                     (supervision requerida) (motivo dependencia)))
  (assert (aviso (persona ?id) (tipo seguridad)
    (mensaje "Adaptar la propuesta y valorar supervision adecuada.")))
)

; SUBPROBLEMA 3: condiciones declaradas, no diagnosticadas por el sistema
(defrule condicion-requiere-revision
  (declare (salience 80))
  (Persona (id ?id) (tieneCondicion $?cond)
           (autorizacionMedica desconocida))
  (test (> (length$ ?cond) 0))
  (not (valoracion (persona ?id)))
  =>
  (assert (valoracion (persona ?id) (perfil revision-profesional)
                     (supervision pendiente) (motivo condicion-declarada)))
  (assert (aviso (persona ?id) (tipo revision-profesional)
    (mensaje "Revisar las indicaciones aplicables antes de concretar ejercicios e intensidad.")))
)
(defrule condicion-con-indicacion
  (declare (salience 75))
  (Persona (id ?id) (tieneCondicion $?cond)
           (autorizacionMedica si))
  (test (> (length$ ?cond) 0))
  (not (valoracion (persona ?id)))
  =>
  (assert (valoracion (persona ?id) (perfil adaptado)
                     (supervision segun-indicacion) (motivo condicion-declarada)))
  (assert (aviso (persona ?id) (tipo adaptacion)
    (mensaje "Aplicar las indicaciones profesionales y las recomendaciones de las fuentes.")))
)
(defrule condicion-sin-indicacion
  (declare (salience 75))
  (Persona (id ?id) (tieneCondicion $?cond)
           (autorizacionMedica no))
  (test (> (length$ ?cond) 0))
  (not (valoracion (persona ?id)))
  =>
  (assert (valoracion (persona ?id) (perfil revision-profesional)
                     (supervision pendiente) (motivo falta-indicacion)))
  (assert (aviso (persona ?id) (tipo revision-profesional)
    (mensaje "No concretar un plan personalizado hasta aclarar las indicaciones.")))
)

; SUBPROBLEMA 4: perfil inicial
(defrule perfil-inicial
  (declare (salience 10))
  (Persona (id ?id) (autonomia independiente)
           (caidasRecientes no) (movilidad sin_limitacion)
           (tieneCondicion))
  (not (valoracion (persona ?id)))
  =>
  (assert (valoracion (persona ?id) (perfil inicial)
                     (supervision no-determinada)
                     (motivo sin-factores-de-precaucion-declarados)))
  (assert (objetivo (persona ?id) (tipo condicion-fisica-general)
    (descripcion "Combinar resistencia, fortalecimiento, flexibilidad y equilibrio de acuerdo con la valoracion.")))
)
(defrule sedentarismo-progresion-gradual
  (Persona (id ?id) (diasActividadHabitual 0))
  (valoracion (persona ?id) (perfil inicial))
  (not (objetivo (persona ?id) (tipo progresion-gradual)))
  =>
  (assert (objetivo (persona ?id) (tipo progresion-gradual)
    (descripcion "Plantear progresion gradual de actividad desde periodos breves hacia actividad moderada.")))
)

; SUBPROBLEMA 5: imprimir resultados
(defrule mostrar-valoracion
  (declare (salience -10))
  (valoracion (persona ?id) (perfil ?perfil)
              (supervision ?sup) (motivo ?motivo))
  =>
  (printout t crlf "Persona: " ?id
    crlf "Perfil para planificar ejercicio: " ?perfil
    crlf "Supervision: " ?sup
    crlf "Motivo: " ?motivo crlf)
)
(defrule mostrar-objetivo
  (declare (salience -20))
  (objetivo (persona ?id) (tipo ?tipo) (descripcion ?desc))
  =>
  (printout t "Objetivo [" ?id "]: " ?tipo " - " ?desc crlf)
)
(defrule mostrar-aviso
  (declare (salience -30))
  (aviso (persona ?id) (tipo ?tipo) (mensaje ?msg))
  =>
  (printout t "Aviso [" ?id " / " ?tipo "]: " ?msg crlf)
)

; Ejemplo de entrada:
; (assert (Persona (id P1) (edad 72) (autonomia independiente)
;   (caidasRecientes si) (diasActividadHabitual 0) (diasDisponibles 4)
;   (minutosActividadHabitual 0) (minutosDisponibles 45)
;   (movilidad sin_limitacion) (supervisionDisponible si)
;   (autorizacionMedica desconocida) (tieneCondicion)
;   (disponeMaterial silla)))
; Ejecutar despues: (run)



; OBJETIVOS DERIVADOS DE LAS GUIAS CONSULTADAS
; Guia Ayuntamiento de Madrid, capitulo 3: fuerza, aeróbico, flexibilidad y equilibrio.
; Guia cardiovascular HRU Malaga: esfuerzo moderado, control de FC, calentamiento
; y vuelta a la calma; suspender ante dolor precordial o malestar.

(defrule objetivo-fuerza-funcional
  (valoracion (persona ?id) (perfil initial|inicial|adaptacion|precaucion))
  (not (objetivo (persona ?id) (tipo fuerza-funcional)))
  =>
  (assert (objetivo (persona ?id) (tipo fuerza-funcional)
    (descripcion "Fortalecimiento funcional adaptado para conservar fuerza y autonomia; ajustar carga al perfil.")))
)

(defrule objetivo-flexibilidad
  (valoracion (persona ?id) (perfil initial|inicial|adaptacion|precaucion))
  (not (objetivo (persona ?id) (tipo flexibilidad)))
  =>
  (assert (objetivo (persona ?id) (tipo flexibilidad)
    (descripcion "Movilidad y estiramientos suaves, regulares y sin movimientos bruscos.")))
)

(defrule objetivo-equilibrio-general
  (valoracion (persona ?id) (perfil initial|inicial|adaptacion|precaucion))
  (not (objetivo (persona ?id) (tipo equilibrio)))
  =>
  (assert (objetivo (persona ?id) (tipo equilibrio)
    (descripcion "Considerar equilibrio y coordinacion; usar apoyo o supervision ante inestabilidad o caidas.")))
)

(defrule objetivo-resistencia-sedentarismo
  (Persona (id ?id) (diasActividadHabitual 0))
  (valoracion (persona ?id) (perfil initial|inicial))
  (not (objetivo (persona ?id) (tipo resistencia-aerobica)))
  =>
  (assert (objetivo (persona ?id) (tipo resistencia-aerobica)
    (descripcion "Iniciar gradualmente y progresar hacia actividad moderada; la guia propone aumentar desde 5 minutos hasta unos 30, si se tolera.")))
)

(defrule objetivo-cardiorrespiratorio-con-autorizacion
  (Persona (id ?id) (tieneCondicion $?cond) (autorizacionMedica si))
  (test (member$ cardiovascular ?cond))
  (valoracion (persona ?id) (perfil adaptado))
  (not (objetivo (persona ?id) (tipo resistencia-aerobica-controlada)))
  =>
  (assert (objetivo (persona ?id) (tipo resistencia-aerobica-controlada)
    (descripcion "Si el profesional ha indicado ejercicio aerobico, mantener intensidad moderada y respetar la frecuencia cardiaca prescrita; parar ante dolor en el pecho, mareo o malestar.")))
)


