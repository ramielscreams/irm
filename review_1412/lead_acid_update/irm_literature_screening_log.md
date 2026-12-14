# Literature screening log (v0.1, 14 December 2026)

This log documents the structured search that supplements the purposive literature base of the chapter. It records what was searched, where, when, how many records came back, how many were screened, and why each screened record was included or excluded. The record-level decisions are in `irm_literature_screening_log.csv` (306 rows). Queries Q11 to Q13 were added on the same day, after the decision to include lead-acid batteries as a bounded third variant for the 2/3-wheeler segment.

## 1. Purpose and status of the search

The chapter is a framework-and-method chapter, not a systematic review. The search was therefore designed to do three narrower jobs:

1. Test the gap claim in Section 2.7, that urban metabolism studies rarely carry an explicit electric-vehicle material layer.
2. Find the nearest-neighbour studies (dynamic MFA of traction batteries, India-specific recycling and LCA, Delhi studies) so that the framework is positioned against them rather than against a straw man.
3. Make the selection of sources reproducible and auditable, so that a reader can see which studies were seen and set aside.

It is reported in the spirit of PRISMA 2020 (identification, screening, inclusion), but it does not claim PRISMA compliance: there was one database, one screener, and screening of the top 25 relevance-ranked records rather than of every hit.

## 2. Database, date and settings

| Item | Setting |
|---|---|
| Database | OpenAlex (api.openalex.org), queried through its public REST API |
| Search date | 14 December 2026 (counts re-checked the same day) |
| Field searched | `title_and_abstract.search` (titles and abstracts; Boolean operators and quoted phrases) |
| Document types | `type:article` or `type:review` |
| Language, year | No language or year filter |
| Ranking | `relevance_score` descending |
| Screened per query | Top 25 (all 6 for Q01) |
| Screener | One reviewer (Claude, for the author); decisions to be checked by the author |
| Screening basis | Title, venue, year and citation count for all records; abstract read for every included record |

OpenAlex was chosen because it is open, has a documented API, and indexes Crossref DOIs, so that every included record could be checked against Crossref metadata. Scopus and Web of Science were not available to this project. Google Scholar was not used because its result counts are not reproducible.

## 3. Search strings and counts

| ID | Theme | Search string | Hits | Screened | Included (new) | Already cited | Duplicates |
|---|---|---|---|---|---|---|---|
| Q01 | Urban metabolism and EVs | "urban metabolism" AND ("electric vehicle" OR "electric mobility" OR "lithium-ion") | 6 | 6 | 2 | 0 | 0 |
| Q02 | MFA of traction batteries | ("material flow" OR "substance flow") AND ("lithium-ion" OR "traction batter" OR "electric vehicle batter") | 137 | 25 | 5 | 1 | 0 |
| Q03 | India recycling and end of life | ("lithium-ion" OR "electric vehicle batter") AND (recycling OR "second life" OR "end-of-life") AND India | 46 | 25 | 5 | 0 | 0 |
| Q04 | Second life and environment | ("second life" OR "second-life") AND ("electric vehicle" OR traction) AND (environmental OR "life cycle") | 296 | 25 | 3 | 1 | 0 |
| Q05 | Criticality and supply risk | ("critical mineral" OR "critical raw material" OR criticality) AND ("electric vehicle" OR "lithium-ion") AND ("supply risk" OR concentration) | 1,257 | 25 | 2 | 1 | 1 |
| Q06 | Industrial ecology data models | ("industrial ecology" OR "socioeconomic metabolism") AND ("data model" OR database OR ontology) | 113 | 25 | 1 | 2 | 0 |
| Q07 | India LCA of electric vehicles | ("life cycle assessment" OR "well-to-wheel") AND ("electric vehicle" OR "electric bus" OR "electric two-wheeler") AND India | 38 | 25 | 4 | 0 | 0 |
| Q08 | Dynamic stock-flow of batteries | ("dynamic material flow" OR "stock-flow") AND ("electric vehicle" OR battery) AND ("end-of-life" OR retired OR outflow) | 54 | 25 | 2 | 0 | 5 |
| Q09 | Delhi studies | Delhi AND ("electric vehicle" OR "electric bus" OR "e-rickshaw" OR "charging infrastructure") | 146 | 25 | 3 | 0 | 0 |
| Q10 | Recycling routes | ("direct recycling" OR hydrometallurgical OR pyrometallurgical) AND "lithium-ion" | 1,435 | 25 | 0 | 0 | 0 |
| Q11 | Lead-acid in 2/3-wheelers (added 14 Dec, after the lead-acid scope decision) | "lead-acid" AND ("e-rickshaw" OR "electric rickshaw" OR "two-wheeler" OR "three-wheeler") | 51 | 25 | 2 | 0 | 2 |
| Q12 | Lead-acid recycling in India (added 14 Dec) | "lead-acid" AND (recycling OR "secondary lead" OR smelting) AND India | 30 | 25 | 2 | 0 | 2 |
| Q13 | Lead-acid vs lithium-ion life cycle (added 14 Dec) | "lead-acid" AND "lithium-ion" AND ("life cycle" OR environmental) AND (vehicle OR traction) | 82 | 25 | 0 | 0 | 0 |
| | **Total** | | **3,691** | **306** | **31** | **5** | **10** |

