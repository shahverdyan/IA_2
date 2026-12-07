

(defclass CondicionSalud
    (is-a USER)
    (slot nombreCondicion
        (type STRING)
    )
)



(defclass EnfermedadCronica
    (is-a CondicionSalud)
)


(defclass LimitacionFuncional
    (is-a CondicionSalud)
)
; en el main habrá que prenguntar que tiene y ponerlo en la clase que corresponda 