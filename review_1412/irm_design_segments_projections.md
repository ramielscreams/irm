# Proposed design: vehicle segments, projections and reference year

*Design proposal only (12 December 2026). No database change has been made. It builds on the Set 2 draft data dictionary: it assumes `measurement_units` and the `observation_status` vocabulary exist.*

## 1. Decision recorded: three vehicle segments (ak, 12 Dec 2026)

All forms of road vehicle transport are in scope, segmented the way the market is:

| Segment | Stored as | Typical asset types | Typical technology variants | Notes |
|---|---|---|---|---|
| Passenger four-wheelers | `use_case` row "Private passenger mobility, four-wheelers" | Passenger car | BEV car, LFP pack; BEV car, NMC811 pack | Best-documented inventories and India LCAs (ICCT 2025) |
| Two- and three-wheelers | `use_case` row "Two- and three-wheeler mobility" | Two-wheeler; three-wheeler (L5); e-rickshaw (L3) | E2W LFP/NMC; E3W LFP; e-rickshaw lead-acid and LIB | 2W and 3W kept as separate asset types so they can be split; e-rickshaw battery types (lead-acid versus lithium-ion) to be verified |
| Public transport | `use_case` row "Public transport" | Bus | E-bus, LFP pack | Read as road public transport first; metro rail can be added later as its own asset class because it has no traction battery |

**Why `use_case` and not a new table.** A segment describes what the vehicle is used for, which is what `use_case` already means. Using it needs no schema change, works with the existing `technology_use_cases`, `abatement_profile_use_cases` and `urban_deployments.use_case_id` links, and gives the projections table (below) a natural parent. Vehicle classes go in `asset_type` under an `asset_class` such as "Road vehicles", linked through `asset_type_technologies` and `urban_deployment_asset_types`.

**Mapping to data.** VAHAN reports registrations by vehicle class, which will be mapped to the three segments in a lookup kept with the data-entry protocol.

**Scope consequence.** The Set 1 audit warned that the project is feasible if one pathway is completed end to end before widening. Three segments keep that risk alive. Recommendation: build the structure for all three now, then populate **passenger four-wheelers first** (best data), followed by two- and three-wheelers, then buses. Each segment uses the same tables, so this adds data, not design.

## 2. Proposed: projections joined to use cases (3 new tables)

Projections (future fleet size, sales share, electricity demand, battery retirements) must never mix with observed data. They need two things: a parent use case (your request) and a named scenario, so that projections from different sources or assumptions are not combined.

### `scenarios` (new entity)

| Column | Type | Null | Rule | Purpose |
|---|---|---|---|---|
| id, uuid, name | as other entities | No | | For example "Delhi EV Policy 2026 targets", "IEA STEPS 2026" |
| description | TEXT | Yes | | Assumptions in words |
| scenario_type | TEXT | No | CHECK in (baseline, policy_target, exploratory, sensitivity) | Separates official targets from your own what-ifs |
| base_year | SMALLINT | No | | Year the scenario starts from |
| horizon_year | SMALLINT | No | >= base_year | Last projected year |

### `use_case_projections` (new sub-table off `use_case`)

| Column | Type | Null | Rule | Purpose |
|---|---|---|---|---|
| id, uuid, name | as other entities | No | | |
| use_case_id | BIGINT | No | FK to use_case | The segment being projected (your requirement) |
| scenario_id | BIGINT | No | FK to scenarios | Which set of assumptions |
| resource_location_id | BIGINT | No | FK to resource_locations | Delhi, NCR or India, never mixed |
| technology_id | BIGINT | Yes | FK to technology | Optional: projection for one variant, for example LFP share |
| projection_year | SMALLINT | No | between scenarios.base_year and horizon_year (checked in entry protocol) | |
| projection_variable | TEXT | No | CHECK in (fleet_stock, new_registrations, sales_share, vehicle_km, passenger_km, electricity_demand, charging_points, battery_capacity_added, battery_retirements, chemistry_share) | What is projected |
| quantity, quantity_min, quantity_max | NUMERIC | Yes | min <= quantity <= max | |
| unit_id | BIGINT | Yes | FK to measurement_units; required when quantity is set | |
| basis_description | TEXT | Yes | | How the value was derived |
| observation_status | TEXT | No | adds 'projected' to the shared vocabulary | Keeps projections out of observed-data views |
| created_at | TIMESTAMPTZ | No | DEFAULT now() | |
| uniqueness | constraint | | UNIQUE (use_case_id, scenario_id, resource_location_id, technology_id, projection_year, projection_variable) NULLS NOT DISTINCT | One value per combination |

### `use_case_projection_sources` (provenance junction)

Same pattern as the existing nine `*_sources` junctions, with the proposed `locator` column. This makes ten provenance junctions.

### Also relevant (optional, recommended)

- **`scenario_id` (nullable) on `resource_flows` and `resource_metrics`.** Projected battery retirements are flows, not just numbers about a use case. Tagging them with a scenario lets the same tables hold scenario flows, while views that show observed data filter `scenario_id IS NULL`. This also resolves gap A5 in `irm_research_gaps.md` (how scenarios are represented).
- **The six comparative scenarios in white paper Section 6.7** (chemistry, grid mix, recovery route and so on) become rows in `scenarios`.

### Table count

| State | Tables |
|---|---|
| Live today | 53 |
| After Set 2 (if approved) | 56 |
| After this proposal | 59 (`scenarios`, `use_case_projections`, `use_case_projection_sources`) |

## 3. Study periods (DECIDED by ak, 12 Dec 2026)

| Period | Years | Used for |
|---|---|---|
| Historical study | 2015 to 2025 (FY 2015-16 to FY 2024-25 for Indian fiscal-year data; calendar 2015 to 2025 for global data) | How fleets, chemistries, grid intensity and dependencies built up |
| Reference year | FY 2025-26 (1 Apr 2025 to 31 Mar 2026) | The 'now' snapshot; the main demonstration pathway |
| Prospective horizon | 2026 to 2035 | Projections in `use_case_projections`, by scenario |

Design consequences:
- `scenarios.base_year` = 2026 (or FY 2025-26) and `horizon_year` = 2035 for the core scenarios; `projection_year` must fall in 2026 to 2035.
- Historical values are observations, stored in `resource_flows` and `resource_metrics` with their own `period_start` and `period_end`, never as projections.
- Requirement rows need the Set 2 `reference_year` column, because chemistry and pack intensity changed between 2015 and 2025.
- Criticality lists, grid emission factors and battery rules change over the period: always store the edition or year.
- The 2015 to 2025 registration series makes a simplified stock-flow estimate of battery retirements to 2035 possible (see white paper Section 2.2).

## 3a. Reference year (background to the decision)

**What the chapter currently says.** Section 4.3 says the reference year is "the most recent complete fiscal or calendar year for which consistent data exist (expected to be 2025 or FY 2025-26)". It has not been fixed.

**Recommendation: FY 2025-26 (1 April 2025 to 31 March 2026).**
- It is the latest complete Indian fiscal year, and Indian sources report this way: CEA grid emission factors, Battery Waste Management Rules EPR returns, and most ministry statistics. VAHAN can be filtered to the same dates.
- Global background sources (IEA, USGS) report calendar 2025. These are accepted for background supply-chain data, and the mismatch is recorded in each row's `period_start` and `period_end`, not hidden.
- Anything after 31 March 2026 is a projection and goes in `use_case_projections`.
- Caveat, not yet verified: whether the latest CEA database (version 22.0, listed September 2026) already covers FY 2025-26. If it covers only FY 2024-25, that factor is used and flagged.
