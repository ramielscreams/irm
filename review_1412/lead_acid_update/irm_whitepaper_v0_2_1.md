---
title: "Urban Decarbonization Through Material and Resource Flows: A Database Framework for Closed-Loop Electric Mobility Systems"
subtitle: "Preliminary white paper and book chapter draft (v0.1)"
author: "Aditya Kumar, O.P. Jindal Global University"
date: "12 December 2026 (expanded 14 December 2026)"
---

# Urban Decarbonization Through Material and Resource Flows: A Database Framework for Closed-Loop Electric Mobility Systems

*Preliminary manuscript, version 0.1 (12 December 2026; expanded 14 December 2026 with a literature screening log, worked examples and a threats-to-validity section; long by design, for later trimming). Project designation: IRM. Status: pre-empirical. No database population or empirical results are reported.*

## Abstract

Urban decarbonization is commonly evaluated through reductions in greenhouse gas emissions occurring within municipal boundaries. This framing obscures the material, energy and infrastructural systems on which low-carbon technologies depend, many of which lie outside the city and outside the operational phase of the technology. Battery-electric mobility illustrates the problem: vehicles that emit nothing at the point of use depend on mined and refined minerals, geographically concentrated processing, electricity systems of varying carbon intensity, and end-of-life recovery systems whose performance remains uncertain. Industrial ecology has developed rigorous methods for describing such systems, including material flow analysis, life cycle assessment and general data models for socioeconomic metabolism, yet these methods are rarely connected to the technology-oriented decarbonization inventories used in urban planning. This chapter proposes a relational database framework, developed within the IRM research project, that links a technology-oriented decarbonization architecture (assets, problems, solutions, technologies, providers, use cases and abatement profiles) to a resource-oriented layer representing resources, requirements, supply-chain stages, locations, urban deployments, end-of-life pathways, recovery methods, recovered materials, quantified flows, metrics and source provenance. The framework treats the city as an open metabolic system embedded in regional and global supply webs, and treats emissions abatement as one analytical dimension among several. The chapter sets out the theoretical foundations, a secondary-data methodology, system boundaries and functional units, an indicator framework covering material, supply-chain, energy and circularity dimensions, and a validation strategy based on competency questions. Battery-electric passenger mobility in India, with Delhi-NCR as the preferred urban reference context, serves as the demonstration case, with lithium iron phosphate and nickel-manganese-cobalt chemistries modelled separately. The current 53-table PostgreSQL schema is audited and its limitations are made explicit. The anticipated contribution is methodological: a traceable, extensible structure for asking which urban decarbonization technologies depend on which resources, where those dependencies are concentrated, and where recovery pathways exist or are missing.

**Keywords:** urban metabolism; material flow analysis; electric mobility; critical minerals; circular economy; lithium-ion battery recycling; relational database; Delhi-NCR

---

## 1. Introduction

### 1.1 Urban decarbonization and resource dependency

Cities are the setting for a large share of global energy use and greenhouse gas emissions, and urban systems are a central arena for mitigation (Lwasa et al., 2022). Municipal climate action is typically organised around community-scale emission inventories that attribute emissions to activities taking place within, or directly attributable to, a city (World Resources Institute [WRI] et al., 2014). Such inventories are indispensable for accountability, but they describe a city primarily as a source of emissions rather than as a system that draws on materials, energy and infrastructure supplied from elsewhere.

The urban metabolism tradition offers a different starting point. From Wolman's (1965) accounting of the water, food and fuel inputs and the waste outputs of a hypothetical American city, through comparative studies of metropolitan regions (Kennedy et al., 2007) and of the world's megacities (Kennedy et al., 2015), this literature treats the city as an open system whose functioning depends on spatial relationships with hinterlands and global resource webs (Kennedy et al., 2007). Decarbonization does not remove that dependence. It changes its composition: from fossil fuel flows towards flows of metals, minerals, manufactured components and electricity.

### 1.2 Limitations of conventional emissions-oriented assessments

Three limitations of emissions-only assessment motivate this research. First, territorial inventories exclude, or treat only partially, the upstream emissions embodied in the manufacture of low-carbon technologies and the downstream burdens of their disposal. Second, even when life-cycle emissions are included, a single carbon metric does not express resource dependency: two technologies with similar life-cycle emissions may depend on materials with very different supply concentration, recyclability and substitutability (Graedel et al., 2015). Third, emission accounts say little about the in-use stocks that cities accumulate and the delayed waste flows those stocks will generate, which are central concerns of dynamic material flow analysis (Müller et al., 2014).

### 1.3 Electric mobility as a resource-intensive transition

Battery-electric vehicles (BEVs) shift environmental burdens from the operational phase towards material production and electricity generation. Life cycle assessments have shown that the advantage of BEVs over combustion vehicles depends strongly on the carbon intensity of electricity and on production-phase burdens, particularly battery manufacture (Hawkins et al., 2013; Ellingsen et al., 2014). Battery demand creates dependencies on lithium, graphite and, for nickel-based cathodes, nickel, cobalt and manganese, with supply chains whose refining stages are geographically concentrated (Olivetti et al., 2017; International Energy Agency [IEA], 2026b). Global electric car sales exceeded 20 million in 2025, representing about one quarter of new car sales (IEA, 2026a). The scale of deployment makes the resource dimension of electrification an urban planning question as well as an industrial one.

### 1.4 Research problem and justification

The research problem is that urban decarbonization assessments, and the databases that support them, are generally organised around technologies and their emission-abatement potential, while the industrial ecology tools that describe material and energy systems are organised around processes, stocks and flows. The two perspectives are seldom connected in a single, queryable structure at the scale of an urban technology portfolio. The IRM project began from an existing relational decarbonization database that catalogued infrastructure assets, lifecycle stages, problems, solutions, technologies, providers, use cases and abatement profiles. This chapter argues that extending such a database with an explicit resource layer is a defensible way to examine how urban decarbonization pathways depend on external resource systems, provided that the distinction between conceptual relationships and quantified physical flows is maintained throughout.

### 1.5 Research questions and objectives

The central research question, retained from the IRM proposal, is:

> How can urban decarbonization pathways be mapped through material, energy and technology flows, and how can a structured database support the identification of resource dependencies, circular pathways and infrastructure risks?

Six supporting research questions (SRQ) structure the work:

1. SRQ1. What information is required to represent urban decarbonization technologies as interconnected material, energy and infrastructure flows?
2. SRQ2. How can decarbonization technologies be linked to their upstream material and energy dependencies?
3. SRQ3. How can a relational database represent relationships between assets, technologies, resources, providers, deployment contexts and end-of-life pathways?
4. SRQ4. What critical-resource dependencies emerge when electric mobility is mapped through this framework?
5. SRQ5. Where do opportunities exist for reuse, recycling and material recovery within urban decarbonization systems?
6. SRQ6. How can this framework support more resource-resilient and circular urban infrastructure planning?

The corresponding objectives are to (i) define a conceptual model of urban decarbonization as material and energy metabolism; (ii) audit and extend the existing database into a research instrument that can hold both conceptual dependencies and quantified flows with provenance; (iii) populate a minimum viable, fully traceable representation of battery-electric passenger mobility for an Indian urban context; and (iv) evaluate the instrument against explicit competency questions. SRQ1 to SRQ3 are primarily methodological; SRQ4 and SRQ5 are empirical and will be answered only after population; SRQ6 is interpretive.

## 2. Literature Review and Theoretical Foundations

The review follows an integrative design (Snyder, 2019): it synthesises conceptual and empirical work across disciplines in order to build a framework, rather than estimating a pooled effect. The search protocol is described in Section 4.2.

### 2.1 Urban metabolism

Wolman's (1965) "The Metabolism of Cities" framed the city as an organism with inputs and outputs and launched a tradition of urban resource accounting. Kennedy et al. (2007) assembled metabolism studies of eight metropolitan regions in consistent units and found that most exhibited increasing per capita metabolism of water, energy and materials. They emphasised accumulation and storage processes, including materials in the building stock, and noted the lack of common conventions as an obstacle to interpretation. Kennedy et al. (2011) reviewed the application of urban metabolism to planning and design, identifying uses in sustainability indicators, greenhouse gas accounting, mathematical modelling and design. Kennedy et al. (2015) quantified energy and material flows for 27 megacities, including Delhi, showing that megacities account for substantial shares of global electricity and gasoline use and solid waste generation.

Indian urban metabolism research has begun to resolve who, within a city, drives resource use. Nagpure et al. (2022) developed a socially differentiated urban metabolism method and applied it to Delhi, Coimbatore and Rajkot, finding that the highest-income fifth of households contributed more than three times the greenhouse gas emissions of the lowest-income fifth. For electric mobility this is a reminder that vehicle segments are not socially neutral: a policy that electrifies private passenger cars and one that electrifies buses and three-wheelers act on different parts of a city's metabolism and on different households. The closest study to the present framework in its object is Xiong et al. (2026), who treat the batteries and motors of China's electric vehicle fleet as urban minerals and estimate their potential to resupply critical materials. That study is national in its data and analytical in its purpose; it does not propose a database that links urban deployments, policy provisions, supply-chain geography and source provenance.

At the global scale, Krausmann et al. (2018) traced the socioeconomic metabolism of the world economy from extraction to outflows of wastes and emissions between 1900 and 2015, showing the long-term growth of in-use stocks. The IPCC's assessment of urban systems treats cities as nodes of consumption whose emissions and resource use extend through supply chains, and highlights consumption-based accounting as complementary to territorial inventories (Lwasa et al., 2022).

Two lessons from this literature shape IRM. First, the city's metabolism cannot be understood without its hinterland: urban demand is met by production systems located elsewhere. Second, stocks matter as much as flows: infrastructure and vehicles accumulate materials that become future secondary resources only after a delay. A limitation is that most urban metabolism studies operate at the level of aggregate material categories and do not resolve specific technologies or components, which is the resolution needed to connect metabolism with decarbonization interventions.

### 2.2 Industrial ecology and material flow analysis

Industrial ecology emerged around the proposition that industrial systems could be designed to cycle materials in the manner of ecosystems (Frosch & Gallopoulos, 1989). Industrial symbiosis extended this idea to exchanges of by-products, water and energy among co-located firms (Chertow, 2000). Both strands emphasise that environmental performance is a property of systems of processes rather than of isolated products.

Material flow analysis (MFA) is the core quantitative method of this field. It describes a system of processes connected by flows and stocks within a defined spatial and temporal boundary, constrained by mass conservation at each process (Brunner & Rechberger, 2016). Several variants are relevant:

- **Economy-wide MFA (EW-MFA)** accounts for aggregate material inputs and outputs of national economies using standardised categories (Eurostat, 2018). It is suited to national indicators, not to technology-level analysis.
- **Process-based MFA** resolves a system into specific transformation, use and waste-management processes, and is the form most compatible with a technology-oriented database.
- **Substance flow analysis (SFA)** traces a single element or compound, such as cobalt or lithium, through a process network, and is appropriate where element-specific recovery and losses matter.
- **Dynamic stock-flow modelling** links inflows, stocks and outflows through lifetime distributions, enabling projection of future end-of-life flows from present deployment (Müller et al., 2014).

Uncertainty is intrinsic to MFA because data are heterogeneous in origin and quality. Laner et al. (2014) distinguish descriptive MFA, which quantifies material turnover, from exploratory MFA, which identifies critical parameters and system behaviour, and recommend uncertainty treatment proportionate to the study's goal and data. For IRM, process-based MFA and SFA at the level of battery materials are the appropriate approaches for the demonstration case. Because the study adopts a 2015 to 2025 historical period and a 2035 horizon, a simplified dynamic stock-flow model becomes useful: historical registrations by segment, combined with assumed battery lifetime distributions, would allow estimation of the in-use battery stock and of end-of-life battery flows to 2035. Whether this is feasible depends on assembling segment-level registration series and defensible lifetime assumptions. EW-MFA serves only as contextual reference.

Material flow analysis of traction batteries is now an established sub-field. Richa et al. (2014) projected future waste flows of lithium-ion batteries from electric vehicles, an early statement of the problem that end-of-life flows arrive years after deployment. Song et al. (2019) applied MFA to the critical raw materials of lithium-ion batteries in China, and Liu et al. (2021) built a dynamic MFA of critical metals in China's lithium-ion battery system for 2000 to 2018. Shafique et al. (2022) traced end-of-life lithium-ion batteries from battery electric vehicles in the United States and China. Kamran et al. (2021) built a dynamic MFA of battery metals for electric vehicles and grid storage in the United Kingdom and examined how shared mobility and end-of-life strategies change future demand. Rosenberg et al. (2023) coupled dynamic MFA with LCA to evaluate the environmental benefit of direct and hydrometallurgical closed-loop recycling of electric vehicle battery systems.

Three points follow for IRM. First, these studies are national or supranational, not urban; none resolves a single city. Second, their outputs are model results, not observations: a projected outflow in 2035 is the product of assumed lifetimes and assumed sales. Third, each study encodes its own system definition, process list and boundary. A database that stores their outputs must therefore record, with each value, the system boundary, the model type and the scenario, and must not treat values from different studies as interchangeable. Pauliuk et al. (2015) set out a general system structure and accounting framework for socioeconomic metabolism, separating the system definition from the quantities counted within it. IRM's separation of `resource_flows` from the requirement tables is compatible with that logic in relational form, although IRM does not implement the full framework.

### 2.3 Lifecycle emissions and environmental accounting

Life cycle assessment (LCA) evaluates the potential environmental impacts of a product system across its life cycle relative to a functional unit, following a four-phase procedure of goal and scope, inventory, impact assessment and interpretation (International Organization for Standardization [ISO], 2006a, 2006b). LCA differs from MFA in purpose and accounting logic. MFA asks how much of a material moves where, and conserves mass; LCA asks what environmental impacts are associated with delivering a function, and relies on allocation rules and characterisation factors. The two are complementary: an MFA establishes physical flows and stocks that an LCA can then characterise.

Electric vehicle LCAs illustrate the sensitivity of results to system boundaries and parameters. Hawkins et al. (2013) found that the life-cycle benefit of BEVs depends on the electricity mix and on production-phase impacts. Ellingsen et al. (2014) provided a detailed inventory of a lithium-ion traction battery pack, highlighting the contribution of cell manufacturing energy. For India, a review of six life-cycle assessments of passenger cars found that grid carbon intensity, test-cycle energy consumption and the real-world adjustment factor explained about three quarters of the variance in reported life-cycle greenhouse gas intensity (International Council on Clean Transportation [ICCT], 2025). Bieker (2021) compared life-cycle emissions of combustion and electric passenger cars across major markets including India and emphasised the importance of accounting for the expected change in the electricity mix over the vehicle lifetime. Peer-reviewed India-specific LCAs add two further dimensions, vehicle segment and geography. Peshin et al. (2022) assessed life-cycle greenhouse gas and criteria air pollutant emissions of alternative and conventional fuel vehicles across Indian states. In most states, four-wheeled battery electric vehicles had higher greenhouse gas and SO2 emissions than the other vehicle options assessed, whereas electrified buses and three-wheelers were the best greenhouse gas strategy in many states but the worst for SO2. Upadhyayula et al. (2019) examined lightweighting and electrification strategies for passenger cars in India to 2030 from a life-cycle perspective. Bhatt et al. (2025) combined LCA with the Avoid-Shift-Improve framework for India's mobility transition and reported large reductions for electric buses. Gupta et al. (2024) compared electric two-wheeler battery types in India and found lead-acid batteries to have the highest environmental impact of those assessed. Rathore et al. (2026) compared NMC811 and LFP batteries for India's electric vehicle sector using ReCiPe 2016, for present conditions and a 2040 scenario, and reported a global warming potential of 9.31 kg CO2-eq per kg of battery for NMC811 and 4.44 kg CO2-eq per kg for LFP.