Note on Q10: the first version of this query combined route terms with comparison terms and exceeded OpenAlex's limit on Boolean operators, so it returned an error. It was rerun on the same day in the simpler form shown. Note on counts: hit totals include duplicates across queries; they are reported as returned and are not de-duplicated.

## 4. Inclusion and exclusion criteria

Include (I) a record when all of these hold:

- It is a peer-reviewed article or review with a resolvable DOI.
- It speaks directly to one of the chapter's constructs: urban or national material flows of traction batteries, end-of-life and second-life pathways, supply risk of battery materials, data models for socio-economic metabolism, India-specific life-cycle evidence, or Delhi-specific electric mobility evidence.
- Its abstract supports the specific use the chapter makes of it.

Exclusion codes used in the CSV:

| Code | Meaning | Count |
|---|---|---|
| C | Already cited in v0.1 of the chapter | 5 |
| D | Duplicate of a record already screened under an earlier query | 10 |
| E1 | Out of scope: different sector, material or question (e.g. consumer electronics, fuel cells, adoption behaviour) | 56 |
| E2 | Below the database's resolution: process chemistry, cell-level testing or plant engineering | 45 |
| E3 | Not verifiable as peer-reviewed research: no DOI, repository deposit, non-research item, or venue that could not be verified | 54 |
| E5 | Relevant but not added: overlaps an included source, or abstract not yet retrieved (flagged "candidate for v0.2") | 105 |

E5 is the important category for trimming and extension. Records marked "candidate for v0.2" are relevant and could be added after their abstracts or full texts are read. They were not cited, because the brief forbids citing findings from a search snippet.

## 5. What the search shows

1. **The gap claim holds, narrowly stated.** Q01 returned only six records that combine urban metabolism with EVs or lithium-ion batteries. Two of them are directly relevant: Xiong et al. (2026) on urban minerals in EV batteries and motors in China, and Nagpure et al. (2022) on socially differentiated urban metabolism in Delhi, Coimbatore and Rajkot. Neither builds a relational database that links urban deployment, battery chemistry, criticality and end-of-life pathways with provenance. The chapter should say "rare", not "absent".
2. **Battery MFA is well developed at national scale.** Q02 and Q08 show a mature literature on national dynamic MFA for China, the UK, Europe and Australia. The framework's contribution is not a new MFA method; it is a data structure that can hold such results next to urban deployment and policy data.
3. **India evidence is thinner and mostly recent.** Q03 and Q07 return 46 and 38 records. The usable peer-reviewed India evidence is a small set of LCAs (Peshin et al., 2022; Upadhyayula et al., 2019; Bhatt et al., 2025; Rathore et al., 2026; Gupta et al., 2024) and recycling studies (Deshwal et al., 2022; Bhuyan et al., 2022; Kala & Mishra, 2021; Kumar et al., 2025).
4. **Delhi evidence is mostly about charging and adoption.** Of 25 screened Q09 records, three were usable for this chapter: charging siting (Sheppard et al., 2016), grid impacts (Ghatikar et al., 2017) and a field survey of lead-acid batteries in e-rickshaws (Tirpude, 2020). Most of the rest are consumer-behaviour studies, which are outside scope.
5. **Lead-acid evidence is about collection channels and costs, not materials.** Q11 to Q13 found Delhi-specific work on e-rickshaw economics and on how used lead-acid batteries move between formal and informal recyclers, but most records were charger or cell engineering (E2) or lead-exposure health studies, which are outside the bounded scope chosen for lead-acid (E1). Q12 also surfaced an India-wide foresight study of end-of-life EV battery material flows for 2030 to 2050 (Sriniketh et al., 2026, J. Clean. Prod.), whose abstract could not be retrieved; it is the most important record to read before the next version.
6. **Recycling-route evidence is dominated by process chemistry.** All 25 screened Q10 records were either process-level (E2) or overlap the route-level LCA sources already cited (Ciez & Whitacre, 2019) or newly included (Tao et al., 2021; Rosenberg et al., 2023). This supports the decision to model recycling routes as `eol_pathways` rows with route-level yields, not as process models.

## 6. Included records (31)

