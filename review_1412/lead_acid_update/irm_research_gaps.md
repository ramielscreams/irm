# IRM research gaps and unresolved issues (v0.1, 12 December 2026)

Ordered by priority. "Blocks" says which research question or step the issue holds up.

## A. Decisions needed from the researcher (before Set 2 migration)

| # | Issue | Why it matters | Blocks | Recommendation |
|---|---|---|---|---|
| A1 | Approve or amend the Set 2 data dictionary | Requirement rows hold no quantities; units are free text; flow endpoints are ambiguous | SRQ2, SRQ3, all quantitative work | Approve the seven listed items; they are low-risk on an empty database |
| A2 | Vehicle segment | DECIDED 12 Dec: three segments (passenger 4W; 2W/3W; public transport) as use cases | Case scope | Populate passenger 4W first; see irm_design_segments_projections.md |
| A3 | NMC variant (NMC811 default vs NMC622) | Changes Ni/Co/Mn intensity | SRQ4 | Keep NMC811 unless the chosen inventory reports 622 |
| A4 | Geographic level for each quantity (NCT Delhi / NCR / India) | Avoids silently mixing levels | SRQ4 to SRQ6 | Adopt location hierarchy (P) and report at observed level only |
| A5 | Scenario and projection representation | Requested 12 Dec: projections sub-table off use_case | Section 6.7 | Approve proposed `scenarios`, `use_case_projections`, `use_case_projection_sources` and optional scenario_id on flows/metrics |
| A6 | Study periods | DECIDED 12 Dec: historical 2015-2025, reference FY 2025-26, horizon 2035 | All indicators | CEA coverage CONFIRMED 14 Dec (v22.0 covers FY 2025-26, 0.675 tCO2/MWh). Still to do: assemble 2015-2025 VAHAN series by segment; choose battery lifetime assumptions for retirements to 2035 |

## B. Architectural weaknesses in the implemented schema

1. `resource_flows` origin/destination checks are "at least one" and NOT VALID; undirected `supply_chain_stage_id` and `urban_deployment_id` duplicate the directed columns. Traversal and aggregation are unsafe until fixed (P).
2. `resource_metrics` has ten optional subject FKs with no exactly-one rule (P).
3. Free-text `unit` columns; no quantity kinds or conversions (P: `measurement_units`).
4. `resource_locations` has only a name: no type, parent or ISO code (P).
5. `resource_sources` has only a name: no authors, year, DOI, URL, access date, licence; junctions lack page/table locators (P).
6. No uncertainty representation beyond proposed min/max; no data-quality (pedigree) scores (M).
7. No temporal dimension on requirements or deployments (P adds reference_year, dates).
8. No secondary indexes on 104 FK columns (M; scheduled step 6).
9. No views or saved queries; analytical capability is undemonstrated (M).
10. Junctions carry almost no relationship attributes (only `flow_direction`); nature and evidence of links not recorded (P adds `evidence_level` on technology-EoL links only).
11. No representation of dynamic stocks, lifetimes or retirement distributions (M; out of scope for v1).
12. `fk_resource_metrics_resource_flow` cascades on delete, so deleting a flow deletes its observations (P: change to RESTRICT).
13. Naming differs between layers (singular core, plural extension). Cosmetic; do not rename before demonstration.

## C. Methodological issues

1. Literature review: screening log DONE 14 Dec 2026 (irm_literature_screening_log.md and .csv; 10 strings, 3,528 hits, 231 screened, 27 included). Remaining: second screener check of the I and E5 rows; read the E5 records flagged 'candidate for v0.2' before citing them; consider a second database (Scopus or Web of Science) if access is available.
2. Emissions metrics come from external LCAs with different boundaries; the database must store scope and boundary per value and must not be described as an ISO 14040/44 LCA.
3. Retirement and collection volumes in India are modelled, not observed; collection-rate denominators will be estimates.
4. Fleet chemistry mix for Delhi is not published in VAHAN; LFP/NMC shares will need proxies or scenarios.
5. Grid emission factor choice (national, regional, marginal) changes results and must be fixed per scenario.
6. HHI needs complete country distributions for the same material, stage and year; refining shares are often only in IEA charts.
7. Double counting of recovered materials across intermediate processes needs an explicit rule in views (count at re-entry to manufacturing).
8. Mass balance will often not close with secondary data; record imbalance, do not force.

## D. Source and evidence gaps

