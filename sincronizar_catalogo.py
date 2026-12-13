"""Exporta el conocimiento editable en Protégé al bloque de hechos de main.clp."""

import argparse
import re
import sys
from pathlib import Path

from rdflib import Graph, Literal, Namespace, RDF, RDFS, URIRef, XSD


RAIZ = Path(__file__).resolve().parent
SBC = Namespace("http://www.semanticweb.org/ontologia-ejercicio-mayores#")
INICIO = "; INICIO del catalogo generado desde OWL"
FIN = "; FIN del catalogo generado desde OWL"


def unico(grafo, sujeto, propiedad):
    valores = list(grafo.objects(sujeto, propiedad))
    if len(valores) != 1:
        raise ValueError(f"{sujeto} requiere exactamente un valor de {propiedad}")
    return valores[0]


def texto(grafo, sujeto, propiedad):
    valor = unico(grafo, sujeto, propiedad)
    if not isinstance(valor, Literal) or valor.datatype not in (None, XSD.string) or valor.language:
        raise ValueError(f"Se esperaba una cadena en {sujeto}, {propiedad}")
    if not str(valor).strip() or any(ord(c) < 32 for c in valor):
        raise ValueError(f"Se esperaba texto no vacío en una línea en {sujeto}, {propiedad}")
    return str(valor)


def cadena_clips(grafo, sujeto, propiedad):
    valor = texto(grafo, sujeto, propiedad)
    return '"' + valor.replace('\\', '\\\\').replace('"', '\\"') + '"'


def codigo(grafo, individuo, clase):
    if not isinstance(individuo, URIRef) or (individuo, RDF.type / (RDFS.subClassOf * "*"), clase) not in grafo:
        raise ValueError(f"{individuo} debe ser un individuo de {clase}")
    valor = texto(grafo, individuo, SBC.codigoCLIPS)
    if not re.fullmatch(r"[a-zA-Z][a-zA-Z0-9_-]*", valor):
        raise ValueError(f"Código CLIPS no válido en {individuo}: {valor!r}")
    return valor


def relacion(grafo, sujeto, propiedad, clase):
    return codigo(grafo, unico(grafo, sujeto, propiedad), clase)


def booleano(grafo, sujeto, propiedad):
    valor = unico(grafo, sujeto, propiedad)
    if not isinstance(valor, Literal) or valor.datatype != XSD.boolean or valor.ill_typed:
        raise ValueError(f"{sujeto}: {propiedad} debe ser booleano")
    return valor.toPython()


def actividad(grafo, sujeto):
    identificador = codigo(grafo, sujeto, SBC.ActividadDeCatalogo)
    familia = relacion(grafo, sujeto, SBC.esDeTipo, SBC.TipoDeEjercicio)
    objetivo = relacion(grafo, sujeto, SBC.persigueObjetivo, SBC.ObjetivoDeEjercicio)
    lineas = [f"  (actividad (id {identificador}) (familia {familia}) (objetivo {objetivo})"]
    for atributo in ("precisaAutonomia", "precisaSupervision"):
        if booleano(grafo, sujeto, SBC[atributo]):
            lineas.append(f"    ({atributo} si)")
    for slot, propiedad, clase in (
        ("material", SBC.requiereMaterial, SBC.Material),
        ("recomendada", SBC.recomendadaPara, SBC.EnfermedadOCircunstancia),
        ("evitar", SBC.excluirEnCatalogoPara, SBC.EnfermedadOCircunstancia),
    ):
        valores = sorted(codigo(grafo, v, clase) for v in grafo.objects(sujeto, propiedad))
        if valores:
            lineas.append(f"    ({slot} {' '.join(valores)})")
    lineas.append(f"    (tecnica {cadena_clips(grafo, sujeto, SBC.tecnica)})")
    lineas.append(f"    (fuente {cadena_clips(grafo, sujeto, SBC.referenciaGuia)}))")
    return "\n".join(lineas)


