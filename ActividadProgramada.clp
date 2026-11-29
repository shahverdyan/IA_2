(deftemplate Programa
    (slot id)
    (slot destinatario)
    (slot nivelPrograma (default inicial))
    (multislot contieneSesion)
)

(deftemplate Sesion
    (slot id)
    (slot diaSesion (default 1))
    (slot duracionTotalMin (default 30))
    (multislot contieneActividad)
)

(deftemplate ActividadProgramada
    (slot id)
    (slot actividadBase)
    (slot faseSesion (default principal))
    (slot posicionEnSesion (default 1))
    (slot duracionMin)
    (slot series (default 0))
    (slot repeticiones (default 0))
    (slot intensidadCualitativa)
)

(deffacts casos-prueba-actividades
    (Programa (id prog-juan) (destinatario Juan) (contieneSesion ses-juan-1))
    (Sesion (id ses-juan-1) (contieneActividad act-juan-1))
    (ActividadProgramada (id act-juan-1) (actividadBase Caminar) (duracionMin 30) (intensidadCualitativa "moderada"))

    (Programa (id prog-maria) (destinatario Maria) (contieneSesion ses-maria-1))
    (Sesion (id ses-maria-1) (contieneActividad act-maria-1))
    (ActividadProgramada (id act-maria-1) (actividadBase LevantarseSilla) (duracionMin 15) (series 2) (repeticiones 10) (intensidadCualitativa "ligera_20RM"))

    (Programa (id prog-antonio) (destinatario Antonio) (contieneSesion ses-antonio-1))
    (Sesion (id ses-antonio-1) (contieneActividad act-antonio-1))
    (ActividadProgramada (id act-antonio-1) (actividadBase FlexionPlantarApoyo) (duracionMin 10) (series 2) (repeticiones 8) (intensidadCualitativa "suave_con_apoyo"))

    (Programa (id prog-carmen) (destinatario Carmen) (contieneSesion ses-carmen-1))
    (Sesion (id ses-carmen-1) (contieneActividad act-carmen-1))
    (ActividadProgramada (id act-carmen-1) (actividadBase DiagonalCuello) (faseSesion calentamiento) (duracionMin 5) (series 1) (repeticiones 6) (intensidadCualitativa "muy_suave"))

    (Programa (id prog-elena) (destinatario Elena) (nivelPrograma mantenimiento) (contieneSesion ses-elena-1))
    (Sesion (id ses-elena-1) (diaSesion 2) (duracionTotalMin 45) (contieneActividad act-elena-1))
    (ActividadProgramada (id act-elena-1) (actividadBase FlexionHombros) (duracionMin 15) (series 3) (repeticiones 12) (intensidadCualitativa "moderada"))

    (Programa (id prog-josep) (destinatario Josep) (nivelPrograma mejora) (contieneSesion ses-josep-1))
    (Sesion (id ses-josep-1) (duracionTotalMin 40) (contieneActividad act-josep-1))
    (ActividadProgramada (id act-josep-1) (actividadBase PedalearBicicletaEstatica) (duracionMin 30) (intensidadCualitativa "moderada"))
)
