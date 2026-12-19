# IRM progress report: review of 14 December 2026

**Folder:** `review_1412` (root files; the lead-acid round is in `lead_acid_update`, which has its own report)
**Prepared:** 19 December 2026, from the files in this folder and the project record
**Contents of this folder:** white paper v0.2 (.md), literature screening log (.md, .csv), source register, bibliography, research gaps.

*Tidied 19 December 2026: the figures, the Set 1/Set 2 explainer, the research alignment note and the segments and projections design were exact copies of the files in `review_1212` and were removed from this folder; use the `review_1212` copies. The figure links in the white paper here point to `irm_figures/`, so they will not display from this folder. The .docx of the draft was also removed; the current white paper is `irm_whitepaper_draft_2026-12-14` in the main folder. Earlier states remain in the Git history.*

## 1. Stage covered

Work from 12 to 14 December 2026: making the literature review systematic and reproducible, grounding the framework in real instances, and stating the threats to validity.

## 2. What was done

**Systematic literature screening (new).**
- Database: OpenAlex, searched 14 December 2026.
- 10 search strings, **3,528 hits** (not de-duplicated across strings), **231 records screened**, **27 included**.
- Inclusion and exclusion criteria, counts per string and the limitations of a single-database, single-screener search are recorded in `irm_literature_screening_log.md`; the record-level decisions are in the `.csv`.

**Source verification.**
- Verified against primary documents: the Delhi Electric Vehicles Policy 2026 gazette; the CEA CO2 Baseline Database v22 (FY 2025-26, weighted average 0.675 tCO2/MWh); the USGS Mineral Commodity Summaries 2026; IPCC report DOIs.
- Two statements corrected (Ciez and Baars).
- Register and bibliography grew from 65 to **92 sources**.

**White paper v0.2 (expanded).**
- New Section 6.8, **six worked examples** (Table 3) showing how real Delhi and India instances would be recorded: a policy target stored as a projection, operational emissions from a CEA factor, an LFP versus NMC811 comparison in its native unit, lead-acid e-rickshaw batteries in Delhi, segment and state dependence of life-cycle results, and policy instruments acting on end-of-life pathways.
- New Section 8.7, **threats to validity** (Table 6).
- Tables renumbered 1 to 7. About 19,500 words including references: long by design, to be trimmed later.

**Research gaps.** Section F added to `irm_research_gaps.md`, listing the design questions raised by the examples: a policy-instrument entity, a source junction on end-of-life pathways, an emission-factor type, the place of lead-acid, and per-kg versus per-kWh conversion.

## 3. State at the end of this review

| Item | State |
|---|---|
| Database | 53 tables, empty (unchanged) |
| Set 2 | Drafted, not approved |
| Projections | Proposed |
| Manuscript | v0.2, pre-empirical, with worked examples |
| Literature | Systematic screening: 3,528 / 231 / 27; 92 sources |

## 4. Decisions made at this review

- The chapter is a **framework and method with worked examples and real instances**, not a fully populated database. Retirement modelling, capacity gaps, concentration series and sensitivity runs are future work.
- The manuscript is kept long, to be trimmed later.

## 5. What came next

Later the same day, Example 4 led to a scope decision on lead-acid batteries: see `review_1412/lead_acid_update`.
