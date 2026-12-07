; Sistema basado en conocimiento para ejercicio en personas mayores.
; La salida es una valoracion funcional para planificar ejercicio.
; No diagnostica enfermedades: las condiciones son datos declarados por la persona.
; Cargar este archivo en CLIPS; introducir un hecho Persona; ejecutar (run).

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
  ; Ejemplos de simbolos: cardiovascular, respiratoria, diabetes,
  ; obesidad, osteoporosis, colesterol, musculoesqueletica,
  ; caida_previa, movilidad_limitada.
  (multislot tieneCondicion (type SYMBOL))
  ; Ejemplos: silla, banda_elastica, mancuernas, colchoneta.
  (multislot disponeMaterial (type SYMBOL))
)

(deftemplate valoracion
  (slot persona (type SYMBOL))
  (slot perfil (type SYMBOL))
  (slot supervision (type SYMBOL))
  (slot motivo (type SYMBOL))
)

(deftemplate objetivo
  (slot persona (type SYMBOL))
  (slot tipo (type SYMBOL))
  (slot descripcion (type STRING))
)

(deftemplate aviso
  (slot persona (type SYMBOL))
  (slot tipo (type SYMBOL))
  (slot mensaje (type STRING))
)

; SUBPROBLEMA 1: datos funcionales incompletos
(defrule datos-funcionales-desconocidos
  (declare (salience 100))
  (Persona (id ?id)
           (autonomia desconocida))
  (not (valoracion (persona ?id)))
  =>
  (assert (valoracion (persona ?id)
                      (perfil evaluacion-incompleta)
                      (supervision pendiente)
                      (motivo autonomia-desconocida)))
  (assert (aviso (persona ?id)
                 (tipo completar-datos)
                 (mensaje "Falta conocer el grado de autonomia.")))
)

(defrule movilidad-desconocida
  (declare (salience 100))
  (Persona (id ?id)
           (movilidad desconocida))
  (not (valoracion (persona ?id)))
  =>
  (assert (valoracion (persona ?id)
                      (perfil evaluacion-incompleta)
                      (supervision pendiente)
                      (motivo movilidad-desconocida)))
  (assert (aviso (persona ?id)
                 (tipo completar-datos)
                 (mensaje "Falta conocer la situacion de movilidad.")))
)

(defrule caidas-desconocidas
  (declare (salience 100))
  (Persona (id ?id)
           (caidasRecientes desconocido))
  (not (valoracion (persona ?id)))
  =>
  (assert (valoracion (persona ?id)
                      (perfil evaluacion-incompleta)
                      (supervision pendiente)
                      (motivo caidas-desconocidas)))
  (assert (aviso (persona ?id)
                 (tipo completar-datos)
                 (mensaje "Falta conocer si ha habido caidas recientes.")))
)

; SUBPROBLEMA 2: factores que requieren precaucion y supervision
(defrule caidas-recientes
  (declare (salience 80))
  (Persona (id ?id) (caidasRecientes si))
  (not (valoracion (persona ?id)))
  =>
  (assert (valoracion (persona ?id)
                      (perfil precaucion)
                      (supervision requerida)
                      (motivo caidas-recientes)))
  (assert (aviso (persona ?id)
                 (tipo seguridad)
                 (mensaje "Priorizar una propuesta supervisada y revisar las guias.")))
)

(defrule movilidad-limitada
  (declare (salience 80))
  (Persona (id ?id) (movilidad limitada))
  (not (valoracion (persona ?id)))
  =>
  (assert (valoracion (persona ?id)
                      (perfil precaucion)
                      (supervision requerida)
                      (motivo movilidad-limitada)))
  (assert (aviso (persona ?id)
                 (tipo seguridad)
                 (mensaje "Adaptar las actividades y valorar supervision.")))
)

(defrule autonomia-dependiente
  (declare (salience 80))
  (Persona (id ?id) (autonomia dependiente))
  (not (valoracion (persona ?id)))
  =>
  (assert (valoracion (persona ?id)
                      (perfil precaucion)
                      (supervision requerida)
                      (motivo autonomia-dependiente)))
  (assert (aviso (persona ?id)
                 (tipo seguridad)
                 (mensaje "La propuesta requiere adaptacion y supervision.")))
)

(defrule ayuda-parcial-requiere-adaptacion
  (declare (salience 70))
  (Persona (id ?id) (autonomia ayuda_parcial))
  (not (valoracion (persona ?id)))
  =>
  (assert (valoracion (persona ?id)
                      (perfil adaptacion)
                      (supervision recomendada)
                      (motivo autonomia-ayuda-parcial)))
)

; SUBPROBLEMA 3: condiciones declaradas y revision profesional
(defrule condicion-sin-indicacion-conocida
  (declare (salience 90))
  (Persona (id ?id)
           (tieneCondicion $?condiciones)
           (autorizacionMedica desconocida))
  (test (> (length$ ?condiciones) 0))
  (not (valoracion (persona ?id)))
  =>
  (assert (valoracion (persona ?id)
                      (perfil revision-profesional)
                      (supervision pendiente)
                      (motivo condicion-declarada-sin-indicacion)))
  (assert (aviso (persona ?id)
                 (tipo revision-profesional)
                 (mensaje "Confirmar las indicaciones aplicables antes de concretar ejercicios e intensidad.")))
)

