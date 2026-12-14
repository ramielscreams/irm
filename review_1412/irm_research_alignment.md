# IRM research alignment (v0.1, 12 December 2026)

Maps each research question to methodology, database capability, required data, outputs and validation. Status codes: **I** implemented in the live 53-table schema; **P** proposed in the Set 2 data dictionary (not approved); **M** missing (not yet designed).

## 1. Research questions to methods, schema, data and outputs

| RQ | Methodology step(s) | Database capability needed (status) | Required data | Expected output | Validation criterion |
|---|---|---|---|---|---|
| Central RQ | All 14 steps | Linked technology and resource layers (I); quantified flows with unambiguous endpoints (P) | All below | Traceable EV pathway, dependency and circularity queries | All 10 competency questions answerable on the demonstration data |
| SRQ1 Information required | 1, 3, 4 | Entity inventory of 53 tables (I); attribute dictionary (P) | Literature on MFA/LCA data models | Data dictionary; entity list with justification | Every concept in Figures 1 to 3 maps to a table or column |
| SRQ2 Link technologies to upstream dependencies | 4, 5, 9, 10 | `material_requirements`, `energy_requirements` (I); quantity, unit, basis, observation_status on requirements (P); `supply_chain_stages` with locations (I) | Material intensities (kg/kWh) for LFP and NMC; supply-route stages and countries | Requirement matrix by chemistry; supply-route maps | Each demonstration technology has quantified requirements with sources |
| SRQ3 Relational representation | 3, 5, 12 | Junction tables, composite consistency FKs (I); exactly-one origin/destination (P); exactly-one metric subject (P); location hierarchy (P); FK indexes (M) | Schema only | Audited schema, migration scripts, ERD | Schema integrity checks pass; recursive CTE traverses a full loop without ambiguity |
| SRQ4 Critical-resource dependencies | 6, 9, 10 | Criticality frameworks and assessments (P); country shares as metrics (P) | USGS 2025, EU 2024/1252, India 2023 lists; USGS/IEA country shares by stage | Dependency-by-framework table; stage-level concentration (HHI where data complete) | Results reproducible from committed views; each figure sourced |
| SRQ5 Reuse, recycling, recovery opportunities | 9, 11 | `eol_pathways`, `recovery_methods`, `recovered_materials`, `recovered_material_input_flows` (I); pathway_type, method_type, yield, grade, evidence_level (P) | Recovery yields by process and chemistry; EPR collection data; Indian recycler locations | Pathway inventory with evidence level; recovery-yield ranges; gaps in local capacity | Every pathway graded; recovered material linked to a manufacturing stage where claimed |
| SRQ6 Planning support | 13, 14 | Urban deployments with status, counts, dates (P); abatement metrics with scope and counterfactual (P); views (M) | Delhi registrations (VAHAN); CEA grid factor; charger counts | Planner-facing views; interpretation of coincident abatement and recovery | Competency questions 9 and 10 answered; limitations stated |

## 2. Indicators: inputs, boundary and source

| Indicator | Formula | Unit | Inputs | Boundary | Potential source | Interpretation | Limitation |
|---|---|---|---|---|---|---|---|
| Material intensity | M_m / FU | kg/kWh | Pack inventory | Cell + pack | BatPaC; Ellingsen et al. (2014) | Dependency per unit capacity | Design and vintage specific |
| Virgin material demand | Σ deployment × intensity × (1 − recycled content) | t/yr | Registrations, intensity, recycled content | Fleet additions in year | VAHAN; producer data | Primary pressure of deployment | Chemistry mix of fleet unknown |
| Secondary material demand | Σ deployment × intensity × recycled content | t/yr | As above | As above | As above | Secondary supply needed | Recycled content data scarce |
| In-use stock | Σ vehicles in use × material per vehicle | t | Fleet by vintage, chemistry | City | VAHAN; intensities | Future secondary resource | Retirement not observed |
| Material losses | Σ flows with flow_type = loss | t/period | Process-level flows | Per process | Process studies | Where leakage occurs | Rarely reported |
| Import dependence | Net imports / apparent consumption | % | Trade, production | National | Trade statistics, USGS | National exposure | HS codes vs battery grade |
| Concentration (HHI) | Σ (share_i × 100)² | 0 to 10,000 | Complete country shares | Material × stage × year | USGS (mining), IEA (refining) | Higher = more concentrated; thresholds are conventions (e.g. competition-policy guidelines), not physical limits | Ownership ignored; needs full distribution |
| Criticality agreement | Count of frameworks listing m | 0 to 3 | Lists with editions | Jurisdiction | USGS, EU, India | Robustness of criticality label | Lists not methodologically comparable |
| Substitution potential | Qualitative: chemistry alternatives available (yes/no + evidence) | category | Chemistry options | Technology | Literature | Flexibility | Performance trade-offs not captured |
| Electricity demand | Fleet vkm × kWh/vkm (at wall) | MWh/yr | vkm, intensity | City fleet | Surveys, test data | Grid load | Activity data weak |
| Operational GHG | kWh/vkm (wall) × EF_grid | g CO2e/vkm | Intensity, grid EF | Tank-to-wheel plus generation | CEA | Use-phase emissions | Average vs marginal EF |
| Embodied GHG | Production GHG / lifetime vkm | g CO2e/vkm | LCA values | Cradle to gate | ICCT; LCA literature | Production share | Heterogeneous boundaries |
| Avoided emissions | E_counterfactual − E_BEV | g CO2e/vkm | Both on same FU and scope | Stated | ICCT | Abatement | Invalid without explicit counterfactual |
| Process energy / water / waste | Per kg output | MJ/kg; L/kg; kg/kg | Process inventories | Per process | LCA literature | Hidden burdens | Sparse for Indian processes |
| Collection rate | Collected / reaching end of life | % | EPR returns; retirement model | National or state | CPCB | System capture | Denominator is modelled |
| Recycling process efficiency | Output fractions mass / input mass | % | Recycler data | Process | Regulatory returns | Process performance | Mass-based, hides element loss |
| Recovery yield (element) | Element recovered / element in feed | % | Process studies | Process × element | Harper et al. (2019); Ciez & Whitacre (2019) | Element-specific performance | Lab vs industrial scale |
| Recycled content | Recycled m in product / total m | % | Producer declarations | Product | EPR; EU regulation (comparative) | Market pull for secondary | Scrap type ambiguity |
| Material retention | Material still in use or recovered / material deployed | % | Stock and flow series | Cohort | Dynamic model (future) | Circularity of cohort | Needs dynamic model |
| Lifetime extension | Added service years | years | Second-life studies | Product | Casals et al. (2019) | Value retention | Depends on displaced product |

Definitions that must not be merged: collection rate (products), recycling process efficiency (process mass), recovery yield (element), recycled content (product composition), circular material use rate (economy-wide share of secondary material). End-of-life recovery rate of an element = collection rate × recovery yield only for the same population, period and boundary.

## 3. Development sequence aligned to objectives

| Objective | Database capability | Data input | Analytical output | Validation |
|---|---|---|---|---|
| O1 Conceptual model | None | Literature | Figures 1 to 3 | Each pathway step maps to an entity |
| O2 Research instrument | Set 2 migration; FK indexes; views | None | Migrated schema | Integrity, unit and endpoint checks pass |
| O3 Minimum viable EV pathway | Observation status, provenance fields, units | One LFP and one NMC pack; one supply route per key material; Delhi deployment; one EoL loop | Populated pathway | 100% provenance coverage; mass balance within stated uncertainty |
| O4 Evaluation | Competency-question views | Demonstration data | Answers to 10 questions | Reproducible from fresh restore |