Two consequences follow for the database. First, the sign of the life-cycle benefit can change between segments and between states, so an emissions metric that does not carry its segment and its geographic scope is not interpretable. Second, the studies report results per kg of battery, per kWh of capacity, per vehicle or per vehicle-km. These cannot be compared without conversion factors (for example, pack specific energy in Wh/kg), and those conversion factors are themselves data that need a source.

Modelling tools such as GREET (Argonne National Laboratory, n.d.-b) and BatPaC (Argonne National Laboratory, n.d.-a) provide parameterised inventories and battery design data, but embed assumptions specific to their context and must be used with explicit documentation.

The IRM database will store life-cycle emission metrics drawn from such sources, with their boundaries recorded. It will not itself perform an ISO 14040/14044-compliant LCA, because it will not define a single goal and scope, conduct a full inventory, apply an impact assessment method or undergo critical review. This limitation is deliberate and is stated wherever emissions indicators are reported.

### 2.4 Circular economy and closed-loop supply webs

Circular economy definitions are numerous and inconsistent; an analysis of 114 definitions found that many emphasise recycling over higher-value retention strategies and rarely address systemic change (Kirchherr et al., 2017). The ISO 59000 series now provides vocabulary and a framework for measuring circularity performance (ISO, 2024a, 2024b). A sociometabolic assessment of global material flows estimated that about 4 Gt of waste materials were recycled in 2005, compared with 62 Gt of processed materials, and attributed the low degree of circularity to the large share of materials used for energy and to the continuing growth of in-use stocks (Haas et al., 2015). This result is directly relevant to electrification: a rapidly growing battery stock cannot be supplied by secondary materials from a much smaller earlier cohort, however efficient recycling becomes.

Pauliuk (2018) appraised the circular economy standard BS 8001:2017 and proposed a dashboard of system-level indicators in place of single scores, arguing that circularity is multi-dimensional. This position informs the decision in Section 4.6 not to build a composite index. The literature also distinguishes technical recovery potential (what a process can achieve under defined conditions) from observed recovery performance (what a system achieves given collection, logistics and markets). Collection rate, process recovery yield, recycled content and secondary material substitution are different quantities and must not be conflated.

Evidence on collection matters as much as evidence on processes. Wang et al. (2026) modelled China's electric vehicle battery recycling system and found that a strategically designed extended producer responsibility scheme could double formal recycling relative to business as usual. The relevance for India is analogical, not direct. India's Battery Waste Management Rules, 2022 also rest on extended producer responsibility (Section 6.5), and the share of retired batteries that reaches formal recyclers is a quantity that the database must store separately from the recovery yield of any recycling process.

### 2.5 Critical minerals and electric mobility

Material criticality combines supply risk, vulnerability to supply restriction and, in some frameworks, environmental implications. Graedel et al. (2012) set out a methodology using these dimensions, and Graedel et al. (2015) applied it to 62 metals and metalloids, finding that the metals of most concern tend to be by-products, used in small quantities for specialised applications, and lacking effective substitutes. Criticality lists are jurisdiction- and time-specific. The United States, the European Union and India each maintain lists: the U.S. Geological Survey's 2025 list (U.S. Geological Survey [USGS], 2025), the critical and strategic raw materials of Regulation (EU) 2024/1252 (European Parliament & Council of the European Union, 2024) and the Ministry of Mines' 2023 list of 30 critical minerals (Ministry of Mines, 2023). The lists agree on most battery materials but differ in ways that matter for chemistry choice; for example, manganese appears on the US and EU lists but not on India's 2023 list.

For lithium-ion batteries, Olivetti et al. (2017) analysed potential supply bottlenecks and identified cobalt as the metal of greatest near-term concern, owing to geographic concentration and by-product supply. Xu et al. (2020) projected material demand for automotive lithium batteries to 2050 and found that in a nickel-cobalt-manganese (NMC) dominated scenario, demand for lithium, cobalt and nickel could increase by more than an order of magnitude, while lithium iron phosphate (LFP) or other chemistries would substantially reduce cobalt and nickel demand; they also found that closed-loop recycling plays a minor but increasing role before 2050 and that second use delays recycling potential. The IEA reports that, excluding rare earths, the average share of the top refining country across key energy minerals rose to 72% in 2025, and that export restrictions on minerals have expanded (IEA, 2026b). Ballinger et al. (2019) assessed the vulnerability of electric vehicle deployment to critical mineral supply, and Sun et al. (2019) estimated supply risks across the entire lithium-ion battery supply chain rather than at the mining stage alone. The second point is central to IRM's design: risk can sit at the refining or precursor stage even where ore is widely distributed, which is why supply-chain stages, and not only resources, carry geographic attributes in the schema. Sovacool et al. (2020) argue that minerals for low-carbon technologies raise governance concerns that require coordinated policy across supply chains.

Material requirements depend on chemistry and design. LFP cathodes contain no nickel or cobalt; NMC cathodes do, in proportions that vary by formulation; nickel-cobalt-aluminium (NCA) cathodes contain nickel, cobalt and aluminium. Rare earth elements are required for permanent-magnet synchronous motors but not for induction or wound-rotor motors. Graphite is the dominant anode material in both families. Lead-acid batteries, still used in parts of India's two- and three-wheeler fleet, depend on a different material set altogether: lead, an antimony or calcium grid alloy, sulfuric acid and a polymer case. Their resource questions are less about supply concentration than about collection and the environmental control of secondary lead smelting. Representing these differences explicitly, rather than as an average "EV", is a design requirement for the database.

### 2.6 Sustainability databases and information architectures

Industrial ecology has developed general data structures for socioeconomic metabolism. Pauliuk et al. (2016) proposed a practical ontology in which systems of processes and flows can be formulated as directed graphs, and recommended guidelines for semantic data annotation and database design. Pauliuk et al. (2019) presented a general data model for socioeconomic metabolism, implemented as a relational database with a user interface, and launched the Industrial Ecology Data Commons (IEDC) prototype (Industrial Ecology Freiburg, n.d.) to address the fragmentation of data across methods. The Open Dynamic Material Systems Model (ODYM) provides an open-source Python framework for dynamic MFA in which systems, processes, stocks, flows and parameters are object-based and data are exchanged in a standardised format (Pauliuk & Heeren, 2020). The Metabolism of Cities platform collects urban metabolism data and studies (Metabolism of Cities, n.d.). LCA databases and tools, such as GREET, provide process inventories. Data management principles relevant to all of these, notably findability, accessibility, interoperability and reusability, are summarised in the FAIR principles (Wilkinson et al., 2016), and data quality in inventories has long been assessed with pedigree-type indicators (Weidema & Wesnæs, 1996).

The relational model itself (Codd, 1970) offers declarative integrity constraints and set-based querying. PostgreSQL supports recursive common table expressions, which allow traversal of hierarchical or network-structured data stored in tables. This makes graph-like analysis possible without making PostgreSQL a native graph database: traversal is expressed in SQL over rows, cycle detection must be written explicitly, and performance depends on indexing.

### 2.7 Research gap and conceptual synthesis

The structured search reported in Section 4.2 returned only six records that combine urban metabolism with electric vehicles or lithium-ion batteries, of which two were relevant on screening (Nagpure et al., 2022; Xiong et al., 2026). Neither these nor any other source screened describes a framework that links a technology-and-intervention inventory of the kind used in decarbonization planning to process-level material and energy flows, supply-chain stage geography, end-of-life pathways and source provenance within one queryable structure applied to an Indian city. This is a statement about the screened literature, not a claim that no comparable system exists. The IEDC data model is more general and more mature for representing socioeconomic metabolism, and ODYM is more capable for dynamic stock-flow modelling; neither is organised around decarbonization interventions, abatement profiles and urban deployment contexts. Urban metabolism studies resolve cities but rarely technologies; EV material studies resolve technologies but rarely cities; decarbonization inventories resolve interventions but rarely materials. The gap IRM addresses is therefore one of integration at a particular level of resolution: urban decarbonization technologies, their resource requirements, and the supply and recovery systems that connect them to places. The contribution is methodological and must be demonstrated through a traceable case rather than asserted.

## 3. Conceptual Framework

### 3.1 Cities as open resource systems

IRM treats the city as an open metabolic system with a defined boundary across which materials, energy and emissions pass (Figure 1). The general material pathway is: external resource systems, extraction, processing and refining, manufacturing, urban infrastructure, technology use, degradation, waste, collection, recovery, secondary materials and re-entry into manufacturing. Each step is a process in the MFA sense; each arrow is a flow with an origin and a destination; urban infrastructure and vehicles are stocks.

![Figure 1. Conceptual model of the city as an open metabolic system. Conceptual, not quantitative.](irm_figures/fig01_urban_metabolism.png)

*Figure 1. The city as an open metabolic system embedded in external resource and recovery systems. Conceptual illustration; arrow widths carry no quantitative meaning. Source: author.*

The boundary is analytical. Recovery systems may lie inside or outside the city; electricity generation for Delhi lies largely outside the National Capital Territory. The framework therefore records the location of every process and does not assume that "urban" and "local" coincide.

### 3.2 Material and energy metabolism

Two coupled pathways are distinguished. The material pathway for electric mobility runs from critical minerals through battery and component manufacturing, vehicles and charging infrastructure, urban mobility, battery degradation, repair, refurbishment or second-life application, recycling and material recovery, back to manufacturing. The energy pathway runs from generation through transmission and distribution, the grid and charging infrastructure to the vehicle and the mobility service (Figure 3). Additional pathways for process energy, water use, manufacturing waste, transport, maintenance and emissions attach to processes on both pathways.

The two pathways are coupled at several points: refining and cell manufacturing consume electricity and heat; charging infrastructure is itself made of copper, aluminium, steel and power electronics; and the carbon intensity of electricity affects both operational and embodied emissions.

### 3.3 Upstream and downstream dependencies