(defrule condicion-con-indicacion-profesional
  (declare (salience 75))
  (Persona (id ?id)
           (tieneCondicion $?condiciones)
           (autorizacionMedica si))
  (test (> (length$ ?condiciones) 0))
  (not (valoracion (persona ?id)))
  =>
  (assert (valoracion (persona ?id)
                      (perfil adaptado)
                      (supervision segun-indicacion-profesional)
                      (motivo condicion-declarada)))
  (assert (aviso (persona ?id)
                 (tipo adaptacion)
                 (mensaje "Aplicar las indicaciones profesionales y las recomendaciones documentadas.")))
)

(defrule condicion-sin-autorizacion
  (declare (salience 75))
  (Persona (id ?id)
           (tieneCondicion $?condiciones)
           (autorizacionMedica no))
  (test (> (length$ ?condiciones) 0))
  (not (valoracion (persona ?id)))
  =>
  (assert (valoracion (persona ?id)
                      (perfil revision-profesional)
                      (supervision pendiente)
                      (motivo falta-de-autorizacion)))
  (assert (aviso (persona ?id)
                 (tipo revision-profesional)
                 (mensaje "No generar una propuesta personalizada hasta aclarar las indicaciones aplicables.")))
)

; SUBPROBLEMA 4: perfil inicial sin factores declarados de precaucion
(defrule perfil-autonomo-inicial
  (declare (salience 10))
  (Persona (id ?id)
           (autonomia independiente)
           (caidasRecientes no)
           (movilidad sin_limitacion)
           (tieneCondicion))
  (not (valoracion (persona ?id)))
  =>
  (assert (valoracion (persona ?id)
                      (perfil inicial)
                      (supervision no-determinada)
                      (motivo sin-factores-de-precaucion-declarados)))
)

; SUBPROBLEMA 5: objetivos de ejercicio derivados del perfil
(defrule objetivo-equilibrio-por-caidas
  (valoracion (persona ?id) (perfil precaucion) (motivo caidas-recientes))
  (not (objetivo (persona ?id) (tipo equilibrio)))
  =>
  (assert (objetivo (persona ?id)
                    (tipo equilibrio)
                    (descripcion "Valorar ejercicios de equilibrio segun las guias y con supervision adecuada.")))
)

(defrule objetivo-movilidad-funcional
  (valoracion (persona ?id) (perfil precaucion) (motivo movilidad-limitada))
  (not (objetivo (persona ?id) (tipo movilidad-funcional)))
  =>
  (assert (objetivo (persona ?id)
                    (tipo movilidad-funcional)
                    (descripcion "Valorar actividades funcionales adaptadas a la movilidad.")))
)

(defrule objetivo-fuerza-con-adaptacion
  (valoracion (persona ?id) (perfil adaptacion))
  (not (objetivo (persona ?id) (tipo fuerza-funcional)))
  =>
  (assert (objetivo (persona ?id)
                    (tipo fuerza-funcional)
                    (descripcion "Considerar fortalecimiento funcional adaptado y respaldado por las guias.")))
)

(defrule objetivo-progresion-por-sedentarismo
  (valoracion (persona ?id) (perfil inicial))
  (Persona (id ?id) (diasActividadHabitual 0))
  (not (objetivo (persona ?id) (tipo progresion-gradual)))
  =>
  (assert (objetivo (persona ?id)
                    (tipo progresion-gradual)
                    (descripcion "Iniciar una progresion gradual de actividad segun las guias.")))
)

(defrule objetivo-mantenimiento-general
  (valoracion (persona ?id) (perfil inicial))
  (not (objetivo (persona ?id) (tipo condicion-fisica-general)))
  =>
  (assert (objetivo (persona ?id)
                    (tipo condicion-fisica-general)
                    (descripcion "Seleccionar objetivos de resistencia, fuerza, equilibrio y flexibilidad segun valoracion y fuentes.")))
)

; SUBPROBLEMA 6: resumen legible de la valoracion
(defrule mostrar-valoracion
  (declare (salience -10))
  (valoracion (persona ?id)
              (perfil ?perfil)
              (supervision ?supervision)
              (motivo ?motivo))
  =>
  (printout t crlf "Persona: " ?id
              crlf "Perfil para planificar ejercicio: " ?perfil
              crlf "Supervision: " ?supervision
              crlf "Motivo: " ?motivo crlf)
)

(defrule mostrar-objetivos
  (declare (salience -20))
  (objetivo (persona ?id) (tipo ?tipo) (descripcion ?descripcion))
  =>
  (printout t "Objetivo [" ?id "]: " ?tipo " - " ?descripcion crlf)
)

(defrule mostrar-avisos
  (declare (salience -30))
  (aviso (persona ?id) (tipo ?tipo) (mensaje ?mensaje))
  =>
  (printout t "Aviso [" ?id " / " ?tipo "]: " ?mensaje crlf)
)

; EJEMPLO DE ENTRADA (quitar el punto y coma inicial para probar):
; (assert (Persona
;   (id P1) (edad 72) (autonomia independiente)
;   (caidasRecientes si) (diasActividadHabitual 0)
;   (diasDisponibles 4) (minutosActividadHabitual 0)
;   (minutosDisponibles 45) (movilidad sin_limitacion)
;   (supervisionDisponible si) (autorizacionMedica desconocida)
;   (tieneCondicion) (disponeMaterial silla)))
; Despues ejecutar: (run)
