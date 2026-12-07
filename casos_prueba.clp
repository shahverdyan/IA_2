; Casos de prueba para main.clp
; Cargar main.clp y este archivo, ejecutar (reset) y despues (run).

(deffacts casos-prueba
  (Persona
    (id caso-caidas)
    (edad 78)
    (autonomia ayuda_parcial)
    (caidasRecientes si)
    (diasActividadHabitual 2)
    (diasDisponibles 4)
    (minutosActividadHabitual 20)
    (minutosDisponibles 45)
    (movilidad limitada)
    (supervisionDisponible si)
    (autorizacionMedica desconocida)
    (tieneCondicion)
    (disponeMaterial silla))

  (Persona
    (id caso-sedentarismo)
    (edad 69)
    (autonomia independiente)
    (caidasRecientes no)
    (diasActividadHabitual 0)
    (diasDisponibles 5)
    (minutosActividadHabitual 0)
    (minutosDisponibles 60)
    (movilidad sin_limitacion)
    (supervisionDisponible si)
    (autorizacionMedica no_necesaria)
    (tieneCondicion)
    (disponeMaterial silla banda_elastica)))
)
