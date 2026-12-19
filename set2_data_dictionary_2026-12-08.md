> **Status (added 19 December 2026):** historical design record. This draft of 8 December 2026 was approved in parts (2.1 to 2.4) and applied to the live database on 15 December 2026 (53 to 56 tables), followed by a cleanup the same day. Where the built schema differs from this draft, the database (`ak.backup`, `schema.sql`) is authoritative. Known differences: the parent-child location hierarchy was dropped in favour of ISO country and ISO 3166-2 subdivision codes plus an `urban_region` field; parent hierarchies for technologies and resources (2.5) are deferred; `observation_status` keeps five values, and projections get their own mode column. Previously named `IRM Set 2 data dictionary (draft).md`.

# IRM Set 2 data dictionary (draft)

Dec 8, 2026 · @aditya

This draft adds descriptive and quantitative attributes to the 24 entity tables and to the junctions that need them, and proposes 3 small new tables (units, criticality frameworks, criticality assessments). All 53 tables are empty, so every change below can be applied without backfilling. No SQL is written until the items in the approval section are confirmed.

## Decisions applied

Four decisions from the Set 1 audit (Section I) shape this dictionary.

| Decision | Applied as |
| --- | --- |
| Evidence registry | `resource_sources` keeps its name and its 9 provenance FKs and gains citation columns. Page, table or figure locators go on each `*_sources` junction, because one report supports different records at different pages. |
| Battery chemistry | Both LFP and NMC are modelled as separate `technology` rows under a common parent (for example "EV battery pack" > "EV battery pack, LFP" and "EV battery pack, NMC811"). Their material requirements are never combined. NMC811 is the default NMC variant unless the data favours NMC622. |
| Functional unit | Battery materials use kg per kWh of nominal pack capacity. Energy uses kWh per km and kg CO2e per kWh. Units are stored in a lookup table so incompatible units cannot be summed by mistake. |
| Criticality framework | Several frameworks are stored side by side, each with issuer, jurisdiction and edition. Analyses either pick one framework for a scenario (for example the list matching the case-study country) or show agreement across frameworks. There is no weighted composite score. |

### Does combining the criticality lists work?

Yes, as a comparison, not as a merged list. The three current lists agree on most battery materials and disagree on exactly the ones that separate LFP from NMC, which is a finding in its own right for SRQ4.

| Material (proposal s.8, plus chemistry-specific inputs) | USGS 2025 (US, 60 minerals) | EU CRMA 2024 (34 critical, 17 strategic) | India Ministry of Mines 2023 (30 minerals) | Listed in | Main chemistry |
| --- | --- | --- | --- | --- | --- |
| Lithium | Critical | Critical and strategic (battery grade) | Critical | 3 of 3 | Both |
| Graphite | Critical | Critical and strategic (battery grade) | Critical | 3 of 3 | Both (anode) |
| Copper | Critical (added 2025) | Critical and strategic | Critical | 3 of 3 | Both |
| Rare earth elements | Critical (15 listed individually) | Critical; magnet REEs strategic | Critical (as REE group) | 3 of 3 | Motors, not cells |
| Cobalt | Critical | Critical and strategic | Critical | 3 of 3 | NMC |
| Nickel | Critical | Critical and strategic (battery grade) | Critical | 3 of 3 | NMC |
| Phosphorus / phosphate | Critical (phosphate, added 2025) | Critical (phosphate rock, phosphorus), not strategic | Critical (phosphorous) | 3 of 3 | LFP |
| Manganese | Critical | Critical and strategic (battery grade) | Not listed | 2 of 3 | NMC |
| Aluminium | Critical | Critical and strategic (bauxite, alumina, aluminium) | Not listed | 2 of 3 | Both (casing, current collector) |
| Iron / steel | Not listed | Not listed | Not listed | 0 of 3 | LFP cathode, vehicle body |

