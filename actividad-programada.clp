(deftemplate actividad-programada
    (slot persona)
    (slot tipo-ejercicio)
    (slot frecuencia)
    (slot duracion-o-carga)
    (slot supervision) ; si, no, cuidador
)

(deffacts casos-prueba-actividades
    ;; Cas 1: Activitat per a Juan (Sedentari)
    (actividad-programada
        (persona Juan)
        (tipo-ejercicio "Caminata rapida, fuerza 2 dias no consecutivos, equilibrio y estiramientos")
        (frecuencia "6 dias/semana (lunes a sabado)")
        (duracion-o-carga "30 minutos/dia")
        (supervision no)
    )

    ;; Cas 2: Activitat per a Maria (Fràgil)
    (actividad-programada
        (persona Maria)
        (tipo-ejercicio "Entrenamiento de fuerza y potencia individualizado")
        (frecuencia "2-3 dias/semana")
        (duracion-o-carga "8-10 repeticiones (20 RM) progresando a 4-6 repeticiones (15 RM)")
        (supervision si)
    )

    ;; Cas 3: Activitat per a Antonio (Dependència lleu)
    (actividad-programada
        (persona Antonio)
        (tipo-ejercicio "Fisioterapia preventiva, paseos acompanados y equilibrio con apoyo")
        (frecuencia "3-4 dias/semana")
        (duracion-o-carga "20-25 minutos con reduccion progresiva de apoyo")
        (supervision si)
    )

    ;; Cas 4: Activitat per a Carmen (Molt dependent)
    (actividad-programada
        (persona Carmen)
        (tipo-ejercicio "Cambios posturales en cama, sedestacion y paseos cortos con andador")
        (frecuencia "Diaria (microsesiones)")
        (duracion-o-carga "5-10 minutos segun tolerancia al esfuerzo")
        (supervision cuidador)
    )

    ;; Cas 5: Activitat per a Elena (Cuidadora)
    (actividad-programada
        (persona Elena)
        (tipo-ejercicio "Gimnasia grupal de fuerza de tronco, brazos, piernas y equilibrio")
        (frecuencia "2-3 dias/semana")
        (duracion-o-carga "45-60 minutos/sesion")
        (supervision si)
    )

    ;; Cas 6: Activitat per a Josep (Actiu)
    (actividad-programada
        (persona Josep)
        (tipo-ejercicio "Natacion suave o bicicleta estatica combinada con yoga adaptado")
        (frecuencia "4-5 dias/semana")
        (duracion-o-carga "40 minutos a intensidad moderada")
        (supervision no)
    )
)
