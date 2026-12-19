# Urban Decarbonization Through Material and Resource Flows

### A Database Framework for Closed-Loop Electric Mobility Systems

Aditya Kumar, B.Sc. (Hons.) Environment and Sustainable Development, O.P. Jindal Global University

## Overview

This project extends a relational decarbonization database (assets, problems, solutions, technologies, providers, use cases and abatement profiles) with a resource layer: the materials, energy, supply-chain stages, locations, urban deployments, end-of-life pathways, recovery methods, flows, metrics and sources on which an urban decarbonization technology depends. The city is treated as an open metabolic system. Battery-electric mobility in India, with Delhi-NCR as the urban reference context, is the demonstration case, with LFP and NMC chemistries compared side by side and lead-acid included qualitatively for two- and three-wheelers.

## Status (19 December 2026)

| Area | State |
|---|---|
| Database | PostgreSQL 18, **56 tables** (27 entities, 29 junctions), 117 foreign keys, 161 CHECK constraints. Only the unit list (86 units) is populated. |
| Set 1 (structural audit) | Complete (8 Dec 2026) |
| Set 2 (resource layer extension) | Applied and cleaned up (15 Dec 2026) |
| Projections (scenarios, use-case projections) | Approved, not yet built (would bring the total to 59 tables) |
| White paper / book chapter | Draft of 14 Dec 2026 (v0.2.1), pre-empirical |
| Literature | OpenAlex screening: 3,691 hits, 306 screened, 31 included; 96 sources |

## Repository layout

| Path | Contents |
|---|---|
| `ak.backup` | Full pg_dump of the live database (custom format; restore with `pg_restore`). The authoritative record. |
| `schema.sql` | Plain-text, schema-only export of the live database (no data). Loads with `psql`; pgAdmin's Query Tool rejects the `\restrict` and `\unrestrict` lines that pg_dump 18 adds. |
| `erd_1912.pgerd` | pgAdmin ERD of the live database (56 tables), exported 19 Dec 2026 |
| `whitepaper_draft/` | Current white paper draft, named by the date of its last change, with its figures |
| `irm_set1_set2_explainer_2026-12-19.md` | Plain-language guide to the database work so far |
| `set2_data_dictionary_2026-12-08.md` | Set 2 design record (historical) |
| `irm_prop.md` | Original research proposal |
| `review_1212/`, `review_1412/`, `schema_alignment_1512/` | Dated review snapshots, each with a `progress_report/` |
| `review_1912/` | Review handoff of 19 Dec 2026: consolidated draft and file inventory |

Review folders are snapshots and are not edited after delivery; later changes go into a new folder.

## Technology

PostgreSQL 18, pgAdmin 4, SQL, Git.

## Author

Aditya Kumar