Reading the table: an NMC pack depends on three materials (cobalt, nickel, manganese) that LFP avoids, all critical in the EU and US lists. LFP shifts dependence toward phosphate and iron; iron is on none of the lists. Manganese and aluminium show why the framework must be recorded per classification: they are critical in two jurisdictions but not in India's 2023 list.

Scenario use: for an Indian city, the India list would be the primary framework, with the EU and US lists as a sensitivity comparison. For a generic or non-Indian case, report agreement across all three. India's list has not been checked here for revisions after 2023; that check belongs in the Set 5 data collection.

## Conventions

These rules apply to every table below. Existing `id`, `uuid` and `name` columns are kept as they are and are not repeated in the group tables.

- **Description.** Every entity gains `description TEXT NULL`. Long explanations belong here, not in `name`.
- **Natural keys.** Classification tables and `resources` get a case-insensitive unique name (`UNIQUE` index on `lower(name)`). Child tables are unique within their parent, for example `asset_type` on `(asset_class_id, lower(name))`.
- **Quantities.** `NUMERIC` without fixed precision, so reported values keep their digits. Ranges use `_min` and `_max` columns beside the central value, with `CHECK (min <= value AND value <= max)`. Unknown stays `NULL`, never `0`.
- **Percentages.** Stored as 0 to 100 with unit `%`, checked `BETWEEN 0 AND 100`.
- **Controlled vocabularies.** Short fixed lists use `TEXT` plus a named `CHECK` (the style the schema already uses for `flow_direction`). Lists that grow or need metadata get a lookup table.
- **Dates.** `DATE` for periods and access dates, `SMALLINT` for a reference or publication year, `TIMESTAMPTZ` only for `created_at` on observation tables.
- **Naming.** New constraints follow `chk_<table>_<rule>`, `uq_<table>_<columns>` and `fk_<table>_<target>`. Existing names are not changed.

### New lookup: `measurement_units` (new table, needs approval)

| Column | Type | Null | Rule | Purpose |
| --- | --- | --- | --- | --- |
| `id` | BIGINT identity | No | PK | Surrogate key |
| `code` | TEXT | No | UNIQUE | Symbol as written: `kg`, `kg/kWh`, `kWh`, `kWh/km`, `kg CO2e/kWh`, `g CO2e/km`, `%`, `t/yr`, `kW`, `count` |
| `quantity_kind` | TEXT | No | CHECK in (mass, energy, power, material\_intensity, energy\_intensity, emissions\_intensity, emissions, ratio, rate, count) | Stops kW being compared with kWh, and kg with kg/kWh |
| `base_unit_code` | TEXT | Yes | FK to `measurement_units.code` | The unit conversions target (t converts to kg) |
| `factor_to_base` | NUMERIC | Yes | > 0 | Multiply by this to convert to the base unit |
| `description` | TEXT | Yes |  | Including the functional unit, for example "per kWh nominal pack capacity" |

The existing free-text `unit` columns on `resource_flows` and `resource_metrics` are replaced by `unit_id` FKs to this table. Both tables are empty, so nothing is lost.

### Observation status (shared vocabulary)

Every row that holds a number gains `observation_status TEXT NOT NULL` with `CHECK IN ('reported','calculated','estimated','assumed','illustrative')`. Analytical views exclude `illustrative` by default, so test data cannot be mistaken for evidence. Rows that hold a converted value also gain `reported_value_text` (the value and unit exactly as the source printed it) and `conversion_note`.

## Group A: core decarbonization tables

The ten original tables stay light: they provide context for Pathway A, so most need only a description and a natural key. The exceptions are `technology` (the hub of every pathway), `lifecycle_stage` (which carries the urban boundary) and `abatement_profile`.

