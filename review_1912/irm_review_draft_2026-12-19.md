---
title: "IRM: Review handoff draft"
subtitle: "Urban Decarbonization Through Material and Resource Flows: A Database Framework for Closed-Loop Electric Mobility Systems"
author: "Aditya Kumar, B.Sc. (Hons.) Environment and Sustainable Development, O.P. Jindal Global University"
date: "19 December 2026 (first review handoff)"
---

# IRM review handoff draft (19 December 2026)

**Document:** `irm_review_draft_2026-12-19`
**Prepared for:** first supervisory review and steering
**Covers work from:** 4 December to 19 December 2026
**Status of the project:** design stage complete for the core schema; pre-empirical (no evidence data loaded yet)

## How to read this document

Part A is a one-page summary of where the project stands and what I need from this review. Part B contains a short progress report for each stage of work so far, written so that each can be read on its own. Part C lists the decisions taken, the decisions still open, and the questions on which I would value your steer. Part D is a reading guide to the files behind this draft.

Throughout, I separate three states, because the manuscript must do the same:

- **Implemented:** exists in the live PostgreSQL database and has been verified from the database backup.
- **Approved, not yet implemented:** designed and approved by me, waiting to be built.
- **Proposed or open:** designed or raised, but not yet decided.

---

# Part A. Summary

## A1. What the project is

The project extends an existing relational decarbonization database (assets, problems, solutions, technologies, providers, use cases and abatement profiles) with a resource-oriented layer. The layer records the materials, energy, supply-chain stages, locations, urban deployments, end-of-life pathways, recovery methods, recovered materials, quantified flows, metrics and sources on which an urban decarbonization technology depends. The city is treated as an open metabolic system embedded in regional and global supply webs. Battery-electric mobility in India, with Delhi-NCR as the urban reference context, is the demonstration case.

The research is positioned as **design science research with empirical case studies and scenario analysis**. Its three intended contributions are architectural (the schema), empirical (selected, sourced populations of it) and prospective (scenario projections to 2035).

## A2. Where it stands on 19 December 2026

| Area | State |
|---|---|
| Database structure | **56 tables** (27 entities, 29 junctions), 117 foreign keys, 161 CHECK constraints, 47 UNIQUE constraints, 6 unique indexes, 7 functions, 33 triggers. Verified from the database backup committed on 15 December 2026, 21:00 IST. |
| Database contents | Only the unit reference list is populated (86 measurement units). All other tables are empty by design at this stage. |
| Schema cleanup | Done. Parallel columns and duplicate constraints left by the Set 2 migration were removed on 15 December; the backup reflects the cleaned state. |
| Projections design | Approved on 15 December (3 new tables, giving 59). Implementation specification written; **not yet built**. |
| Manuscript | White paper and book-chapter draft, long by design for later trimming (about 20,000 words including tables and references; about 14,700 words of prose before the lead-acid round). 10 sections, 7 tables, 6 figures, 6 worked examples drawn from real Delhi and India instances. |
| Literature base | Systematic screening on OpenAlex: 13 search strings, 3,691 hits, 306 records screened, 31 included. Source register and bibliography of 96 sources. |
| Repository | Tidied on 19 December: one current white paper draft (`whitepaper_draft/`, named by its last-change date), a progress report in every review folder, a current plain-text schema (`schema.sql`) and ERD (`erd_1912.pgerd`), both matching the 56-table database. |
| Alignment of paper and schema | Every schema name the chapter uses either exists or is labelled "proposed". Coverage of the chapter's 33 concepts: 11 (33%) on the 53-table baseline, 23 (70%) after Set 2, 25 (76%) once the projections are built. |

## A3. What I would like from this review

1. A view on the **research positioning** (design science with case studies) and on whether the three contributions are pitched at the right level for the final output.
2. A steer on the **open decisions** in Part C, in particular the NMC variant, the scope of the policy-instrument question, and how far lead-acid should go.
3. A view on the **manuscript's length and structure** before I trim it from about 15,000 words of prose towards the 6,000 to 8,000 words of the brief.
4. Agreement on the **next stage**: building the projections tables, then populating the three demonstration cases (NMC, LFP, lead-acid) with sourced data.

