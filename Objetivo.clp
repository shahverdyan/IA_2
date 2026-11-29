(deftemplate objetivo
    (slot Persona)
    (slot Descripcion)
    (slot Tipo) ; preventivo, fuerza-potencia, prevencion-caidas, estimulacion, bienestar, cardiovascular
)

(deffacts casos-prueba-objetivos
    ;; Cas 1: Persona gran independent i sedentària
    (objetivo
        (Persona Juan)
        (Descripcion "Revertir el sedentarismo y mantener la independencia funcional")
        (Tipo preventivo)
    )

    ;; Cas 2: Ancià fràgil amb risc de pèrdua muscular
    (objetivo
        (Persona Maria)
        (Descripcion "Prevenir la sarcopenia y mejorar la velocidad de la marcha")
        (Tipo fuerza-potencia)
    )

    ;; Cas 3: Persona amb dependència lleu o moderada
    (objetivo
        (Persona Antonio)
        (Descripcion "Reducir el riesgo de caidas y conservar la autonomia basica")
        (Tipo prevencion-caidas)
    )

    ;; Cas 4: Persona gran molt dependent
    (objetivo
        (Persona Carmen)
        (Descripcion "Preservar capacidades funcionales activas evitando fatiga y dolor")
        (Tipo estimulacion)
    )

    ;; Cas 5: Cuidador/a d'una Persona gran
    (objetivo
        (Persona Elena)
        (Descripcion "Prevenir lesiones musculares por sobrecarga y mejorar bienestar")
        (Tipo bienestar)
    )

    ;; Cas 6: Persona gran activa amb objectiu de manteniment aeròbic
    (objetivo
        (Persona Josep)
        (Descripcion "Mantener la capacidad cardiorrespiratoria y la movilidad articular")
        (Tipo cardiovascular)
    )
)