| Table | Column | Type | Null | Rule | Why |
| --- | --- | --- | --- | --- | --- |
| `asset_class` | `description` | TEXT | Yes |  | Context |
| `asset_type` | `description` | TEXT | Yes |  | Context |
| `asset_type` | `asset_class_id` (existing) | BIGINT | Becomes No | Unique with `lower(name)` | Every asset type belongs to a class |
| `lifecycle_stage` | `description` | TEXT | Yes |  |  |
| `lifecycle_stage` | `stage_order` | SMALLINT | No | UNIQUE, > 0 | Lets queries order stages from extraction to recovery |
| `lifecycle_stage` | `system_boundary` | TEXT | No | CHECK in (external, urban) | Draws the urban metabolism boundary the audit found missing: extraction to manufacturing are external, deployment to collection are urban |
| `problem` | `description` | TEXT | Yes |  |  |
| `solution_category` | `description` | TEXT | Yes |  |  |
| `solution` | `description` | TEXT | Yes |  |  |
| `solution` | `solution_category_id` (existing) | BIGINT | Becomes No |  | Every solution is classified |
| `technology` | `description` | TEXT | Yes |  |  |
| `technology` | `parent_technology_id` | BIGINT | Yes | FK to `technology(id)`, ON DELETE RESTRICT, CHECK `<> id` | Variant hierarchy: LFP and NMC packs under one parent, so results can be shown per chemistry or rolled up |
| `technology` | `technology_type` | TEXT | No | CHECK in (product, component, infrastructure, process) | Separates vehicles and packs from chargers and grid links (Pathway C, D) and from recycling processes |
| `technology` | `specification` | TEXT | Yes |  | Short defining spec, for example "LFP cathode, 60 kWh pack" |
| `technology` | `technology_readiness_level` | SMALLINT | Yes | BETWEEN 1 AND 9 | Separates demonstrated from emerging recycling routes; must have a source |
| `provider` | `description` | TEXT | Yes |  |  |
| `provider` | `provider_type` | TEXT | Yes | CHECK in (manufacturer, operator, recycler, utility, public\_agency, other) | Distinguishes fleet operators and recyclers from manufacturers |
| `provider` | `location_id` | BIGINT | Yes | FK to `resource_locations` | Country of the provider, for geographic dependency queries |
| `use_case` | `description` | TEXT | Yes |  |  |
| `abatement_profile` | `description` | TEXT | Yes |  |  |
| `abatement_profile` | `baseline_description` | TEXT | Yes |  | What the technology is compared against, for example a diesel bus |
| `abatement_profile` | `emission_scope` | TEXT | Yes | CHECK in (tailpipe, well\_to\_wheel, lifecycle) | Stops tailpipe and lifecycle figures being compared |

Abatement numbers (for example g CO2e per km avoided) are stored as rows in `resource_metrics` linked through `abatement_profile_id`, not as columns here. That keeps one measurement table with one provenance route.

Not added: unit counts, costs or market data on `provider` or `use_case`. They answer no research question.

## Groups B and H: resources, locations, evidence and criticality

`resources` gains the material/energy split that Pathway C needs, `resource_locations` gains a hierarchy so dependencies can be aggregated by country, and `resource_sources` becomes a proper citation record.

