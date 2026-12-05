# Roman Rural Landscapes in Noricum – Controlled Vocabulary (RRLN-CV)

Dominik Hagmann developed RRLN-CV for his doctoral research on rural settlement in northern Noricum. The vocabulary draws on the archaeological inventory of the Austrian Federal Monuments Authority (Bundesdenkmalamt). It contains 150 concepts with German preferred labels. Its three top concepts are *Fundstellen*, *Geonamen* and *nicht-archäologische Objekte*.

**Cite the original publication.** Hagmann, D. (2021). *A Controlled Vocabulary of Archaeological Features in Austria for the PhD Project Roman Rural Landscapes in Noricum (RRLN-CV).* PHAIDRA, University of Vienna. [doi:10.25365/phaidra.321](https://doi.org/10.25365/phaidra.321)

[Browse the vocabulary in SkoHub](https://dominik-hagmann.github.io/rrln-cv/) · [Download the SKOS vocabulary in Turtle](https://raw.githubusercontent.com/Dominik-Hagmann/rrln-cv/main/rrln-cv.ttl) · [Read the paper on the RRLN dataset](https://doi.org/10.5334/johd.129)

## Files and provenance

| File | Contents |
| --- | --- |
| [Excel workbook](sources/RRLN_CONTROLLED_VOCABULARY.xlsx) | Author’s copy, version 1.0.0. Its size matches the 66,914 bytes registered for the PHAIDRA deposit. A repository checksum was unavailable for comparison. |
| [RDF/XML export](sources/RRLN_CONTROLLED_VOCABULARY-2021-04-03.rdf) | Original SKOS export dated 3 April 2021, version 1.0.0. |
| [Turtle edition](rrln-cv.ttl) | Browser edition derived from the April RDF/XML. It retains all 150 concept identifiers and every statement about the concepts, including German labels, hierarchy, definitions, citations and external mappings. |

The Turtle edition adjusts metadata for the vocabulary as a whole. It identifies the original English title and description as English, adds German translations, expands the Creative Commons property names, and records the licence, PHAIDRA DOI and namespace explicitly. The source export gives 32 March 2021 for both creation and modification. The Turtle edition omits those two dates. The original workbook and RDF/XML preserve the historical metadata.

## Concept identifiers

The [identifier table](concept-identifiers.csv) lists every German preferred label alongside its April 2021 RDF identifier and its proposed w3id access URI. The w3id registration has been [submitted for review](https://github.com/perma-id/w3id.org/pull/7421). The redirects become available after w3id accepts and deploys the registration.

| Concept | w3id access URI | Current SkoHub record |
| --- | --- | --- |
| Befunde | `https://w3id.org/rrln-cv/16` | [HTML](https://dominik-hagmann.github.io/rrln-cv/rrl.univie.ac.at/RRLN-CV-concept-16.html) · [JSON-LD](https://dominik-hagmann.github.io/rrln-cv/rrl.univie.ac.at/RRLN-CV-concept-16.jsonld) |
| Brunnen | `https://w3id.org/rrln-cv/89` | [HTML](https://dominik-hagmann.github.io/rrln-cv/rrl.univie.ac.at/RRLN-CV-concept-89.html) · [JSON-LD](https://dominik-hagmann.github.io/rrln-cv/rrl.univie.ac.at/RRLN-CV-concept-89.jsonld) |

The w3id links use the concept numbers from the April edition. Each number stays with its concept if a label changes. Retired numbers remain reserved. A browser request resolves to the concept’s HTML page. Request `application/ld+json` to retrieve its JSON-LD record. At the scheme URI, `https://w3id.org/rrln-cv/`, request `text/turtle` for the complete vocabulary.

The Turtle and JSON-LD retain the 2021 identifiers. For example, the RDF identifier for *Befunde* is `https://rrl.univie.ac.at/RRLN-CV-concept-16`. The original hostname was unavailable when this edition was prepared.

Earlier working exports assigned some numbers to different concepts. Use the April 2021 release or check the label and hierarchy before joining historical records by number. External links marked `skos:relatedMatch` express an associative mapping.

## Licence

Dominik Hagmann makes the vocabulary available under [Creative Commons Attribution 4.0 International](https://creativecommons.org/licenses/by/4.0/). The [SkoHub Pages template](https://github.com/skohub-io/skohub-pages) is distributed under the [Apache License 2.0](LICENSE-SkoHub).
