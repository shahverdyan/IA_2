(deftemplate ActividadProgramada
    (slot id)
    (slot actividadBase)
    (slot faseSesion)
    (slot posicionEnSesion)
    (slot duracionMin)
    (slot series)
    (slot repeticiones)
    (slot intensidadCualitativa)
)

(deffacts casos-prueba-actividades
    (ActividadProgramada (id act-juan) (actividadBase Caminar) (faseSesion "principal") (posicionEnSesion 1) (duracionMin 30) (series 0) (repeticiones 0) (intensidadCualitativa "moderada"))
    (ActividadProgramada (id act-maria) (actividadBase LevantarseSilla) (faseSesion "principal") (posicionEnSesion 1) (duracionMin 15) (series 2) (repeticiones 10) (intensidadCualitativa "ligera_20RM"))
    (ActividadProgramada (id act-antonio) (actividadBase FlexionPlantarApoyo) (faseSesion "principal") (posicionEnSesion 1) (duracionMin 10) (series 2) (repeticiones 8) (intensidadCualitativa "suave_con_apoyo"))
    (ActividadProgramada (id act-carmen) (actividadBase DiagonalCuello) (faseSesion "calentamiento") (posicionEnSesion 1) (duracionMin 5) (series 1) (repeticiones 6) (intensidadCualitativa "muy_suave"))
    (ActividadProgramada (id act-elena) (actividadBase FlexionHombros) (faseSesion "principal") (posicionEnSesion 1) (duracionMin 15) (series 3) (repeticiones 12) (intensidadCualitativa "moderada"))
    (ActividadProgramada (id act-josep) (actividadBase PedalearBicicletaEstatica) (faseSesion "principal") (posicionEnSesion 1) (duracionMin 30) (series 0) (repeticiones 0) (intensidadCualitativa "moderada"))
)
