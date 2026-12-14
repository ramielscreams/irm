# What Set 1 and Set 2 are, and how they fit together

*Plain-language explainer for the IRM database work (12 December 2026). Sources: the Set 1 audit (claude.ai/artifact/7bdq7YcyUPBGo9VU6T4gFd), the Set 2 draft data dictionary (claude.ai/artifact/H5M73RJg2cZSFagXQygDwv), and the schema file `schema_plain.sql` in the repository.*

## The one-paragraph version

The original database was a **catalogue**: it recorded which technology solves which decarbonization problem for which asset, who provides it, and how much it abates. The extension you built adds a **resource layer**: what each technology is made of and runs on, where those resources come from, where the technology is deployed, and what happens to it at end of life. **Set 1** was an inspection of that extended database. It checked what really exists, found that the structure (the tables and links) is complete but the tables are almost empty of meaningful columns. **Set 2** is a proposal for filling those gaps with the columns, units and rules the analysis needs. Set 1 is finished. Set 2 is drafted and waiting for your approval. Nothing in the database has been changed by either.

## 1. Where it started: the original 10-entity design

The original design answers one question: **"what decarbonization technology is available, and for what?"**

| Table | What a row means |
|---|---|
| `asset_class`, `asset_type` | The kind of infrastructure (for example road vehicles, then two-wheeler) |
| `problem` | The decarbonization problem (for example tailpipe emissions) |
| `solution_category`, `solution` | The type of response (for example electrification) |
| `technology` | The specific technology (for example a battery-electric car) |
| `provider` | Who supplies it |
| `use_case` | What it is used for |
| `lifecycle_stage` | Which stage of life a solution applies to |
| `abatement_profile` | Its emissions-abatement potential |

These are connected by "junction" tables (for example `solution_technologies`, `technology_use_cases`), which let one solution use many technologies and one technology serve many solutions. This many-to-many pattern is the backbone of the whole database and has been kept everywhere.

What this design **cannot** say: what a technology is made of, where the materials come from, what electricity it uses, or what happens to it when it is thrown away.

## 2. What is new: the resource layer (already built, before Set 1)

The resource layer adds 14 entity tables. With the junction tables that connect both layers, the database has 53 tables in total (24 entities and 29 junctions). They answer a second question: **"what resources and infrastructure does this technology depend on?"**

| New table(s) | What it adds | Simple example |
|---|---|---|
| `resources`, `resource_categories` | Things the system consumes, both materials and energy | Lithium; electricity |
| `material_requirements`, `energy_requirements` | "Technology X needs resource Y at lifecycle stage Z" | An LFP pack needs lithium |
| `supply_chains`, `supply_chain_stages`, `resource_locations` | Ordered steps from mine to product, each located somewhere | Brine extraction in Chile, then refining in China, then cell making |
| `urban_deployments` | A technology actually in use in a place for a use case | Battery-electric cars registered in Delhi |
| `eol_pathways`, `recovery_methods`, `recovered_materials` | What happens at end of life and what comes back | Second life, then hydrometallurgical recycling, then lithium carbonate |
| `resource_flows` | A measured amount of a resource moving from one place or stage to another over a period | 120 t of lithium hydroxide shipped in 2025 (made-up example) |
| `resource_metrics` | Any other measured number about something | Recovery yield 90% (made-up example) |
| `resource_sources` | The evidence behind a record | A journal article or report |

**How the two layers join.** `technology` is the hinge. The original layer hangs off one side of it (problems, solutions, providers, use cases, abatement). The new layer hangs off the other side (requirements, supply chains, deployments, end of life). `use_case` and `abatement_profile` also connect to `urban_deployments`, so a deployment in Delhi can be read both ways: what it abates, and what it consumes. Figure 5 in the white paper shows this.

**The key idea to keep in mind.** A link between two rows says a dependency *exists*. It does not say *how much*, *from where* or *when*. Only `resource_flows` and `resource_metrics` hold numbers. This is the distinction the white paper keeps returning to: a conceptual relationship is not a quantified material flow.

## 3. Set 1: the structural audit (complete, 8 December 2026)

**What it was.** An inspection, not a change. It compared the live database (through the pgAdmin ERD and a plain-text schema dump) with the repository, the proposal and the brief.