| Table | Column | Type | Null | Rule | Why |
| --- | --- | --- | --- | --- | --- |
| `resources` | `description` | TEXT | Yes |  |  |
| `resources` | `resource_form` | TEXT | No | CHECK in (material, energy) | Separates material and energy pathways without a second table |
| `resources` | `energy_role` | TEXT | Yes | CHECK in (source, carrier); required when form is energy, NULL otherwise | Coal and solar are sources, electricity is a carrier (brief s.12) |
| `resources` | `parent_resource_id` | BIGINT | Yes | FK to `resources(id)`, CHECK `<> id` | Links compounds and grades to an element: lithium hydroxide and lithium carbonate under lithium, so criticality and recovery roll up |
| `resources` | `chemical_formula` | TEXT | Yes |  | For example LiOH, Li2CO3, FePO4 |
| `resources` | `resource_category_id` (existing) | BIGINT | Becomes No |  | Every resource is classified |
| `resource_categories` | `description` | TEXT | Yes |  | Categories describe what a resource is (battery metal, energy carrier), not whether it is critical |
| `resource_locations` | `description` | TEXT | Yes |  |  |
| `resource_locations` | `location_type` | TEXT | No | CHECK in (world\_region, country, subnational\_region, city, site) | Distinguishes a mine or plant from a country |
| `resource_locations` | `parent_location_id` | BIGINT | Yes | FK to `resource_locations(id)`, CHECK `<> id` | Site to city to country, for concentration queries |
| `resource_locations` | `iso_country_code` | CHAR(2) | Yes | CHECK `~ '^[A-Z]{2}$'` | Unambiguous country join |
| `resource_sources` | `source_type` | TEXT | No | CHECK in (journal\_article, report, dataset, standard, book, web\_page, other) | Evidence type |
| `resource_sources` | `authors` | TEXT | Yes |  | Person authors as printed |
| `resource_sources` | `organization` | TEXT | Yes |  | Corporate author or publisher, for example IEA, USGS |
| `resource_sources` | `title` | TEXT | No |  | Full title; `name` becomes the short citation key, for example "USGS 2025 critical minerals" |
| `resource_sources` | `publication_year` | SMALLINT | Yes | BETWEEN 1900 AND 2100 |  |
| `resource_sources` | `doi` | TEXT | Yes | UNIQUE, CHECK `~ '^10\.'` | Stable identifier |
| `resource_sources` | `url` | TEXT | Yes |  |  |
| `resource_sources` | `access_date` | DATE | Yes |  | Required for web pages and datasets that change |
| `resource_sources` | `licence` | TEXT | Yes |  | Whether the extracted data can be committed to the public repo |
| `*_sources` (all 9 junctions) | `locator` | TEXT | Yes |  | Page, table or figure supporting that specific record |

### New tables for criticality (need approval)

`criticality_frameworks`: one row per published list and edition.

| Column | Type | Null | Rule | Why |
| --- | --- | --- | --- | --- |
| `id`, `uuid`, `name` | as other entities | No |  | For example "USGS Final List of Critical Minerals 2025" |
| `issuing_body` | TEXT | No |  | USGS, European Union, Ministry of Mines (India) |
| `jurisdiction_location_id` | BIGINT | No | FK to `resource_locations` | Country or region the list applies to |
| `edition_year` | SMALLINT | No | UNIQUE with `issuing_body` | Lists change: copper and phosphate joined the US list in 2025 |
| `resource_source_id` | BIGINT | No | FK to `resource_sources` | The document itself |

`resource_criticality_assessments`: one row per resource per framework.

| Column | Type | Null | Rule | Why |
| --- | --- | --- | --- | --- |
| `resource_id` | BIGINT | No | PK part, FK | The element or group as listed |
| `criticality_framework_id` | BIGINT | No | PK part, FK, ON DELETE CASCADE | Assessments belong to their framework |
| `status` | TEXT | No | CHECK in (critical, strategic, not\_listed) | `not_listed` is recorded only when checked, so "not assessed" stays distinguishable from "not critical" |
| `grade_qualifier` | TEXT | Yes |  | For example "battery grade" in the EU strategic list |
| `locator` | TEXT | Yes |  | Annex or table in the framework document |

This replaces the idea of a criticality category in `resource_categories`, which could not hold jurisdiction or year. The comparison table in Decisions applied is the first query this structure supports.

## Groups C and D: requirements and supply chains

A requirement row now holds the one value the analysis adopts for that technology, resource and lifecycle stage (for example kg of lithium per kWh in an LFP pack). Other published values for the same dependency are kept as `resource_metrics` rows linked to the requirement, so the comparison stays visible without two competing "true" values.

