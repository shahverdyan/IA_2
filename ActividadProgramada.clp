(deftemplate ActividadProgramada
    (slot Persona)
    (slot TipoEjercicio)
    (slot frecuencia)
    (slot DuracionOCarga)
    (slot Supervision) ; si, no, cuidador
)

(deffacts casos-prueba-actividades
    ;; Cas 1: Activitat per a Juan (Sedentari)
    (ActividadProgramada
        (Persona Juan)
        (TipoEjercicio "Caminata rapida, fuerza 2 dias no consecutivos, equilibrio y estiramientos")
        (frecuencia "6 dias/semana (lunes a sabado)")
        (DuracionOCarga "30 minutos/dia")
        (Supervision no)
    )

    ;; Cas 2: Activitat per a Maria (Fràgil)
    (ActividadProgramada
        (Persona Maria)
        (TipoEjercicio "Entrenamiento de fuerza y potencia individualizado")
        (frecuencia "2-3 dias/semana")
        (DuracionOCarga "8-10 repeticiones (20 RM) progresando a 4-6 repeticiones (15 RM)")
        (Supervision si)
    )

    ;; Cas 3: Activitat per a Antonio (Dependència lleu)
    (ActividadProgramada
        (Persona Antonio)
        (TipoEjercicio "Fisioterapia preventiva, paseos acompanados y equilibrio con apoyo")
        (frecuencia "3-4 dias/semana")
        (DuracionOCarga "20-25 minutos con reduccion progresiva de apoyo")
        (Supervision si)
    )

    ;; Cas 4: Activitat per a Carmen (Molt dependent)
    (ActividadProgramada
        (Persona Carmen)
        (TipoEjercicio "Cambios posturales en cama, sedestacion y paseos cortos con andador")
        (frecuencia "Diaria (microsesiones)")
        (DuracionOCarga "5-10 minutos segun tolerancia al esfuerzo")
        (Supervision cuidador)
    )

    ;; Cas 5: Activitat per a Elena (Cuidadora)
    (ActividadProgramada
        (Persona Elena)
        (TipoEjercicio "Gimnasia grupal de fuerza de tronco, brazos, piernas y equilibrio")
        (frecuencia "2-3 dias/semana")
        (DuracionOCarga "45-60 minutos/sesion")
        (Supervision si)
    )

    ;; Cas 6: Activitat per a Josep (Actiu)
    (ActividadProgramada
        (Persona Josep)
        (TipoEjercicio "Natacion suave o bicicleta estatica combinada con yoga adaptado")
        (frecuencia "4-5 dias/semana")
        (DuracionOCarga "40 minutos a intensidad moderada")
        (Supervision no)
    )
)
