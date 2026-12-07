
(deftemplate Persona
    (slot edad
        (type INTEGER)
        (range 65 120)
    )

    (slot autonomia
        (type SYMBOL)
        (allowed-values independiente ayuda_parcial dependiente desconocida)
    )

    (slot caidasRecientes
        (type SYMBOL)
        (allowed-values si no desconocido)
    )

    (slot diasActividadHabitual
        (type INTEGER)
        (range 0 7)
    )

    (slot diasDisponibles
        (type INTEGER)
        (range 0 7)
    )

    (slot minutosActividadHabitual
        (type INTEGER)
        (range 0 1440)
    )

    (slot minutosDisponibles
        (type INTEGER)
        (range 0 1440)
    )

    (slot movilidad
        (type SYMBOL)
        (allowed-values sin_limitacion limitada desconocida)
    )

    (slot supervisionDisponible
        (type SYMBOL)
        (allowed-values si no desconocido)
    )

    (multislot disponeMaterial
        (type INSTANCE-NAME)
        (allowed-classes Material)
    )

    (multislot tieneCondicion
        (type INSTANCE-NAME)
        (allowed-classes CondicionPersonal)
    )

)