| Table | Column | Type | Null | Rule | Why |
| --- | --- | --- | --- | --- | --- |
| `material_requirements` | `description` | TEXT | Yes |  |  |
| `material_requirements` | `component` | TEXT | Yes |  | Where the material sits: cathode, anode, current collector, casing |
| `material_requirements` | `quantity` | NUMERIC | Yes | >= 0 | Adopted material intensity |
| `material_requirements` | `quantity_min`, `quantity_max` | NUMERIC | Yes | min <= quantity <= max | Literature ranges |
| `material_requirements` | `unit_id` | BIGINT | Yes | FK to `measurement_units`; required when quantity is set | kg/kWh for battery materials, kg/vehicle for vehicle-level ones |
| `material_requirements` | `basis_description` | TEXT | Yes | Required when quantity is set | Functional unit in words, for example "per kWh nominal pack capacity, cell plus pack" |
| `material_requirements` | `reference_year` | SMALLINT | Yes |  | Intensities change as chemistries improve |
| `material_requirements` | `observation_status` | TEXT | Yes | Shared vocabulary; required when quantity is set |  |
| `material_requirements` | uniqueness | constraint |  | UNIQUE (`technology_id`, `resource_id`, `lifecycle_stage_id`) NULLS NOT DISTINCT | One adopted dependency per technology, resource and stage |
| `energy_requirements` | same columns as above, except `component` |  |  |  | kWh/km for operation, kWh/kWh for manufacturing energy per unit of capacity |
| `supply_chains` | `description` | TEXT | Yes |  | Scope of the chain, for example "Lithium, brine route to LFP cathode" |
| `supply_chain_stages` | `description` | TEXT | Yes |  |  |
| `supply_chain_stages` | `stage_type` | TEXT | No | CHECK in (extraction, processing, refining, material\_manufacturing, component\_manufacturing, cell\_manufacturing, pack\_manufacturing, vehicle\_manufacturing, distribution, deployment, collection, recycling) | A standard process vocabulary, so stages from different chains can be compared and the closed loop (Pathway F) can be traced by type |
| `supply_chain_stages` | `operator_provider_id` | BIGINT | Yes | FK to `provider` | Who operates the stage, where known |
| `supply_chain_stage_resources` | `material_status` | TEXT | Yes | CHECK in (primary, secondary) | Marks recycled inputs, so secondary supply re-entering manufacturing is queryable |