**What it confirmed.**
- 53 tables exist exactly: 24 entities and 29 junctions, joined by 104 foreign keys. None is disconnected, and all are empty.
- Every entity follows the same pattern: a numeric `id`, a `uuid` for stable outside reference, and a `name`.
- The table count grew in four stages (24, then 31, then 36, then 53), and each stage was matched to the evidence.
- The repository did not hold the 53-table version when the audit began. That was fixed the same day: `schema_plain.sql` was committed.

**What it found missing or risky.** In plain terms, the tables are wired together correctly but hold almost no information beyond a name. The most important findings were:

| Finding | What it means in practice |
|---|---|
| Requirements have no quantity or unit | You can say "an LFP pack needs lithium" but not "0.1 kg per kWh" |
| `resource_sources` has only a name | A record can point to a source, but the source has no author, year, DOI or page |
| No criticality model | Nothing records whether lithium is "critical", or under which country's list |
| Flows have overlapping ways to say where they go | Two people could record the same shipment differently; tracing a loop by query is unsafe |
| Metrics can point at nothing, or at several things at once | Totals could double count or be meaningless |
| Units are free text | "kg", "KG" and "kilograms" could all appear, and kg could be added to kWh by mistake |
| No flag for how a number was obtained | A made-up test value could later be mistaken for evidence |
| Locations have no hierarchy | The database cannot tell that Delhi is in NCR, which is in India |
| End-of-life routes have no type or maturity | Second life and recycling are told apart only by their names; a proven route looks the same as a theoretical one |

The audit concluded that the structure does not need more tables to be useful. It needs these attributes and rules, which is what Set 2 is for.

## 4. Set 2: the data dictionary (drafted, not approved)

**What it is.** A column-by-column proposal for what each table should hold and what rules it should obey. No SQL has been written. Once you approve it, it becomes one migration script that runs inside a single transaction and checks that the tables are still empty.

**What it proposes, grouped by purpose.**

1. **Numbers where the analysis needs them.** Requirement rows gain a quantity, minimum and maximum, unit, basis ("per kWh nominal pack capacity") and reference year. End-of-life links gain an evidence level (theoretical, technically feasible, demonstrated). Recovered materials gain yield and grade.
2. **Units you cannot mix up.** A new `measurement_units` table lists each unit with its kind (mass, energy, emissions intensity and so on). Flows and metrics point to it instead of typing free text.
3. **Criticality, compared rather than merged.** Two new tables, `criticality_frameworks` (one row per published list and edition) and `resource_criticality_assessments` (lithium under the India 2023 list, and so on), so the US, EU and India lists sit side by side. There is no combined score.
4. **Honest evidence.** `resource_sources` gains authors, title, year, DOI, URL, access date and licence. Each `*_sources` link gains a page or table locator. Every number gains an `observation_status`: reported, calculated, estimated, assumed or illustrative.
5. **Rules that make queries safe.** Each flow must have exactly one origin and one destination (losses may have no destination). Each metric must describe exactly one thing. Deleting a flow can no longer silently delete its measurements.
6. **Geography and variants.** Locations gain a type (country, city, site) and a parent, so Delhi rolls up to India. Technologies and resources can have a parent, so "EV battery pack, LFP" and "EV battery pack, NMC811" sit under one "EV battery pack", and lithium hydroxide sits under lithium.

**What changes in the table count.** 53 tables become 56 (the three new tables above). Everything else is new columns and rules on existing tables.

## 5. How the pieces fit: the build sequence

| Step | What it does | Status |
|---|---|---|
| Original design | Technology catalogue (10 entities) | Exists |
| Resource extension | 14 entities and their junctions (53 tables) | Exists, empty |
| **Set 1** | Inspect what exists and list gaps | **Complete** |
| **Set 2** | Design the columns, units and rules | **Drafted, awaiting your approval** |
| Set 2 migration | Apply the approved design to the database | Not started |
| Segments and projections | Three vehicle segments; a projections table off `use_case` (see `irm_design_segments_projections.md`) | Proposed today |
| Indexes, entry protocol | Speed and consistent data entry | Not started |
| Population | One fully sourced EV pathway first | Not started |
| Views and validation | Queries that answer the ten competency questions | Not started |

## 6. What you need to decide to move forward

1. **Approve Set 2, or say what to change.** The approval list is at the end of the data dictionary.
2. **Confirm the segment and projection design** in `irm_design_segments_projections.md`. It adds three more tables on top of Set 2 (56 becomes 59).
3. **Study periods are set:** 2015 to 2025 historical, FY 2025-26 reference, 2035 horizon (see the design note).