Upstream dependencies are the materials, energy and processes required before a technology enters urban use. Downstream dependencies are the processes required after use: collection, sorting, testing, repair, repurposing, recycling and disposal. In both directions the framework distinguishes foreground processes, which the case study describes specifically (for example, Delhi's vehicle fleet and charging network), from background systems, which are represented by secondary data at national or global level (for example, global refining shares).

### 3.4 Linear, circular and interconnected supply pathways

A linear pathway runs from extraction to disposal. A circular pathway returns materials to production, but no real system is fully circular (Figure 2). Losses occur at every stage: incomplete collection, informal processing, yield losses in recycling, slag and residues, and dissipative uses. Recovery is delayed by the service life of the product and, where batteries are repurposed, by a second service life (Xu et al., 2020). Recycling may be closed-loop, returning battery-grade material to battery manufacture, or open-loop, supplying other product systems. Material quality may degrade.

![Figure 2. Linear versus circular material pathways. Conceptual.](irm_figures/fig02_linear_vs_circular.png)

*Figure 2. Linear pathway and circular supply web, showing delays, alternative end-of-life routes, open- and closed-loop recycling and losses. Conceptual illustration. Source: author.*

The term "supply web" is used in preference to "supply chain" because each process may have multiple inputs and outputs, alternative supply routes, and substitution between materials. A lithium supply, for instance, may come from brine or hard-rock routes processed in different countries, and a cathode may be manufactured from virgin or recycled precursors.

### 3.5 Integration of decarbonization and resource resilience

The framework positions emissions abatement as one dimension of assessment, alongside material dependency, supply concentration, energy system dependency and recovery potential. A technology may perform well on one and poorly on another. Electrification itself is positioned within the Avoid-Shift-Improve approach to sustainable transport (Banister, 2008; Jaramillo et al., 2022): reducing travel demand and shifting to public transport and active modes reduce material requirements per unit of accessibility, while vehicle electrification improves the technology of the remaining motorised travel. IRM concentrates on the improve dimension because that is where the resource transition is most acute, but its database structure can represent public transport fleets as urban deployments, and the discussion returns to this point in Section 8.4.

![Figure 3. Integrated EV material and energy pathways. Conceptual.](irm_figures/fig03_ev_material_energy.png)

*Figure 3. Integrated material and energy pathways for urban battery-electric mobility. Rare earth elements apply only to permanent-magnet motor designs; cobalt and nickel apply only to nickel-based cathodes. Conceptual illustration; no quantities implied. Source: author.*

## 4. Research Methodology

### 4.1 Research design

The research uses a secondary-data, design-oriented methodology in which the database is both the product of conceptual work and the instrument of analysis. It proceeds through fourteen steps (Figure 4), with two iterative loops: schema defects found during validation return to structural design, and data gaps return to acquisition.

![Figure 4. Research methodology workflow.](irm_figures/fig04_methodology.png)

*Figure 4. Research methodology workflow. Step 3 was completed in December 2026; all other steps are proposed. Source: author.*

The steps are: (1) conceptual framework development; (2) literature search and screening; (3) audit of the existing database architecture; (4) identification of necessary resource-flow entities; (5) development and refinement of relational structures; (6) secondary data acquisition; (7) data classification and standardisation; (8) source verification and provenance recording; (9) representative EV resource-flow mapping; (10) material and energy dependency analysis; (11) circularity and recovery analysis; (12) analytical query development; (13) framework validation; and (14) interpretation and identification of limitations.

### 4.2 Literature and secondary data acquisition

The literature review is integrative rather than systematic (Snyder, 2019), because the research question spans fields with different publication practices and the aim is framework construction. To keep it reproducible, the protocol records search strings, databases, dates and inclusion decisions. Searches combine concept blocks for (a) urban metabolism or MFA, (b) electric vehicles or lithium-ion batteries, (c) recycling, second life or circularity, (d) critical minerals or supply risk, and (e) data models or databases. Inclusion criteria are relevance to at least one SRQ, peer review or authoritative institutional origin, and accessible full text or official summary. For version 0.1, 36 journal articles and books were verified against Crossref metadata, and official reports and regulations were checked at their issuing bodies' websites. The source register (irm_source_registry.csv) records each source's type, theme, relevant finding, data suitability and limitations. 

To make source selection auditable, a structured search was run on 14 December 2026 in OpenAlex, an open bibliographic index whose records carry Crossref DOIs. Ten search strings were applied first, and three more on lead-acid batteries were added the same day after the scope decision described in Section 4.3. All were applied to titles and abstracts, restricted to articles and reviews and ranked by relevance. They covered urban metabolism and EVs; MFA of traction batteries; Indian recycling and end of life; second life; criticality and supply risk; industrial ecology data models; Indian LCAs of electric vehicles; dynamic stock-flow models; Delhi studies; recycling routes; and lead-acid batteries in 2/3-wheelers, their recycling in India, and their comparison with lithium-ion. The strings returned 3,691 records in total, not de-duplicated. The 25 highest-ranked records for each string (six for the first) were screened, 306 in all. Of these, 31 were included as new sources, 5 were already cited, 10 were duplicates, and 260 were excluded with a recorded reason: out of scope (56), below the database's resolution because they concern process chemistry or cell testing (45), not verifiable as peer-reviewed research (54), or relevant but overlapping an included source or not yet read beyond the abstract (105). The strings, counts, criteria and every record-level decision are in irm_literature_screening_log.md and its companion CSV. The search follows the reporting logic of PRISMA 2020 (identification, screening, inclusion) without claiming compliance: it used one database and one screener and screened only the top-ranked records. Its limits are discussed in Section 8.7.

Official documents were not found through the search but retrieved directly from the issuing body and checked against the primary text: the Delhi Electric Vehicles Policy, 2026, from the Delhi Transport Department; version 22.0 of the CEA CO2 Baseline Database user guide; and the USGS Mineral Commodity Summaries 2026.

Secondary data sources are classified by tier: peer-reviewed studies; official statistics and regulatory documents (for example, the USGS Mineral Commodity Summaries, the Central Electricity Authority CO2 Baseline Database, the VAHAN registration dashboard, the CPCB battery EPR portal); international agency reports (IEA, ICCT); and parameterised models (GREET, BatPaC). Industry sources are used only where no alternative exists, and are flagged.

### 4.3 System boundaries and functional units

**Geographical boundary.** The foreground system is passenger battery-electric mobility in Delhi-NCR. Three geographic levels are recorded and never silently merged: the National Capital Territory of Delhi, the wider NCR (including parts of Haryana, Uttar Pradesh and Rajasthan), and India. Background systems (mining, refining, cell manufacturing) are located at country level where data permit.

**Temporal boundary.** Three periods are distinguished. The *historical study period* is 2015 to 2025 (FY 2015-16 to FY 2024-25 for Indian sources reported by fiscal year, calendar 2015 to 2025 for global sources), covering the early growth of electric mobility in India, the 2020 Delhi EV policy and the 2022 battery waste rules. The *reference year* is the Indian fiscal year 2025-26 (1 April 2025 to 31 March 2026), the latest complete year and the reporting basis of Indian grid, registration and battery EPR data; global data for calendar 2025 are accepted, with each value's own period recorded. The *prospective horizon* runs to 2035; values after the reference year are projections, recorded against named scenarios in a proposed projections table and never mixed with observations. Each period answers a different question: how dependencies built up, where they stand now, and how they could change.

**Technological boundary.** Battery-electric road transport in three market segments: passenger four-wheelers; two- and three-wheelers; and public transport (initially buses). Within each segment, battery chemistries are modelled as separate technology variants. LFP and NMC are the primary variants and the basis of the chemistry comparison. Lead-acid is added as a bounded third variant for the 2/3-wheeler segment only, because field evidence shows it in use in Delhi's e-rickshaws (Section 6.8, Example 4); it is treated qualitatively (materials, recovery route, policy coverage), and no lead-acid life-cycle or toxicity assessment is attempted. The structure covers all three segments, but population proceeds one segment at a time, beginning with passenger four-wheelers, for which inventories and Indian life-cycle studies are most complete.

**Lifecycle boundary.** Cradle-to-grave with recovery: from extraction through refining, manufacturing, use and end of life, including second life and recycling. Within this, the urban boundary encloses deployment, use, maintenance and collection.

**Functional units.** Different questions require different reference quantities (Table 1). Quantities expressed against different functional units, boundaries, periods or locations must not be summed or directly compared, because the comparison would mix incommensurable bases.

*Table 1. Proposed functional and reference units.*

| Analytical question | Unit | Notes |
|---|---|---|
| Material intensity of a battery chemistry | kg material per kWh nominal pack capacity | Adopted IRM convention for battery materials |
| Material content of a pack or vehicle | kg per battery pack; kg per vehicle | Requires stated capacity and vehicle segment |
| Operational energy | kWh per vehicle-km | Specify test cycle or real-world basis; at-wall versus at-battery |
| Operational and life-cycle GHG | g CO2e per vehicle-km | Specify scope (tank-to-wheel, well-to-wheel, life cycle) |
| Mobility service | per passenger-km | Only where occupancy data are available |
| Grid intensity | kg CO2e per kWh | Specify generation-based or consumption-based, and year |
| Recovery output | tonnes recovered material per reporting period | Specify element versus compound and grade |

### 4.4 Database development methodology

Development follows the sequence set at the start of the project: audit tables and relationships; define descriptive and quantitative attributes; standardise data types and units; establish mandatory fields and uniqueness constraints; review redundant relationships and cross-table consistency; index foreign keys; establish data entry protocols; populate a representative EV pathway; develop analytical queries and views; and validate against the research objectives. The first step was completed in December 2026 (Section 9.1); the second was drafted as a data dictionary but not approved. Schema changes are written as transactional migration scripts with pre-checks and post-checks and are applied only after the researcher's approval. Every structural decision is tested against the competency questions in Section 7 before data entry begins.

### 4.5 Material and energy flow mapping

Mapping proceeds from the foreground outward. For each technology variant, material requirements are recorded per functional unit with their lifecycle stage and component. Supply chains are recorded as ordered stages with locations, and each stage's input and output resources. Urban deployments record the technology, place, use case and, where available, fleet or charger counts. Quantified flows record a resource moving from one node (location, supply-chain stage or deployment) to another, with quantity, unit and period. End-of-life pathways and recovery methods link to recovered materials, which in turn may be inputs to new flows.

Two disciplines govern mapping. First, a database relationship records that a dependency exists; it does not establish a quantified flow. A link between a technology and cobalt asserts that the technology may require cobalt, not how much, from where, or when. Second, process-level mass balance is checked wherever a process has quantified inputs and outputs, with stock change included:

```text
sum(inputs) = sum(outputs) + change in stock          (per process, per period, per material)
```

Imbalances larger than the stated uncertainty indicate missing flows, unit errors or inconsistent boundaries, and are recorded rather than forced to close.

### 4.6 Indicator development

Indicators are defined individually (Section 7 and Table 4) and reported as a dashboard, following Pauliuk (2018). No composite sustainability score is constructed, because weighting material dependency against emissions or circularity would embed value judgements that the data cannot justify and would obscure trade-offs that planners need to see.

### 4.7 Data quality, uncertainty and validation

Each numerical value carries an observation status (reported, calculated, estimated, assumed or illustrative), as proposed in the draft data dictionary. Missing values are stored as NULL and never as zero; a recorded zero means that a source reports zero. Ranges are stored as minimum and maximum beside an adopted central value. Conflicting observations are retained as separate metric rows with their sources; one value is adopted for analysis and the reason recorded. Data quality is described using pedigree-type dimensions (reliability, completeness, temporal, geographic and technological correlation) adapted from Weidema and Wesnæs (1996), and uncertainty is handled at the descriptive level recommended by Laner et al. (2014) for descriptive MFA, using ranges and sensitivity cases rather than full probabilistic propagation. Scenario values are tagged and excluded from observed-data views by default. Validation criteria are set out in Section 9.5.

## 5. Proposed Database Framework

This section distinguishes three levels throughout: **implemented** (present in the live schema as audited on 8 December 2026), **proposed** (drafted in the Set 2 data dictionary but not approved) and **missing** (identified as necessary but not yet designed).

### 5.1 Original decarbonization architecture

The original architecture comprises ten core entities, implemented with singular table names: `asset_class`, `asset_type`, `lifecycle_stage`, `problem`, `solution_category`, `solution`, `technology`, `provider`, `use_case` and `abatement_profile`. They are connected by many-to-many junction tables such as `solution_problems`, `solution_technologies`, `solution_lifecycle_stages`, `technology_providers`, `technology_use_cases`, `asset_type_technologies`, `abatement_profile_technologies` and `abatement_profile_use_cases`, and by one-to-many foreign keys such as `asset_type.asset_class_id` and `solution.solution_category_id`. This structure answers the question "which technology addresses which problem for which asset, through which solution, offered by whom, with what abatement profile".

### 5.2 Resource-oriented architectural extension

The extension adds fourteen entities, with plural table names: `resource_categories`, `resources`, `material_requirements`, `energy_requirements`, `supply_chains`, `supply_chain_stages`, `resource_locations`, `urban_deployments`, `eol_pathways`, `recovery_methods`, `recovered_materials`, `resource_flows`, `resource_metrics` and `resource_sources` (Figure 5). Energy carriers such as electricity are represented as rows in `resources`, so that `energy_requirements` links a technology to an energy resource in the same way that `material_requirements` links it to a material.

![Figure 5. Original core and resource-oriented extension.](irm_figures/fig05_architecture.png)

*Figure 5. The ten-entity decarbonization core and the fourteen-entity resource extension in the implemented schema. Only selected relationships are shown. Source: schema_plain.sql, repository commit 037523e.*

Historical development is reconciled as follows. The schema began with 24 entity tables, gained 7 core junction tables (31 tables), then 5 more (36 tables, the state of a backup dated 4 December 2026), and then 11 relationship and 6 provenance junctions together with new columns (53 tables). The 36-to-53 step added quantity, unit and period columns and origin and destination foreign keys to `resource_flows`, value and subject columns to `resource_metrics`, and `lifecycle_stage_id` to requirement, end-of-life and supply-chain stage tables, and replaced `urban_deployments.technology_id` with the junction `urban_deployment_technologies`.

### 5.3 Entity classifications and relationships

The implemented schema has 53 tables: 24 entity tables and 29 junction tables, connected by 104 foreign-key constraints (Figure 6). Every entity table has a `bigint` identity primary key, a `uuid` column with a default of `gen_random_uuid()` and a uniqueness constraint, and a mandatory `name`. The identity key supports efficient joins; the UUID supports stable external reference and merging across database instances. Junction tables use composite primary keys of their two foreign keys, which prevents duplicate links.

![Figure 6. High-level entity relationship diagram.](irm_figures/fig06_erd_high_level.png)

*Figure 6. High-level entity relationship diagram of selected implemented tables. Junction tables are shown as labelled many-to-many relationships; columns are shown only for `resource_flows`. Source: author, from schema_plain.sql.*

Referential actions are consistently declared: all foreign keys cascade on update; 33 cascade on delete (typically from an entity to its own junction rows) and 71 restrict deletion (typically protecting referenced entities and sources). Four composite constraints enforce cross-table consistency. `resource_flows` references `material_requirements`, `energy_requirements` and `recovered_materials` through composite keys on (id, resource_id), so that a flow attached to a requirement must carry the same resource as the requirement. `recovered_materials` references the pair (eol_pathway_id, recovery_method_id) in `eol_pathway_recovery_methods`, so that a recovered material can only be attributed to a recovery method valid for its pathway. Supply-chain stages are unique by (supply_chain_id, stage_order), with `stage_order` constrained to be positive.

The architecture is normalised: classifications are separate tables, and many-to-many relationships are resolved through junctions rather than repeated columns. Relationship attributes are, however, almost absent: the only one implemented is `flow_direction` on `supply_chain_stage_resources`, constrained to input or output. Most junctions record only that two entities are related, not the nature, strength or evidence level of the relation.

### 5.4 Representation of material and energy flows

The implemented representation separates three kinds of statement:

1. **Requirement statements** (`material_requirements`, `energy_requirements`): a technology requires a resource at a lifecycle stage. In the implemented schema these rows have no quantity or unit, so they record dependency without magnitude.
2. **Flow statements** (`resource_flows`): a quantity of a resource moves between nodes over a period. Implemented columns include `quantity` (non-negative), `unit` (required when quantity is present), `period_start` and `period_end` (ordered), and origin and destination references to locations, supply-chain stages or urban deployments.
3. **Metric statements** (`resource_metrics`): a measured or reported value describes a subject, such as a resource, flow, technology or abatement profile, with `metric_value`, `unit` and period.

This separation is the key to the distinction between conceptual relationships and physical flows. Two weaknesses in the implemented version are significant. First, the origin and destination checks on `resource_flows` require at least one origin and at least one destination reference, are declared NOT VALID, and coexist with older undirected columns (`supply_chain_stage_id`, `urban_deployment_id`). A flow could therefore have ambiguous endpoints, which would break traversal and double-count in aggregation. Second, `resource_metrics` has ten optional subject foreign keys and no rule that exactly one is used, so a metric's subject can be ambiguous. Units are free text, so incompatible units cannot be detected by the database.

The Set 2 data dictionary proposes remedies that are not yet implemented: a `measurement_units` table with a `quantity_kind` classification and conversion factors, replacing free-text units with foreign keys; "exactly one" origin and destination rules (with an exception for losses and disposal); an "exactly one subject" rule for metrics; quantity, range, unit, basis and observation-status columns on requirement rows; and a `flow_type` (transfer, loss, recovery, disposal) and `material_status` (primary, secondary) on flows.

### 5.5 Supply-chain and geographical dependencies

Supply chains are implemented as ordered sequences of stages, each with a mandatory location (`supply_chain_stages.resource_location_id`) and optional lifecycle stage, with input and output resources recorded in `supply_chain_stage_resources`. Alternative routes are represented as separate supply chains. Geography is held in `resource_locations`, which in the implemented schema has only a name. Without a location type, a parent location or a country code, the database cannot distinguish Delhi from NCR from India, aggregate site-level data to countries, or compute concentration by country. The data dictionary proposes `location_type`, `parent_location_id` and `iso_country_code`. Concentration measures such as a country's share of global refining are proposed as metrics attached to a stage and location rather than as columns.

### 5.6 Recovery pathways and circularity

End-of-life is represented by `eol_pathways`, linked to technologies (`technology_eol_pathways`), deployments (`urban_deployment_eol_pathways`) and recovery methods (`eol_pathway_recovery_methods`). Recovered materials reference a resource and a valid pathway-method pair, and can be linked to subsequent flows through `recovered_material_input_flows`, which is how a recovered material re-enters manufacturing in the data. The implemented schema cannot yet distinguish repair from second life from recycling except by name, cannot record recovery yields or material grade, and cannot record how well established a pathway is. The data dictionary proposes `pathway_type`, a `method_type` vocabulary (mechanical, pyrometallurgical, hydrometallurgical, direct recycling), recovery yield with ranges, product form and grade, and an `evidence_level` (theoretical, technically feasible, demonstrated) on each technology-pathway link. That last attribute is how the database will separate technical recovery potential from observed performance.

### 5.7 Data provenance and relational integrity

Provenance is implemented through nine `*_sources` junctions linking `resource_sources` to requirements, flows, metrics, supply-chain stages, recovered materials, urban deployments and abatement profiles. This design allows one source to support many records and one record to cite several sources. However, `resource_sources` holds only a name, so it cannot yet store authors, year, DOI, URL, access date or licence, and the junctions cannot record the page or table supporting a particular record. The data dictionary proposes these fields. The implemented schema has no secondary indexes on foreign-key columns, no views, functions or triggers, and no rows. Indexing foreign keys is a scheduled step; it is not needed for correctness but will matter for join and traversal performance once data are loaded.

Naming is consistent within each layer (snake_case throughout; singular in the core, plural in the extension) but inconsistent across layers. Renaming would be cosmetic and is not recommended before the demonstration is complete.

### 5.8 Analytical capabilities

Because no views or queries exist yet, analytical capability is currently potential, not demonstrated. The structure supports three classes of query once populated:

- **Dependency queries** joining technologies, requirements and resources, optionally filtered by criticality framework, answer which technologies depend on which resources.
- **Path queries** using recursive common table expressions over `resource_flows` can follow a resource from a supply-chain stage through deployment to collection, recovery and re-entry into manufacturing. This requires the exactly-one origin and destination rule and explicit cycle detection, because closed loops are, by definition, cycles.
- **Coverage queries** identify records without sources, technologies without end-of-life pathways, or resources without recovery routes, which directly support the data-gap competency question.

These are relational queries with graph-like behaviour. Where the network becomes large or analysis requires graph algorithms such as centrality, data can be exported to dedicated graph or MFA tools, including ODYM's data format.

## 6. Electric Mobility as a Demonstration Case

### 6.1 Case selection and geographic context

Electric mobility is selected because it is a high-profile urban decarbonization intervention with well-documented and contested resource dependencies. India is the national context and Delhi-NCR the preferred urban reference context. Delhi is a megacity included in comparative metabolism studies (Kennedy et al., 2015), has had a dedicated electric vehicle policy since 2020, and notified its successor, the Delhi Electric Vehicles Policy, 2026, in the Delhi Gazette on 30 June 2026. The policy took effect on 1 July 2026 and remains in force until 31 March 2030 (Government of NCT of Delhi, 2026). National vehicle registration data are available through the VAHAN dashboard (Ministry of Road Transport and Highways, n.d.), grid emission factors through the Central Electricity Authority's CO2 Baseline Database (Central Electricity Authority [CEA], 2026), and battery waste and extended producer responsibility data through the CPCB portal (Central Pollution Control Board [CPCB], n.d.). Data availability at city level is uneven: registration data can be filtered by registering authority, but electricity supplied to Delhi comes from generation located largely outside it, and battery recycling capacity is located elsewhere in India. The case will therefore report each quantity at the level at which it is observed, and Delhi-specific, NCR-wide and national figures will be labelled as such.

Delhi-specific peer-reviewed evidence on electric mobility is concentrated on charging and grid integration rather than on materials. Sheppard et al. (2016) modelled cost-effective siting of charging infrastructure for Delhi, and Ghatikar et al. (2017) examined distribution grid impacts of battery electric vehicle adoption in a preliminary case study for Delhi. The one study found in the search that observes a battery stock in Delhi directly is a field survey of lead-acid batteries in e-rickshaws (Tirpude, 2020), discussed in Section 6.8. The relative absence of material and end-of-life evidence at city level is itself a finding of the search, and it is the gap that the framework is meant to make visible.

### 6.2 Critical material and component requirements

The material requirements of interest are lithium, cobalt, nickel, manganese, graphite, phosphorus and iron in cells; aluminium and copper in current collectors, casings, wiring and motors; steel in the vehicle body and pack housing; and neodymium, praseodymium and dysprosium in permanent-magnet motors where used. Requirements will be recorded per kWh of nominal pack capacity for battery materials, and per vehicle for body, motor and wiring materials, by chemistry variant (Table 2). Values will be taken from peer-reviewed inventories and from BatPaC where its assumptions are documented, with ranges retained.

*Table 2. Qualitative material dependency by battery chemistry and motor design (presence or absence only; quantities to be populated). Lead-acid is included for the 2/3-wheeler segment only and is not quantified in this study.*

| Material | LFP | NMC | NCA | Lead-acid (2/3W only) | Permanent-magnet motor | Induction motor |
|---|---|---|---|---|---|---|
| Lithium | Yes (cathode, electrolyte) | Yes | Yes | No | No | No |
| Iron, phosphorus | Yes (cathode) | No | No | No | Iron in steel | Iron in steel |
| Nickel | No | Yes | Yes | No | No | No |
| Cobalt | No | Yes | Yes | No | No | No |
| Manganese | No | Yes | No | No | No | No |
| Lead | No | No | No | Yes (grids, active material) | No | No |
| Antimony or calcium (grid alloy) | No | No | No | Yes (design-dependent) | No | No |
| Sulfuric acid (electrolyte) | No | No | No | Yes | No | No |
| Polypropylene (case) | No | No | No | Yes (typical) | No | No |
| Aluminium | Collector, casing | Collector, casing | Cathode dopant, collector, casing | No | Housing | Housing, rotor (in some designs) |
| Graphite | Anode (typical) | Anode (typical) | Anode (typical) | No | No | No |
| Copper | Collector, wiring | Collector, wiring | Collector, wiring | Minor (connectors) | Windings | Windings, rotor (in some designs) |
| Rare earths (Nd, Pr, Dy) | No | No | No | No | Yes | No |

*Source: author's synthesis of general battery and motor chemistry; to be verified and quantified from sources recorded in the database.*

The comparison of criticality lists already drafted for the project shows that LFP avoids three materials (cobalt, nickel, manganese) that are critical on the US and EU lists, while shifting dependence towards phosphate and iron, of which phosphate appears on all three lists and iron on none. This is presented here as a hypothesis-generating observation for SRQ4, not a finding.

### 6.3 Manufacturing and upstream supply systems

The upstream system includes extraction, refining to battery-grade chemicals, precursor and active-material production, cell manufacture, module and pack assembly, and vehicle assembly. The IEA reports high geographic concentration at the refining stage (IEA, 2026b), and the USGS reports production and reserves by country (USGS, 2026). For India, the relevant questions are the degree of import dependence at each stage and the extent to which domestic cell manufacturing changes it. Supply-chain stages will be recorded with country-level locations; concentration indices such as the Herfindahl-Hirschman Index (sum of squared national shares) will be computed only where a complete distribution of shares is available for the same material, stage and year.

### 6.4 Urban infrastructure and operational energy

Urban infrastructure includes public and private charging points, distribution network connections and transformer capacity, depots for fleets, maintenance facilities, and collection points for used batteries. Charging infrastructure is represented as technology of infrastructure type deployed in urban locations, with its own material requirements. Operational energy is recorded as kWh per vehicle-km, distinguishing energy at the battery from energy drawn at the wall, the difference being charging losses. Operational emissions are derived by multiplying energy at the wall by a grid emission factor for a stated year and geographic scope. Because Delhi's electricity is supplied from the northern regional grid and beyond, the choice between national, regional and contractual emission factors must be explicit, and the CEA database is the primary source for national and regional factors. Version 22.0 of the database, documented in a user guide dated August 2026, covers FY 2025-26, the reference year of this study. It reports a weighted average emission factor of 0.675 tCO2/MWh for the Indian grid, together with an operating margin of 0.963, a build margin of 0.446 and a combined margin of 0.705 tCO2/MWh (CEA, 2026). These are different quantities answering different questions: the weighted average describes the emissions intensity of electricity actually generated, while the margins are intended to describe the effect of an additional load or new capacity. The choice between them must be recorded with each derived value (Section 6.8, Example 2).

### 6.5 Degradation and end-of-life pathways

Battery capacity fades with use and calendar age. A pack retired from automotive use may be repaired, refurbished for further automotive use, repurposed for stationary storage, or sent for recycling. Electric vehicle batteries are commonly warranted for eight to ten years and are typically retired from traction use at about 80% of their original capacity (Casals et al., 2019). Second-life use can extend useful life, but its environmental benefit depends on what it displaces and on remaining capacity (Casals et al., 2019); the environmental benefit is linked to the degradation state of the cell materials (Canals Casals et al., 2017). Second life also faces technical, safety, testing and business-model barriers (Hossain et al., 2019), and the choice between second life and direct recycling is a decision that depends on the condition of the pack (Zhu et al., 2021). Tao et al. (2021) found that batteries with higher specific energy perform better in life-cycle terms during first use but offer smaller second-life benefits, that direct cathode recycling is the most effective recycling route, and that hydrometallurgical recycling gives limited benefits for high-performance lithium-ion batteries.

Recycling processes differ in what they recover (Harper et al., 2019; Gaines, 2018; Ciez & Whitacre, 2019). Pyrometallurgical processes smelt cells and recover cobalt, nickel and copper in an alloy, typically losing lithium, aluminium and manganese to slag unless further processed. Hydrometallurgical processes leach active materials and can recover lithium as well as transition metals, at the cost of reagent use and wastewater. Direct recycling aims to recover cathode material while preserving its structure, avoiding the energy of re-synthesis; it is less mature and sensitive to feedstock consistency. Ciez and Whitacre (2019) compared pyrometallurgical, hydrometallurgical and direct cathode recycling for NMC622, NCA and LFP cells. They found that pyrometallurgical and hydrometallurgical recycling did not significantly reduce life-cycle greenhouse gas emissions, whereas direct cathode recycling had the potential to reduce emissions and to be economically competitive. Mayyas et al. (2019) review the challenges for recycling in the automotive battery supply chain.

India-specific evidence on recycling is mostly recent and mostly qualitative or techno-economic. Deshwal et al. (2022) analysed the economics of lithium-ion battery recycling in India. Bhuyan et al. (2022) evaluated the lithium-ion battery recycling industry in an emerging economy through a multi-stakeholder, multi-criteria decision-making approach. Kala and Mishra (2021) reviewed opportunities and challenges for battery recycling in India, and Kumar et al. (2025) reviewed metal recovery technologies, their sustainability and the challenges of deploying them in India. None of these studies reports observed city-level flows of retired traction batteries. The database can therefore hold recycling routes and their reported yields, but the quantities of Delhi batteries entering each route are, for now, a known unknown.

Lead-acid batteries, included as a bounded variant for the 2/3-wheeler segment, follow a separate and older end-of-life system. In Delhi and the National Capital Region, a deposit-refund arrangement gives consumers a discount on a new battery when they return a used one to the retailer. Gupt (2015) found that this instrument works well at bringing used batteries back, but that organised recycling remains limited, because retailers often sell used batteries to informal scrap dealers and unregistered smelters, who pay more and impose lower storage costs and taxes. Gupt and Sahay (2015) evaluated alternative extended producer responsibility and deposit-refund designs for used lead-acid batteries in India and found the most effective option to be one that brought informal collectors into the formal system while excluding informal smelters. The Battery Waste Management Rules, 2022 apply to all battery chemistries, including lead-acid. For e-rickshaws in Delhi, battery replacement is also an economic variable: in a life-cycle cost analysis, e-rickshaws with lithium-ion batteries gave better profits over a standard nine-year life than those with lead-acid batteries (Das & Nezamuddin, 2026). For the database, these sources justify two `eol_pathways` rows for lead-acid, formal and informal, linked to a secondary-lead smelting `recovery_methods` row. Their health and pollution consequences are real but lie outside the bounded scope chosen for this chemistry.

In India, the Battery Waste Management Rules, 2022 establish extended producer responsibility for batteries, including electric vehicle batteries, with collection and recycling obligations and minimum use of domestically recycled materials in new batteries from FY 2027-28 (Ministry of Environment, Forest and Climate Change, 2022; Press Information Bureau, 2025a). A NITI Aayog report recommends chemistry-wise disclosure of metal composition and purity standards for recycled materials (NITI Aayog, 2026). An incentive scheme for critical mineral recycling, part of the National Critical Mineral Mission, was approved in September 2025 (Press Information Bureau, 2025b). The EU Batteries Regulation sets recycling efficiency, material recovery and recycled content requirements and introduces a battery passport (European Parliament & Council of the European Union, 2023). It is used here as comparative evidence of what traceability requirements look like, not as law applicable to India.

### 6.6 Secondary materials and circular supply webs

Dunn et al. (2021), in a dynamic global MFA, estimated that under idealised conditions retired batteries could supply 60% of cobalt, 53% of lithium, 57% of manganese and 53% of nickel demand in 2040, while emphasising that regional recycling and manufacturing infrastructure must be developed for this potential to be realised. Baars et al. (2021) modelled cobalt flows in electric vehicle batteries in Europe and found that circular economy strategies reduce reliance on primary cobalt, with new battery technologies offering the most promising route. These estimates are scenario results, not observations, and are recorded as such. For Delhi-NCR, the question is narrower: which recovery pathways exist for batteries retired in the city, where they are located, and which recovered materials can re-enter battery manufacturing as battery-grade inputs rather than lower-grade products. The database will represent this by linking urban deployments to end-of-life pathways, pathways to recovery methods, methods to recovered materials with grade, and recovered materials to subsequent flows.

### 6.7 Proposed scenario analysis

Scenarios are proposed as structured comparisons, each holding all other variables constant, and will be implemented only where evidence allows:

1. **Linear versus circular supply.** All end-of-life batteries landfilled or stockpiled versus collection and recycling at reported rates.
2. **Virgin versus secondary inputs.** Cathode materials from primary sources versus a stated recycled-content share.
3. **Chemistry.** LFP versus NMC packs of equal nominal capacity.
4. **Electricity mix.** Current national or regional grid factor versus a stated future or low-carbon mix.
5. **Recovery route.** Direct recycling at retirement versus second-life use followed by recycling.
6. **Supply concentration.** A concentrated reference supply chain versus a diversified alternative.

These scenarios are illustrative of the framework's use. They are not a generic comparison of combustion and electric vehicles, nor a study of consumer adoption.

### 6.8 Worked examples: recording real instances of decarbonization

The framework is meant to hold evidence, not to generate it. This section therefore shows, with real and sourced instances from India and Delhi, how evidence would be recorded in the database, what each record would and would not license, and where the implemented schema is not yet able to hold the evidence faithfully. The numbers below are quoted from their sources for illustration. They are not results of this study, they have not been entered into the database, and no conclusion about Delhi's resource metabolism is drawn from them. Table names refer to the implemented 53-table schema; columns marked "proposed" belong to the Set 2 data dictionary or to the segments-and-projections design, neither of which has been applied.

*Table 3. Worked examples: real instances and how the framework records them.*

| No. | Real instance | Source | Value as reported | Where it is recorded | Status label (proposed) | What it demonstrates |
|---|---|---|---|---|---|---|
| 1 | Electric-only new two-wheeler registrations in Delhi from 1 April 2028; all new intra-state DTC and Transport Department buses electric | Delhi EV Policy 2026, cl. 8.2.1 and 8.6.2 | Policy targets (100% of new registrations in the stated class) | `use_case` (2/3-wheelers; public transport); proposed `scenarios` (type `policy_target`) and `use_case_projections` (variable `sales_share`) | `projected` | Separating a target from an observed outcome |
| 2 | National grid CO2 emission factor for FY 2025-26 | CEA CO2 Baseline Database v22.0 | 0.675 tCO2/MWh (weighted average); OM 0.963, BM 0.446, CM 0.705 | `resource_metrics` against the electricity `resources` row, with `resource_metric_sources` | `reported` | Factor choice changes derived operational emissions by up to about 43% |
| 3 | Global warming potential of NMC811 and LFP batteries in India | Rathore et al. (2026) | 9.31 and 4.44 kg CO2-eq per kg of battery | `resource_metrics` against two `technology` variant rows | `reported` | Storing values in their native functional unit; why conversion to kWh needs its own sourced factor |
| 4 | Lead-acid batteries in Delhi e-rickshaws | Tirpude (2020) | Field survey, October 2019, North-West Delhi: 50 operators, 20 charging-station operators, 40 battery vendors | `technology` (lead-acid traction battery) linked to the 2/3-wheeler `use_case`; source on the Delhi `urban_deployments` row | `reported` (sample only) | A real battery stock outside LFP and NMC; added as a bounded third variant |
| 5 | Segment and state dependence of the life-cycle benefit of electrification | Peshin et al. (2022) | Direction of effect by segment and state | `resource_metrics` with proposed `location_id` and `system_boundary` | `reported` | Why metrics must carry geography and segment |
| 6 | Battery EPR, recycled-content obligation and recycling incentive | BWMR 2022; PIB (2025a, 2025b); Delhi EV Policy 2026, cl. 7.1 | Recycled-content obligation from FY 2027-28; Rs 1,500 crore scheme, FY 2025-26 to FY 2030-31, 20% capital subsidy | `eol_pathways`, `urban_deployment_eol_pathways`, `recovery_methods`; sources via `urban_deployment_sources` | `reported` (instrument) | Policy instruments have no table of their own |

*Source: author, from the sources cited in the table. Values are quoted for illustration and have not been entered into the database.*

**Example 1. A municipal policy target recorded as a projection, not an observation.** The Delhi Electric Vehicles Policy, 2026 provides that, from 1 April 2028, only electric two-wheelers will be newly registered in Delhi (cl. 8.2.1). It requires all new intra-state buses procured by DTC and the Transport Department to be electric (cl. 8.6.2), sets a staged electrification requirement for school buses reaching 30% by 31 March 2030 (cl. 8.4.1), and requires each vehicle dealer to provide at least one public charging station (cl. 6.2) (Government of NCT of Delhi, 2026). These are real instruments of urban decarbonization, but they are commitments about the future, not measurements. In the proposed design, the two-wheeler provision would become a `scenarios` row of type `policy_target` named after the policy, and a `use_case_projections` row for the 2/3-wheeler use case with `projection_variable` = `sales_share`, the Delhi `resource_locations` row, the projection year in which the provision first applies in full, and a value of 100% for the electric share of new registrations. The row would carry `observation_status` = `projected`, and its source would be the gazette notification. The historical registration series from VAHAN for 2015 to 2025 would sit beside it with status `reported`. The comparison that matters analytically, between what was targeted and what happened, is only possible if the two are never stored in the same column without a label. The implemented schema has no place for the projection at all: it can record that the 2/3-wheeler use case exists in Delhi, but not the target. This is the gap the proposed projections table closes.

Two further points show the limits of the example. The staged school-bus percentages are tied to dates in the policy text that should be entered clause by clause, not inferred. And the dealer charging-station requirement describes infrastructure that should exist, not infrastructure that does; it can populate a `policy_target` projection of `charging_points`, but an observed count requires a separate source.

**Example 2. Operational emissions from a sourced grid factor.** Operational emissions are derived as

E_op = e_wall × EF,

where e_wall is the electricity drawn at the wall per vehicle-km (kWh/vkm) and EF is the grid emission factor (kg CO2/kWh, numerically equal to tCO2/MWh). The CEA CO2 Baseline Database, version 22.0, gives four candidate values of EF for FY 2025-26 (CEA, 2026). Holding e_wall fixed, the choice of factor alone changes the result. Relative to the weighted average of 0.675 tCO2/MWh, the combined margin (0.705) gives a result about 4.4% higher, the operating margin (0.963) about 42.7% higher, and the build margin (0.446) about 33.9% lower. These percentages are arithmetic on the reported factors, not findings about any vehicle. No value of e_wall is given here, because the chapter has not yet sourced one for any Delhi segment; supplying an invented one would produce a number that looks like a result and is not.

In the database, the national factor would be one `resource_metrics` row against the electricity `resources` row, with `metric_value` 0.675, `unit` "tCO2/MWh", `period_start` 1 April 2025 and `period_end` 31 March 2026, and a link through `resource_metric_sources` to the CEA user guide. Three weaknesses of the implemented schema appear immediately. The unit is free text, so "tCO2/MWh" and "kg CO2/kWh" would not be recognised as the same quantity; the proposed `measurement_units` table addresses this. There is no column for geographic scope, so "national grid" would have to be written into the row's name; the proposed `location_id` on `resource_metrics` addresses this. And there is no column to say which of the four factor types the row holds; until one exists, the type must be part of the name and the analyst must not mix them in one query. Whether the CEA factor includes transmission and distribution losses should be confirmed from the user guide before any derived value is computed, because energy at the wall and energy generated differ by those losses.

**Example 3. A chemistry comparison in its native functional unit.** Rathore et al. (2026) report a global warming potential of 9.31 kg CO2-eq per kg of battery for NMC811 and 4.44 kg CO2-eq per kg for LFP in the Indian context. The NMC811 value is about 2.1 times the LFP value per kg. That ratio cannot be carried over to the study's functional unit, kg CO2-eq per kWh of capacity, because NMC811 stores more energy per kg than LFP: the per-kWh gap is smaller than the per-kg gap by the ratio of the two chemistries' specific energies, and those specific energies are not reported in the study's abstract. The database therefore stores each value exactly as reported, in `resource_metrics` against a `technology` variant row for each chemistry (LFP and NMC811, in line with the decision to model chemistries as separate variants), with the impact method (ReCiPe 2016) and the boundary recorded with the source. A conversion to per-kWh values would be a separate `calculated` row, linked both to this source and to the source of the specific-energy figure used. The example also shows why the choice of NMC variant matters: an NMC111 or NMC622 value would not be interchangeable with this NMC811 value.

**Example 4. A real battery stock that widened the chemistry scope.** Tirpude (2020) surveyed e-rickshaw operators, charging-station operators and battery vendors in North-West Delhi in October 2019 and identified constant-current chargers as the main cause of short battery life in the lead-acid batteries used by e-rickshaws. This is a real instance from the city, inside the historical study period, and it exposes a scope decision. The project models LFP and NMC chemistries; a material inventory of Delhi's 2/3-wheeler segment that included only those two chemistries would omit a battery stock that the city's own field evidence shows to be in use. The example can be recorded honestly in the implemented schema: a `technology` row for the lead-acid traction battery, linked through `technology_use_cases` to the 2/3-wheeler `use_case`, and the survey attached as a source to the Delhi `urban_deployments` row. What cannot be recorded from this source is the size of the stock: a purposive sample of 50 operators says nothing about how many e-rickshaws or batteries there are. The status label must therefore apply to the sample counts only. The broader point, that lead-acid batteries may be a material part of Delhi's 2/3-wheeler segment, led to a scope decision in December 2026: lead-acid is now a bounded third variant for that segment only. Bench testing of an e-rickshaw valve-regulated lead-acid pack under a severe duty profile showed gradual ageing followed by an abrupt collapse in running time after about 164 cycles (Mayavan et al., 2026). This supports treating lead-acid packs in this segment as short-lived, which matters for any later estimate of retirements, but a laboratory cycle count is not a field lifetime and must not be entered as one. In the database, lead-acid is recorded with its material set (Table 2), its two end-of-life pathways (Section 6.5) and its sources, with no life-cycle emission values. The example therefore shows the framework absorbing a scope change through new rows, not new tables.

**Example 5. Segment and state dependence.** Peshin et al. (2022) found that in most Indian states four-wheeled battery electric vehicles had higher life-cycle greenhouse gas and SO2 emissions than the other vehicle options assessed, while electrified buses and three-wheelers were the best greenhouse gas strategy in many states but the worst for SO2. The finding is a direct argument for the segment structure the project adopted in December 2026 (passenger four-wheelers, 2/3-wheelers and public transport). It also shows that an emissions metric without a state, a segment and a pollutant is uninterpretable. In the implemented schema, a state-level value could be attached to a technology, but the state could only be written into the row's name. With the proposed `location_id` and `system_boundary` on `resource_metrics`, each state-level result becomes a separate, queryable row.

**Example 6. Policy instruments acting on end-of-life pathways.** India's Battery Waste Management Rules, 2022 establish extended producer responsibility for batteries, including electric vehicle batteries, with an obligation to use domestically recycled materials in new batteries from FY 2027-28 (Ministry of Environment, Forest and Climate Change, 2022; Press Information Bureau, 2025a). An incentive scheme of Rs 1,500 crore for critical mineral recycling, running from FY 2025-26 to FY 2030-31 and offering a 20% capital expenditure subsidy, was approved in September 2025 (Press Information Bureau, 2025b). At the city level, the Delhi policy requires compliance with the national rules, provides for battery collection centres under the Delhi Pollution Control Committee through public-private partnership, and requires battery traceability through unique identifiers (Government of NCT of Delhi, 2026, cl. 7.1). In the implemented schema, the collection route can be recorded as an `eol_pathways` row ("collection at DPCC-designated centres, then authorised recycler") linked to Delhi deployments through `urban_deployment_eol_pathways`, and to `recovery_methods` through `eol_pathway_recovery_methods`. The instruments themselves have nowhere to go. There is no table for policy instruments, `eol_pathways` has no source junction, and traceability identifiers have no counterpart. The sources can be attached only indirectly, through `urban_deployment_sources`. Wang et al. (2026) show for China that the design of an EPR scheme can change formal recycling volumes substantially, which means that the instrument is an explanatory variable, not background. Whether to add a policy-instrument entity is a design question for a later set; it is noted here rather than resolved, to keep the chapter within the database's present scope.

**What the examples show together.** Each real instance could be named and sourced in the implemented schema, but only a minority could be stored with its quantity, unit, geography and status in a form that a query could use. The gaps are consistent: free-text units, no geographic scope on metrics, no status label, no scenario or projection dimension, no source junction on end-of-life pathways, and no policy-instrument entity. The first four are addressed by the proposals in Section 9.2; the last two are open. The examples therefore support the claim that the schema is the right shape for the problem, and show specifically what it lacks; they do not support any claim about the resource performance of electric mobility in Delhi.

## 7. Proposed Analytical Applications

All applications in this section are proposed. None has been run.

### 7.1 Resource dependency assessment

Dependency assessment identifies which technologies depend on which resources, and how intensively. Qualitatively, it is a join of technologies, requirements and resources; quantitatively, it uses material intensities per functional unit. Each resource can be tagged with its status under each criticality framework, enabling comparison across frameworks without merging them.

### 7.2 Supply-chain vulnerability

Vulnerability indicators include import dependence, geographic and processing concentration, the number of alternative supply routes recorded, and substitution potential (for example, the availability of LFP as an alternative to nickel-based chemistries). Concentration is computed per stage, because concentration at refining may be high even where mining is diverse.

### 7.3 Material and energy flow assessment

Where flows are quantified, the database supports per-process mass balance checks, identification of loss points, and the separation of material and energy flows. Results are reported per material and per functional unit, never summed across materials.

### 7.4 Circularity and recovery analysis

Circularity is assessed with separate indicators (Table 4): collection rate, recycling process efficiency, element-specific recovery yield, recycled content and secondary material substitution. The analysis records whether each recovery pathway is theoretical, technically feasible or demonstrated, and whether recovered material is battery-grade.

*Table 4. Proposed indicator matrix (abbreviated; full definitions in irm_research_alignment.md).*

| Dimension | Indicator | Definition and formula | Unit | Required data and source type | Limitations |
|---|---|---|---|---|---|
| Material | Material intensity | Mass of material m per functional unit: M_m / FU | kg/kWh; kg/vehicle | Pack inventories, BatPaC, peer-reviewed LCIs | Chemistry and design specific; vintage matters |
| Material | Virgin material demand | Sum over technologies of deployment x intensity x (1 - recycled content) | t/yr | Registrations, intensities, recycled-content data | Requires deployment data; scenario-dependent |
| Material | In-use stock | Sum of material in vehicles in use at time t | t | Fleet by vintage and chemistry | Fleet chemistry mix rarely reported in India |
| Supply chain | Import dependence | Net imports / apparent consumption, per material and stage | % | Trade and production statistics | Trade codes may not match battery-grade products |
| Supply chain | Concentration (HHI) | Sum over countries of (share_i x 100)^2, per material, stage, year | index 0-10,000 | Country production or refining shares (USGS, IEA) | Requires complete distribution; ignores company ownership |
| Supply chain | Criticality agreement | Number of frameworks listing material m | count (0-3) | USGS, EU, India lists | Lists differ in method and date |
| Energy | Operational energy intensity | Energy at wall / vehicle-km | kWh/vkm | Test-cycle and real-world data | Test-cycle bias; climate effects |
| Energy | Operational GHG | Energy at wall x grid emission factor | g CO2e/vkm | CEA factors | Average versus marginal factors |
| Energy | Embodied GHG | Production emissions / lifetime vkm | g CO2e/vkm | LCA literature, GREET | Boundary and allocation dependent; not ISO-compliant here |
| Energy | Avoided emissions | Counterfactual emissions - BEV emissions, same FU and scope | g CO2e/vkm | Explicit counterfactual vehicle | Meaningless without stated counterfactual |
| Circularity | Collection rate | Batteries collected / batteries reaching end of life | % | EPR portal, retirement estimates | End-of-life volumes are modelled, not observed |
| Circularity | Recycling process efficiency | Mass of output fractions / mass of input batteries | % | Recycler or regulatory data | Mass-based; hides element losses |
| Circularity | Recovery yield (element) | Mass of element recovered / mass of element in feed | % | Process studies | Varies by process and chemistry |
| Circularity | Recycled content | Recycled mass of m in new product / total m in product | % | Producer declarations | Pre- versus post-consumer scrap must be separated |
| Circularity | Lifetime extension | Additional service years from repair or second life | years | Second-life studies | Depends on displaced alternative |

Recycling rate, recovery yield, recycled content and circular material use are defined separately because they measure different things. A collection rate refers to products; a recycling process efficiency to the mass output of a process; a recovery yield to a specific element; recycled content to the composition of a new product; and a circular material use rate to secondary material as a share of total material use in an economy. Multiplying collection rate by recovery yield gives an end-of-life recovery rate for an element only when both refer to the same population, period and boundary.

**Preventing double counting.** Recovered material passing through successive processes (for example, black mass to mixed hydroxide to precursor) is counted once, at the point where it re-enters product manufacture. Intermediate flows are recorded but tagged so that aggregation queries count only flows whose destination is a manufacturing stage.

### 7.5 Integration with emissions-abatement assessment

Abatement profiles from the original architecture are retained. The proposed approach stores abatement values as metrics linked to `abatement_profile`, with the counterfactual, emission scope (tailpipe, well-to-wheel or life cycle) and boundary recorded, as the data dictionary proposes. Queries can then identify technologies for which emissions reduction and established recovery pathways coincide, and those for which abatement is high but recovery pathways are absent.

### 7.6 Database-supported urban infrastructure planning

For planners, the anticipated use is not optimisation but structured inquiry: which deployments in a city depend on which external resources; which end-of-life flows they will generate and when; and where local collection or recovery capacity is missing. Competency questions (Section 9.5) express these uses as testable queries.

## 8. Discussion

### 8.1 Theoretical implications

The framework operationalises a claim from urban metabolism, that cities depend on hinterlands and global resource webs (Kennedy et al., 2007), at the resolution of specific decarbonization technologies. It suggests that decarbonization changes the composition of urban metabolism rather than removing it, and that a city's dependence on external systems should be assessed per technology and per material. Whether this proves analytically useful is an empirical question for the demonstration.

### 8.2 Methodological contributions

The anticipated methodological contributions are: (i) a relational structure that links an intervention-oriented decarbonization inventory to a process-and-flow representation; (ii) an explicit separation of requirement, flow and metric statements, preventing conceptual links from being read as quantified flows; (iii) provenance at the level of individual records; (iv) an evidence-level grading of recovery pathways; and (v) a competency-question validation protocol. Each is a design proposal until tested.

### 8.3 Potential applications

Beyond electric mobility, the same structure could represent other urban decarbonization technologies with resource dependencies, such as rooftop solar photovoltaics, stationary storage, heat pumps or electric buses. The generalisability claim rests on the technology and resource entities being domain-neutral, which they are in the implemented schema.

### 8.4 Policy and planning implications

Three tentative implications follow from the framework rather than from data. First, municipal EV policies could be read alongside national battery EPR and recycling incentives as parts of one system. Second, chemistry choices in fleet procurement have resource-dependency consequences that are not visible in emission metrics. Third, within an Avoid-Shift-Improve framing, the material intensity of mobility provision per passenger-km is lower for well-used shared and public transport than for private cars, which suggests that resource-resilience goals support, rather than compete with, shift policies (Banister, 2008; Jaramillo et al., 2022). These are hypotheses for later evaluation.

### 8.5 Comparison with existing frameworks

*Table 5. IRM compared with selected industrial ecology information systems.*

| Feature | IEDC data model (Pauliuk et al., 2019) | ODYM (Pauliuk & Heeren, 2020) | IRM (current and proposed) |
|---|---|---|---|
| Primary purpose | Store and exchange IE datasets of all kinds | Dynamic MFA modelling | Link decarbonization technologies to resource dependencies for urban planning |
| Implementation | Relational database with UI, open source | Python framework, standardised data files | PostgreSQL schema, 53 tables, unpopulated |
| Core objects | Processes, products, stocks, flows, coefficients | Systems, processes, stocks, flows, parameters | Technologies, problems, solutions, resources, requirements, stages, deployments, flows, pathways |
| Dynamic stocks and lifetimes | Stores data for them | Full support | Not supported; proposed as future work |
| Mass balance | Depends on dataset | Enforced in model | Proposed as validation query |
| Decarbonization context (problem, solution, abatement) | Not specific | Not specific | Native |
| Provenance | Dataset level | Dataset level | Record level via junctions (citation fields proposed) |
| Maturity | Published prototype | Published, used in studies | Pre-empirical |

IRM is not a substitute for either system. It is narrower in its process ontology and lacks dynamic modelling, but it is organised around the questions urban decarbonization planning asks. Interoperability, for example exporting flows in an ODYM-compatible structure or aligning classification terms with the IEDC, is a desirable extension.

### 8.6 Limitations and unresolved methodological questions

The principal limitations are: the database is unpopulated, so no claim about its analytical usefulness is yet supported; city-level data on fleet chemistry, battery retirement and recovery are sparse in India; requirement rows have no quantities in the implemented schema; units are free text; flows can have ambiguous endpoints; locations lack hierarchy; there is no scenario dimension or uncertainty representation beyond what is proposed; the database cannot perform dynamic stock modelling; and emissions indicators are compiled from external LCAs with heterogeneous boundaries and cannot be treated as an internally consistent LCA. Unresolved questions are listed in irm_research_gaps.md.

### 8.7 Threats to validity

Because the chapter proposes a framework and a method rather than reporting an empirical result, the relevant question is not whether a finding is valid but whether the framework, once populated, would support valid inferences, and whether the claims made here about the framework are warranted. The threats below are organised under the four conventional headings of construct, internal, external and conclusion validity, followed by threats specific to the data and to the review. Each threat is paired with the mitigation the design adopts and with what remains unmitigated. Table 6 summarises them.

*Table 6. Threats to validity and their treatment.*

| Type | Threat | Mitigation in the design | Residual risk |
|---|---|---|---|
| Construct | "Resource dependency" and "circularity" measured by proxies that do not capture them | Separate indicators, no composite score; definitions fixed in the alignment document | Indicators may still be read as a single verdict |
| Construct | Conflating collection, recovery yield, recycled content and substitution | Separate indicator per quantity; separate rows | Sources often report one under another's name |
| Construct | Treating policy targets as outcomes | Proposed `observation_status` = `projected`; scenario type `policy_target` | Not implemented; relies on discipline until Set 2 is applied |
| Internal | Combining values with different boundaries, functional units or years | Native units stored; conversions as separate `calculated` rows; boundary recorded | Free-text units and no boundary column in the implemented schema |
| Internal | Double counting in flow networks | Proposed exactly-one origin and destination; mass-balance checks per process | Unbalanced systems are possible where data are partial |
| Internal | Selection of convenient sources | Screening log; source tiers; registry | One screener; top-25 screening |
| External | Generalising from national to city level | Each quantity reported at the level observed | Delhi-specific material data are scarce |
| External | Chemistry scope omitted a stock in use (lead-acid in 3W) | Lead-acid added as a bounded, qualitative variant for 2/3W | Lead-acid share of the fleet unknown; no lead-acid LCA |
| External | Transfer of results from other countries (China, EU, UK) | Labelled as comparative evidence | Analogies may not hold in India's market structure |
| Conclusion | Small number of cases and no statistical test | Claims limited to demonstration of capability | Usefulness of the framework remains unproven |
| Conclusion | Scenario differences read as predictions | Scenarios as structured comparisons with stated assumptions | Readers may still read them as forecasts |
| Data | Missing data in Indian official series | Gaps recorded as gaps; no imputation without a status label | Key quantities (retirements, chemistry mix) may stay unknown |
| Data | Informal recycling and second-hand flows invisible in official data | Stated as a limitation | Observed recovery may overstate the formal share or understate total recovery |
| Review | Search limited to one database and English | Official documents retrieved directly; log published | Relevant regional or non-English work may be missed |

**Construct validity.** The framework's central constructs, resource dependency, supply concentration and circularity, are not directly observable. They are represented by indicators: material intensity per kWh, country shares at each supply-chain stage, the Herfindahl-Hirschman Index where a complete share distribution is available, collection rates, recovery yields and recycled content. The threat is that these indicators measure something narrower than the construct. A low HHI at the mining stage, for example, does not imply low dependency if refining is concentrated (Sun et al., 2019). A high recovery yield in a process says nothing about how many retired batteries reach that process. The design mitigates this in three ways: it refuses a composite score (Pauliuk, 2018), it reports each indicator for a stated stage and material, and it keeps collection, recovery, recycled content and substitution as separate quantities. The residual risk is interpretive: a dashboard can still be read as a verdict, and the chapter cannot control how its outputs are used.

A second construct threat concerns what counts as "decarbonization". The chapter treats electrification as one intervention within Avoid-Shift-Improve and uses emissions abatement as one dimension among several. Where a source reports only greenhouse gases, the database cannot say anything about the co-pollutant trade-offs that Peshin et al. (2022) show to be material in India, and the absence of a value must not be read as the absence of an effect.

A third construct threat is the treatment of policy provisions as evidence. A policy clause is evidence that a commitment exists. It is not evidence that the commitment was met. Example 1 in Section 6.8 shows how the proposed `policy_target` scenario type keeps these apart. Until the proposal is applied, the separation depends on naming conventions, which are fragile.

**Internal validity.** For a database, internal validity concerns whether the relationships it reports between entities follow from the data rather than from artefacts of how the data were combined. The largest threat is the combination of values that are not commensurable: different functional units (per kg, per kWh, per vehicle, per vehicle-km), different system boundaries (cradle-to-gate, cradle-to-grave, well-to-wheel), different impact methods, different years and different geographies. The worked examples show that this threat is not hypothetical: two of the six real instances could not be stored in the implemented schema without writing unit or geography into a name. The mitigation is to store every value in its native unit and boundary, to perform conversions only as separate `calculated` rows that cite both the original value and the conversion factor, and to exclude `illustrative` rows from analytical views by default. These mitigations are proposed, not implemented.

A second internal threat is double counting in flow networks. Because the implemented `resource_flows` table allows several optional origin and destination columns, one flow can appear to connect two origins, and the same physical quantity can be counted twice when flows are summed. The proposed exactly-one origin and exactly-one destination constraints remove the structural cause. Partial data can still produce systems that do not balance; mass-balance checks at each process would make such imbalances visible but cannot correct them.

A third internal threat is source selection. If sources are chosen because they support the framework, the framework's apparent coherence is an artefact. The screening log (Section 4.2) records every screened record and the reason for its inclusion or exclusion, which allows a reader to audit the selection. It does not remove the risk, because screening was done by one reviewer and covered only the top-ranked records.

**External validity.** External validity concerns whether the framework, and any results it later produces, transfer beyond the case. Three threats stand out. First, much of the quantitative literature on battery material flows is national and concerns China, Europe, the United Kingdom or the United States (Liu et al., 2021; Kamran et al., 2021; Shafique et al., 2022; Baars et al., 2021). Transferring their parameters to Delhi assumes similar vehicle use, lifetimes, chemistries and recycling markets, which is unlikely. These studies are therefore used as methodological precedents and comparative evidence, not as parameter sources for Delhi without explicit labelling.

Second, the chosen chemistry scope (LFP and NMC) fits the passenger four-wheeler segment better than the 2/3-wheeler segment, where lead-acid batteries are documented in Delhi's e-rickshaws (Tirpude, 2020) and assessed in Indian two-wheeler studies (Gupta et al., 2024). Any material inventory of the 2/3-wheeler segment built only on LFP and NMC would have been incomplete. The design therefore adds lead-acid as a bounded third variant for that segment, recorded qualitatively. Two residual threats remain. The share of lead-acid in Delhi's 2/3-wheeler fleet is unknown, because registration data do not record battery chemistry; and the exclusion of lead-acid life-cycle and health impacts means that any comparison across chemistries in this segment is incomplete on the environmental side.

Third, Delhi is not a typical Indian city. It is a megacity with its own electric vehicle policy, a large public bus operator and a dense charging network, and its electricity is supplied largely from outside its boundary. Results for Delhi would not transfer directly to smaller cities. The framework itself, however, is designed to be city-agnostic: the location hierarchy proposed in Set 2 allows the same structure to hold another city's data.

**Conclusion validity.** The chapter draws no statistical conclusions, so the usual threats to statistical conclusion validity (low power, violated assumptions) do not apply in their standard form. The analogous threat is over-generalisation from a small number of worked examples. Six instances are enough to show that the framework can represent real evidence and to show where it cannot; they are not enough to show that the framework improves decisions. The claim made in this chapter is accordingly limited to representational adequacy and traceability. A claim about usefulness would need a populated database, a set of analytical queries run against it, and some form of comparison with how the same questions are answered without it (Section 9.5).

Scenario comparisons carry a related threat. A scenario is a structured comparison under stated assumptions; when the difference between two scenarios is reported as a number, it is easily read as a forecast. The design records scenario type and assumptions with each projected value, but it cannot prevent misreading.

**Data validity and reliability.** Several quantities that the framework needs are not available in Indian official statistics at the required resolution. These include the chemistry mix of the vehicle fleet by segment, observed retirements of traction batteries, the share of retired batteries reaching formal recyclers, and the recovery yields achieved by Indian recyclers in practice. The CPCB EPR portal and the VAHAN dashboard provide some of the inputs, but not these. Informal collection, repair and recycling, where they occur, fall outside formal EPR reporting, so any observed recovery figure will describe only the formal system. The extent of informal activity for traction batteries in Delhi was not established by any source screened for this chapter. The framework's response is to record gaps as gaps, to label every estimate with its status, and to refuse imputation that is not labelled. This protects validity at the cost of completeness: some analyses will not be possible for the reference year.

Reliability is threatened by the dynamic character of the sources. Official dashboards are revised; the CEA database is reissued annually with new factors; OpenAlex counts change as records are added. Each value is therefore stored with its retrieval date or version, and the screening log records its search date. A second analyst re-running the work later should expect some values to differ and should be able to see why.

**Threats arising from the review.** The literature base combines a purposive core, verified against Crossref, with a structured search in a single open database. OpenAlex's coverage of Indian journals and government publications is incomplete, the search used English-language strings only, and only the 25 highest-ranked records per string were screened. For the two broadest strings, on criticality (1,257 hits) and on recycling routes (1,435 hits), this is a small fraction, and those themes are anchored on official lists and route-level LCAs rather than on a sweep of the literature. Some relevant records were set aside because only their titles had been read; they are flagged in the log as candidates for the next version, and none of their findings is cited.

**What this chapter cannot conclude.** On the evidence presented, the chapter cannot conclude that electric mobility in Delhi increases or decreases dependence on any critical material; that any chemistry is preferable for any segment; that Delhi's batteries will reach any particular recovery pathway; that the Delhi policy targets will be met; or that the database, once populated, will change a planning decision. It can conclude that the implemented schema has the right overall structure to link urban deployments to materials, energy, supply-chain stages, end-of-life pathways and sources; that it cannot yet hold quantities with their units, geography and status; and that a specific, bounded set of changes would allow it to do so.

## 9. Research Development and Validation

### 9.1 Current implementation status

As of 12 December 2026, the verified state is:

- **Implemented:** 53 tables (24 entities, 29 junctions), 104 foreign keys, 9 CHECK constraints (2 declared NOT VALID), identity and UUID keys on every entity, composite consistency keys on flows and recovered materials. The schema is committed to the repository as `schema_plain.sql` together with a pgAdmin ERD (`transition_erd.pgerd`) and a 36-table backup (`ak.backup`).
- **Not implemented:** data (0 rows), secondary indexes, views, functions, triggers, measurement units, criticality frameworks, scenario or uncertainty attributes, location hierarchy, citation fields.
- **Drafted, not approved:** the Set 2 data dictionary, which would add three tables (`measurement_units`, `criticality_frameworks`, `resource_criticality_assessments`; 53 to 56 tables), replace free-text units with foreign keys, enforce exactly one origin and destination per flow and exactly one subject per metric, and add descriptive and quantitative attributes.

### 9.2 Remaining database development requirements

Reconciling the development sequence with the current state (Table 7) shows that the first step is complete, the second and third are drafted, and the rest remain.

*Table 7. Development sequence and status.*

| Step | Status | Next action |
|---|---|---|
| 1. Audit tables and relationships | Complete (Dec 2026) | None |
| 2. Define descriptive and quantitative attributes | Drafted (Set 2) | Approve or amend |
| 3. Standardise data types and units | Drafted (`measurement_units`) | Approve; write migration |
| 4. Mandatory fields and uniqueness | Partly drafted | Confirm five NOT NULL changes and natural keys |
| 5. Redundant relationships and consistency | Identified (undirected flow columns, metric subjects) | Decide freeze or drop |
| 6. Index foreign keys | Not started | Add after step 5 |
| 7. Data collection and entry protocols | Not started | Write protocol with observation status and provenance rules |
| 8. Populate representative EV pathway | Not started | One chemistry, one supply route, one city, end to end |
| 9. Analytical queries and views | Not started | Build against competency questions |
| 10. Validate against objectives | Not started | Run competency questions and integrity checks |

Three vehicle segments have been adopted (passenger four-wheelers; two- and three-wheelers; public transport), represented as use cases. A projections sub-table joined to `use_case`, with a `scenarios` table and a provenance junction, has been proposed (53 to 56 tables under Set 2, 59 with this addition). Decisions still required before population are the NMC variant, approval of the projections design, and confirmation of the FY 2025-26 reference year.

### 9.3 Data acquisition priorities

Priorities follow the minimum viable demonstration: (1) material intensities for one LFP and one NMC passenger-car pack; (2) country-level refining and production shares for lithium, nickel, cobalt, graphite and manganese; (3) the CEA grid emission factor for the reference year (retrieved: version 22.0, FY 2025-26; Section 6.4); (4) Delhi registrations of passenger BEVs from VAHAN for the reference year; (5) recovery yields by process from peer-reviewed studies; (6) EPR-reported battery collection and recycling data at the level CPCB publishes; and (7) the three criticality lists with their editions. The literature screening log was completed in December 2026 (Section 4.2); records flagged in it as candidates for the next version should be read in full before they are cited. Two further data needs emerged from the worked examples in Section 6.8: the chemistry mix of Delhi's 2/3-wheeler stock, including the share of lead-acid batteries, and the clause-by-clause targets of the Delhi Electric Vehicles Policy, 2026, entered as `policy_target` projections.

### 9.4 Demonstration case implementation

The demonstration will be a single, fully traceable pathway: one chemistry, one supply route per key material, one urban deployment (passenger BEVs registered in Delhi in the reference year), one end-of-life pathway with second life, and one recycling route returning a recovered material to a manufacturing stage. Every number will carry a source, unit, period and observation status. Only after this pathway validates will a second chemistry and further technologies be added.

### 9.5 Analytical validation

The database will be evaluated as a research instrument against structural criteria and competency questions. Structural criteria are: schema integrity (all constraints valid, including those now NOT VALID); referential integrity (no orphan rows); relationship completeness (every technology in the demonstration has requirements, a supply route and an end-of-life pathway); unit consistency (no aggregation across quantity kinds); duplicate detection (natural-key uniqueness); provenance coverage (share of quantitative rows with at least one source and locator; target 100% for the demonstration); material balance (per-process imbalance within stated uncertainty); temporal consistency (periods ordered and comparable); query reproducibility (views committed to the repository and returning identical results from a fresh restore); analytical usefulness (each competency question answerable); and extensibility (a second technology added without schema change).

The competency questions, with the tables that would answer them, are:

1. Which technologies depend on particular critical minerals? (`technology`, `material_requirements`, `resources`, proposed criticality tables)
2. Which materials support multiple decarbonization technologies? (`material_requirements` grouped by resource)
3. Which supply-chain stages present concentrated dependencies? (`supply_chain_stages`, `resource_locations`, `resource_metrics`)
4. Which technologies depend on specific energy systems? (`energy_requirements`, `resources`)
5. Where do material losses occur? (`resource_flows` with proposed `flow_type`)
6. Which recovery pathways are available? (`technology_eol_pathways`, `eol_pathway_recovery_methods`)
7. Which recovered materials re-enter manufacturing? (`recovered_materials`, `recovered_material_input_flows`, `resource_flows`)
8. Which technologies lack established recovery pathways? (anti-join on `technology_eol_pathways`, with proposed `evidence_level`)
9. Where do emissions reduction and resource recovery opportunities coincide? (`abatement_profile_technologies`, `resource_metrics`, `technology_eol_pathways`)
10. Which data gaps prevent a reliable assessment? (coverage queries on `*_sources` and NULL quantities)

Questions 5, 8 and 9 cannot be answered reliably with the implemented schema alone; they depend on proposed attributes.

### 9.6 Future research directions

Future work includes full dynamic stock-flow modelling of Delhi's EV battery stock beyond the simplified 2015 to 2035 estimate; extension to buses, two- and three-wheelers and charging infrastructure materials; interoperability with ODYM and the IEDC; whether a policy-instrument entity, and a source junction for end-of-life pathways, should be added to the schema (Section 6.8, Example 6); whether the bounded treatment of lead-acid in the 2/3-wheeler segment should be extended to quantities and life-cycle values; a double-screened, multi-database extension of the literature search; and application of the framework to other urban decarbonization technologies.

## 10. Conclusion

This chapter has argued that urban decarbonization should be assessed through the material, energy and infrastructure flows required to create, operate and recover low-carbon technologies, not only through emissions within the city. It has proposed a relational database framework that extends a technology-oriented decarbonization inventory with a resource layer, and has set out the theory, methodology, indicators and validation strategy for a demonstration based on battery-electric passenger mobility in Delhi-NCR. The audit of the existing 53-table schema shows a sound relational foundation, with consistent keys, referential actions and record-level provenance links, but also shows that the structure cannot yet hold quantities on requirements, enforce units, guarantee unambiguous flow endpoints, or distinguish geographic levels. These limitations must be resolved before data entry. The contribution anticipated is methodological: a traceable structure for asking which urban decarbonization technologies depend on which resources, where those dependencies are concentrated, and where recovery pathways exist or are absent. Whether the framework delivers useful insight for resource-resilient urban planning will be established only by the demonstration case.

## References

Argonne National Laboratory. (n.d.-a). *BatPaC: Battery performance and cost model*. Retrieved December 12, 2026, from https://www.anl.gov/cse/electrochemical-chemical-TEA/BatPaC

Argonne National Laboratory. (n.d.-b). *GREET: The Greenhouse gases, Regulated Emissions, and Energy use in Technologies model*. Retrieved December 12, 2026, from https://greet.anl.gov/

Baars, J., Domenech, T., Bleischwitz, R., Melin, H. E., & Heidrich, O. (2021). Circular economy strategies for electric vehicle batteries reduce reliance on raw materials. *Nature Sustainability, 4*(1), 71–79. https://doi.org/10.1038/s41893-020-00607-0

Ballinger, B., Stringer, M., Schmeda-Lopez, D. R., Kefford, B., Parkinson, B., Greig, C., & Smart, S. (2019). The vulnerability of electric vehicle deployment to critical mineral supply. *Applied Energy, 255*, Article 113844. https://doi.org/10.1016/j.apenergy.2019.113844

Banister, D. (2008). The sustainable mobility paradigm. *Transport Policy, 15*(2), 73–80. https://doi.org/10.1016/j.tranpol.2007.10.005

Bhatt, Y., Koroma, M. S., Roychoudhury, J., & Arora, A. (2025). Integrating life cycle assessment and avoid-shift-improve frameworks for sustainable mobility transition in India. *Sustainable Energy Technologies and Assessments, 77*, Article 104327. https://doi.org/10.1016/j.seta.2025.104327

Bhuyan, A., Tripathy, A., Padhy, R., & Gautam, A. (2022). Evaluating the lithium-ion battery recycling industry in an emerging economy: A multi-stakeholder and multi-criteria decision-making approach. *Journal of Cleaner Production, 331*, Article 130007. https://doi.org/10.1016/j.jclepro.2021.130007

Bieker, G. (2021). *A global comparison of the life-cycle greenhouse gas emissions of combustion engine and electric passenger cars*. International Council on Clean Transportation. https://theicct.org/publication/a-global-comparison-of-the-life-cycle-greenhouse-gas-emissions-of-combustion-engine-and-electric-passenger-cars/

Brunner, P. H., & Rechberger, H. (2016). *Handbook of material flow analysis: For environmental, resource, and waste engineers* (2nd ed.). CRC Press. https://doi.org/10.1201/9781315313450

Canals Casals, L., Amante García, B., Aguesse, F., & Iturrondobeitia, A. (2017). Second life of electric vehicle batteries: Relation between materials degradation and environmental impact. *The International Journal of Life Cycle Assessment, 22*(1), 82–93. https://doi.org/10.1007/s11367-015-0918-3

Casals, L. C., Amante García, B., & Canal, C. (2019). Second life batteries lifespan: Rest of useful life and environmental analysis. *Journal of Environmental Management, 232*, 354–363. https://doi.org/10.1016/j.jenvman.2018.11.046

Central Electricity Authority. (2026). *CO2 baseline database for the Indian power sector: User guide* (Version 22.0). Government of India. https://cea.nic.in/api/cdm-report-version/view-pdf/en/82

Central Pollution Control Board. (n.d.). *Centralized EPR portal for battery waste management*. Government of India. Retrieved December 12, 2026, from https://eprbattery.cpcb.gov.in/

Chertow, M. R. (2000). Industrial symbiosis: Literature and taxonomy. *Annual Review of Energy and the Environment, 25*, 313–337. https://doi.org/10.1146/annurev.energy.25.1.313

Ciez, R. E., & Whitacre, J. F. (2019). Examining different recycling processes for lithium-ion batteries. *Nature Sustainability, 2*(2), 148–156. https://doi.org/10.1038/s41893-019-0222-5

Codd, E. F. (1970). A relational model of data for large shared data banks. *Communications of the ACM, 13*(6), 377–387. https://doi.org/10.1145/362384.362685

Das, S., & Nezamuddin, N. (2026). Economy of owning and operating an electric rickshaw in Delhi, India. *Transportation Research Today, 1*, Article 100008. https://doi.org/10.1016/j.trt.2026.100008

Deshwal, D., Sangwan, P., & Dahiya, N. (2022). Economic analysis of lithium ion battery recycling in India. *Wireless Personal Communications, 124*(4), 3263–3286. https://doi.org/10.1007/s11277-022-09512-5

Dunn, J., Slattery, M., Kendall, A., Ambrose, H., & Shen, S. (2021). Circularity of lithium-ion battery materials in electric vehicles. *Environmental Science & Technology, 55*(8), 5189–5198. https://doi.org/10.1021/acs.est.0c07030

Ellingsen, L. A.-W., Majeau-Bettez, G., Singh, B., Srivastava, A. K., Valøen, L. O., & Strømman, A. H. (2014). Life cycle assessment of a lithium-ion battery vehicle pack. *Journal of Industrial Ecology, 18*(1), 113–124. https://doi.org/10.1111/jiec.12072

European Parliament & Council of the European Union. (2023). Regulation (EU) 2023/1542 of 12 July 2023 concerning batteries and waste batteries. *Official Journal of the European Union, L 191*. https://eur-lex.europa.eu/eli/reg/2023/1542/oj

European Parliament & Council of the European Union. (2024). Regulation (EU) 2024/1252 of 11 April 2024 establishing a framework for ensuring a secure and sustainable supply of critical raw materials. *Official Journal of the European Union*. https://eur-lex.europa.eu/eli/reg/2024/1252/oj

Eurostat. (2018). *Economy-wide material flow accounts handbook* (2018 ed.). Publications Office of the European Union. https://ec.europa.eu/eurostat/web/products-manuals-and-guidelines/-/ks-gq-18-006

Frosch, R. A., & Gallopoulos, N. E. (1989). Strategies for manufacturing. *Scientific American, 261*(3), 144–152. https://doi.org/10.1038/scientificamerican0989-144

Gaines, L. (2018). Lithium-ion battery recycling processes: Research towards a sustainable course. *Sustainable Materials and Technologies, 17*, e00068. https://doi.org/10.1016/j.susmat.2018.e00068

Ghatikar, G., Ahuja, A., & Pillai, R. K. (2017). Battery electric vehicle global adoption practices and distribution grid impacts: A preliminary case study for Delhi, India. *Technology and Economics of Smart Grids and Sustainable Energy, 2*(1), Article 19. https://doi.org/10.1007/s40866-017-0034-5

Government of NCT of Delhi. (2026). *Delhi Electric Vehicles Policy, 2026* (F. No. JC/EV/TPT/2026/02/281; Delhi Gazette Extraordinary, Part IV, No. 169, 30 June 2026). Transport Department. https://transport.delhi.gov.in/sites/default/files/Transport/marquee-files/delhi_ev_policy_2026-30.pdf

Graedel, T. E., Barr, R., Chandler, C., Chase, T., Choi, J., Christoffersen, L., Friedlander, E., Henly, C., Jun, C., Nassar, N. T., Schechner, D., Warren, S., Yang, M., & Zhu, C. (2012). Methodology of metal criticality determination. *Environmental Science & Technology, 46*(2), 1063–1070. https://doi.org/10.1021/es203534z

Graedel, T. E., Harper, E. M., Nassar, N. T., Nuss, P., & Reck, B. K. (2015). Criticality of metals and metalloids. *Proceedings of the National Academy of Sciences, 112*(14), 4257–4262. https://doi.org/10.1073/pnas.1500415112

Gupt, Y., & Sahay, S. (2015). Managing used lead acid batteries in India: Evaluation of EPR-DRS approaches. *Journal of Health and Pollution, 5*(8), 52–63. https://doi.org/10.5696/i2156-9614-5-8.52

Gupt, Y. (2015). Economic instruments and the efficient recycling of batteries in Delhi and the National Capital Region of India. *Environment and Development Economics, 20*(2), 236–258. https://doi.org/10.1017/S1355770X14000382

Gupta, A., Bose, D., Tiwari, S. K., Sharma, V., & Prakash, J. (2024). Techno-economic and environmental impact analysis of electric two-wheeler batteries in India. *Clean Energy, 8*(3), 147–156. https://doi.org/10.1093/ce/zkad094

Haas, W., Krausmann, F., Wiedenhofer, D., & Heinz, M. (2015). How circular is the global economy? An assessment of material flows, waste production, and recycling in the European Union and the world in 2005. *Journal of Industrial Ecology, 19*(5), 765–777. https://doi.org/10.1111/jiec.12244

Harper, G., Sommerville, R., Kendrick, E., Driscoll, L., Slater, P., Stolkin, R., Walton, A., Christensen, P., Heidrich, O., Lambert, S., Abbott, A., Ryder, K., Gaines, L., & Anderson, P. (2019). Recycling lithium-ion batteries from electric vehicles. *Nature, 575*(7781), 75–86. https://doi.org/10.1038/s41586-019-1682-5

Hawkins, T. R., Singh, B., Majeau-Bettez, G., & Strømman, A. H. (2013). Comparative environmental life cycle assessment of conventional and electric vehicles. *Journal of Industrial Ecology, 17*(1), 53–64. https://doi.org/10.1111/j.1530-9290.2012.00532.x

Hossain, E., Murtaugh, D., Mody, J., Faruque, H. M. R., Haque Sunny, M. S., & Mohammad, N. (2019). A comprehensive review on second-life batteries: Current state, manufacturing considerations, applications, impacts, barriers & potential solutions, business strategies, and policies. *IEEE Access, 7*, 73215–73252. https://doi.org/10.1109/ACCESS.2019.2917859

Industrial Ecology Freiburg. (n.d.). *Industrial Ecology Data Commons (IEDC)*. University of Freiburg. Retrieved December 12, 2026, from https://www.database.industrialecology.uni-freiburg.de/

International Council on Clean Transportation. (2025). *Review of greenhouse gas life-cycle assessments of passenger cars in India* [Working paper]. https://theicct.org/publication/review-of-ghg-life-cycle-assessments-of-passenger-cars-in-india-jun25/

International Energy Agency. (2026a). *Global EV outlook 2026*. https://www.iea.org/reports/global-ev-outlook-2026

International Energy Agency. (2026b). *Global critical minerals outlook 2026*. https://www.iea.org/reports/global-critical-minerals-outlook-2026

International Organization for Standardization. (2006a). *Environmental management — Life cycle assessment — Principles and framework* (ISO Standard No. 14040:2006). https://www.iso.org/standard/37456.html

International Organization for Standardization. (2006b). *Environmental management — Life cycle assessment — Requirements and guidelines* (ISO Standard No. 14044:2006). https://www.iso.org/standard/38498.html

International Organization for Standardization. (2024a). *Circular economy — Vocabulary, principles and guidance for implementation* (ISO Standard No. 59004:2024). [Edition and URL to be verified.]

International Organization for Standardization. (2024b). *Circular economy — Measuring and assessing circularity performance* (ISO Standard No. 59020:2024). [Edition and URL to be verified.]

Jaramillo, P., Kahn Ribeiro, S., Newman, P., Dhar, S., Diemuodeke, O. E., Kajino, T., Lee, D. S., Nugroho, S. B., Ou, X., Hammer Strømman, A., & Whitehead, J. (2022). Transport. In P. R. Shukla et al. (Eds.), *Climate change 2022: Mitigation of climate change. Contribution of Working Group III to the Sixth Assessment Report of the Intergovernmental Panel on Climate Change* (pp. 1049–1160). Cambridge University Press. https://doi.org/10.1017/9781009157926.012 [Page range to be verified against the published volume.]

Kala, S., & Mishra, A. (2021). Battery recycling opportunity and challenges in India. *Materials Today: Proceedings, 46*, 1543–1556. https://doi.org/10.1016/j.matpr.2021.01.927

Kamran, M., Raugei, M., & Hutchinson, A. (2021). A dynamic material flow analysis of lithium-ion battery metals for electric vehicles and grid storage in the UK: Assessing the impact of shared mobility and end-of-life strategies. *Resources, Conservation and Recycling, 167*, Article 105412. https://doi.org/10.1016/j.resconrec.2021.105412

Kennedy, C. A., Stewart, I., Facchini, A., Cersosimo, I., Mele, R., Chen, B., Uda, M., Kansal, A., Chiu, A., Kim, K., Dubeux, C., Lebre La Rovere, E., Cunha, B., Pincetl, S., Keirstead, J., Barles, S., Pusaka, S., Gunawan, J., Adegbile, M., … Sahin, A. D. (2015). Energy and material flows of megacities. *Proceedings of the National Academy of Sciences, 112*(19), 5985–5990. https://doi.org/10.1073/pnas.1504315112

Kennedy, C., Cuddihy, J., & Engel-Yan, J. (2007). The changing metabolism of cities. *Journal of Industrial Ecology, 11*(2), 43–59. https://doi.org/10.1162/jie.2007.1107

Kennedy, C., Pincetl, S., & Bunje, P. (2011). The study of urban metabolism and its applications to urban planning and design. *Environmental Pollution, 159*(8–9), 1965–1973. https://doi.org/10.1016/j.envpol.2010.10.022

Kirchherr, J., Reike, D., & Hekkert, M. (2017). Conceptualizing the circular economy: An analysis of 114 definitions. *Resources, Conservation and Recycling, 127*, 221–232. https://doi.org/10.1016/j.resconrec.2017.09.005

Krausmann, F., Lauk, C., Haas, W., & Wiedenhofer, D. (2018). From resource extraction to outflows of wastes and emissions: The socioeconomic metabolism of the global economy, 1900–2015. *Global Environmental Change, 52*, 131–140. https://doi.org/10.1016/j.gloenvcha.2018.07.003

Kumar, N., Mishra, A., & Kumar, D. (2025). Recovery of valuable metals from spent lithium ion battery: Technologies, sustainability, and challenges in India. *Minerals Engineering, 227*, Article 109312. https://doi.org/10.1016/j.mineng.2025.109312

Laner, D., Rechberger, H., & Astrup, T. (2014). Systematic evaluation of uncertainty in material flow analysis. *Journal of Industrial Ecology, 18*(6), 859–870. https://doi.org/10.1111/jiec.12143

Liu, W., Liu, W., Li, X., Liu, Y., Ogunmoroti, A., Li, M., Bi, M., & Cui, Z. (2021). Dynamic material flow analysis of critical metals for lithium-ion battery system in China from 2000–2018. *Resources, Conservation and Recycling, 164*, Article 105122. https://doi.org/10.1016/j.resconrec.2020.105122

Lwasa, S., Seto, K. C., Bai, X., Blanco, H., Gurney, K. R., Kılkış, Ş., Lucon, O., Murakami, J., Pan, J., Sharifi, A., & Yamagata, Y. (2022). Urban systems and other settlements. In P. R. Shukla et al. (Eds.), *Climate change 2022: Mitigation of climate change. Contribution of Working Group III to the Sixth Assessment Report of the Intergovernmental Panel on Climate Change* (pp. 861–952). Cambridge University Press. https://doi.org/10.1017/9781009157926.010 [Page range to be verified against the published volume.]

Mayavan, S., Nagarjuna, N., Prasad, V. S., Seenichamy, P., & Arumugasamy, K. (2026). Unravelling capacity fading in valve regulated lead acid battery pack for e-rickshaw applications. *Scientific Reports*. [Volume and article number to be verified.] https://doi.org/10.1038/s41598-026-75154-3

Mayyas, A., Steward, D., & Mann, M. (2019). The case for recycling: Overview and challenges in the material supply chain for automotive li-ion batteries. *Sustainable Materials and Technologies, 19*, e00087. https://doi.org/10.1016/j.susmat.2018.e00087

Metabolism of Cities. (n.d.). *Metabolism of Cities*. Retrieved December 12, 2026, from https://metabolismofcities.org/

Ministry of Environment, Forest and Climate Change. (2022). *Battery Waste Management Rules, 2022*. Government of India.

Ministry of Mines. (2023). *Critical minerals for India: Report of the committee on identification of critical minerals*. Government of India.

Ministry of Road Transport and Highways. (n.d.). *VAHAN dashboard*. Government of India. Retrieved December 12, 2026, from https://analytics.parivahan.gov.in/analytics/publicdashboard/vahan

Müller, E., Hilty, L. M., Widmer, R., Schluep, M., & Faulstich, M. (2014). Modeling metal stocks and flows: A review of dynamic material flow analysis methods. *Environmental Science & Technology, 48*(4), 2102–2113. https://doi.org/10.1021/es403506a

Nagpure, A. S., Tong, K., & Ramaswami, A. (2022). Socially-differentiated urban metabolism methodology informs equity in coupled carbon-air pollution mitigation strategies: Insights from three Indian cities. *Environmental Research Letters, 17*(9), Article 094025. https://doi.org/10.1088/1748-9326/ac881e

NITI Aayog. (2026). *Advancing circular economy of waste electronic and electrical equipment (e-waste) and lithium-ion batteries in India*. Government of India. https://www.niti.gov.in/sites/default/files/2026-01/Advancing-Circular-Economy-of-Waste-Electronic-and-Electrical-Equipment-Ewaste-and-Lithium-Ion-Batteries-in-India.pdf

Olivetti, E. A., Ceder, G., Gaustad, G. G., & Fu, X. (2017). Lithium-ion battery supply chain considerations: Analysis of potential bottlenecks in critical metals. *Joule, 1*(2), 229–243. https://doi.org/10.1016/j.joule.2017.08.019

Pauliuk, S., & Heeren, N. (2020). ODYM—An open software framework for studying dynamic material systems: Principles, implementation, and data structures. *Journal of Industrial Ecology, 24*(3), 446–458. https://doi.org/10.1111/jiec.12952

Pauliuk, S. (2018). Critical appraisal of the circular economy standard BS 8001:2017 and a dashboard of quantitative system indicators for its implementation in organizations. *Resources, Conservation and Recycling, 129*, 81–92. https://doi.org/10.1016/j.resconrec.2017.10.019

Pauliuk, S., Heeren, N., Hasan, M. M., & Müller, D. B. (2019). A general data model for socioeconomic metabolism and its implementation in an industrial ecology data commons prototype. *Journal of Industrial Ecology, 23*(5), 1016–1027. https://doi.org/10.1111/jiec.12890

Pauliuk, S., Majeau-Bettez, G., & Müller, D. B. (2015). A general system structure and accounting framework for socioeconomic metabolism. *Journal of Industrial Ecology, 19*(5), 728–741. https://doi.org/10.1111/jiec.12306

Pauliuk, S., Majeau-Bettez, G., Müller, D. B., & Hertwich, E. G. (2016). Toward a practical ontology for socioeconomic metabolism. *Journal of Industrial Ecology, 20*(6), 1260–1272. https://doi.org/10.1111/jiec.12386

Peshin, T., Sengupta, S., & Azevedo, I. L. (2022). Should India move toward vehicle electrification? Assessing life-cycle greenhouse gas and criteria air pollutant emissions of alternative and conventional fuel vehicles in India. *Environmental Science & Technology, 56*(13), 9569–9582. https://doi.org/10.1021/acs.est.1c07718

Press Information Bureau. (2025a, December 18). *Circular economy of batteries* [Parliament question reply, Ministry of Environment, Forest and Climate Change]. https://pib.gov.in/PressReleasePage.aspx?PRID=2205804

Press Information Bureau. (2025b, September 3). *Cabinet approves Rs. 1,500 crore incentive scheme to promote critical mineral recycling in the country*. https://www.pmindia.gov.in/en/news_updates/cabinet-approves-rs-1500-crore-incentive-scheme-to-promote-critical-mineral-recycling-in-the-country/

Rathore, S., Patel, K., Kain, R., Singh, S. K., & Gupta, L. (2026). Environmental impacts of NMC811 and LFP lithium-ion batteries in India's electric vehicle sector. *Environmental Progress & Sustainable Energy, 45*(3), Article e70431. https://doi.org/10.1002/ep.70431

Richa, K., Babbitt, C. W., Gaustad, G., & Wang, X. (2014). A future perspective on lithium-ion battery waste flows from electric vehicles. *Resources, Conservation and Recycling, 83*, 63–76. https://doi.org/10.1016/j.resconrec.2013.11.008

Rosenberg, S., Kurz, L., Huster, S., Wehrstein, S., Kiemel, S., Schultmann, F., Reichert, F., Wörner, R., & Glöser-Chahoud, S. (2023). Combining dynamic material flow analysis and life cycle assessment to evaluate environmental benefits of recycling: A case study for direct and hydrometallurgical closed-loop recycling of electric vehicle battery systems. *Resources, Conservation and Recycling, 198*, Article 107145. https://doi.org/10.1016/j.resconrec.2023.107145

Shafique, M., Rafiq, M., Azam, A., & Luo, X. (2022). Material flow analysis for end-of-life lithium-ion batteries from battery electric vehicles in the USA and China. *Resources, Conservation and Recycling, 178*, Article 106061. https://doi.org/10.1016/j.resconrec.2021.106061

Sheppard, C., Gopal, A. R., Harris, A., & Jacobson, A. E. (2016). Cost-effective electric vehicle charging infrastructure siting for Delhi. *Environmental Research Letters, 11*(6), Article 064010. https://doi.org/10.1088/1748-9326/11/6/064010

Snyder, H. (2019). Literature review as a research methodology: An overview and guidelines. *Journal of Business Research, 104*, 333–339. https://doi.org/10.1016/j.jbusres.2019.07.039

Song, J., Yan, W., Cao, H., Song, Q., Ding, H., Lv, Z., Zhang, Y., & Sun, Z. (2019). Material flow analysis on critical raw materials of lithium-ion batteries in China. *Journal of Cleaner Production, 215*, 570–581. https://doi.org/10.1016/j.jclepro.2019.01.081

Sovacool, B. K., Ali, S. H., Bazilian, M., Radley, B., Nemery, B., Okatz, J., & Mulvaney, D. (2020). Sustainable minerals and metals for a low-carbon future. *Science, 367*(6473), 30–33. https://doi.org/10.1126/science.aaz6003

Sun, X., Hao, H., Hartmann, P., Liu, Z., & Zhao, F. (2019). Supply risks of lithium-ion battery materials: An entire supply chain estimation. *Materials Today Energy, 14*, Article 100347. https://doi.org/10.1016/j.mtener.2019.100347

Tao, Y., Rahn, C. D., Archer, L. A., & You, F. (2021). Second life and recycling: Energy and environmental sustainability perspectives for high-performance lithium-ion batteries. *Science Advances, 7*(45), Article eabi7633. https://doi.org/10.1126/sciadv.abi7633

Tirpude, S. (2020). An investigation into awareness and usage of lead acid batteries in e-rickshaws: A field survey in New Delhi. *Indian Journal of Science and Technology, 13*(33), 3467–3483. https://doi.org/10.17485/ijst/v13i33.1065

Upadhyayula, V. K. K., Parvatker, A. G., Baroth, A., & Shanmugam, K. (2019). Lightweighting and electrification strategies for improving environmental performance of passenger cars in India by 2030: A critical perspective based on life cycle assessment. *Journal of Cleaner Production, 209*, 1604–1613. https://doi.org/10.1016/j.jclepro.2018.11.153

U.S. Geological Survey. (2025). *Final 2025 list of critical minerals*. U.S. Department of the Interior. [Federal Register citation to be verified.]

U.S. Geological Survey. (2026). *Mineral commodity summaries 2026*. https://doi.org/10.3133/mcs2026

Wang, H., Feng, K., Sun, L., Heidrich, O., Davies, S. H., Yang, F., Li, J., Wang, P., & Zhang, N. (2026). Strategic extended producer responsibility can double China's formal electric vehicle battery recycling with improved sustainability. *One Earth, 9*(5), Article 101701. https://doi.org/10.1016/j.oneear.2026.101701

Weidema, B. P., & Wesnæs, M. S. (1996). Data quality management for life cycle inventories: An example of using data quality indicators. *Journal of Cleaner Production, 4*(3–4), 167–174. https://doi.org/10.1016/S0959-6526(96)00043-1

Wilkinson, M. D., Dumontier, M., Aalbersberg, I. J., Appleton, G., Axton, M., Baak, A., Blomberg, N., Boiten, J.-W., da Silva Santos, L. B., Bourne, P. E., Bouwman, J., Brookes, A. J., Clark, T., Crosas, M., Dillo, I., Dumon, O., Edmunds, S., Evelo, C. T., Finkers, R., … Mons, B. (2016). The FAIR guiding principles for scientific data management and stewardship. *Scientific Data, 3*, 160018. https://doi.org/10.1038/sdata.2016.18

Wolman, A. (1965). The metabolism of cities. *Scientific American, 213*(3), 178–190. https://doi.org/10.1038/scientificamerican0965-178

World Resources Institute, C40 Cities Climate Leadership Group, & ICLEI – Local Governments for Sustainability. (2014). *Global protocol for community-scale greenhouse gas emission inventories*. World Resources Institute. https://ghgprotocol.org/ghg-protocol-cities

Xiong, X., Xu, G., Liu, W., Zeng, X., Zhao, L., Kanwal, Q., Nakajima, K., Nansai, K., & Chen, J. (2026). From wasteland to wonderland: Releasing resupply potential from urban minerals of electric vehicle batteries and motors in China. *Joule, 10*(8), Article 102602. https://doi.org/10.1016/j.joule.2026.102602

Xu, C., Dai, Q., Gaines, L., Hu, M., Tukker, A., & Steubing, B. (2020). Future material demand for automotive lithium-based batteries. *Communications Materials, 1*, 99. https://doi.org/10.1038/s43246-020-00095-x


Zhu, J., Mathews, I., Ren, D., Li, W., Cogswell, D., Xing, B., Sedlatschek, T., Kantareddy, S. N. R., Yi, M., Gao, T., Xia, Y., Zhou, Q., Wierzbicki, T., & Bazant, M. Z. (2021). End-of-life or second-life options for retired electric vehicle batteries. *Cell Reports Physical Science, 2*(8), Article 100537. https://doi.org/10.1016/j.xcrp.2021.100537

