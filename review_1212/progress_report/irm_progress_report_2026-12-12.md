# IRM progress report: review of 12 December 2026

**Folder:** `review_1212`
**Prepared:** 19 December 2026, from the files in this folder and the project record
**Contents of this folder:** white paper v0.1 (.md; the .docx was removed on 19 December 2026 and remains in the Git history), source register, bibliography, research alignment, research gaps, Set 1/Set 2 explainer, segments and projections design (proposal), 6 figures

## 1. Stage covered

Work from 4 to 12 December 2026: the Set 1 structural audit, the Set 2 data dictionary draft, the first full draft of the white paper, and the first scoping decisions for the case study.

## 2. What was done

**Set 1: structural audit (completed 8 December).**
- The live PostgreSQL database `ak` was read in full from a pgAdmin ERD and a plain-text schema dump.
- Result: **53 tables** (24 entities, 29 junctions), **104 foreign keys**, 9 CHECK constraints, no indexes beyond keys, no views, functions or triggers, and no data.
- The database's growth was reconstructed: 24 → 31 → 36 (backup of 4 December) → 53 tables.
- Four weaknesses found: the source register held only a name; material and energy requirements had no quantity or unit; no criticality model; flows could have more than one origin or destination.

**Set 2: data dictionary (drafted 8 December, parked).**
- Column-level design for the resource layer: 3 new tables (`measurement_units`, `criticality_frameworks`, `resource_criticality_assessments`), units as references instead of free text, exactly one origin and destination per flow, citation fields on `resource_sources`.
- Parked pending approval; not applied at this review.

**White paper v0.1 (12 December).**
- Ten sections from introduction to conclusion, 5 tables, 6 figures (urban metabolism, linear versus circular supply, EV material and energy flows, methodology, architecture, high-level ERD).
- About 12,600 words including references. 65 sources in the register and bibliography; 36 journal articles and books verified against Crossref metadata.
- The literature review was integrative; a formal screening log was listed as a remaining task.

**Research decisions recorded.**
- 8 Dec: LFP and NMC modelled side by side as separate variants; kg per kWh of battery capacity as functional unit; several criticality frameworks (US, EU, India) side by side; citation columns on the existing source register.
- 12 Dec: India and Delhi-NCR as context; three vehicle segments (passenger four-wheelers, 2/3-wheelers, public transport); periods 2015 to 2025 historical, FY 2025-26 reference year, 2035 horizon.

**Design proposal.** `irm_design_segments_projections.md` proposed a `scenarios` table, a `use_case_projections` table and its source junction (to 59 tables after Set 2). It was a proposal only at this date.

## 3. State at the end of this review

| Item | State |
|---|---|
| Database | 53 tables, empty (implemented) |
| Set 2 | Drafted, not approved |
| Projections | Proposed |
| Manuscript | v0.1, pre-empirical |
| Literature | Integrative review, 65 sources |

## 4. Open at this point

NMC variant; approval of Set 2; approval of the projections design; a formal screening log; the research gaps in sections A to E of `irm_research_gaps.md`.

## 5. What came next

See `review_1412` (14 December): the manuscript was expanded with a screening log, worked examples and a threats-to-validity section.