| Query | Record | Use in chapter |
|---|---|---|
| Q01 | Xiong et al. (2026), Joule, 10.1016/j.joule.2026.102602 | Nearest-neighbour work (2.7) |
| Q01 | Nagpure, Tong & Ramaswami (2022), ERL, 10.1088/1748-9326/ac881e | Indian urban metabolism incl. Delhi (2.1, 6.1) |
| Q02 | Song et al. (2019), J Clean Prod, 10.1016/j.jclepro.2019.01.081 | National LIB MFA precedent (2.2) |
| Q02 | Shafique et al. (2022), RCR, 10.1016/j.resconrec.2021.106061 | EoL BEV battery MFA (2.2, 6.5) |
| Q02 | Liu et al. (2021), RCR, 10.1016/j.resconrec.2020.105122 | Dynamic MFA precedent (2.2) |
| Q02 | Kamran, Raugei & Hutchinson (2021), RCR, 10.1016/j.resconrec.2021.105412 | Dynamic MFA with mobility scenarios (2.2, 6.7) |
| Q02 | Richa et al. (2014), RCR, 10.1016/j.resconrec.2013.11.008 | EV battery waste-flow projection (2.2) |
| Q03 | Deshwal, Sangwan & Dahiya (2022), Wireless Pers Commun, 10.1007/s11277-022-09512-5 | India recycling economics (6.5) |
| Q03 | Bhuyan et al. (2022), J Clean Prod, 10.1016/j.jclepro.2021.130007 | India recycling industry (6.5) |
| Q03 | Kala & Mishra (2021), Mater Today Proc, 10.1016/j.matpr.2021.01.927 | India recycling context (6.5) |
| Q03 | Kumar, Mishra & Kumar (2025), Minerals Eng, 10.1016/j.mineng.2025.109312 | Recovery routes (6.5) |
| Q03 | Gupta et al. (2024), Clean Energy, 10.1093/ce/zkad094 | e2W battery chemistries in India (6.2) |
| Q04 | Canals Casals et al. (2017), Int J LCA, 10.1007/s11367-015-0918-3 | Degradation and second life (6.5) |
| Q04 | Zhu et al. (2021), Cell Rep Phys Sci, 10.1016/j.xcrp.2021.100537 | EoL decision options (6.5) |
| Q04 | Tao et al. (2021), Sci Adv, 10.1126/sciadv.abi7633 | Second life vs recycling by chemistry (6.5) |
| Q05 | Ballinger et al. (2019), Appl Energy, 10.1016/j.apenergy.2019.113844 | Supply vulnerability (2.5) |
| Q05 | Sun et al. (2019), Mater Today Energy, 10.1016/j.mtener.2019.100347 | Stage-wise supply risk (2.5) |
| Q06 | Pauliuk, Majeau-Bettez & Müller (2015), JIE, 10.1111/jiec.12306 | System structure for socio-economic metabolism (2.6) |
| Q07 | Bhatt et al. (2025), SETA, 10.1016/j.seta.2025.104327 | LCA + ASI for India (2.3) |
| Q07 | Upadhyayula et al. (2019), J Clean Prod, 10.1016/j.jclepro.2018.11.153 | India passenger-vehicle LCA (2.3) |
| Q07 | Rathore et al. (2026), Environ Prog Sustain Energy, 10.1002/ep.70431 | NMC811 vs LFP in India (worked example) |
| Q07 | Peshin, Sengupta & Azevedo (2022), EST, 10.1021/acs.est.1c07718 | State-level India LCA (2.3, worked example) |
| Q08 | Rosenberg et al. (2023), RCR, 10.1016/j.resconrec.2023.107145 | Coupled dMFA-LCA (2.2) |
| Q08 | Wang et al. (2026), One Earth, 10.1016/j.oneear.2026.101701 | EPR and formal collection (2.4, 6.6) |
| Q09 | Sheppard et al. (2016), ERL, 10.1088/1748-9326/11/6/064010 | Delhi charging siting (6.4) |
| Q09 | Tirpude (2020), Indian J Sci Technol, 10.17485/ijst/v13i33.1065 | Delhi e-rickshaw battery survey (worked example) |
| Q09 | Ghatikar, Ahuja & Pillai (2017), Technol Econ Smart Grids, 10.1007/s40866-017-0034-5 | Grid impacts (6.4) |
| Q11 | Das & Nezamuddin (2026), Transportation Research Today, 10.1016/j.trt.2026.100008 | Delhi e-rickshaw life-cycle cost; lead-acid vs lithium-ion (6.5, Example 4) |
| Q11 | Mayavan et al. (2026), Scientific Reports, 10.1038/s41598-026-75154-3 | Abrupt end of life of e-rickshaw lead-acid packs (Example 4) |
| Q12 | Gupt (2015), Environment and Development Economics, 10.1017/S1355770X14000382 | Delhi/NCR lead-acid collection channels (6.5) |
| Q12 | Gupt & Sahay (2015), Journal of Health and Pollution, 10.5696/i2156-9614-5-8.52 | EPR deposit-refund system and informal recycling (6.5) |

## 7. Limitations of the search

- One database. OpenAlex coverage of Indian journals and government grey literature is incomplete, so official documents were found by direct retrieval from the issuing body, not by this search.
- Top-25 screening. Relevant records ranked below 25 were not seen. For Q05 (1,257 hits) and Q10 (1,435 hits) this is a small fraction; those themes are therefore anchored on official lists and route-level LCAs rather than on a sweep of the literature.
- One screener. Decisions have not been double-screened. The author should check the I and E5 rows before submission.
- Relevance ranking is OpenAlex's own algorithm and may change; re-running the strings later may give different counts and orderings.
- English-language strings only.
