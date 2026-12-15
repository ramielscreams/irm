# White paper and schema alignment check (15 December 2026)

**Compared:** the chapter as of 14 December (repo `review_1412/lead_acid_update/irm_whitepaper_v0_2_1.md`, identical to the project copy) against the implemented 53-table schema (`schema_plain.sql`, unchanged since the 8 December baseline). The repo audit of 15 December was used for the schema-side findings. Nothing in the repo, the database or the chapter was changed.

## 1. The short answer

The chapter describes the schema **accurately**, but the schema can **fully represent only a third of what the chapter talks about**.

| Measure | Result now | After Set 2 and the projections design are applied | Ceiling with five small additions |
|---|---|---|---|
| Accuracy: schema names used in the chapter that exist in the schema, or are clearly labelled "proposed" | 78 of 78 (100%) | 100% | 100% |
| Accuracy: factual statements about the schema that check out | 12 of 13 (one error: "nine" source junctions, there are eight) | 13 of 13 once fixed | 13 of 13 |
| Coverage: chapter concepts the schema holds **fully** (structure plus attributes) | **11 of 33 (33%)** | **26 of 33 (79%)** | **33 of 33 (100%)** |
| Coverage: chapter concepts the schema can at least **name** as a row | 21 of 33 (64%) | 31 of 33 (94%) | 33 of 33 |
| Schema tables the chapter mentions | 40 of 53 (75%) | n/a | 53 of 53 with an appendix |

The figure to watch is **coverage**. It is **33%** today, would be **79%** once Set 2 and the projections design are applied, and could reach **100%** with five small additions (section 5). The accuracy measures are already where they should be. The coverage gap is not an error in the chapter: the chapter is careful to label each gap as "proposed" or "missing". But it means the chapter is mostly describing a schema that does not yet exist.

## 2. Concept-by-concept coverage

The test is the one the chapter sets itself in the alignment document (SRQ1): *every concept in Figures 1 to 3 maps to a table or column*. I extended it to the concepts the chapter adds in Sections 4 to 7.

Status key:
- **Implemented:** the structure and the attributes needed both exist.
- **Name only:** it can be stored as a named row, but the attribute that makes it usable (quantity, type, geography) is missing.
- **Proposed:** it needs Set 2 or the projections design.
- **Missing:** not yet designed.