---

# Part B. Progress reports by stage

Each report follows the same pattern: purpose, what was done, result, what remains.

## B1. Set 1: Structural audit (completed 8 December 2026)

**Purpose.** Establish exactly what the existing database contained before extending it, so that every later proposal could be checked against real structure rather than memory.

**What was done.**

- Read the live database structure from a pgAdmin ERD export and a plain-text schema dump of the live database `ak` (PostgreSQL 18.6, schema `public`).
- Reconciled the database's growth through its milestones: 24 entity tables, then 7 core junctions (31), then 5 more (36, the 4 December backup), then 11 relationship and 6 provenance junctions (53).
- Catalogued every constraint, key and relationship, and tested the structure against the research questions.

**Result.**

- **53 tables** (24 entities and 29 junctions), **104 foreign keys**, 9 CHECK constraints, no secondary indexes, views, functions or triggers. All tables empty.
- The many-to-many architecture is sound and was preserved as a rule for all later work.
- Four structural weaknesses were identified that block the research questions:
  1. `resource_sources`, used as the bibliographic evidence register by nine provenance junctions, held only a name: no author, year, DOI or type.
  2. Material and energy requirements had no quantity or unit, so "kg of lithium per kWh" could not be stored.
  3. There was no way to record the criticality of a mineral.
  4. A resource flow could have several origins or destinations at once, which makes flow accounting ambiguous.
- A baseline plain-text copy of the 53-table schema was saved and committed to the repository as `schema_plain.sql` (replaced on 19 December by `schema.sql`, the 56-table export; the baseline remains in the Git history).

**Remaining.** Nothing; Set 1 is closed. The audit report is the reference for "what existed before the extension".

## B2. Set 2: Data dictionary and resource layer extension (drafted 8 December; applied 15 December 2026)

**Purpose.** Turn the audit findings into a precise, column-level design for the extension, and decide the research choices that the design depends on.

**What was done.**

- Drafted a data dictionary defining each new or changed table and column (repository file `IRM Set 2 data dictionary (draft).md`).
- Took the research decisions the design needed (Part C, C1): LFP and NMC modelled side by side as separate technology variants; kg per kWh of battery capacity as the functional unit for battery materials; several criticality frameworks (US, EU, India) stored side by side without a weighted composite score; citation fields added to the existing source register.
- The design was approved in four parts (2.1 to 2.4) and applied to the live database on 15 December.

**Result (implemented, verified from the backup).**

- **3 new tables, 53 to 56:** `measurement_units`, `criticality_frameworks`, `resource_criticality_assessments`.
- Free-text unit columns replaced by references to `measurement_units`; 86 units seeded (47 canonical, 39 convertible, with conversion factors). Money per mass is recorded in USD per metric tonne.
- Citation columns added to `resource_sources` (type, authors, year, DOI and related fields) so that every value can be traced to a source.
- Each `resource_flows` row now has exactly one origin and one destination.
- Quantity and unit on requirements, so material intensities can be stored in the functional unit.
- Geography: the planned parent-child location hierarchy was **dropped** in favour of ISO country codes, ISO 3166-2 subdivision codes and an `urban_region` field (for example, Delhi NCR).
- Foreign keys rose from 104 to 117.

**Deferred.** Cascade-delete review (2.6) and the uniqueness rule for adopted requirement values (2.7) are scheduled for the last week of December.

## B3. Schema cleanup and paper-schema alignment (15 December 2026)

**Purpose.** Remove the redundancies left by building Set 2 in several passes, and check whether the white paper describes the database accurately.

**What was done.**