Geographic concentration (for example a country's share of global refining) is a measured quantity, so it goes in `resource_metrics` against the stage and location, not as a column here.

Branching or alternative routes: keep one `supply_chains` row per route (brine route, hard-rock route). This uses the existing `UNIQUE (supply_chain_id, stage_order)` as it is.

## Groups E and F: deployments, end-of-life and recovery

The key addition here is an evidence level on each technology's end-of-life route, which is how the database separates theoretical, technically feasible and demonstrated circularity (brief s.9).

| Table | Column | Type | Null | Rule | Why |
| --- | --- | --- | --- | --- | --- |
| `urban_deployments` | `description` | TEXT | Yes |  |  |
| `urban_deployments` | `deployment_status` | TEXT | No | CHECK in (operational, pilot, planned, hypothetical) | A scenario deployment must never read as a real one |
| `urban_deployments` | `start_date`, `end_date` | DATE | Yes | end >= start | Temporal scope |
| `urban_deployments` | `unit_count` | INTEGER | Yes | >= 0 | Fleet size or number of chargers; what is counted is named in `description` |
| `urban_deployments` | `operator_provider_id` | BIGINT | Yes | FK to `provider` | Transport authority or fleet operator |
| `urban_deployments` | `resource_location_id`, `use_case_id` (existing) | BIGINT | Become No |  | A deployment always has a place and a purpose |
| `eol_pathways` | `description` | TEXT | Yes |  |  |
| `eol_pathways` | `pathway_type` | TEXT | No | CHECK in (repair, refurbishment, reuse, second\_life, remanufacturing, recycling, disposal) | Answers s.13 Q3 and Q5 without relying on names |
| `technology_eol_pathways` | `evidence_level` | TEXT | Yes | CHECK in (theoretical, technically\_feasible, demonstrated) | Circularity claims are graded per technology, not per pathway in general |
| `technology_eol_pathways` | `sequence_order` | SMALLINT | Yes | > 0 | Second life before recycling, for the same technology |
| `recovery_methods` | `description` | TEXT | Yes |  |  |
| `recovery_methods` | `method_type` | TEXT | No | CHECK in (mechanical, pyrometallurgical, hydrometallurgical, direct\_recycling, other) | Standard recycling taxonomy |
| `recovery_methods` | `technology_readiness_level` | SMALLINT | Yes | BETWEEN 1 AND 9 |  |
| `recovered_materials` | `description` | TEXT | Yes |  |  |
| `recovered_materials` | `product_form` | TEXT | Yes |  | For example lithium carbonate, black mass, cobalt sulphate |
| `recovered_materials` | `grade` | TEXT | Yes | CHECK in (battery\_grade, technical\_grade, unspecified) | Whether the material can re-enter cell manufacturing |
| `recovered_materials` | `recovery_yield` | NUMERIC | Yes | BETWEEN 0 AND 100 | Adopted yield in %, for the method and pathway on this row |
| `recovered_materials` | `recovery_yield_min`, `recovery_yield_max` | NUMERIC | Yes | min <= yield <= max |  |
| `recovered_materials` | `observation_status` | TEXT | Yes | Required when yield is set |  |
| `recovery_method_technologies` (meaning) | documented, no column |  |  |  | Defined as "technologies whose end-of-life products this method can process". A recycling plant itself is a `technology` row of type process linked through `supply_chain_stage_technologies` |

Fleet energy use, charging demand and deployment-level material stock are quantities: they go in `resource_flows` or `resource_metrics` with `urban_deployment_id`, not here.

## Group G: resource flows and metrics

The two observation tables get the rules that make recursive traversal and safe aggregation possible: exactly one origin and one destination per flow, exactly one subject per metric, and units from the lookup.

### `resource_flows`

| Column | Type | Null | Rule | Why |
| --- | --- | --- | --- | --- |
| `description` | TEXT | Yes |  |  |
| `flow_type` | TEXT | No | CHECK in (transfer, loss, recovery, disposal) | Losses and recovered flows become queryable (brief s.21) |
| `material_status` | TEXT | Yes | CHECK in (primary, secondary) | Secondary supply re-entering manufacturing |
| `unit_id` | BIGINT | Yes | FK to `measurement_units`; replaces `unit` | Unit vocabulary |
| `quantity_min`, `quantity_max` | NUMERIC | Yes | min <= quantity <= max |  |
| `observation_status` | TEXT | Yes | Required when quantity is set |  |
| `reported_value_text`, `conversion_note` | TEXT | Yes |  | Original figure as printed, and how it was standardized |
| `created_at` | TIMESTAMPTZ | No | DEFAULT now() | Entry audit trail |
| origin rule | constraint |  | `num_nonnulls(origin_location_id, origin_supply_chain_stage_id, origin_urban_deployment_id) = 1` | One origin node; replaces the current "at least one" check |
| destination rule | constraint |  | Same with destination columns, `= 1`, except `= 0` allowed when `flow_type` is loss or disposal | Losses leave the system |
| `supply_chain_stage_id`, `urban_deployment_id` (existing, undirected) | BIGINT | Yes | Mark deprecated with `COMMENT ON COLUMN`; CHECK they stay NULL | They duplicate origin and destination. Dropping them is a Set 3 decision |

With one origin and one destination per row, a recursive CTE can walk stage to stage, deployment to collection, and recovery back to manufacturing, with a cycle check on the path.

### `resource_metrics`

| Column | Type | Null | Rule | Why |
| --- | --- | --- | --- | --- |
| `description` | TEXT | Yes |  |  |
| `metric_kind` | TEXT | No | CHECK in (material\_intensity, energy\_intensity, emissions\_intensity, emissions\_abatement, recovery\_yield, recycled\_content, production\_share, capacity, efficiency, other) | Groups metrics for queries without parsing names |
| `unit_id` | BIGINT | Yes | FK; replaces `unit` |  |
| `value_min`, `value_max` | NUMERIC | Yes | min <= metric\_value <= max |  |
| `location_id` | BIGINT | Yes | FK to `resource_locations` | Geographic scope, for example the grid of one state, or a country's share of refining |
| `system_boundary` | TEXT | Yes |  | For example "cradle-to-gate" or "tank-to-wheel" |
| `observation_status` | TEXT | No | Shared vocabulary |  |
| `reported_value_text`, `conversion_note` | TEXT | Yes |  |  |
| `created_at` | TIMESTAMPTZ | No | DEFAULT now() |  |
| subject rule | constraint |  | `num_nonnulls(resource_id, resource_flow_id, technology_id, material_requirement_id, energy_requirement_id, supply_chain_stage_id, urban_deployment_id, recovered_material_id, recovery_method_id, abatement_profile_id) = 1` | Closes audit finding F6: every metric describes exactly one thing |

Referential action change: `fk_resource_metrics_resource_flow` moves from ON DELETE CASCADE to RESTRICT, so deleting a flow cannot silently delete its observations (audit C8).

## Approval needed before migration SQL

Adding nullable columns and CHECKs is low-risk and reversible. The items below change existing structure or the table count, so they need a yes before the migration is written. Every table is empty, so none of them loses data.

- [ ] Add 3 tables: `measurement_units`, `criticality_frameworks`, `resource_criticality_assessments` (53 becomes 56).
- [ ] Replace the free-text `unit` column on `resource_flows` and `resource_metrics` with `unit_id`. This drops two columns and recreates `chk_resource_flow_quantity_unit` and `chk_resource_metric_value_unit` against the new column.
- [ ] Replace `chk_resource_flow_origin` and `chk_resource_flow_destination` ("at least one") with "exactly one" rules, and freeze the undirected `supply_chain_stage_id` and `urban_deployment_id` columns on `resource_flows`.
- [ ] Make 5 existing FK columns NOT NULL: `asset_type.asset_class_id`, `solution.solution_category_id`, `resources.resource_category_id`, `urban_deployments.resource_location_id`, `urban_deployments.use_case_id`.
- [ ] Add self-references on `technology`, `resources` and `resource_locations` for variants, grades and place hierarchy.
- [ ] Change `fk_resource_metrics_resource_flow` from ON DELETE CASCADE to RESTRICT.
- [ ] Adopt the convention that a requirement row holds the one adopted value and alternative values live in `resource_metrics`.

Still open, not needed for Set 2: NMC811 or NMC622 as the NMC variant (defaulting to NMC811), the vehicle segment, and the case-study city. The city decides which criticality list is primary.

Once approved, the migration will be one transactional script in a new `migrations/` folder, with pre-checks that each table is still empty and post-checks that list every new column and constraint.

## Sources

- [USGS: Interior Department releases final 2025 List of Critical Minerals](https://www.usgs.gov/news/science-snippet/interior-department-releases-final-2025-list-critical-minerals) (60 minerals, 6 Nov 2025)
- [Council of the EU: Critical raw materials infographic](https://www.consilium.europa.eu/en/infographics/critical-raw-materials/) (34 critical raw materials, CRMA in force 23 May 2024)
- [EC JRC RMIS: Critical and strategic materials](https://rmis.jrc.ec.europa.eu/critical-and-strategic-materials) (17 strategic raw materials, Regulation (EU) 2024/1252)
- [Mercom India: India unveils critical minerals list](https://www.mercomindia.com/india-unveils-critical-clean-energy-and-cut-imports) (30 minerals, 29 Jun 2023; the Ministry of Mines report itself should be cited in the database)
- Schema baseline: `schema_plain.sql`, repository commit 037523e