| # | Concept | Where in the chapter | How the schema holds it now | Status | Note |
|---|---|---|---|---|---|
| 1 | Mining and extraction | Fig 1, 3 | `supply_chain_stages` row (+ `lifecycle_stage`), located by `resource_location_id` | Implemented |  |
| 2 | Processing and refining (precursor, cathode, anode) | Fig 1, 3 | `supply_chain_stages` rows in order (`stage_order`) | Implemented |  |
| 3 | Cell, module, pack and vehicle manufacturing | Fig 1, 2, 3 | `supply_chain_stages` rows; inputs/outputs in `supply_chain_stage_resources` (`flow_direction`) | Implemented |  |
| 4 | Critical minerals (Li, Ni, Co, Mn, graphite, P, Fe) | Fig 3 | `resources` rows under `resource_categories` | Implemented | Criticality itself is P (`criticality_frameworks`, `resource_criticality_assessments`) |
| 5 | Structural and motor materials (Cu, Al, steel, REE) | Fig 3 | `resources` + `material_requirements` (technology needs resource at stage) | Name only | Requirement has no quantity or unit; kg/kWh needs Set 2 columns |
| 6 | Electricity as an energy carrier | Fig 1, 3 | `resources` row + `energy_requirements` | Implemented |  |
| 7 | Generation mix (coal, gas, solar...) | Fig 3 | Only as `resource_metrics` rows named by fuel | Name only | No mix or share structure |
| 8 | Grid emission factor (CEA) | Ch. 6.4, 6.8 | `resource_metrics` on the electricity resource | Name only | No geography column (P `location_id`), no factor-type column (M) |
| 9 | Transmission, distribution and charging losses | Fig 3 | None | Proposed | `flow_type` = loss proposed in Set 2 |
| 10 | Charging equipment and infrastructure | Fig 3 | `technology` / `asset_type` rows; `urban_deployment_technologies` | Implemented | Counts of chargers are P |
| 11 | Urban system boundary (Delhi, NCR, India) | Fig 1; Ch. 6.1 | `resource_locations` (name only) | Proposed | Hierarchy, type, ISO code proposed |
| 12 | Vehicle segments (4W, 2/3W, public transport) | Ch. 4.3 | `use_case` rows; vehicle classes in `asset_type` | Implemented | Decided 12 Dec; no schema change needed |
| 13 | Battery chemistry variants (LFP, NMC, lead-acid) | Ch. 4.3, Table 2 | `technology` rows | Name only | Variant-of-parent self-reference is P |
| 14 | Battery-electric vehicles in urban use | Fig 3 | `urban_deployments` (+ `use_case`, `resource_location_id`, `urban_deployment_technologies`) | Implemented | Status, counts, dates are P |
| 15 | In-use stock | Fig 1, 2 | `urban_deployments` (existence only) | Proposed | Stock quantity, vintage proposed; no lifetime model |
| 16 | Service output (vkm, pkm) | Fig 3 | `resource_metrics` with free-text unit | Name only | Projections design adds `vehicle_km`, `passenger_km` |
| 17 | Service-life delay before end of life | Fig 2 | None | Missing | No lifetime attribute; dynamic stock-flow is future work |
| 18 | Degradation and discard | Fig 1, 3 | `lifecycle_stage` row | Name only |  |
| 19 | Collection | Fig 1, 2 | `eol_pathways` row; `urban_deployment_eol_pathways` | Name only | Collection rate only as an untyped metric |
| 20 | Repair, refurbishment, second life | Fig 1, 2, 3 | `eol_pathways` rows distinguished by name | Proposed | `pathway_type` proposed |
| 21 | Recycling routes (pyro, hydro, direct) | Fig 2, 3 | `recovery_methods` + `eol_pathway_recovery_methods` | Proposed | `method_type`, yields and grade proposed |
| 22 | Recovered / secondary materials | Fig 1, 2, 3 | `recovered_materials` (composite FK to valid pathway-method pair) | Implemented |  |
| 23 | Closed loop (battery-grade) vs open loop | Fig 2 | `recovered_material_input_flows` links to the next flow | Proposed | Grade and product form proposed; `material_status` proposed |
| 24 | Residues, slag, dissipative losses, disposal | Fig 1, 2, 3 | None (only as a flow to a named location) | Proposed | `flow_type` = loss / disposal proposed |
| 25 | Uncollected or informal leakage | Fig 2; Ch. 6.5 | `eol_pathways` row named "informal" | Name only | No formal/informal attribute |
| 26 | Process emissions, waste, water use | Fig 1 | `resource_metrics` | Name only | Free-text units; no boundary column |
| 27 | Physical flows between nodes | Ch. 5.4 | `resource_flows` (quantity, unit, period, origin, destination) | Implemented | Endpoint ambiguity until Set 2 "exactly one" |
| 28 | Source provenance | Ch. 5.7 | `resource_sources` + 8 `*_sources` junctions | Name only | Citation fields proposed; no source junction on `eol_pathways` |
| 29 | Observation status (reported, estimated, projected...) | Ch. 4.7, 6.8 | None | Proposed | Set 2 + projections design |
| 30 | Units and functional unit (kg/kWh) | Ch. 4.3 | Free-text `unit` columns | Proposed | `measurement_units` proposed |
| 31 | Scenarios and projections (2026-2035) | Ch. 6.7, 6.8 | None | Proposed | `scenarios`, `use_case_projections` designed, not approved |
| 32 | Policy instruments (EPR, mandates, subsidies) | Ch. 6.8 Ex. 1, 6 | None | Missing | Open design question (gaps F4) |
| 33 | Abatement profile of the intervention | Ch. 7.5 | `abatement_profile` + junctions to technology, use case, deployment | Implemented | Scope and counterfactual columns P |

**Count:** 11 implemented, 10 name only, 10 proposed, 2 missing (33 concepts).

## 3. Paper says it, schema lacks it

These are all correctly labelled in the chapter, so none is an error. They are what keeps coverage low.

- **Set 2 items (proposed, parked since 8 December):**
  - `measurement_units`
  - quantities on requirement rows
  - "exactly one" origin and destination on flows
  - "exactly one" subject on metrics
  - location hierarchy
  - citation fields on `resource_sources`
  - `observation_status`
  - pathway and method types
  - criticality tables
- **Projections design (awaiting your approval):** `scenarios`, `use_case_projections` and the `projected` status.
- **Not designed anywhere yet:**
  - policy instruments (concept 32)
  - battery lifetime or service-life delay (concept 17)
  - emission-factor type (concept 8)
  - a formal/informal flag on end-of-life routes (concept 25)
  - a source junction on `eol_pathways`

## 4. Schema has it, paper does not explain it

**Thirteen tables are never named in the chapter:**
- six of the eight source junctions: `abatement_profile_sources`, `energy_requirement_sources`, `material_requirement_sources`, `recovered_material_sources`, `resource_flow_sources`, `supply_chain_stage_sources`
- `abatement_profile_urban_deployments`
- `recovery_method_technologies`
- `supply_chain_resources`
- `supply_chain_stage_technologies`
- `urban_deployment_asset_types`
- `urban_deployment_material_requirements`
- `urban_deployment_energy_requirements`

Most are covered by a general phrase such as "provenance junctions", but a reviewer reading the ERD will look for them. The repo audit (2.9) notes that three of them overlap with other routes through the schema. The chapter is a natural place to say what each one adds.

