(deftemplate objetivo
    (slot persona)
    (slot descripcion)
    (slot tipo) ; preventivo, fuerza-potencia, prevencion-caidas, estimulacion, bienestar, cardiovascular
)

(deffacts casos-prueba-objetivos
    ;; Cas 1: Persona gran independent i sedentària
    (objetivo
        (persona Juan)
        (descripcion "Revertir el sedentarismo y mantener la independencia funcional")
        (tipo preventivo)
    )

    ;; Cas 2: Ancià fràgil amb risc de pèrdua muscular
    (objetivo
        (persona Maria)
        (descripcion "Prevenir la sarcopenia y mejorar la velocidad de la marcha")
        (tipo fuerza-potencia)
    )

    ;; Cas 3: Persona amb dependència lleu o moderada
    (objetivo
        (persona Antonio)
        (descripcion "Reducir el riesgo de caidas y conservar la autonomia basica")
        (tipo prevencion-caidas)
    )

    ;; Cas 4: Persona gran molt dependent
    (objetivo
        (persona Carmen)
        (descripcion "Preservar capacidades funcionales activas evitando fatiga y dolor")
        (tipo estimulacion)
    )

    ;; Cas 5: Cuidador/a d'una persona gran
    (objetivo
        (persona Elena)
        (descripcion "Prevenir lesiones musculares por sobrecarga y mejorar bienestar")
        (tipo bienestar)
    )

    ;; Cas 6: Persona gran activa amb objectiu de manteniment aeròbic
    (objetivo
        (persona Josep)
        (descripcion "Mantener la capacidad cardiorrespiratoria y la movilidad articular")
        (tipo cardiovascular)
    )
)
