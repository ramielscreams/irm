# IRM progress report: schema alignment and Set 2 build, 15 December 2026

**Folder:** `schema_alignment_1512`
**Prepared:** 19 December 2026, from the files in this folder, the database backup committed on 15 December (21:00 IST) and the project record
**Contents of this folder:** white paper and schema alignment check (.md, .docx)

## 1. Stage covered

15 December 2026: checking the white paper against the database, building Set 2, cleaning up the result, and approving the projections design.

## 2. What was done

**Paper-schema alignment check** (this folder).
- Every schema name in the white paper v0.2.1 and every factual claim it makes about the schema was checked against the 53-table schema.
- Accuracy: **78 of 78** schema names exist or are labelled "proposed"; **12 of 13** factual statements check out (the error: "nine" source junctions where the baseline had eight).
- Coverage of the chapter's 33 concepts: **11 (33%)** held fully by the 53-table schema. The chapter is accurate but mostly describes a schema that did not yet exist.

**Set 2 approved and built (parts 2.1 to 2.4).**
- **53 → 56 tables**: `measurement_units`, `criticality_frameworks`, `resource_criticality_assessments`.
- Units became references to `measurement_units`; **86 units** seeded (47 canonical, 39 convertible).
- Citation columns on `resource_sources`; quantity and unit on requirements; exactly one origin and destination per flow.
- The geographic parent-child hierarchy was dropped in favour of ISO country and ISO 3166-2 subdivision codes plus an `urban_region` field.
- Foreign keys 104 → 117. Coverage rose to **23 of 33 (70%)**.

**Cleanup.**
- Building Set 2 in passes left parallel columns and duplicate constraints. A first single-file cleanup failed on the live database; it was replaced by seven segmented, tested steps (preflight, attributes, constraints, locations, units, 76 functional tests, closing audit).
- The committed backup shows the cleanup applied: **56 tables, 117 FKs, CHECK constraints 170 → 161, UNIQUE 49 → 47, unique indexes 4 → 6, columns 540 → 532**, units unchanged.

**Projections design approved.**
- `scenarios`, `use_case_projections`, `use_case_projection_sources`, and an optional `scenario_id` on flows and metrics. Target **59 tables, 126 FKs**; coverage would reach **25 of 33 (76%)**.
- Implementation specification written. **Not yet built.**

**Research strategy set (15 December, evening).**
- Positioning: design science research with empirical case studies and scenario analysis; architectural, empirical and prospective contributions.
- Three demonstration cases: A NMC, B LFP, C lead-acid (qualitative).
- Population at three levels: empirical, illustrative, conceptual; not every table will be populated.
- Effort split: architecture 30%, empirical population 35%, comparative analysis 20%, scenarios 10%, conceptual extensions 5%.
- Progress to be measured by four indicators: structural, functional, empirical and analytical.
- Work split: code and SQL go to Codex; Claude handles documentation only.

## 3. State at the end of this stage

| Item | State |
|---|---|
| Database | 56 tables, cleaned; only `measurement_units` populated |
| Set 2 | Applied (2.1 to 2.4). Deferred: cascade-delete review (2.6), adopted-requirement uniqueness (2.7) |
| Projections | Approved, specified, not built |
| Manuscript | v0.2.1, still describes 53 tables |

## 4. Open

NMC variant; two optional projection rules (scenario rows never "observed"; a unit-validation trigger); confirmation that the 76 functional tests and the closing audit passed; updating the manuscript to the 56-table state.