- **Cleanup.** A first single-file cleanup script failed on the live database (it collided with the 86 units already loaded, and a re-run hit an aborted pgAdmin transaction). It was replaced by seven segmented steps (preflight, attribute cleanup, constraint cleanup, location cleanup, unit check, 76 functional tests and a closing schema audit), tested on a rebuilt copy first.
- **Alignment check.** Every schema name and every factual claim about the schema in the chapter was checked against the schema, and the chapter's 33 concepts were scored for coverage.

**Result.**

- **Cleanup applied.** The backup committed on 15 December at 21:00 IST shows the intended end state: 56 tables, 117 foreign keys, CHECK constraints reduced from 170 to 161, UNIQUE constraints from 49 to 47, unique indexes from 4 to 6, columns from 540 to 532, and the 86 units unchanged. Parallel columns (for example, two pairs of deployment date columns, two recovery-type columns) are gone.
- **Alignment.** Accuracy is high: 78 of 78 schema names used in the chapter exist or are labelled "proposed", and 12 of 13 factual statements check out (the error: the chapter says nine source junctions where the baseline had eight). Coverage is the weaker measure: the chapter describes more than the database can yet hold (see A2).
- I decided to replace the single coverage percentage with **four progress indicators**: structural (the table exists), functional (tested by queries and constraints), empirical (populated with evidence) and analytical (used in a finding). On 19 December the project is strong on the first, has 76 tests behind the second, and has not yet started the third and fourth.

**Remaining.** Two small factual corrections in the chapter (B5). The plain-text schema (`schema.sql`) and the ERD (`erd_1912.pgerd`) were refreshed to the cleaned 56-table state on 19 December.

## B4. Vehicle segments, study periods and projections design (12 to 15 December 2026)

**Purpose.** Fix the scope of the case study and give the database a way to hold forward-looking values without mixing them with observations.

**Decided.**

- **Segments:** passenger four-wheelers, two- and three-wheelers, and public transport, stored as three `use_case` rows. Population starts with passenger four-wheelers.
- **Periods:** historical 2015 to 2025; reference year FY 2025-26; prospective horizon 2035.
- **Lead-acid:** a bounded, qualitative third chemistry for the 2/3-wheeler segment only, prompted by field evidence from Delhi's e-rickshaws. No lead-acid quantities or life-cycle assessment.

**Approved design (not yet built).** Three new tables, `scenarios`, `use_case_projections` (projected values joined to a use case, year, location and scenario) and `use_case_projection_sources`, plus an optional `scenario_id` on flows and metrics. Target: **59 tables, 126 foreign keys**. Projection rows carry their own mode column, so the observation status of real data stays unchanged. An implementation specification has been written for the build.

**Population strategy.** All tables are built in full, but populated at three levels: empirical, illustrative (labelled assumptions) and conceptual (structure only). Three demonstration cases each follow the full pathway from extraction to secondary supply: **A, NMC** (critical-mineral dependency and upstream risk); **B, LFP** (mass market and recycling economics); **C, lead-acid** (mature circularity and informal recycling, qualitative). One or two complete scenarios are enough as proof of concept.

## B5. White paper v0.1 and literature review (12 to 15 December 2026)

**Purpose.** Write the argument, method and framework as a book-chapter draft, grounded in a documented literature search, so that the database is justified by the literature and the chapter is checked against the database.

**What was done.**

- **Draft (12 December).** Ten sections: introduction; literature and theory (urban metabolism, industrial ecology and MFA, life-cycle accounting, circular economy, critical minerals, sustainability databases); conceptual framework; methodology; proposed database framework; electric mobility case; analytical applications; discussion; development and validation; conclusion. Six figures (urban metabolism, linear versus circular, EV material and energy flows, methodology, architecture, high-level ERD).
- **Expansion (14 December).** A systematic screening log, six worked examples (Section 6.8, Table 3) and a threats-to-validity section (8.7, Table 6). Key sources verified against their primary documents: the Delhi EV Policy 2026 gazette, CEA CO2 Baseline Database v22 (FY 2025-26, weighted average 0.675 tCO2/MWh), USGS Mineral Commodity Summaries 2026 and the IPCC reports.
- **Lead-acid round (14 December).** Three further search strings; the lead-acid variant added to scope, tables and examples.

