---
title: "IRM file inventory and cleanup record"
date: "19 December 2026"
---

# IRM file inventory and cleanup record (19 December 2026)

**Scope:** the local repository folder `D:\irm` (a clone of GitHub `ramielscreams/irm`) and the project's shared folder.
**Status:** the cleanup below was approved by the researcher and carried out on 19 December 2026. Every removed file was committed before, so it remains in the Git history and can be restored.

## 1. What the audit found (morning of 19 December)

1. `D:\irm` was a clean clone of the repository at commit `6de3758` (15 December, 21:00 IST): 72 tracked files, nothing uncommitted.
2. A quarter of the repository was duplicated: the 18 figures in `review_1412/irm_figures/` were identical to `review_1212/irm_figures/` (2.1 MB of 8.2 MB), and three documents were repeated unchanged across the two review folders.
3. The white paper had three version names for one lineage (v0_1 → v0_2 → v0_2_1), and the project-folder copy labelled v0_1 was really v0_2_1.
4. The plain-text schema (`schema_plain.sql`) and the ERD (`transition_erd.pgerd`) were still the 8 December 53-table state. The current 56-table schema existed only inside the binary `ak.backup`.
5. A Word lock file (`~$m_whitepaper_v0_1.docx`) had been committed.
6. `README.md` rendered as plain text on GitHub (escaped Markdown) and was out of date.

The backup confirmed that the 15 December cleanup had run: 56 tables, 117 foreign keys, 161 CHECK and 47 UNIQUE constraints.

## 2. What was changed

**Removed**

| File | Reason |
|---|---|
| `review_1412/irm_figures/` (18 files) | Exact copy of `review_1212/irm_figures/` |
| `review_1412/irm_set1_set2_explainer.md`, `irm_research_alignment.md`, `irm_design_segments_projections.md` | Exact copies of the `review_1212` files |
| White paper .docx in `review_1212`, `review_1412`, `review_1412/lead_acid_update` | Superseded; the .md of each version is kept in its folder |
| `review_1212/~$m_whitepaper_v0_1.docx` | Word lock file |
| `ak.sql` | October 14-table prototype (binary dump despite the `.sql` name) |
| `schema_plain.sql` | 53-table baseline, replaced by `schema.sql` |
| `transition_erd.pgerd` | 53-table ERD, replaced by `erd_1912.pgerd` |
| `IRM Set 2 data dictionary (draft).md` | Renamed (see below) |
| `schema_alignment_1512/irm_schema_alignment_2026-12-15.docx` | The .md is kept |

**Added or replaced**

| File | What it is |
|---|---|
| `schema.sql` | Plain, schema-only export of the live database: 56 tables, 117 foreign keys, 161 CHECK constraints, no data (checked) |
| `erd_1912.pgerd` | pgAdmin ERD of the live database: 56 tables, 117 relationships (checked) |
| `whitepaper_draft/irm_whitepaper_draft_2026-12-14.md`, `.docx` and `irm_figures/` | Current white paper (v0.2.1), named by the date of its last change, with its figures |
| `set2_data_dictionary_2026-12-08.md` | The Set 2 design, renamed without spaces, with a note on what was applied and where the build differs |
| `irm_set1_set2_explainer_2026-12-19.md` | Plain-language explainer brought up to the 56-table state |
| `README.md` | Rewritten: status table and folder guide |
| `.gitignore` | Now ignores Office lock files (`~$*`) |
| `progress_report/` in every review folder | One progress report per stage (12, 14, 14 lead-acid, 15 and 19 December) |
| `review_1912/` | Review handoff draft and this record |

## 3. Inventory after the cleanup

| Path | Contents | Status |
|---|---|---|
| `README.md`, `.gitignore` | Project overview and ignore rules | Current |
| `ak.backup` | Full pg_dump of the live database (15 Dec, 21:00 IST) | Authoritative |
| `schema.sql`, `erd_1912.pgerd` | Plain schema and ERD of the live database | Current |
| `whitepaper_draft/` | Current manuscript and figures | Current |
| `irm_set1_set2_explainer_2026-12-19.md` | Plain-language guide | Current |
| `set2_data_dictionary_2026-12-08.md` | Set 2 design record | Historical, annotated |
| `irm_prop.md` | Original research proposal | Historical |
| `review_1212/` | 12 Dec: white paper v0.1 (.md), sources, gaps, explainer, alignment, projections design (proposal), figures, progress report | Snapshot |
| `review_1412/` | 14 Dec: white paper v0.2 (.md), screening log, sources, gaps, progress report | Snapshot |
| `review_1412/lead_acid_update/` | 14 Dec lead-acid round: white paper v0.2.1 (.md), screening log, sources, gaps, progress report | Snapshot |
| `schema_alignment_1512/` | 15 Dec paper-schema alignment check, progress report | Snapshot |
| `review_1912/` | 19 Dec handoff draft, this record, progress report | Snapshot |

Review folders are snapshots and are not edited after delivery; later changes go into a new folder.

## 4. Remaining, by choice

- The white paper drafts in `review_1412` and `review_1412/lead_acid_update` link to an `irm_figures/` folder that is not beside them, so their .md previews show no images. Left as is; the figures are in `review_1212/irm_figures/` and `whitepaper_draft/irm_figures/`.
- `review_1412/lead_acid_update/irm_whitepaper_v0_2_1.md` and `whitepaper_draft/irm_whitepaper_draft_2026-12-14.md` are identical. Both are kept: one is the snapshot, the other the working draft.

## 5. Project shared folder (outside the repository)

Three items there still lag behind `D:\irm`: `research/_snapshots/` (a duplicate of `review_1412`), `research/irm_whitepaper_v0_1.*` (really v0.2.1), and `schema/live_56_tables_2026-12-15.sql` (exported before the 15 December cleanup). They do not affect the repository.

## 6. Recommendations going forward

1. **One version scheme.** Manuscript versions as vMAJOR.MINOR in the title block (next: v0.3); everything else date-stamped `YYYY-MM-DD`; the working draft in `whitepaper_draft/` renamed to the date of each change.
2. **Keep `schema.sql` and the ERD in step with the database.** Re-export both after every schema change (next: the projections build, 56 to 59 tables), in the same commit as the new `ak.backup`.
3. **Keep executed migration scripts.** The backup records the result, not the reasons or the test results. For a design-science thesis, the dated scripts and their 76 functional tests are cheap evidence of rigour.
4. **One progress report per review folder**, in the same structure, so each stage can be read on its own.
