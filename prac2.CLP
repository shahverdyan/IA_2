(deftemplate persona
    (slot nombre)
    (slot edad)
    (slot nivel)
)

(deffacts datos
    (persona
        (nombre Juan)
        (edad 72)
        (nivel bajo)
    )
)

(defrule detectar-nivel-bajo
    (persona
        (nombre ?nombre)
        (nivel bajo)
    )
    =>
    (printout t "La persona " ?nombre
                " necesita un programa inicial." crlf)
)