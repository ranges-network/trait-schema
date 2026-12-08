# Trait Schema
Trait Schema is a schema for specifying the structure of organism trait values.

Documentation: <https://ranges-network.org/trait-schema/>

## The schema

The schema is written in [LinkML](https://linkml.io/) and lives in
[`src/schema/trait-value.yml`](src/schema/trait-value.yml). All other formats
(OWL, JSON Schema, JSON-LD, SHACL) and the documentation are generated from
this file, so edit the schema there and then regenerate the outputs (see
[Makefile targets](#makefile-targets)).

### Structure

- **`TraitValue` class**: a single class representing one specimen record and
  its trait values.
- **Slots** (the fields of a `TraitValue`), in two groups:
  - *Record and specimen fields* based on [Darwin Core](https://dwc.tdwg.org/)
    terms, e.g. `occurrenceID`, `catalogNumber`, `scientificName`, `family`,
    `day`/`month`/`year`, `countryCode`, `decimalLatitude`/`decimalLongitude`.
  - *Trait fields*, e.g. `body_mass`, `ear_length`, `hind_foot_length`,
    `tail_length`, `forearm_length`, `embryo_count`, `life_stage`, `sex`,
    `pregnancy`, `testis_position`.
- **Enums** (`ear_enum`, `embryo_enum`, `hind_foot_enum`, `thumb_enum`) that
  record which body part a measurement was taken from or includes. Each
  permissible value is linked to an UBERON term through `meaning`.

### Ontology links

Slots are connected to OBO ontology terms in two ways:

- **`related_mappings`** list ontology terms related to a slot (e.g. FOVT,
  OBA, PATO, UBERON, GO, OBI). `make field-mappings` exports these to a CSV.
- **`pun_as` annotations** state how a slot should *also* be treated as an
  OWL class ("punning"). For example:

  ```yaml
  body_mass:
    annotations:
      pun_as: rdf:type owl:Class; rdfs:subClassOf OBA:VT0001259
  ```

  `src/scripts/pun-annotations-to-ttl.py` turns these annotations into Turtle
  so that each trait slot becomes a subclass of its ontology term in the OWL
  output. The value is copied into the Turtle as written, so it must use
  CURIEs whose prefixes are declared in the schema's `prefixes:` block (e.g.
  `OBA:VT0001259`, not `OBA_VT0001259`).

### Prefixes

Every CURIE prefix used in the schema (in mappings, annotations, etc.) must be
declared in the `prefixes:` section at the top of `trait-value.yml`. Otherwise
LinkML reports `Unrecognized prefix` and the generated files may be invalid.
Schema elements use the `traitvalue:` prefix
(`http://purl.obolibrary.org/obo/FOVT/data#`).

## Setup

The Python tools (LinkML, rdflib, pandas, ...) are managed with
[uv](https://docs.astral.sh/uv/), which pins exact library versions so
everyone gets the same results.

1. Install uv (e.g. `brew install uv`, or see the
   [uv installation docs](https://docs.astral.sh/uv/getting-started/installation/)).
2. From the repository root, create the environment:

   ```sh
   uv sync
   ```

   This creates `.venv/` with Python 3.11 and the exact package versions in
   `uv.lock`. If Python 3.11 isn't installed, uv downloads it.

3. Install [ROBOT](https://robot.obolibrary.org/) (Java) if you are running the
   OWL/data build scripts. ROBOT is not a Python package, so uv does not
   manage it.

### How uv is used

| File | Purpose |
|------|---------|
| `pyproject.toml` | Lists the Python libraries the scripts use, pinned to exact versions. |
| `uv.lock` | Records the exact version of every package, including dependencies of dependencies. Committed to the repo. |
| `.python-version` | The Python version uv uses for the environment (3.11). |
| `.venv/` | The environment itself. Created by `uv sync`; not committed. |

Run Python scripts and LinkML commands with `uv run` so they use the pinned
environment:

```sh
uv run gen-owl src/schema/trait-value.yml
uv run src/scripts/pun-annotations-to-ttl.py src/schema/trait-value.yml
```

Notes:

- `uv run` works from any directory inside the repo. uv searches upward from
  the **current directory** for `pyproject.toml`, and uses the `uv.lock` and
  `.venv/` next to it. From outside the repo, pass the project explicitly:
  `uv run --project /path/to/trait-schema ...`.
- Running a script directly (e.g. `./src/scripts/foo.py`) uses the
  system `python3` from its `#!/usr/bin/env python3` line, **not** the pinned
  environment. Use `uv run`.
- `uv run` keeps `.venv/` in sync with `uv.lock` automatically, so after
  pulling changes to the lock file you don't need to re-run `uv sync`.

### Changing library versions

1. Edit the version pin in `pyproject.toml` (or add a new library there; or
   use `uv add <package>==<version>`).
2. Run `uv lock` to update `uv.lock`, then `uv sync`.
3. Commit `pyproject.toml` and `uv.lock` together.

To change the Python version, run `uv python pin <version>` and update
`requires-python` in `pyproject.toml` to match.

## Makefile targets

Run these from the repository root. All generators read
`src/schema/trait-value.yml` and run through `uv run`.

| Target | Command | Output |
|--------|---------|--------|
| `make` / `make gendoc` | `gen-doc` | Markdown documentation in `docs/` (copies any hand-written pages from `src/docs/` first). Published with MkDocs. |
| `make products` | all of the targets below except `field-mappings` | All generated schema formats. |
| `make jsonld` | `gen-jsonld` | `jsonld/trait-value.jsonld`: the schema as JSON-LD. |
| `make jsonld-context` | `gen-jsonld-context` | `jsonld-context/trait-value.context.jsonld`: a JSON-LD context for turning JSON data into RDF. |
| `make jsonschema` | `gen-json-schema` | `jsonschema/trait-value.schema.json`: JSON Schema for validating JSON data. |
| `make owl` | `gen-owl` | The schema as an OWL ontology, in two formats with the same content: `owl/trait-value.ttl` (Turtle) and `owl/trait-value.owl` (RDF/XML). |
| `make shacl` | `gen-shacl` | `shacl/trait-value.shacl`: SHACL shapes for validating RDF data. |
| `make field-mappings` | `src/scripts/field-mappings-info.py` | `field-mappings/field-mappings.csv`: each slot and its `related_mappings`. Reads `jsonld/trait-value.jsonld`, so run `make jsonld` first. |
| `make clean-docs` | | Deletes generated files in `docs/` and `docs/images/` (keeps `README.md`). |
| `make clean-products` | | Deletes all files except `README.md` in `jsonld/`, `jsonld-context/`, `jsonschema/`, `shacl/` and `owl/`. |

## Building the OWL ontology and RANGES test data

The scripts in [`src/test-linkml/`](src/test-linkml/) build an OWL ontology
from the schema, merge it with FOVT, and combine it with specimen data. Run
them from that directory (they require ROBOT):

```sh
cd src/test-linkml
./build-ranges-data.sh
```

This runs two steps:

1. **`build-owl.sh`**
   - `gen-owl` converts the schema to OWL (`schema.tmp.ttl`).
   - `robot merge` merges it with the FOVT ontology (`traitvalue.tmp.ttl`).
   - `pun-annotations-to-ttl.py` converts the `pun_as` annotations to Turtle
     (`pun.tmp.ttl`).
   - `robot merge` combines them into `traitvalue.ttl`.
2. **`build-data.sh`**
   - `spreadsheet-to-rdf.py` converts `ASUoccurrence-new-cols.csv` to RDF
     (`data.ttl`) using the schema.
   - `robot merge` combines the data with `traitvalue.ttl` into
     `ranges-test-data.ttl`.

The scripts use `set -e`, so the build stops at the first failing step instead
of continuing with out-of-date files. `src/scripts/build-owl.sh` is a version
of step 1 that writes its files to `src/scripts/temp/`.