**Literature screening (OpenAlex, 14 December 2026).**

| Measure | Value |
|---|---|
| Search strings | 13 (Q1 to Q13) |
| Hits (not de-duplicated across strings) | 3,691 |
| Records screened | 306 |
| Records included | 31 |
| Source register and bibliography | 96 sources |

**The six worked examples** show how real instances are recorded: (1) the Delhi EV Policy 2026 two-wheeler registration target, recorded as a projection, not an observation; (2) operational emissions from a sourced CEA grid factor; (3) an LFP and NMC811 comparison kept in its native unit; (4) lead-acid e-rickshaw batteries in Delhi, which widened the chemistry scope; (5) segment and state dependence of life-cycle results; (6) policy instruments (Battery Waste Management Rules 2022, the 2025 critical-mineral recycling scheme, Delhi's collection provisions) acting on end-of-life pathways.

**Known issues in the manuscript, to fix before the next version.**

1. The chapter was written against the 53-table baseline and predates the Set 2 build. The abstract, Sections 5.1, 6.8, 8.5, 9.1, 9.2 and the conclusion still describe 53 tables and 104 foreign keys, call Set 2 "drafted, not approved" and the projections "proposed", and describe `ak.backup` as a 36-table backup. The database now has 56 tables and 117 foreign keys, Set 2 is applied, and the projections are approved (59 tables once built).
2. "Nine" source junctions should read eight for the baseline; the Figure 4 caption still lists a step that is now complete.
3. The case is described in places as "passenger mobility" only; the decided scope is three segments.
4. The version label inside the manuscript still reads "version 0.1", although the file history runs v0.1 (12 Dec), v0.2 (14 Dec) and v0.2.1 (14 Dec, lead-acid). The current draft is now kept as `whitepaper_draft/irm_whitepaper_draft_2026-12-14`, named by the date of its last change; the next revision should carry v0.3 in its title block.
5. Still unverified: Ministry of Mines 2023 report, USGS 2025 list (Federal Register citation), ISO 59004 and 59020, IPCC page ranges, Harper et al. full text, and whether CEA factors include transmission and distribution losses.
6. Must-read before v0.2: Sriniketh, Mishra and Pani (2026), *Journal of Cleaner Production* 575, 149275, an India-wide foresight of end-of-life EV battery material flows for 2030 to 2050. It may be the closest Indian precedent and could change the statement that no Indian battery MFA exists.
7. Length: about 15,000 words of prose against a 6,000 to 8,000 word brief, by design. Sections 6.8 and 8.7 and Tables 3 and 6 are self-contained and can be shortened independently.

---

# Part C. Decisions

## C1. Decisions taken

| Date | Decision |
|---|---|
| 8 Dec | Evidence register: citation columns on the existing `resource_sources`; keep its provenance links |
| 8 Dec | Battery chemistry: LFP and NMC as separate technology variants; compositions are never mixed |
| 8 Dec | Functional unit: kg per kWh of battery capacity (kWh per km and kg CO2e per kWh for energy) |
| 8 Dec | Criticality: several frameworks (US, EU, India) side by side; no weighted composite score |
| 12 Dec | Context: India, Delhi-NCR; three vehicle segments |
| 12 Dec | Periods: 2015 to 2025 historical; FY 2025-26 reference; 2035 horizon |
| 14 Dec | Lead-acid: bounded, qualitative, 2/3-wheelers only |
| 15 Dec | Set 2 parts 2.1 to 2.4 approved and applied; geographic hierarchy dropped for ISO codes and `urban_region` |
| 15 Dec | Cleanup of parallel columns and duplicate constraints approved and applied |
| 15 Dec | Projections design approved (59 tables); hybrid population; three demonstration cases; four progress indicators |
| 15 Dec | Effort split: architecture and integrity 30%, empirical population 35%, comparative analysis 20%, scenarios 10%, conceptual extensions 5% |

## C2. Decisions still open

| # | Question | Why it matters | My current leaning |
|---|---|---|---|
| 1 | **Which NMC variant** (NMC111, 622 or 811) | Values are not interchangeable between variants; Example 3 uses NMC811 | NMC811 as primary, since recent Indian LCA data use it; note others as sensitivity |
| 2 | **Two optional projection rules**: scenario rows may never be "observed"; a unit-validation trigger on projections | Data integrity versus build effort | Accept both |
| 3 | **Policy-instrument entity** (EPR, recycled-content obligation, subsidy, municipal mandate) | Example 6 shows instruments shape recycling volumes but have no table | Defer; record in text for now |
| 4 | **Source junction on end-of-life pathways** | Pathways cannot carry their own evidence | Add in a later set |
| 5 | **Emission-factor type** (weighted average versus operating, build or combined margin) | Example 2: different factors answer different questions | Add a type column on metrics |
| 6 | **Lead-acid share** of Delhi's 2/3-wheeler fleet | Unknown; no screened source quantifies it | State as a limitation unless a source is found |
| 7 | **Cascade-delete review and adopted-requirement uniqueness** (2.6, 2.7) | Integrity rules | Scheduled for last week of December |
| 8 | **Final output length and form** (book chapter, white paper or thesis chapter) | Drives how much to trim | Seeking your steer |

## C3. Questions for the supervisor

1. Is "design science research with empirical case studies and scenario analysis" the right methodological frame, and are the three contributions realistic for this stage of study?
2. Is three demonstration cases (NMC, LFP, lead-acid) the right breadth, or should the work go deeper on fewer?
3. Should the literature search be extended to a second database (Scopus or Web of Science) and double screening, or is a single-database, single-screener search acceptable if its limitations are stated?
4. Which parts of the long draft should be cut first?

---

# Part D. Reading guide and next steps

## D1. What to read, in order

All paths are relative to the project repository (`ramielscreams/irm`).

| Priority | File | What it is |
|---|---|---|
| 1 | `review_1912/irm_review_draft_2026-12-19` (this document) | Summary and progress reports |
| 2 | `whitepaper_draft/irm_whitepaper_draft_2026-12-14` (.docx or .md) | Current manuscript (v0.2.1, last changed 14 December) |
| 3 | `schema_alignment_1512/irm_schema_alignment_2026-12-15.md` | How far the database can hold what the paper describes |
| 4 | `irm_set1_set2_explainer_2026-12-19.md` | Plain-language guide to the database work, current to 19 December |
| 5 | `review_1412/lead_acid_update/irm_research_gaps.md` | Open issues, sections A to F |
| 6 | `review_1412/lead_acid_update/irm_literature_screening_log.md` and `irm_source_registry.csv` | Search record and evidence base |
| 7 | `set2_data_dictionary_2026-12-08.md` | Set 2 design record, with a note on what was applied |
| 8 | `schema.sql`, `erd_1912.pgerd`, `ak.backup` | The database itself: plain schema, pgAdmin ERD, full backup |

Each review folder (`review_1212`, `review_1412`, `review_1412/lead_acid_update`, `schema_alignment_1512`, `review_1912`) holds the files delivered at that review, unchanged, and a `progress_report/` subfolder describing that stage.

## D2. Next steps (proposed)

1. **Build the projections tables** (56 to 59), then re-run the functional tests.
2. **Revise the manuscript to v0.3**: fix the known issues in B5, act on this review's feedback, read Sriniketh et al. (2026), and begin trimming.
3. **Populate Case A (NMC) and Case B (LFP)** for passenger four-wheelers: resources, material requirements in kg per kWh, criticality assessments, CEA grid factors, with every row sourced.
4. **Record Case C (lead-acid)** qualitatively for the 2/3-wheeler segment.
5. **Report progress on the four indicators** (structural, functional, empirical, analytical) at the next review.