**Redundancies found by the repo audit that the chapter does not mention:**
- **Audit 2.1:** the plain foreign keys duplicate the composite ones on `resource_flows`. The chapter praises the composite keys (5.3) but does not mention the duplicates.
- **Audit 2.2:** the legacy `supply_chain_stage_id` and `urban_deployment_id` columns on `resource_flows`. The chapter does mention these in 5.4.
- **Audit 2.3:** `resource_flows.recovered_material_id` and the `recovered_material_input_flows` junction both link flows to recovered materials. Section 5.6 presents only the junction as the re-entry route.
- **Audit 2.6:** no name is unique in any lookup table.

## 5. Where the chapter and the repo audit disagree

You will need to settle these before the handover, because a reviewer could read both documents.

| Topic | Chapter says | Repo audit says | Suggested resolution |
|---|---|---|---|
| Source junctions | "nine `*_sources` junctions" (5.7) | Eight junctions; `resource_sources` is the entity they point to | Correct the chapter to eight |
| UUID column | Justified as supporting "stable external reference and merging across database instances" (5.3) | Recommends dropping it unless you plan to merge databases or expose IDs | Your call. If you keep the UUID, the chapter's reason stands. If you drop it, delete that sentence |
| Renaming singular/plural tables | "not recommended before the demonstration is complete" (5.7) | Do it in the Set 2 migration, while the tables are empty | The audit's timing is cheaper. If you agree, change the chapter's sentence to match |
| Cascading deletes | "33 cascade on delete (typically from an entity to its own junction rows)" (5.3) | Four of the 33 delete evidence-bearing rows (requirements, metrics, stages) | Add one sentence naming the four, and say they are proposed for RESTRICT |
| Figure 4 status | Caption says only step 3 is complete | Step 2 (literature screening) was completed on 14 December | Update the caption |

## 6. How to raise the coverage figure in the upcoming reviews

Ordered by gain per unit of effort. The before-and-after numbers use the 33-concept test in section 2.

1. **Fix the five disagreements in section 5.** This takes under an hour of editing and makes accuracy 100%. The section 5 items do not change coverage, but they are what a reviewer would catch first.
2. **Add a one-page schema crosswalk as an appendix.** List all 53 tables with their layer, their role in one line, the chapter section that uses them, and their status. This brings "tables mentioned" from 75% to 100%, and it answers the "what does this junction do" question the audit raised (2.9).
3. **Un-park Set 2, with the audit's schema fixes 2.1 to 2.8 folded into the same migration script.** This is the big step. It moves 9 proposed concepts and 4 name-only concepts to implemented. Coverage goes from **33% to 73%**. It is also the cheapest it will ever be, because every table is still empty.
4. **Approve the projections design.** This covers scenarios, projections and vehicle-km, which brings coverage from 73% to **79%**. It is already drafted (`irm_design_segments_projections.md`).
5. **Decide the five small additions,** each a column or a small table:
   - an emission-factor type
   - a formal/informal flag on `eol_pathways`
   - an `eol_pathway_sources` junction
   - a battery lifetime parameter, held as a metric with a proper unit once Set 2 is in
   - whether policy instruments get an entity or stay as sources

   Together these close the last 7 concepts and bring coverage to **100%**. The policy-instrument decision is the only one with real scope risk; the chapter currently records it as an open question, which is a defensible position for the handover.
6. **Turn "potential" into "demonstrated".** Section 5.8 says no queries exist yet. For the handover, load the six worked examples in Section 6.8 as `illustrative` rows and run the three query types (dependency, path, coverage) against them. This does not change the coverage number. It gives the reviewer evidence that the structure works.
7. **Re-run this check at each review.** The identifier and claim checks are scripted, so repeating them takes minutes. Keep this file next to each review folder, so the professor can see the coverage figure move from one review to the next.

**A realistic target for the last-week-of-December handover:**
- Steps 1 and 2 done, so the chapter and schema descriptions agree completely and every table is explained.
- Step 3 written as a migration script but not yet applied, so the chapter can report "33% implemented, 79% designed and ready to apply".

That is an honest and strong position for a pre-empirical chapter.

## 7. Method and limits of this check

- **Identifiers:** every backtick-quoted name in the chapter, excluding the reference list, was matched against the tables and columns in `schema_plain.sql`.
- **Proposed names:** the 26 names not found in the schema were each checked against the Set 2 data dictionary or the projections design, and against the wording around them in the chapter. All are introduced as proposed.
- **Structural claims:** the 13 checked were the table count; the entity and junction split; the FK count; the cascade and restrict counts; the update cascades; the four composite FKs; the stage uniqueness; `flow_direction`; the ten metric subjects; the at-least-one and NOT VALID endpoint checks; the source-junction count; the absence of indexes and views; and the name-only `resource_locations`.
- **Concept list:** taken from the node labels of Figures 1 to 3 and the concepts the chapter adds in Sections 4.3, 5, 6.7, 6.8 and 7.5. The status of each concept is my judgement. "Name only" versus "Implemented" is the judgement most open to debate (for example, concept 18).
- **What was not checked:** the live pgAdmin database (the schema file is the reference) and the proposal document.