| Source | Gap | Action |
|---|---|---|
| Delhi EV Policy 2026 | RESOLVED 14 Dec: gazette text read (F. No. JC/EV/TPT/2026/02/281, Gazette Part IV No. 169, 30 Jun 2026; in force 1 Jul 2026 to 31 Mar 2030) | Enter clause-level targets as policy_target projections when the projections design is approved; confirm intermediate school-bus dates (cl. 8.4.1) |
| CEA CO2 Baseline Database | RESOLVED 14 Dec: v22.0 (Aug 2026) covers FY 2025-26; weighted average 0.675, OM 0.963, BM 0.446, CM 0.705 tCO2/MWh | Confirm whether factors include T&D losses before computing at-the-wall emissions |
| Ministry of Mines 2023 critical minerals report | Primary document not accessed; revisions after 2023 unchecked | Obtain report; check for updates |
| USGS 2025 critical minerals list | Federal Register citation not verified | Verify citation |
| USGS MCS 2026 DOI | RESOLVED 14 Dec: 10.3133/mcs2026, published 6 Feb 2026 | None |
| ISO 59004/59020 | Editions and URLs not verified; paywalled | Verify via ISO catalogue |
| IPCC AR6 WGIII Ch. 8 and 10 | DOIs (…926.010, …926.012) and author lists verified 14 Dec; page ranges still unverified and flagged in the reference list | Verify against PDF |
| Baars et al. (2021), Ciez & Whitacre (2019), Harper et al. (2019) | Abstracts of Baars and Ciez checked 14 Dec; manuscript corrected (Baars = EU cobalt MFA; Ciez sentence on LFP revenue removed as unsupported). Harper full text not read | Read full text before citing any number |
| India-specific peer-reviewed battery MFA | Structured search (Q02, Q03, Q08) found none for India; India evidence is LCA and recycling-economics only; but see F9 (Sriniketh et al., 2026, found later in Q12, not yet read) | State as a gap; repeat in Scopus/Web of Science if access is available |
| BWMR 2022 amendments (2023 to 2025) | Not compiled | Compile from MoEFCC gazette |

## E. Discrepancies found during reconciliation

- Project memory index described the proposed Set 2 tables as "units reference, citations, resource-metric anchor". The data dictionary itself proposes `measurement_units`, `criticality_frameworks` and `resource_criticality_assessments`, with citation fields added to `resource_sources`. The manuscript follows the data dictionary.
- The proposal's "Critical Material", "Source Region", "Processing / Refining", "Energy Source" and "Emissions Profile" entities are not separate tables: they are realised through `resources` + `resource_categories`, `resource_locations`, `supply_chain_stages`, energy rows in `resources`, and `abatement_profile` / `resource_metrics`. Criticality has no implemented home until the proposed tables are approved.
- The proposal file referred to as `irm_prop.md` was not found under that name; the uploaded proposal text ("Proposed Final Year Research Project") was used.
- Manuscript prose is about 9,200 words, above the 6,000 to 8,000 target. Candidates for cutting: Section 5.2 history paragraph, Section 2.5 detail, Section 6.5 policy paragraph.

## F. Issues raised by the worked examples and threats-to-validity sections (14 December 2026)

| ID | Issue | Where | Status |
|---|---|---|---|
| F1 | No geographic-scope column on `resource_metrics` (state or national values must be written into the name) | 6.8 Ex. 2, 5 | Addressed by proposed Set 2 `location_id`; not applied |
| F2 | No column for emission-factor type (weighted average vs operating, build or combined margin) | 6.8 Ex. 2 | Open; could be handled by `system_boundary` or a metric-type column |
| F3 | No source junction on `eol_pathways` | 6.8 Ex. 6 | Open design question |
| F4 | No policy-instrument entity (EPR, recycled-content obligation, subsidy, municipal mandate) | 6.8 Ex. 1, 6 | Open; deliberately not added in v0.1 to stay in scope |
| F5 | Lead-acid batteries documented in Delhi e-rickshaws, outside the LFP/NMC scope | 4.3, 6.5, 6.8 Ex. 4, 8.7, Table 2 | DECIDED 14 Dec: bounded inclusion as a third variant for 2/3W only, qualitative (materials, formal/informal EoL routes, policy coverage); no lead-acid LCA or toxicity analysis. Still unknown: lead-acid share of Delhi's 2/3W fleet |
| F9 | Sriniketh, Mishra & Pani (2026), J. Clean. Prod. 575, 149275 (10.1016/j.jclepro.2026.149275): India-wide foresight of end-of-life EV battery material flows 2030-2050, found in Q12; abstract not retrievable | Screening log | Read in full before v0.2; it may be the closest India precedent and could change the 'no India battery MFA' statement in gaps D |
| F6 | Per-kg vs per-kWh results need sourced specific-energy factors for conversion | 6.8 Ex. 3 | Source pack specific energy for each chemistry variant |
| F7 | Informal collection and recycling not visible in formal data; no screened source quantifies it for Delhi | 8.7 | State as limitation |
| F8 | Manuscript length: prose now well above the 6,000-8,000 word brief by design (ak asked for a long draft to trim) | Whole chapter | Trim later; Sections 6.8 and 8.7 and Table 3/6 are self-contained and can be shortened independently |