def pauta(grafo, sujeto):
    condicion = relacion(grafo, sujeto, SBC.paraCondicion, SBC.EnfermedadOCircunstancia)
    objetivos = sorted(codigo(grafo, v, SBC.ObjetivoDeEjercicio)
                       for v in grafo.objects(sujeto, SBC.objetivoDePauta))
    if not objetivos:
        raise ValueError(f"{sujeto} requiere al menos un objetivo")
    dias = unico(grafo, sujeto, SBC.diasRecomendados)
    if not isinstance(dias, Literal) or dias.datatype != XSD.integer or dias.ill_typed or not 3 <= int(dias) <= 7:
        raise ValueError(f"{sujeto}: diasRecomendados debe ser un entero de 3 a 7")
    forma = "".join(f" ({slot} si)" for slot, propiedad in (("cierreProlongado", SBC.cierreProlongado),
                                                             ("porBloques", SBC.aerobicoPorBloques))
                    if booleano(grafo, sujeto, propiedad))
    return "\n".join((
        f"  (pauta (condicion {condicion}) (objetivo {' '.join(objetivos)}) (dias {int(dias)}){forma}",
        f"    (precaucion {cadena_clips(grafo, sujeto, SBC.precaucion)})",
        f"    (fuente {cadena_clips(grafo, sujeto, SBC.referenciaGuia)}))",
    ))


def catalogo(grafo):
    # Los códigos se comparten entre OWL y CLIPS dentro de cada vocabulario.
    tipos = RDF.type / (RDFS.subClassOf * "*")
    for clase in (SBC.ActividadDeCatalogo, SBC.Material, SBC.EnfermedadOCircunstancia,
                  SBC.TipoDeEjercicio, SBC.ObjetivoDeEjercicio):
        usados = set()
        for sujeto in set(grafo.subjects(tipos, clase)):
            valor = codigo(grafo, sujeto, clase)
            if valor in usados:
                raise ValueError(f"Código duplicado en {clase}: {valor}")
            usados.add(valor)

    def vocabulario(clase):
        return " ".join(sorted(codigo(grafo, sujeto, clase)
                               for sujeto in set(grafo.subjects(tipos, clase))))

    grupos = [f"  (vocabulario (materiales {vocabulario(SBC.Material)})"
              f" (condiciones {vocabulario(SBC.EnfermedadOCircunstancia)}))"]
    for clase, titulo, convertir in (
        (SBC.ActividadDeCatalogo, "Actividades", actividad),
        (SBC.PautaDeEjercicio, "Pautas por condicion declarada", pauta),
    ):
        registros = {}
        for sujeto in set(grafo.subjects(tipos, clase)):
            orden = unico(grafo, sujeto, SBC.ordenCatalogo)
            if not isinstance(orden, Literal) or orden.datatype != XSD.integer or orden.ill_typed:
                raise ValueError(f"Se esperaba ordenCatalogo entero en {sujeto}")
            if int(orden) in registros:
                raise ValueError(f"ordenCatalogo duplicado en {clase}: {orden}")
            registros[int(orden)] = convertir(grafo, sujeto)
        if not registros:
            raise ValueError(f"Catálogo vacío para {clase}")
        grupos.append("  ; " + titulo + "\n" + "\n\n".join(registros[i] for i in sorted(registros)))
    return "(deffacts conocimiento\n\n" + "\n\n".join(grupos) + ")\n"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--comprobar", action="store_true", help="verificar sin escribir")
    opciones = parser.parse_args()
    grafo = Graph().parse(RAIZ / "OntologiaEjercicioMayores.owl", format="xml")
    archivo = RAIZ / "main.clp"
    original = archivo.read_text(encoding="utf-8")
    principio = INICIO + "\n"
    final = "\n" + FIN + "\n"
    if original.count(principio) != 1 or original.count(final) != 1:
        raise ValueError("Revisar los delimitadores del catálogo en main.clp")
    antes, resto = original.split(principio)
    _, despues = resto.split(final)
    actualizado = antes + principio + catalogo(grafo) + final + despues
    if actualizado == original:
        print("El catálogo CLIPS coincide con la ontología.")
        return 0
    if opciones.comprobar:
        print("El catálogo de main.clp está desactualizado.", file=sys.stderr)
        return 1
    archivo.write_text(actualizado, encoding="utf-8", newline="\n")
    print("Catálogo de main.clp actualizado.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
