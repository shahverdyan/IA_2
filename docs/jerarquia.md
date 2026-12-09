# Jerarquía de la ontología

Las 62 clases declaradas en el OWL se agrupan por clase raíz. Cada flecha enlaza una clase con una subclase. Las restricciones sobre valores se pueden consultar en Protégé.

## ActividadFísica

```mermaid
flowchart LR
  C3["ActividadFísica"] --> C1["ActividadCotidiana"]
  C3["ActividadFísica"] --> C10["Deporte"]
  C3["ActividadFísica"] --> C12["Ejercicio"]
  C12["Ejercicio"] --> C2["ActividadDeCatalogo"]
```

## EnfermedadOCircunstancia

```mermaid
flowchart LR
  C18["EnfermedadOCircunstancia"] --> C4["AntecedenteDeCaída"]
  C18["EnfermedadOCircunstancia"] --> C17["EnfermedadCrónica"]
  C18["EnfermedadOCircunstancia"] --> C46["ProblemaDeMovilidad"]
  C18["EnfermedadOCircunstancia"] --> C47["ProblemaMusculoesquelético"]
  C17["EnfermedadCrónica"] --> C8["ColesterolElevado"]
  C17["EnfermedadCrónica"] --> C11["Diabetes"]
  C17["EnfermedadCrónica"] --> C37["Obesidad"]
  C17["EnfermedadCrónica"] --> C39["Osteoporosis"]
  C17["EnfermedadCrónica"] --> C45["ProblemaCardiovascular"]
  C17["EnfermedadCrónica"] --> C48["ProblemaRespiratorio"]
```

## FaseDeSesión

```mermaid
flowchart LR
  C23["FaseDeSesión"] --> C24["Finalización"]
  C23["FaseDeSesión"] --> C28["InicioSuave"]
  C23["FaseDeSesión"] --> C51["ProgresiónDelEsfuerzo"]
```

## InstrumentoDeMedición

```mermaid
flowchart LR
  C29["InstrumentoDeMedición"] --> C20["EscalaDeBorg"]
```

## NivelDeFormaFísica

```mermaid
flowchart LR
  C32["NivelDeFormaFísica"] --> C33["NivelDeMantenimiento"]
  C32["NivelDeFormaFísica"] --> C34["NivelDeMejora"]
  C32["NivelDeFormaFísica"] --> C35["NivelHabitual"]
  C32["NivelDeFormaFísica"] --> C36["NivelInicial"]
  C32["NivelDeFormaFísica"] --> C55["Sedentario"]
```

## ObjetivoDeEjercicio

```mermaid
flowchart LR
  C38["ObjetivoDeEjercicio"] --> C19["Equilibrio"]
  C38["ObjetivoDeEjercicio"] --> C25["Flexibilidad"]
  C38["ObjetivoDeEjercicio"] --> C26["FortalecimientoMuscular"]
  C38["ObjetivoDeEjercicio"] --> C31["MovilidadFuncional"]
  C38["ObjetivoDeEjercicio"] --> C50["ProgresionGradual"]
  C38["ObjetivoDeEjercicio"] --> C53["Resistencia"]
```

## Persona

```mermaid
flowchart LR
  C43["Persona"] --> C44["PersonaMayor"]
```

## Recomendación

```mermaid
flowchart LR
  C52["Recomendación"] --> C41["PautaDeEjercicio"]
```

## SeleccionDeActividad

```mermaid
flowchart LR
  C56["SeleccionDeActividad"] --> C0["ActividadCandidata"]
  C56["SeleccionDeActividad"] --> C21["ExclusionDeActividad"]
```

## TipoDeEjercicio

```mermaid
flowchart LR
  C59["TipoDeEjercicio"] --> C7["Calentamiento"]
  C59["TipoDeEjercicio"] --> C13["EjercicioAeróbico"]
  C59["TipoDeEjercicio"] --> C14["EjercicioDeEquilibrio"]
  C59["TipoDeEjercicio"] --> C15["EjercicioDeFlexibilidad"]
  C59["TipoDeEjercicio"] --> C16["EjercicioDeFuerza"]
  C59["TipoDeEjercicio"] --> C61["VueltaALaCalma"]
```

## Clases raíz sin subclases declaradas

AvisoDePlanificacion, BloqueoDePlanificacion, Contraindicación, FactorDePlanificacion, FuenteDocumental, Material, ParámetroDeSesión, PerfilDeSalud, ProgramaDeEjercicio, Riesgo, SesiónDeEjercicio, Síntoma, ValoracionDePlanificacion.
