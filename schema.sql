--
-- PostgreSQL database dump
--

\restrict ivcIhf8e86bexxh0QVImwmA31efnMuZexfOqnBLNASeS6cyokhB1hME1K1gREUu

-- Dumped from database version 18.6
-- Dumped by pg_dump version 18.6

-- Started on 2026-12-19 14:28:00

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- TOC entry 5 (class 2615 OID 24892)
-- Name: public; Type: SCHEMA; Schema: -; Owner: postgres
--

CREATE SCHEMA public;


ALTER SCHEMA public OWNER TO postgres;

--
-- TOC entry 319 (class 1255 OID 26908)
-- Name: convert_measurement(numeric, bigint, bigint); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.convert_measurement(p_value numeric, p_from_unit_id bigint, p_to_unit_id bigint) RETURNS numeric
    LANGUAGE plpgsql STABLE STRICT
    AS $$
DECLARE
    from_unit RECORD;
    to_unit RECORD;
BEGIN

    IF p_value IN (
        'NaN'::NUMERIC,
        'Infinity'::NUMERIC,
        '-Infinity'::NUMERIC
    ) THEN

        RAISE EXCEPTION
            'Measurement value must be finite.';

    END IF;

    SELECT
        quantity_kind,
        conversion_factor,
        COALESCE(canonical_unit_id, id) AS canonical_id
    INTO from_unit
    FROM public.measurement_units
    WHERE id = p_from_unit_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION
            'Unknown source measurement unit: %.',
            p_from_unit_id;
    END IF;

    SELECT
        quantity_kind,
        conversion_factor,
        COALESCE(canonical_unit_id, id) AS canonical_id
    INTO to_unit
    FROM public.measurement_units
    WHERE id = p_to_unit_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION
            'Unknown destination measurement unit: %.',
            p_to_unit_id;
    END IF;

    IF from_unit.quantity_kind <> to_unit.quantity_kind
       OR from_unit.canonical_id <> to_unit.canonical_id THEN

        RAISE EXCEPTION
            'Incompatible measurement kinds: % and %.',
            from_unit.quantity_kind,
            to_unit.quantity_kind;

    END IF;

    RETURN
        p_value
        * from_unit.conversion_factor
        / to_unit.conversion_factor;

END;
$$;


ALTER FUNCTION public.convert_measurement(p_value numeric, p_from_unit_id bigint, p_to_unit_id bigint) OWNER TO postgres;

--
-- TOC entry 304 (class 1255 OID 26710)
-- Name: set_record_updated_at(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.set_record_updated_at() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN

    NEW.updated_at := CURRENT_TIMESTAMP;

    RETURN NEW;

END;
$$;


ALTER FUNCTION public.set_record_updated_at() OWNER TO postgres;

--
-- TOC entry 318 (class 1255 OID 26906)
-- Name: validate_measurement_unit(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.validate_measurement_unit() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
    parent_unit RECORD;
BEGIN

    IF TG_OP = 'UPDATE' THEN

        IF NEW.quantity_kind IS DISTINCT FROM OLD.quantity_kind
           OR NEW.conversion_factor IS DISTINCT FROM OLD.conversion_factor
           OR NEW.canonical_unit_id IS DISTINCT FROM OLD.canonical_unit_id
           OR NEW.symbol IS DISTINCT FROM OLD.symbol THEN

            RAISE EXCEPTION
                'Registered unit definitions are immutable. Register a new unit instead.';

        END IF;

    END IF;

    IF NEW.canonical_unit_id IS NULL THEN

        IF NEW.conversion_factor <> 1 THEN
            RAISE EXCEPTION
                'Canonical units require conversion_factor = 1.';
        END IF;

        RETURN NEW;

    END IF;

    SELECT
        id,
        quantity_kind,
        canonical_unit_id,
        conversion_factor
    INTO parent_unit
    FROM public.measurement_units
    WHERE id = NEW.canonical_unit_id
    FOR KEY SHARE;

    IF NOT FOUND THEN
        RAISE EXCEPTION
            'Canonical measurement unit does not exist.';
    END IF;

    IF parent_unit.quantity_kind <> NEW.quantity_kind THEN
        RAISE EXCEPTION
            'Conversion between incompatible quantity kinds is prohibited.';
    END IF;

    IF parent_unit.canonical_unit_id IS NOT NULL THEN
        RAISE EXCEPTION
            'Conversion chains are prohibited. Reference the canonical unit directly.';
    END IF;

    IF parent_unit.conversion_factor <> 1 THEN
        RAISE EXCEPTION
            'Referenced canonical unit has an invalid conversion factor.';
    END IF;

    RETURN NEW;

END;
$$;


ALTER FUNCTION public.validate_measurement_unit() OWNER TO postgres;

--
-- TOC entry 320 (class 1255 OID 27023)
-- Name: validate_requirement_unit(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.validate_requirement_unit() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
    selected_kind TEXT;
    selected_resource_form TEXT;
BEGIN

    SELECT resource_form
    INTO selected_resource_form
    FROM public.resources
    WHERE id = NEW.resource_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION
            'Referenced requirement resource does not exist.';
    END IF;

    IF TG_TABLE_NAME = 'material_requirements'
       AND selected_resource_form IS DISTINCT FROM 'material' THEN

        RAISE EXCEPTION
            'Material requirements must reference material resources.';

    ELSIF TG_TABLE_NAME = 'energy_requirements'
          AND selected_resource_form IS DISTINCT FROM 'energy' THEN

        RAISE EXCEPTION
            'Energy requirements must reference energy resources.';

    END IF;

    IF NEW.unit_id IS NULL THEN
        RETURN NEW;
    END IF;

    SELECT quantity_kind
    INTO selected_kind
    FROM public.measurement_units
    WHERE id = NEW.unit_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION
            'Referenced measurement unit does not exist.';
    END IF;

    IF TG_TABLE_NAME = 'material_requirements' THEN

        IF selected_kind NOT IN (
            'mass',
            'volume',
            'count',
            'material_intensity_battery_capacity',
            'material_intensity_vehicle',
            'material_intensity_battery',
            'material_intensity_mass',
            'material_intensity_unit',
            'water_intensity_mass'
        ) THEN

            RAISE EXCEPTION
                'Measurement kind % is incompatible with material requirements.',
                selected_kind;

        END IF;

    ELSIF TG_TABLE_NAME = 'energy_requirements' THEN

        IF selected_kind NOT IN (
            'energy',
            'power',
            'operational_energy_intensity',
            'energy_intensity_mass',
            'manufacturing_energy_intensity',
            'energy_intensity_vehicle',
            'energy_intensity_battery',
            'annual_energy_flow'
        ) THEN

            RAISE EXCEPTION
                'Measurement kind % is incompatible with energy requirements.',
                selected_kind;

        END IF;

    END IF;

    RETURN NEW;

END;
$$;


ALTER FUNCTION public.validate_requirement_unit() OWNER TO postgres;

--
-- TOC entry 321 (class 1255 OID 27026)
-- Name: validate_resource_flow_unit(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.validate_resource_flow_unit() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
    selected_kind TEXT;
    selected_resource_form TEXT;
BEGIN

    IF NEW.unit_id IS NULL THEN
        RETURN NEW;
    END IF;

    SELECT quantity_kind
    INTO selected_kind
    FROM public.measurement_units
    WHERE id = NEW.unit_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION
            'Referenced measurement unit does not exist.';
    END IF;

    SELECT resource_form
    INTO selected_resource_form
    FROM public.resources
    WHERE id = NEW.resource_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION
            'Referenced flow resource does not exist.';
    END IF;

    IF selected_resource_form = 'energy' THEN

        IF selected_kind NOT IN (
            'energy',
            'annual_energy_flow'
        ) THEN

            RAISE EXCEPTION
                'Energy flow requires an energy quantity or energy flow rate.';

        END IF;

    ELSIF selected_resource_form = 'material' THEN

        IF selected_kind NOT IN (
            'mass',
            'volume',
            'count',
            'vehicle_count',
            'battery_count',
            'annual_mass_flow',
            'annual_vehicle_flow',
            'annual_battery_flow'
        ) THEN

            RAISE EXCEPTION
                'Material flow requires a compatible physical quantity or flow rate.';

        END IF;

    ELSE

        RAISE EXCEPTION
            'Resource form must be material or energy.';

    END IF;

    RETURN NEW;

END;
$$;


ALTER FUNCTION public.validate_resource_flow_unit() OWNER TO postgres;

--
-- TOC entry 305 (class 1255 OID 27028)
-- Name: validate_resource_form_change(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.validate_resource_form_change() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN

    IF NEW.resource_form IS NOT DISTINCT FROM OLD.resource_form THEN
        RETURN NEW;
    END IF;

    IF EXISTS (
        SELECT 1
        FROM public.material_requirements
        WHERE resource_id = OLD.id
    )
    OR EXISTS (
        SELECT 1
        FROM public.energy_requirements
        WHERE resource_id = OLD.id
    )
    OR EXISTS (
        SELECT 1
        FROM public.resource_flows
        WHERE resource_id = OLD.id
    ) THEN

        RAISE EXCEPTION
            'Resource form cannot change while dependent requirements or flows exist.';

    END IF;

    RETURN NEW;

END;
$$;


ALTER FUNCTION public.validate_resource_form_change() OWNER TO postgres;

--
-- TOC entry 306 (class 1255 OID 27033)
-- Name: validate_resource_metric_unit(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.validate_resource_metric_unit() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
    selected_kind TEXT;
BEGIN

    IF NEW.unit_id IS NULL THEN
        RETURN NEW;
    END IF;

    SELECT quantity_kind
    INTO selected_kind
    FROM public.measurement_units
    WHERE id = NEW.unit_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION
            'Referenced metric measurement unit does not exist.';
    END IF;

    IF NEW.metric_kind IN (
        'recovery_yield',
        'recycled_content',
        'production_share',
        'efficiency',
        'capacity_utilisation'
    ) THEN

        IF selected_kind NOT IN (
            'percentage',
            'dimensionless_ratio'
        ) THEN

            RAISE EXCEPTION
                'Metric % requires a percentage or dimensionless ratio.',
                NEW.metric_kind;

        END IF;

    END IF;

    IF NEW.metric_kind = 'material_intensity'
       AND selected_kind NOT IN (
           'material_intensity_battery_capacity',
           'material_intensity_vehicle',
           'material_intensity_battery',
           'material_intensity_mass',
           'material_intensity_unit',
           'water_intensity_mass'
       ) THEN

        RAISE EXCEPTION
            'Material intensity requires a compatible intensity unit.';

    END IF;

    IF NEW.metric_kind = 'energy_intensity'
       AND selected_kind NOT IN (
           'operational_energy_intensity',
           'energy_intensity_mass',
           'manufacturing_energy_intensity',
           'energy_intensity_vehicle',
           'energy_intensity_battery'
       ) THEN

        RAISE EXCEPTION
            'Energy intensity requires a compatible intensity unit.';

    END IF;

    IF NEW.metric_kind = 'emissions_intensity'
       AND selected_kind NOT IN (
           'electricity_emissions_intensity',
           'electricity_co2_intensity',
           'transport_emissions_intensity',
           'material_emissions_intensity',
           'vehicle_emissions_intensity',
           'battery_emissions_intensity'
       ) THEN

        RAISE EXCEPTION
            'Emissions intensity requires a compatible emissions unit.';

    END IF;

    IF NEW.metric_kind = 'material_price'
       AND selected_kind <> 'mass_cost_intensity' THEN

        RAISE EXCEPTION
            'Material price requires a mass-based monetary intensity.';

    END IF;

    IF NEW.metric_kind = 'abatement_cost'
       AND selected_kind <> 'abatement_cost_intensity' THEN

        RAISE EXCEPTION
            'Abatement cost requires a monetary value per unit of avoided emissions.';

    END IF;

    IF NEW.metric_kind IN (
        'material_price',
        'processing_cost',
        'manufacturing_cost',
        'recycling_cost',
        'transport_cost',
        'capital_expenditure',
        'operating_expenditure',
        'recovered_material_value',
        'abatement_cost'
    )
    AND selected_kind NOT IN (
        'monetary_value_usd',
        'mass_cost_intensity',
        'energy_cost_intensity',
        'vehicle_cost_intensity',
        'battery_cost_intensity',
        'annual_monetary_value',
        'abatement_cost_intensity'
    ) THEN

        RAISE EXCEPTION
            'Economic metric % requires a monetary measurement unit.',
            NEW.metric_kind;

    END IF;

    IF selected_kind IN (
        'monetary_value_usd',
        'mass_cost_intensity',
        'energy_cost_intensity',
        'vehicle_cost_intensity',
        'battery_cost_intensity',
        'annual_monetary_value',
        'abatement_cost_intensity'
    ) THEN

        IF NEW.price_reference_year IS NULL
           OR NEW.price_basis IS NULL THEN

            RAISE EXCEPTION
                'Monetary observations require a price reference year and price basis.';

        END IF;

    END IF;

    IF selected_kind = 'percentage'
       AND NEW.metric_kind IN (
           'recovery_yield',
           'recycled_content',
           'production_share',
           'efficiency',
           'capacity_utilisation'
       ) THEN

        IF NEW.metric_value NOT BETWEEN 0 AND 100
           OR NEW.value_min NOT BETWEEN 0 AND 100
           OR NEW.value_max NOT BETWEEN 0 AND 100 THEN

            RAISE EXCEPTION
                'Percentage observations must fall between zero and one hundred.';

        END IF;

    END IF;

    IF selected_kind = 'dimensionless_ratio'
       AND NEW.metric_kind IN (
           'recovery_yield',
           'recycled_content',
           'production_share',
           'efficiency',
           'capacity_utilisation'
       ) THEN

        IF NEW.metric_value NOT BETWEEN 0 AND 1
           OR NEW.value_min NOT BETWEEN 0 AND 1
           OR NEW.value_max NOT BETWEEN 0 AND 1 THEN

            RAISE EXCEPTION
                'Proportional ratio observations must fall between zero and one.';

        END IF;

    END IF;

    RETURN NEW;

END;
$$;


ALTER FUNCTION public.validate_resource_metric_unit() OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 230 (class 1259 OID 24920)
-- Name: abatement_profile; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.abatement_profile (
    id bigint NOT NULL,
    uuid uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    description text,
    baseline_scenario text,
    intervention_scenario text,
    baseline_emissions_kgco2e numeric,
    intervention_emissions_kgco2e numeric,
    functional_unit text,
    functional_unit_quantity numeric,
    assessment_method text,
    system_boundary text,
    period_start date,
    period_end date,
    assumptions text,
    limitations text,
    avoided_emissions_kgco2e numeric GENERATED ALWAYS AS ((baseline_emissions_kgco2e - intervention_emissions_kgco2e)) STORED,
    abatement_percentage numeric GENERATED ALWAYS AS (
CASE
    WHEN (baseline_emissions_kgco2e > (0)::numeric) THEN (((baseline_emissions_kgco2e - intervention_emissions_kgco2e) * (100)::numeric) / baseline_emissions_kgco2e)
    ELSE NULL::numeric
END) STORED,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    baseline_description text,
    emission_scope text,
    CONSTRAINT chk_abatement_comparison_basis CHECK ((((baseline_emissions_kgco2e IS NULL) AND (intervention_emissions_kgco2e IS NULL)) OR ((functional_unit IS NOT NULL) AND (functional_unit_quantity IS NOT NULL) AND (system_boundary IS NOT NULL)))),
    CONSTRAINT chk_abatement_functional_quantity CHECK ((functional_unit_quantity > (0)::numeric)),
    CONSTRAINT chk_abatement_period CHECK ((period_end >= period_start)),
    CONSTRAINT chk_abatement_profile_emission_scope CHECK ((emission_scope = ANY (ARRAY['tailpipe'::text, 'well_to_wheel'::text, 'lifecycle'::text]))),
    CONSTRAINT chk_abatement_profile_name CHECK ((length(btrim(name)) > 0))
);


ALTER TABLE public.abatement_profile OWNER TO postgres;

--
-- TOC entry 254 (class 1259 OID 25451)
-- Name: abatement_profile_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.abatement_profile ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.abatement_profile_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 296 (class 1259 OID 26451)
-- Name: abatement_profile_sources; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.abatement_profile_sources (
    abatement_profile_id bigint NOT NULL,
    resource_source_id bigint NOT NULL,
    locator text
);


ALTER TABLE public.abatement_profile_sources OWNER TO postgres;

--
-- TOC entry 5872 (class 0 OID 0)
-- Dependencies: 296
-- Name: COLUMN abatement_profile_sources.locator; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.abatement_profile_sources.locator IS 'Page, section, table, figure or dataset record supporting the associated observation.';


--
-- TOC entry 274 (class 1259 OID 25817)
-- Name: abatement_profile_technologies; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.abatement_profile_technologies (
    technology_id bigint NOT NULL,
    abatement_profile_id bigint NOT NULL
);


ALTER TABLE public.abatement_profile_technologies OWNER TO postgres;

--
-- TOC entry 290 (class 1259 OID 26307)
-- Name: abatement_profile_urban_deployments; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.abatement_profile_urban_deployments (
    abatement_profile_id bigint CONSTRAINT abatement_profile_urban_deploymen_abatement_profile_id_not_null NOT NULL,
    urban_deployment_id bigint CONSTRAINT abatement_profile_urban_deployment_urban_deployment_id_not_null NOT NULL
);


ALTER TABLE public.abatement_profile_urban_deployments OWNER TO postgres;

--
-- TOC entry 291 (class 1259 OID 26324)
-- Name: abatement_profile_use_cases; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.abatement_profile_use_cases (
    abatement_profile_id bigint NOT NULL,
    use_case_id bigint NOT NULL
);


ALTER TABLE public.abatement_profile_use_cases OWNER TO postgres;

--
-- TOC entry 221 (class 1259 OID 24893)
-- Name: asset_class; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.asset_class (
    id bigint NOT NULL,
    uuid uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    description text,
    classification_code text,
    classification_system text,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT chk_asset_class_name CHECK ((length(btrim(name)) > 0))
);


ALTER TABLE public.asset_class OWNER TO postgres;

--
-- TOC entry 245 (class 1259 OID 25289)
-- Name: asset_class_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.asset_class ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.asset_class_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 222 (class 1259 OID 24896)
-- Name: asset_type; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.asset_type (
    id bigint NOT NULL,
    uuid uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    asset_class_id bigint NOT NULL,
    description text,
    classification_code text,
    functional_unit text,
    typical_service_life_years numeric,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT chk_asset_type_name CHECK ((length(btrim(name)) > 0)),
    CONSTRAINT chk_asset_type_service_life CHECK ((typical_service_life_years > (0)::numeric))
);


ALTER TABLE public.asset_type OWNER TO postgres;

--
-- TOC entry 5873 (class 0 OID 0)
-- Dependencies: 222
-- Name: COLUMN asset_type.asset_class_id; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.asset_type.asset_class_id IS 'Mandatory parent asset classification.';


--
-- TOC entry 246 (class 1259 OID 25307)
-- Name: asset_type_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.asset_type ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.asset_type_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 275 (class 1259 OID 25834)
-- Name: asset_type_technologies; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.asset_type_technologies (
    asset_type_id bigint NOT NULL,
    technology_id bigint NOT NULL
);


ALTER TABLE public.asset_type_technologies OWNER TO postgres;

--
-- TOC entry 301 (class 1259 OID 26910)
-- Name: criticality_frameworks; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.criticality_frameworks (
    id bigint NOT NULL,
    uuid uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    description text,
    jurisdiction text NOT NULL,
    issuing_authority text NOT NULL,
    framework_version text NOT NULL,
    publication_year integer NOT NULL,
    effective_from date,
    effective_until date,
    methodology text,
    supply_risk_methodology text,
    economic_importance_methodology text,
    resource_source_id bigint NOT NULL,
    source_locator text,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT chk_criticality_frameworks_authority CHECK ((length(btrim(issuing_authority)) > 0)),
    CONSTRAINT chk_criticality_frameworks_jurisdiction CHECK ((length(btrim(jurisdiction)) > 0)),
    CONSTRAINT chk_criticality_frameworks_name CHECK ((length(btrim(name)) > 0)),
    CONSTRAINT chk_criticality_frameworks_period CHECK (((effective_from IS NULL) OR (effective_until IS NULL) OR (effective_until >= effective_from))),
    CONSTRAINT chk_criticality_frameworks_version CHECK ((length(btrim(framework_version)) > 0)),
    CONSTRAINT chk_criticality_frameworks_year CHECK (((publication_year >= 1900) AND (publication_year <= 2100)))
);


ALTER TABLE public.criticality_frameworks OWNER TO postgres;

--
-- TOC entry 5874 (class 0 OID 0)
-- Dependencies: 301
-- Name: TABLE criticality_frameworks; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.criticality_frameworks IS 'Version-specific institutional frameworks defining resource criticality and strategic importance.';


--
-- TOC entry 5875 (class 0 OID 0)
-- Dependencies: 301
-- Name: COLUMN criticality_frameworks.jurisdiction; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.criticality_frameworks.jurisdiction IS 'Applicable jurisdiction, such as India, European Union or United States.';


--
-- TOC entry 5876 (class 0 OID 0)
-- Dependencies: 301
-- Name: COLUMN criticality_frameworks.framework_version; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.criticality_frameworks.framework_version IS 'Edition or version identifier distinguishing successive assessments.';


--
-- TOC entry 5877 (class 0 OID 0)
-- Dependencies: 301
-- Name: COLUMN criticality_frameworks.supply_risk_methodology; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.criticality_frameworks.supply_risk_methodology IS 'Framework-specific supply risk methodology and scoring scale.';


--
-- TOC entry 5878 (class 0 OID 0)
-- Dependencies: 301
-- Name: COLUMN criticality_frameworks.economic_importance_methodology; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.criticality_frameworks.economic_importance_methodology IS 'Framework-specific economic importance methodology and scoring scale.';


--
-- TOC entry 300 (class 1259 OID 26909)
-- Name: criticality_frameworks_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.criticality_frameworks ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.criticality_frameworks_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 293 (class 1259 OID 26400)
-- Name: energy_requirement_sources; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.energy_requirement_sources (
    energy_requirement_id bigint NOT NULL,
    resource_source_id bigint NOT NULL,
    locator text
);


ALTER TABLE public.energy_requirement_sources OWNER TO postgres;

--
-- TOC entry 5879 (class 0 OID 0)
-- Dependencies: 293
-- Name: COLUMN energy_requirement_sources.locator; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.energy_requirement_sources.locator IS 'Page, section, table, figure or dataset record supporting the associated observation.';


--
-- TOC entry 234 (class 1259 OID 24932)
-- Name: energy_requirements; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.energy_requirements (
    id bigint NOT NULL,
    uuid uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    technology_id bigint NOT NULL,
    resource_id bigint NOT NULL,
    lifecycle_stage_id bigint,
    description text,
    power_requirement_kw numeric,
    functional_unit text,
    functional_unit_quantity numeric,
    energy_type text,
    energy_efficiency_percentage numeric(7,4),
    emission_factor_kgco2e_per_kwh numeric,
    reference_year integer,
    estimation_method text,
    assumptions text,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    quantity numeric,
    quantity_min numeric,
    quantity_max numeric,
    basis_description text,
    observation_status text,
    reported_value_text text,
    conversion_note text,
    unit_id bigint,
    CONSTRAINT chk_energy_efficiency CHECK (((energy_efficiency_percentage >= (0)::numeric) AND (energy_efficiency_percentage <= (100)::numeric))),
    CONSTRAINT chk_energy_emission_factor CHECK ((emission_factor_kgco2e_per_kwh >= (0)::numeric)),
    CONSTRAINT chk_energy_functional_quantity CHECK ((functional_unit_quantity > (0)::numeric)),
    CONSTRAINT chk_energy_power CHECK ((power_requirement_kw >= (0)::numeric)),
    CONSTRAINT chk_energy_requirements_basis_nonempty CHECK ((length(btrim(basis_description)) > 0)),
    CONSTRAINT chk_energy_requirements_name CHECK ((length(btrim(name)) > 0)),
    CONSTRAINT chk_energy_requirements_observation_status CHECK ((observation_status = ANY (ARRAY['reported'::text, 'calculated'::text, 'estimated'::text, 'assumed'::text, 'illustrative'::text]))),
    CONSTRAINT chk_energy_requirements_quantity CHECK (((quantity >= (0)::numeric) AND (quantity <> ALL (ARRAY['NaN'::numeric, 'Infinity'::numeric, '-Infinity'::numeric])))),
    CONSTRAINT chk_energy_requirements_quantity_metadata CHECK (((num_nonnulls(quantity, quantity_min, quantity_max) = 0) OR ((unit_id IS NOT NULL) AND (basis_description IS NOT NULL) AND (length(btrim(basis_description)) > 0) AND (observation_status IS NOT NULL)))),
    CONSTRAINT chk_energy_requirements_range CHECK ((((quantity_min IS NULL) OR ((quantity_min >= (0)::numeric) AND (quantity_min <> ALL (ARRAY['NaN'::numeric, 'Infinity'::numeric, '-Infinity'::numeric])))) AND ((quantity_max IS NULL) OR ((quantity_max >= (0)::numeric) AND (quantity_max <> ALL (ARRAY['NaN'::numeric, 'Infinity'::numeric, '-Infinity'::numeric])))) AND ((quantity_min IS NULL) OR (quantity_max IS NULL) OR (quantity_min <= quantity_max)) AND ((quantity_min IS NULL) OR (quantity IS NULL) OR (quantity_min <= quantity)) AND ((quantity_max IS NULL) OR (quantity IS NULL) OR (quantity <= quantity_max)))),
    CONSTRAINT chk_energy_requirements_reference_year CHECK (((reference_year >= 1900) AND (reference_year <= 2100)))
);


ALTER TABLE public.energy_requirements OWNER TO postgres;

--
-- TOC entry 5880 (class 0 OID 0)
-- Dependencies: 234
-- Name: TABLE energy_requirements; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.energy_requirements IS 'Energy dependencies of technologies, including adopted quantities, ranges, units, functional bases and observation status.';


--
-- TOC entry 5881 (class 0 OID 0)
-- Dependencies: 234
-- Name: COLUMN energy_requirements.quantity; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.energy_requirements.quantity IS 'Adopted energy requirement expressed using the recorded unit and functional basis.';


--
-- TOC entry 5882 (class 0 OID 0)
-- Dependencies: 234
-- Name: COLUMN energy_requirements.basis_description; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.energy_requirements.basis_description IS 'Functional basis, such as vehicle-kilometre or nominal battery pack capacity.';


--
-- TOC entry 5883 (class 0 OID 0)
-- Dependencies: 234
-- Name: COLUMN energy_requirements.unit_id; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.energy_requirements.unit_id IS 'Measurement unit associated with the adopted energy requirement and its range.';


--
-- TOC entry 258 (class 1259 OID 25523)
-- Name: energy_requirements_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.energy_requirements ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.energy_requirements_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 278 (class 1259 OID 25945)
-- Name: eol_pathway_recovery_methods; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.eol_pathway_recovery_methods (
    eol_pathway_id bigint NOT NULL,
    recovery_method_id bigint NOT NULL
);


ALTER TABLE public.eol_pathway_recovery_methods OWNER TO postgres;

--
-- TOC entry 239 (class 1259 OID 24947)
-- Name: eol_pathways; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.eol_pathways (
    id bigint NOT NULL,
    uuid uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    lifecycle_stage_id bigint,
    description text,
    pathway_type text NOT NULL,
    eligibility_criteria text,
    collection_requirements text,
    technical_limitations text,
    regulatory_requirements text,
    environmental_implications text,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT chk_eol_pathways_name CHECK ((length(btrim(name)) > 0)),
    CONSTRAINT chk_eol_pathways_type CHECK ((pathway_type = ANY (ARRAY['repair'::text, 'refurbishment'::text, 'reuse'::text, 'second_life'::text, 'remanufacturing'::text, 'recycling'::text, 'energy_recovery'::text, 'disposal'::text])))
);


ALTER TABLE public.eol_pathways OWNER TO postgres;

--
-- TOC entry 263 (class 1259 OID 25613)
-- Name: eol_pathways_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.eol_pathways ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.eol_pathways_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 223 (class 1259 OID 24899)
-- Name: lifecycle_stage; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.lifecycle_stage (
    id bigint NOT NULL,
    uuid uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    description text,
    stage_code text,
    stage_order integer NOT NULL,
    system_boundary text NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT chk_lifecycle_stage_boundary CHECK ((system_boundary = ANY (ARRAY['external'::text, 'urban'::text]))),
    CONSTRAINT chk_lifecycle_stage_name CHECK ((length(btrim(name)) > 0)),
    CONSTRAINT chk_lifecycle_stage_order CHECK ((stage_order > 0))
);


ALTER TABLE public.lifecycle_stage OWNER TO postgres;

--
-- TOC entry 5884 (class 0 OID 0)
-- Dependencies: 223
-- Name: COLUMN lifecycle_stage.system_boundary; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.lifecycle_stage.system_boundary IS 'Default analytical classification of the lifecycle stage relative to the urban system boundary.';


--
-- TOC entry 247 (class 1259 OID 25325)
-- Name: lifecycle_stage_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.lifecycle_stage ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.lifecycle_stage_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 292 (class 1259 OID 26383)
-- Name: material_requirement_sources; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.material_requirement_sources (
    material_requirement_id bigint NOT NULL,
    resource_source_id bigint NOT NULL,
    locator text
);


ALTER TABLE public.material_requirement_sources OWNER TO postgres;

--
-- TOC entry 5885 (class 0 OID 0)
-- Dependencies: 292
-- Name: COLUMN material_requirement_sources.locator; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.material_requirement_sources.locator IS 'Page, section, table, figure or dataset record supporting the associated observation.';


--
-- TOC entry 233 (class 1259 OID 24929)
-- Name: material_requirements; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.material_requirements (
    id bigint NOT NULL,
    uuid uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    technology_id bigint NOT NULL,
    resource_id bigint NOT NULL,
    lifecycle_stage_id bigint,
    description text,
    functional_unit text,
    functional_unit_quantity numeric,
    material_grade text,
    purity_percentage numeric(7,4),
    recycled_content_percentage numeric(7,4),
    reference_year integer,
    estimation_method text,
    assumptions text,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    component text,
    quantity numeric,
    quantity_min numeric,
    quantity_max numeric,
    basis_description text,
    observation_status text,
    reported_value_text text,
    conversion_note text,
    unit_id bigint,
    CONSTRAINT chk_material_functional_quantity CHECK ((functional_unit_quantity > (0)::numeric)),
    CONSTRAINT chk_material_purity CHECK (((purity_percentage >= (0)::numeric) AND (purity_percentage <= (100)::numeric))),
    CONSTRAINT chk_material_recycled_content CHECK (((recycled_content_percentage >= (0)::numeric) AND (recycled_content_percentage <= (100)::numeric))),
    CONSTRAINT chk_material_requirements_basis_nonempty CHECK ((length(btrim(basis_description)) > 0)),
    CONSTRAINT chk_material_requirements_name CHECK ((length(btrim(name)) > 0)),
    CONSTRAINT chk_material_requirements_observation_status CHECK ((observation_status = ANY (ARRAY['reported'::text, 'calculated'::text, 'estimated'::text, 'assumed'::text, 'illustrative'::text]))),
    CONSTRAINT chk_material_requirements_quantity CHECK (((quantity >= (0)::numeric) AND (quantity <> ALL (ARRAY['NaN'::numeric, 'Infinity'::numeric, '-Infinity'::numeric])))),
    CONSTRAINT chk_material_requirements_quantity_metadata CHECK (((num_nonnulls(quantity, quantity_min, quantity_max) = 0) OR ((unit_id IS NOT NULL) AND (basis_description IS NOT NULL) AND (length(btrim(basis_description)) > 0) AND (observation_status IS NOT NULL)))),
    CONSTRAINT chk_material_requirements_range CHECK ((((quantity_min IS NULL) OR ((quantity_min >= (0)::numeric) AND (quantity_min <> ALL (ARRAY['NaN'::numeric, 'Infinity'::numeric, '-Infinity'::numeric])))) AND ((quantity_max IS NULL) OR ((quantity_max >= (0)::numeric) AND (quantity_max <> ALL (ARRAY['NaN'::numeric, 'Infinity'::numeric, '-Infinity'::numeric])))) AND ((quantity_min IS NULL) OR (quantity_max IS NULL) OR (quantity_min <= quantity_max)) AND ((quantity_min IS NULL) OR (quantity IS NULL) OR (quantity_min <= quantity)) AND ((quantity_max IS NULL) OR (quantity IS NULL) OR (quantity <= quantity_max)))),
    CONSTRAINT chk_material_requirements_reference_year CHECK (((reference_year >= 1900) AND (reference_year <= 2100)))
);


ALTER TABLE public.material_requirements OWNER TO postgres;

--
-- TOC entry 5886 (class 0 OID 0)
-- Dependencies: 233
-- Name: TABLE material_requirements; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.material_requirements IS 'Material dependencies of technologies, including adopted quantities, ranges, units, functional bases and observation status.';


--
-- TOC entry 5887 (class 0 OID 0)
-- Dependencies: 233
-- Name: COLUMN material_requirements.component; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.material_requirements.component IS 'Technology component requiring the resource, such as cathode, anode or current collector.';


--
-- TOC entry 5888 (class 0 OID 0)
-- Dependencies: 233
-- Name: COLUMN material_requirements.quantity; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.material_requirements.quantity IS 'Adopted material requirement expressed using the recorded unit and functional basis.';


--
-- TOC entry 5889 (class 0 OID 0)
-- Dependencies: 233
-- Name: COLUMN material_requirements.basis_description; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.material_requirements.basis_description IS 'Functional basis, including the denominator and relevant system boundary.';


--
-- TOC entry 5890 (class 0 OID 0)
-- Dependencies: 233
-- Name: COLUMN material_requirements.unit_id; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.material_requirements.unit_id IS 'Measurement unit associated with the adopted material requirement and its range.';


--
-- TOC entry 257 (class 1259 OID 25505)
-- Name: material_requirements_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.material_requirements ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.material_requirements_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 299 (class 1259 OID 26867)
-- Name: measurement_units; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.measurement_units (
    id bigint NOT NULL,
    uuid uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    symbol text NOT NULL,
    quantity_kind text NOT NULL,
    conversion_factor numeric DEFAULT 1 NOT NULL,
    canonical_unit_id bigint,
    description text,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT chk_measurement_units_canonical_factor CHECK (((canonical_unit_id IS NOT NULL) OR (conversion_factor = (1)::numeric))),
    CONSTRAINT chk_measurement_units_conversion_factor CHECK (((conversion_factor > (0)::numeric) AND (conversion_factor < 'Infinity'::numeric))),
    CONSTRAINT chk_measurement_units_name CHECK ((length(btrim(name)) > 0)),
    CONSTRAINT chk_measurement_units_quantity_kind CHECK ((length(btrim(quantity_kind)) > 0)),
    CONSTRAINT chk_measurement_units_quantity_kind_vocab CHECK ((quantity_kind = ANY (ARRAY['mass'::text, 'volume'::text, 'energy'::text, 'power'::text, 'distance'::text, 'area'::text, 'duration'::text, 'calendar_duration'::text, 'count'::text, 'vehicle_count'::text, 'battery_count'::text, 'cycle_count'::text, 'annual_mass_flow'::text, 'annual_energy_flow'::text, 'annual_vehicle_flow'::text, 'annual_battery_flow'::text, 'operational_energy_intensity'::text, 'energy_intensity_mass'::text, 'manufacturing_energy_intensity'::text, 'energy_intensity_vehicle'::text, 'energy_intensity_battery'::text, 'material_intensity_battery_capacity'::text, 'material_intensity_vehicle'::text, 'material_intensity_battery'::text, 'material_intensity_mass'::text, 'material_intensity_unit'::text, 'water_intensity_mass'::text, 'greenhouse_gas_emissions'::text, 'carbon_dioxide_emissions'::text, 'electricity_emissions_intensity'::text, 'electricity_co2_intensity'::text, 'transport_emissions_intensity'::text, 'material_emissions_intensity'::text, 'vehicle_emissions_intensity'::text, 'battery_emissions_intensity'::text, 'percentage'::text, 'dimensionless_ratio'::text, 'vehicle_mobility_service'::text, 'passenger_mobility_service'::text, 'freight_mobility_service'::text, 'monetary_value_usd'::text, 'annual_monetary_value'::text, 'mass_cost_intensity'::text, 'energy_cost_intensity'::text, 'vehicle_cost_intensity'::text, 'battery_cost_intensity'::text, 'abatement_cost_intensity'::text]))),
    CONSTRAINT chk_measurement_units_self_reference CHECK (((canonical_unit_id IS NULL) OR (canonical_unit_id <> id))),
    CONSTRAINT chk_measurement_units_symbol CHECK ((length(btrim(symbol)) > 0))
);


ALTER TABLE public.measurement_units OWNER TO postgres;

--
-- TOC entry 5891 (class 0 OID 0)
-- Dependencies: 299
-- Name: TABLE measurement_units; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.measurement_units IS 'Registry of standardised measurement units, quantity kinds and multiplicative conversion factors.';


--
-- TOC entry 5892 (class 0 OID 0)
-- Dependencies: 299
-- Name: COLUMN measurement_units.quantity_kind; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.measurement_units.quantity_kind IS 'Semantic measurement classification. Different functional denominators require different quantity kinds.';


--
-- TOC entry 5893 (class 0 OID 0)
-- Dependencies: 299
-- Name: COLUMN measurement_units.conversion_factor; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.measurement_units.conversion_factor IS 'Multiply the recorded value by this factor to obtain the equivalent canonical-unit value.';


--
-- TOC entry 5894 (class 0 OID 0)
-- Dependencies: 299
-- Name: COLUMN measurement_units.canonical_unit_id; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.measurement_units.canonical_unit_id IS 'References the canonical unit of the same quantity kind. NULL identifies a canonical unit.';


--
-- TOC entry 298 (class 1259 OID 26866)
-- Name: measurement_units_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.measurement_units ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.measurement_units_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 224 (class 1259 OID 24902)
-- Name: problem; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.problem (
    id bigint NOT NULL,
    uuid uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    description text,
    environmental_impact text,
    emission_source text,
    affected_system text,
    assessment_method text,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT chk_problem_name CHECK ((length(btrim(name)) > 0))
);


ALTER TABLE public.problem OWNER TO postgres;

--
-- TOC entry 248 (class 1259 OID 25343)
-- Name: problem_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.problem ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.problem_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 228 (class 1259 OID 24914)
-- Name: provider; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.provider (
    id bigint NOT NULL,
    uuid uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    legal_name text,
    description text,
    provider_type text,
    country_code character varying(2),
    website text,
    registration_identifier text,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    location_id bigint,
    CONSTRAINT chk_provider_country_code CHECK (((country_code)::text ~ '^[A-Z]{2}$'::text)),
    CONSTRAINT chk_provider_name CHECK ((length(btrim(name)) > 0)),
    CONSTRAINT chk_provider_type CHECK ((provider_type = ANY (ARRAY['manufacturer'::text, 'operator'::text, 'recycler'::text, 'utility'::text, 'public_agency'::text, 'other'::text])))
);


ALTER TABLE public.provider OWNER TO postgres;

--
-- TOC entry 252 (class 1259 OID 25415)
-- Name: provider_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.provider ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.provider_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 289 (class 1259 OID 26269)
-- Name: recovered_material_input_flows; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.recovered_material_input_flows (
    recovered_material_id bigint NOT NULL,
    resource_flow_id bigint NOT NULL
);


ALTER TABLE public.recovered_material_input_flows OWNER TO postgres;

--
-- TOC entry 5895 (class 0 OID 0)
-- Dependencies: 289
-- Name: TABLE recovered_material_input_flows; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.recovered_material_input_flows IS 'Associates recovered material records with incoming feedstock flows.';


--
-- TOC entry 295 (class 1259 OID 26434)
-- Name: recovered_material_sources; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.recovered_material_sources (
    recovered_material_id bigint NOT NULL,
    resource_source_id bigint NOT NULL,
    locator text
);


ALTER TABLE public.recovered_material_sources OWNER TO postgres;

--
-- TOC entry 5896 (class 0 OID 0)
-- Dependencies: 295
-- Name: COLUMN recovered_material_sources.locator; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.recovered_material_sources.locator IS 'Page, section, table, figure or dataset record supporting the associated observation.';


--
-- TOC entry 241 (class 1259 OID 24953)
-- Name: recovered_materials; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.recovered_materials (
    id bigint NOT NULL,
    uuid uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    resource_id bigint NOT NULL,
    recovery_method_id bigint NOT NULL,
    eol_pathway_id bigint NOT NULL,
    description text,
    input_quantity_kg numeric,
    recovered_quantity_kg numeric,
    purity_percentage numeric(7,4),
    material_grade text,
    intended_application text,
    recovery_date date,
    period_start date,
    period_end date,
    estimation_method text,
    assumptions text,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    product_form text,
    grade text,
    recovery_yield numeric,
    recovery_yield_min numeric,
    recovery_yield_max numeric,
    observation_status text,
    reported_value_text text,
    conversion_note text,
    CONSTRAINT chk_recovered_input_quantity CHECK ((input_quantity_kg >= (0)::numeric)),
    CONSTRAINT chk_recovered_material_period CHECK ((period_end >= period_start)),
    CONSTRAINT chk_recovered_material_purity CHECK (((purity_percentage >= (0)::numeric) AND (purity_percentage <= (100)::numeric))),
    CONSTRAINT chk_recovered_materials_grade CHECK ((grade = ANY (ARRAY['battery_grade'::text, 'technical_grade'::text, 'unspecified'::text]))),
    CONSTRAINT chk_recovered_materials_name CHECK ((length(btrim(name)) > 0)),
    CONSTRAINT chk_recovered_materials_observation_status CHECK ((observation_status = ANY (ARRAY['reported'::text, 'calculated'::text, 'estimated'::text, 'assumed'::text, 'illustrative'::text]))),
    CONSTRAINT chk_recovered_materials_yield CHECK (((recovery_yield >= (0)::numeric) AND (recovery_yield <= (100)::numeric))),
    CONSTRAINT chk_recovered_materials_yield_range CHECK ((((recovery_yield_min IS NULL) OR ((recovery_yield_min >= (0)::numeric) AND (recovery_yield_min <= (100)::numeric))) AND ((recovery_yield_max IS NULL) OR ((recovery_yield_max >= (0)::numeric) AND (recovery_yield_max <= (100)::numeric))) AND ((recovery_yield_min IS NULL) OR (recovery_yield_max IS NULL) OR (recovery_yield_min <= recovery_yield_max)) AND ((recovery_yield_min IS NULL) OR (recovery_yield IS NULL) OR (recovery_yield_min <= recovery_yield)) AND ((recovery_yield_max IS NULL) OR (recovery_yield IS NULL) OR (recovery_yield <= recovery_yield_max)))),
    CONSTRAINT chk_recovered_materials_yield_status CHECK (((num_nonnulls(recovery_yield, recovery_yield_min, recovery_yield_max) = 0) OR (observation_status IS NOT NULL))),
    CONSTRAINT chk_recovered_output_quantity CHECK ((recovered_quantity_kg >= (0)::numeric))
);


ALTER TABLE public.recovered_materials OWNER TO postgres;

--
-- TOC entry 5897 (class 0 OID 0)
-- Dependencies: 241
-- Name: COLUMN recovered_materials.product_form; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.recovered_materials.product_form IS 'Chemical or physical form of the recovered output.';


--
-- TOC entry 5898 (class 0 OID 0)
-- Dependencies: 241
-- Name: COLUMN recovered_materials.grade; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.recovered_materials.grade IS 'Reported recovered-material grade. Battery-grade classification requires supporting evidence.';


--
-- TOC entry 5899 (class 0 OID 0)
-- Dependencies: 241
-- Name: COLUMN recovered_materials.recovery_yield; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.recovered_materials.recovery_yield IS 'Target-resource recovery yield expressed as a percentage from 0 to 100.';


--
-- TOC entry 265 (class 1259 OID 25649)
-- Name: recovered_materials_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.recovered_materials ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.recovered_materials_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 288 (class 1259 OID 26202)
-- Name: recovery_method_technologies; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.recovery_method_technologies (
    recovery_method_id bigint NOT NULL,
    technology_id bigint NOT NULL
);


ALTER TABLE public.recovery_method_technologies OWNER TO postgres;

--
-- TOC entry 5900 (class 0 OID 0)
-- Dependencies: 288
-- Name: TABLE recovery_method_technologies; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.recovery_method_technologies IS 'Associates recovery methods with technologies whose end-of-life products they process.';


--
-- TOC entry 240 (class 1259 OID 24950)
-- Name: recovery_methods; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.recovery_methods (
    id bigint NOT NULL,
    uuid uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    description text,
    process_description text,
    feedstock_requirements text,
    operating_conditions text,
    technology_readiness_level smallint,
    environmental_impacts text,
    technical_limitations text,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    method_type text NOT NULL,
    CONSTRAINT chk_recovery_methods_name CHECK ((length(btrim(name)) > 0)),
    CONSTRAINT chk_recovery_methods_readiness CHECK (((technology_readiness_level >= 1) AND (technology_readiness_level <= 9))),
    CONSTRAINT chk_recovery_methods_type CHECK ((method_type = ANY (ARRAY['mechanical'::text, 'pyrometallurgical'::text, 'hydrometallurgical'::text, 'direct_recycling'::text, 'other'::text])))
);


ALTER TABLE public.recovery_methods OWNER TO postgres;

--
-- TOC entry 264 (class 1259 OID 25631)
-- Name: recovery_methods_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.recovery_methods ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.recovery_methods_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 232 (class 1259 OID 24926)
-- Name: resource_categories; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.resource_categories (
    id bigint NOT NULL,
    uuid uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    description text,
    category_code text,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT chk_resource_categories_name CHECK ((length(btrim(name)) > 0))
);


ALTER TABLE public.resource_categories OWNER TO postgres;

--
-- TOC entry 256 (class 1259 OID 25487)
-- Name: resource_categories_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.resource_categories ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.resource_categories_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 303 (class 1259 OID 26945)
-- Name: resource_criticality_assessments; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.resource_criticality_assessments (
    id bigint NOT NULL,
    uuid uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    resource_id bigint NOT NULL,
    criticality_framework_id bigint CONSTRAINT resource_criticality_assessme_criticality_framework_id_not_null NOT NULL,
    is_critical boolean,
    is_strategic boolean,
    supply_risk_score numeric,
    economic_importance_score numeric,
    assessment_year integer NOT NULL,
    observation_status text NOT NULL,
    resource_source_id bigint NOT NULL,
    source_locator text,
    assessment_notes text,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT chk_resource_criticality_assessment_content CHECK (((num_nonnulls(is_critical, is_strategic, supply_risk_score, economic_importance_score) > 0) OR ((assessment_notes IS NOT NULL) AND (length(btrim(assessment_notes)) > 0)))),
    CONSTRAINT chk_resource_criticality_economic_importance CHECK ((economic_importance_score <> ALL (ARRAY['NaN'::numeric, 'Infinity'::numeric, '-Infinity'::numeric]))),
    CONSTRAINT chk_resource_criticality_name CHECK ((length(btrim(name)) > 0)),
    CONSTRAINT chk_resource_criticality_status CHECK ((observation_status = ANY (ARRAY['reported'::text, 'calculated'::text, 'estimated'::text, 'assumed'::text, 'illustrative'::text]))),
    CONSTRAINT chk_resource_criticality_supply_risk CHECK ((supply_risk_score <> ALL (ARRAY['NaN'::numeric, 'Infinity'::numeric, '-Infinity'::numeric]))),
    CONSTRAINT chk_resource_criticality_year CHECK (((assessment_year >= 1900) AND (assessment_year <= 2100)))
);


ALTER TABLE public.resource_criticality_assessments OWNER TO postgres;

--
-- TOC entry 5901 (class 0 OID 0)
-- Dependencies: 303
-- Name: TABLE resource_criticality_assessments; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.resource_criticality_assessments IS 'Associative entity recording resource-specific classifications under individual criticality framework editions.';


--
-- TOC entry 5902 (class 0 OID 0)
-- Dependencies: 303
-- Name: COLUMN resource_criticality_assessments.is_critical; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.resource_criticality_assessments.is_critical IS 'TRUE: explicitly classified as critical. FALSE: explicitly assessed and not classified as critical. NULL: unavailable or not assessed.';


--
-- TOC entry 5903 (class 0 OID 0)
-- Dependencies: 303
-- Name: COLUMN resource_criticality_assessments.is_strategic; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.resource_criticality_assessments.is_strategic IS 'TRUE: explicitly classified as strategic. FALSE: explicitly assessed and not classified as strategic. NULL: unavailable or not assessed.';


--
-- TOC entry 5904 (class 0 OID 0)
-- Dependencies: 303
-- Name: COLUMN resource_criticality_assessments.supply_risk_score; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.resource_criticality_assessments.supply_risk_score IS 'Original framework-specific supply risk score. No cross-framework normalisation is implied.';


--
-- TOC entry 5905 (class 0 OID 0)
-- Dependencies: 303
-- Name: COLUMN resource_criticality_assessments.economic_importance_score; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.resource_criticality_assessments.economic_importance_score IS 'Original framework-specific economic importance score. No cross-framework normalisation is implied.';


--
-- TOC entry 302 (class 1259 OID 26944)
-- Name: resource_criticality_assessments_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.resource_criticality_assessments ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.resource_criticality_assessments_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 280 (class 1259 OID 26038)
-- Name: resource_flow_sources; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.resource_flow_sources (
    resource_flow_id bigint NOT NULL,
    resource_source_id bigint NOT NULL,
    locator text
);


ALTER TABLE public.resource_flow_sources OWNER TO postgres;

--
-- TOC entry 5906 (class 0 OID 0)
-- Dependencies: 280
-- Name: COLUMN resource_flow_sources.locator; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.resource_flow_sources.locator IS 'Page, section, table, figure or dataset record supporting the associated observation.';


--
-- TOC entry 242 (class 1259 OID 24956)
-- Name: resource_flows; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.resource_flows (
    id bigint NOT NULL,
    uuid uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    resource_id bigint NOT NULL,
    origin_location_id bigint,
    destination_location_id bigint,
    supply_chain_stage_id bigint,
    urban_deployment_id bigint,
    recovered_material_id bigint,
    origin_supply_chain_stage_id bigint,
    destination_supply_chain_stage_id bigint,
    origin_urban_deployment_id bigint,
    destination_urban_deployment_id bigint,
    material_requirement_id bigint,
    energy_requirement_id bigint,
    eol_pathway_id bigint,
    recovery_method_id bigint,
    quantity numeric,
    period_start date,
    period_end date,
    description text,
    flow_type text NOT NULL,
    flow_status text NOT NULL,
    transport_mode text,
    transport_distance_km numeric,
    transport_emissions_kgco2e numeric,
    measurement_method text,
    data_quality text,
    uncertainty_percentage numeric,
    assumptions text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    material_status text,
    quantity_min numeric,
    quantity_max numeric,
    observation_status text,
    reported_value_text text,
    conversion_note text,
    unit_id bigint,
    system_exit_reason text,
    CONSTRAINT chk_resource_flow_data_quality CHECK ((data_quality = ANY (ARRAY['high'::text, 'medium'::text, 'low'::text, 'unknown'::text]))),
    CONSTRAINT chk_resource_flow_period CHECK ((period_end >= period_start)),
    CONSTRAINT chk_resource_flow_status CHECK ((flow_status = ANY (ARRAY['observed'::text, 'estimated'::text, 'modelled'::text, 'projected'::text]))),
    CONSTRAINT chk_resource_flow_transport_distance CHECK ((transport_distance_km >= (0)::numeric)),
    CONSTRAINT chk_resource_flow_transport_emissions CHECK ((transport_emissions_kgco2e >= (0)::numeric)),
    CONSTRAINT chk_resource_flow_uncertainty CHECK ((uncertainty_percentage >= (0)::numeric)),
    CONSTRAINT chk_resource_flows_exact_destination CHECK ((((flow_type <> ALL (ARRAY['loss'::text, 'disposal'::text])) AND (num_nonnulls(destination_location_id, destination_supply_chain_stage_id, destination_urban_deployment_id) = 1)) OR ((flow_type = ANY (ARRAY['loss'::text, 'disposal'::text])) AND (num_nonnulls(destination_location_id, destination_supply_chain_stage_id, destination_urban_deployment_id) <= 1)))),
    CONSTRAINT chk_resource_flows_exact_origin CHECK ((num_nonnulls(origin_location_id, origin_supply_chain_stage_id, origin_urban_deployment_id) = 1)),
    CONSTRAINT chk_resource_flows_legacy_supply_chain_stage_id CHECK ((supply_chain_stage_id IS NULL)),
    CONSTRAINT chk_resource_flows_legacy_urban_deployment_id CHECK ((urban_deployment_id IS NULL)),
    CONSTRAINT chk_resource_flows_material_status CHECK ((material_status = ANY (ARRAY['primary'::text, 'secondary'::text]))),
    CONSTRAINT chk_resource_flows_name CHECK ((length(btrim(name)) > 0)),
    CONSTRAINT chk_resource_flows_observation_status CHECK ((observation_status = ANY (ARRAY['reported'::text, 'calculated'::text, 'estimated'::text, 'assumed'::text, 'illustrative'::text]))),
    CONSTRAINT chk_resource_flows_quantity_finite CHECK (((quantity >= (0)::numeric) AND (quantity <> ALL (ARRAY['NaN'::numeric, 'Infinity'::numeric, '-Infinity'::numeric])))),
    CONSTRAINT chk_resource_flows_quantity_status CHECK (((num_nonnulls(quantity, quantity_min, quantity_max) = 0) OR ((unit_id IS NOT NULL) AND (observation_status IS NOT NULL)))),
    CONSTRAINT chk_resource_flows_range CHECK ((((quantity_min IS NULL) OR ((quantity_min >= (0)::numeric) AND (quantity_min <> ALL (ARRAY['NaN'::numeric, 'Infinity'::numeric, '-Infinity'::numeric])))) AND ((quantity_max IS NULL) OR ((quantity_max >= (0)::numeric) AND (quantity_max <> ALL (ARRAY['NaN'::numeric, 'Infinity'::numeric, '-Infinity'::numeric])))) AND ((quantity_min IS NULL) OR (quantity_max IS NULL) OR (quantity_min <= quantity_max)) AND ((quantity_min IS NULL) OR (quantity IS NULL) OR (quantity_min <= quantity)) AND ((quantity_max IS NULL) OR (quantity IS NULL) OR (quantity <= quantity_max)))),
    CONSTRAINT chk_resource_flows_recovery_output CHECK (((flow_type <> 'recovery'::text) OR (recovered_material_id IS NOT NULL))),
    CONSTRAINT chk_resource_flows_system_exit CHECK ((((num_nonnulls(destination_location_id, destination_supply_chain_stage_id, destination_urban_deployment_id) = 0) AND (flow_type = ANY (ARRAY['loss'::text, 'disposal'::text])) AND (system_exit_reason IS NOT NULL) AND (length(btrim(system_exit_reason)) > 0)) OR ((num_nonnulls(destination_location_id, destination_supply_chain_stage_id, destination_urban_deployment_id) = 1) AND (system_exit_reason IS NULL)))),
    CONSTRAINT chk_resource_flows_type CHECK ((flow_type = ANY (ARRAY['transfer'::text, 'loss'::text, 'recovery'::text, 'disposal'::text])))
);


ALTER TABLE public.resource_flows OWNER TO postgres;

--
-- TOC entry 5907 (class 0 OID 0)
-- Dependencies: 242
-- Name: TABLE resource_flows; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.resource_flows IS 'Directional physical material and energy movements between system nodes.';


--
-- TOC entry 5908 (class 0 OID 0)
-- Dependencies: 242
-- Name: COLUMN resource_flows.supply_chain_stage_id; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.resource_flows.supply_chain_stage_id IS 'Deprecated undirected relationship. Retained pending Section 3 removal. New records must leave this column NULL.';


--
-- TOC entry 5909 (class 0 OID 0)
-- Dependencies: 242
-- Name: COLUMN resource_flows.urban_deployment_id; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.resource_flows.urban_deployment_id IS 'Deprecated undirected relationship. Retained pending Section 3 removal. New records must leave this column NULL.';


--
-- TOC entry 5910 (class 0 OID 0)
-- Dependencies: 242
-- Name: COLUMN resource_flows.recovered_material_id; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.resource_flows.recovered_material_id IS 'Identifies the recovered material represented by an outgoing recovery flow.';


--
-- TOC entry 5911 (class 0 OID 0)
-- Dependencies: 242
-- Name: COLUMN resource_flows.flow_type; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.resource_flows.flow_type IS 'Physical movement classification: transfer, loss, recovery or disposal.';


--
-- TOC entry 5912 (class 0 OID 0)
-- Dependencies: 242
-- Name: COLUMN resource_flows.flow_status; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.resource_flows.flow_status IS 'Mode of the quantity: observed, estimated, modelled or projected. Evidence basis is in observation_status.';


--
-- TOC entry 5913 (class 0 OID 0)
-- Dependencies: 242
-- Name: COLUMN resource_flows.material_status; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.resource_flows.material_status IS 'Primary or secondary material origin. NULL for energy or unspecified origin.';


--
-- TOC entry 5914 (class 0 OID 0)
-- Dependencies: 242
-- Name: COLUMN resource_flows.reported_value_text; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.resource_flows.reported_value_text IS 'Original quantity and unit as presented by the source.';


--
-- TOC entry 5915 (class 0 OID 0)
-- Dependencies: 242
-- Name: COLUMN resource_flows.conversion_note; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.resource_flows.conversion_note IS 'Conversion method and assumptions used to standardise the reported quantity.';


--
-- TOC entry 5916 (class 0 OID 0)
-- Dependencies: 242
-- Name: COLUMN resource_flows.unit_id; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.resource_flows.unit_id IS 'Measurement unit associated with the physical resource flow quantity and its range.';


--
-- TOC entry 5917 (class 0 OID 0)
-- Dependencies: 242
-- Name: COLUMN resource_flows.system_exit_reason; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.resource_flows.system_exit_reason IS 'Explicit reason for a loss or disposal flow leaving the represented system without a destination node.';


--
-- TOC entry 266 (class 1259 OID 25667)
-- Name: resource_flows_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.resource_flows ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.resource_flows_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 237 (class 1259 OID 24941)
-- Name: resource_locations; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.resource_locations (
    id bigint NOT NULL,
    uuid uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    description text,
    location_type text,
    country_code character varying(2),
    administrative_region text,
    city text,
    latitude numeric(9,6),
    longitude numeric(9,6),
    coordinate_reference_system text DEFAULT 'EPSG:4326'::text,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    subdivision_code character varying(6),
    urban_region text,
    CONSTRAINT chk_resource_locations_coordinate_pair CHECK ((((latitude IS NULL) AND (longitude IS NULL)) OR ((latitude IS NOT NULL) AND (longitude IS NOT NULL)))),
    CONSTRAINT chk_resource_locations_country_code CHECK (((country_code)::text ~ '^[A-Z]{2}$'::text)),
    CONSTRAINT chk_resource_locations_country_required CHECK (((location_type IS NULL) OR (location_type = ANY (ARRAY['region'::text, 'other'::text])) OR (country_code IS NOT NULL))),
    CONSTRAINT chk_resource_locations_country_row CHECK (((location_type IS DISTINCT FROM 'country'::text) OR ((subdivision_code IS NULL) AND (city IS NULL) AND (urban_region IS NULL)))),
    CONSTRAINT chk_resource_locations_latitude CHECK (((latitude >= ('-90'::integer)::numeric) AND (latitude <= (90)::numeric))),
    CONSTRAINT chk_resource_locations_longitude CHECK (((longitude >= ('-180'::integer)::numeric) AND (longitude <= (180)::numeric))),
    CONSTRAINT chk_resource_locations_name CHECK ((length(btrim(name)) > 0)),
    CONSTRAINT chk_resource_locations_subdivision_code CHECK (((subdivision_code IS NULL) OR (((subdivision_code)::text ~ '^[A-Z]{2}-[A-Z0-9]{1,3}$'::text) AND (country_code IS NOT NULL) AND ("left"((subdivision_code)::text, 2) = (country_code)::text)))),
    CONSTRAINT chk_resource_locations_type CHECK ((location_type = ANY (ARRAY['country'::text, 'region'::text, 'city'::text, 'extraction_site'::text, 'processing_facility'::text, 'manufacturing_facility'::text, 'deployment_site'::text, 'recovery_facility'::text, 'disposal_site'::text, 'transport_hub'::text, 'other'::text]))),
    CONSTRAINT chk_resource_locations_urban_region CHECK (((urban_region IS NULL) OR (length(btrim(urban_region)) > 0)))
);


ALTER TABLE public.resource_locations OWNER TO postgres;

--
-- TOC entry 5918 (class 0 OID 0)
-- Dependencies: 237
-- Name: COLUMN resource_locations.subdivision_code; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.resource_locations.subdivision_code IS 'ISO 3166-2 subdivision code, e.g. IN-DL. Must begin with country_code.';


--
-- TOC entry 5919 (class 0 OID 0)
-- Dependencies: 237
-- Name: COLUMN resource_locations.urban_region; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.resource_locations.urban_region IS 'Named urban agglomeration that may span subdivisions, e.g. Delhi NCR. Groups locations without a hierarchy.';


--
-- TOC entry 261 (class 1259 OID 25577)
-- Name: resource_locations_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.resource_locations ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.resource_locations_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 279 (class 1259 OID 26021)
-- Name: resource_metric_sources; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.resource_metric_sources (
    resource_metric_id bigint NOT NULL,
    resource_source_id bigint NOT NULL,
    locator text
);


ALTER TABLE public.resource_metric_sources OWNER TO postgres;

--
-- TOC entry 5920 (class 0 OID 0)
-- Dependencies: 279
-- Name: COLUMN resource_metric_sources.locator; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.resource_metric_sources.locator IS 'Page, section, table, figure or dataset record supporting the associated observation.';


--
-- TOC entry 243 (class 1259 OID 24959)
-- Name: resource_metrics; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.resource_metrics (
    id bigint NOT NULL,
    uuid uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    resource_id bigint,
    resource_flow_id bigint,
    technology_id bigint,
    material_requirement_id bigint,
    energy_requirement_id bigint,
    supply_chain_stage_id bigint,
    urban_deployment_id bigint,
    recovered_material_id bigint,
    recovery_method_id bigint,
    abatement_profile_id bigint,
    metric_value numeric,
    period_start date,
    period_end date,
    description text,
    metric_type text,
    functional_unit text,
    functional_unit_quantity numeric,
    measurement_method text,
    reference_year integer,
    uncertainty_percentage numeric,
    data_quality text,
    observation_type text,
    assumptions text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    metric_kind text NOT NULL,
    value_min numeric,
    value_max numeric,
    location_id bigint,
    system_boundary text,
    observation_status text NOT NULL,
    reported_value_text text,
    conversion_note text,
    unit_id bigint,
    price_reference_year integer,
    price_basis text,
    economic_methodology text,
    CONSTRAINT chk_metric_data_quality CHECK ((data_quality = ANY (ARRAY['high'::text, 'medium'::text, 'low'::text, 'unknown'::text]))),
    CONSTRAINT chk_metric_functional_quantity CHECK ((functional_unit_quantity > (0)::numeric)),
    CONSTRAINT chk_metric_observation_type CHECK ((observation_type = ANY (ARRAY['observed'::text, 'estimated'::text, 'modelled'::text, 'projected'::text]))),
    CONSTRAINT chk_metric_uncertainty CHECK ((uncertainty_percentage >= (0)::numeric)),
    CONSTRAINT chk_resource_metric_period CHECK ((period_end >= period_start)),
    CONSTRAINT chk_resource_metrics_boundary_nonempty CHECK ((length(btrim(system_boundary)) > 0)),
    CONSTRAINT chk_resource_metrics_exact_subject CHECK ((num_nonnulls(resource_id, resource_flow_id, technology_id, material_requirement_id, energy_requirement_id, supply_chain_stage_id, urban_deployment_id, recovered_material_id, recovery_method_id, abatement_profile_id) = 1)),
    CONSTRAINT chk_resource_metrics_finite_values CHECK ((((metric_value IS NULL) OR (metric_value <> ALL (ARRAY['NaN'::numeric, 'Infinity'::numeric, '-Infinity'::numeric]))) AND ((value_min IS NULL) OR (value_min <> ALL (ARRAY['NaN'::numeric, 'Infinity'::numeric, '-Infinity'::numeric]))) AND ((value_max IS NULL) OR (value_max <> ALL (ARRAY['NaN'::numeric, 'Infinity'::numeric, '-Infinity'::numeric]))))),
    CONSTRAINT chk_resource_metrics_kind CHECK ((metric_kind = ANY (ARRAY['material_intensity'::text, 'energy_intensity'::text, 'emissions_intensity'::text, 'emissions_abatement'::text, 'recovery_yield'::text, 'recycled_content'::text, 'production_share'::text, 'capacity'::text, 'efficiency'::text, 'material_price'::text, 'processing_cost'::text, 'manufacturing_cost'::text, 'recycling_cost'::text, 'transport_cost'::text, 'capital_expenditure'::text, 'operating_expenditure'::text, 'recovered_material_value'::text, 'abatement_cost'::text, 'throughput'::text, 'capacity_utilisation'::text, 'break_even_throughput'::text, 'other'::text]))),
    CONSTRAINT chk_resource_metrics_name CHECK ((length(btrim(name)) > 0)),
    CONSTRAINT chk_resource_metrics_observation_status CHECK ((observation_status = ANY (ARRAY['reported'::text, 'calculated'::text, 'estimated'::text, 'assumed'::text, 'illustrative'::text]))),
    CONSTRAINT chk_resource_metrics_price_basis CHECK ((price_basis = ANY (ARRAY['nominal'::text, 'constant'::text]))),
    CONSTRAINT chk_resource_metrics_price_year CHECK (((price_reference_year >= 1900) AND (price_reference_year <= 2100))),
    CONSTRAINT chk_resource_metrics_range CHECK ((((value_min IS NULL) OR (value_max IS NULL) OR (value_min <= value_max)) AND ((value_min IS NULL) OR (metric_value IS NULL) OR (value_min <= metric_value)) AND ((value_max IS NULL) OR (metric_value IS NULL) OR (metric_value <= value_max)))),
    CONSTRAINT chk_resource_metrics_range_unit CHECK (((num_nonnulls(metric_value, value_min, value_max) = 0) OR ((unit_id IS NOT NULL) AND (observation_status IS NOT NULL))))
);


ALTER TABLE public.resource_metrics OWNER TO postgres;

--
-- TOC entry 5921 (class 0 OID 0)
-- Dependencies: 243
-- Name: TABLE resource_metrics; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.resource_metrics IS 'Quantitative observations associated with exactly one analytical subject, with independent geographic, temporal, methodological and measurement context.';


--
-- TOC entry 5922 (class 0 OID 0)
-- Dependencies: 243
-- Name: COLUMN resource_metrics.observation_type; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.resource_metrics.observation_type IS 'Mode of the value: observed, estimated, modelled or projected. Evidence basis is in observation_status.';


--
-- TOC entry 5923 (class 0 OID 0)
-- Dependencies: 243
-- Name: COLUMN resource_metrics.location_id; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.resource_metrics.location_id IS 'Geographic scope of the observation, separate from its analytical subject.';


--
-- TOC entry 5924 (class 0 OID 0)
-- Dependencies: 243
-- Name: COLUMN resource_metrics.system_boundary; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.resource_metrics.system_boundary IS 'Measurement boundary, such as cradle-to-gate, well-to-wheel or tank-to-wheel.';


--
-- TOC entry 5925 (class 0 OID 0)
-- Dependencies: 243
-- Name: COLUMN resource_metrics.observation_status; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.resource_metrics.observation_status IS 'Distinguishes reported, calculated, estimated, assumed and illustrative observations.';


--
-- TOC entry 5926 (class 0 OID 0)
-- Dependencies: 243
-- Name: COLUMN resource_metrics.reported_value_text; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.resource_metrics.reported_value_text IS 'Original value and measurement unit as presented by the source.';


--
-- TOC entry 5927 (class 0 OID 0)
-- Dependencies: 243
-- Name: COLUMN resource_metrics.conversion_note; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.resource_metrics.conversion_note IS 'Conversion method and assumptions used to standardise the original measurement.';


--
-- TOC entry 5928 (class 0 OID 0)
-- Dependencies: 243
-- Name: COLUMN resource_metrics.unit_id; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.resource_metrics.unit_id IS 'Measurement unit associated with the metric value and its uncertainty range.';


--
-- TOC entry 5929 (class 0 OID 0)
-- Dependencies: 243
-- Name: COLUMN resource_metrics.price_reference_year; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.resource_metrics.price_reference_year IS 'Currency price year for nominal or constant-price economic observations.';


--
-- TOC entry 5930 (class 0 OID 0)
-- Dependencies: 243
-- Name: COLUMN resource_metrics.price_basis; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.resource_metrics.price_basis IS 'Nominal or constant-price monetary basis.';


--
-- TOC entry 5931 (class 0 OID 0)
-- Dependencies: 243
-- Name: COLUMN resource_metrics.economic_methodology; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.resource_metrics.economic_methodology IS 'Economic calculation, currency conversion or inflation adjustment methodology.';


--
-- TOC entry 267 (class 1259 OID 25685)
-- Name: resource_metrics_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.resource_metrics ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.resource_metrics_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 244 (class 1259 OID 24962)
-- Name: resource_sources; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.resource_sources (
    id bigint NOT NULL,
    uuid uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    description text,
    source_type text NOT NULL,
    authors text,
    publisher text,
    publication_year integer,
    publication_date date,
    doi text,
    url text,
    access_date date,
    geographic_scope text,
    methodology text,
    peer_reviewed boolean,
    data_quality text,
    citation text,
    source_version text,
    limitations text,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    organization text,
    title text NOT NULL,
    licence text,
    CONSTRAINT chk_resource_source_access_date CHECK ((access_date >= publication_date)),
    CONSTRAINT chk_resource_source_data_quality CHECK ((data_quality = ANY (ARRAY['high'::text, 'medium'::text, 'low'::text, 'unknown'::text]))),
    CONSTRAINT chk_resource_sources_access_date CHECK (((source_type <> ALL (ARRAY['website'::text, 'dataset'::text])) OR (access_date IS NOT NULL))),
    CONSTRAINT chk_resource_sources_doi CHECK ((doi ~ '^10\.[0-9]{4,}/[^[:space:]]+$'::text)),
    CONSTRAINT chk_resource_sources_name CHECK ((length(btrim(name)) > 0)),
    CONSTRAINT chk_resource_sources_title_nonempty CHECK ((length(btrim(title)) > 0)),
    CONSTRAINT chk_resource_sources_type CHECK ((source_type = ANY (ARRAY['journal_article'::text, 'report'::text, 'government_report'::text, 'technical_report'::text, 'industry_report'::text, 'dataset'::text, 'standard'::text, 'book'::text, 'website'::text, 'manufacturer_documentation'::text, 'other'::text]))),
    CONSTRAINT chk_resource_sources_url_nonempty CHECK ((length(btrim(url)) > 0)),
    CONSTRAINT chk_resource_sources_year CHECK (((publication_year >= 1900) AND (publication_year <= 2100)))
);


ALTER TABLE public.resource_sources OWNER TO postgres;

--
-- TOC entry 5932 (class 0 OID 0)
-- Dependencies: 244
-- Name: TABLE resource_sources; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.resource_sources IS 'Bibliographic and methodological evidence registry supporting traceable research observations.';


--
-- TOC entry 5933 (class 0 OID 0)
-- Dependencies: 244
-- Name: COLUMN resource_sources.name; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.resource_sources.name IS 'Short citation identifier.';


--
-- TOC entry 5934 (class 0 OID 0)
-- Dependencies: 244
-- Name: COLUMN resource_sources.doi; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.resource_sources.doi IS 'Bare Digital Object Identifier without a URL prefix.';


--
-- TOC entry 5935 (class 0 OID 0)
-- Dependencies: 244
-- Name: COLUMN resource_sources.title; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.resource_sources.title IS 'Full bibliographic title of the source.';


--
-- TOC entry 5936 (class 0 OID 0)
-- Dependencies: 244
-- Name: COLUMN resource_sources.licence; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.resource_sources.licence IS 'Data reuse and redistribution licence or applicable access conditions.';


--
-- TOC entry 268 (class 1259 OID 25703)
-- Name: resource_sources_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.resource_sources ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.resource_sources_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 231 (class 1259 OID 24923)
-- Name: resources; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.resources (
    id bigint NOT NULL,
    uuid uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    resource_category_id bigint NOT NULL,
    description text,
    chemical_formula text,
    cas_number text,
    physical_state text,
    resource_form text NOT NULL,
    default_unit text,
    renewable boolean,
    recyclability_notes text,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    energy_role text,
    CONSTRAINT chk_resource_physical_state CHECK ((physical_state = ANY (ARRAY['solid'::text, 'liquid'::text, 'gas'::text, 'plasma'::text, 'not_applicable'::text]))),
    CONSTRAINT chk_resources_energy_role CHECK ((((resource_form = 'energy'::text) AND (energy_role IS NOT NULL) AND (energy_role = ANY (ARRAY['source'::text, 'carrier'::text]))) OR ((resource_form = 'material'::text) AND (energy_role IS NULL)))),
    CONSTRAINT chk_resources_form CHECK ((resource_form = ANY (ARRAY['material'::text, 'energy'::text]))),
    CONSTRAINT chk_resources_name CHECK ((length(btrim(name)) > 0))
);


ALTER TABLE public.resources OWNER TO postgres;

--
-- TOC entry 5937 (class 0 OID 0)
-- Dependencies: 231
-- Name: COLUMN resources.resource_category_id; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.resources.resource_category_id IS 'Mandatory resource classification.';


--
-- TOC entry 5938 (class 0 OID 0)
-- Dependencies: 231
-- Name: COLUMN resources.resource_form; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.resources.resource_form IS 'Distinguishes physical material resources from energy resources.';


--
-- TOC entry 5939 (class 0 OID 0)
-- Dependencies: 231
-- Name: COLUMN resources.energy_role; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.resources.energy_role IS 'Identifies primary energy sources and energy carriers. NULL for material resources.';


--
-- TOC entry 255 (class 1259 OID 25469)
-- Name: resources_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.resources ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.resources_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 226 (class 1259 OID 24908)
-- Name: solution; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.solution (
    id bigint NOT NULL,
    uuid uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    solution_category_id bigint NOT NULL,
    description text,
    intervention_mechanism text,
    implementation_requirements text,
    limitations text,
    environmental_benefits text,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT chk_solution_name CHECK ((length(btrim(name)) > 0))
);


ALTER TABLE public.solution OWNER TO postgres;

--
-- TOC entry 5940 (class 0 OID 0)
-- Dependencies: 226
-- Name: COLUMN solution.solution_category_id; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.solution.solution_category_id IS 'Mandatory parent solution classification.';


--
-- TOC entry 225 (class 1259 OID 24905)
-- Name: solution_category; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.solution_category (
    id bigint NOT NULL,
    uuid uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    description text,
    classification_code text,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT chk_solution_category_name CHECK ((length(btrim(name)) > 0))
);


ALTER TABLE public.solution_category OWNER TO postgres;

--
-- TOC entry 249 (class 1259 OID 25361)
-- Name: solution_category_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.solution_category ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.solution_category_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 250 (class 1259 OID 25379)
-- Name: solution_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.solution ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.solution_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 270 (class 1259 OID 25749)
-- Name: solution_lifecycle_stages; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.solution_lifecycle_stages (
    solution_id bigint NOT NULL,
    lifecycle_stage_id bigint NOT NULL
);


ALTER TABLE public.solution_lifecycle_stages OWNER TO postgres;

--
-- TOC entry 269 (class 1259 OID 25732)
-- Name: solution_problems; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.solution_problems (
    solution_id bigint NOT NULL,
    problem_id bigint NOT NULL
);


ALTER TABLE public.solution_problems OWNER TO postgres;

--
-- TOC entry 271 (class 1259 OID 25766)
-- Name: solution_technologies; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.solution_technologies (
    solution_id bigint NOT NULL,
    technology_id bigint NOT NULL
);


ALTER TABLE public.solution_technologies OWNER TO postgres;

--
-- TOC entry 276 (class 1259 OID 25880)
-- Name: supply_chain_resources; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.supply_chain_resources (
    supply_chain_id bigint NOT NULL,
    resource_id bigint NOT NULL
);


ALTER TABLE public.supply_chain_resources OWNER TO postgres;

--
-- TOC entry 281 (class 1259 OID 26074)
-- Name: supply_chain_stage_resources; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.supply_chain_stage_resources (
    supply_chain_stage_id bigint NOT NULL,
    resource_id bigint NOT NULL,
    flow_direction text NOT NULL,
    material_status text,
    CONSTRAINT chk_stage_resource_flow_direction CHECK ((flow_direction = ANY (ARRAY['input'::text, 'output'::text]))),
    CONSTRAINT chk_stage_resources_material_status CHECK ((material_status = ANY (ARRAY['primary'::text, 'secondary'::text])))
);


ALTER TABLE public.supply_chain_stage_resources OWNER TO postgres;

--
-- TOC entry 5941 (class 0 OID 0)
-- Dependencies: 281
-- Name: COLUMN supply_chain_stage_resources.material_status; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.supply_chain_stage_resources.material_status IS 'Identifies virgin or recovered material. NULL for energy or unspecified material origin.';


--
-- TOC entry 294 (class 1259 OID 26417)
-- Name: supply_chain_stage_sources; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.supply_chain_stage_sources (
    supply_chain_stage_id bigint NOT NULL,
    resource_source_id bigint NOT NULL,
    locator text
);


ALTER TABLE public.supply_chain_stage_sources OWNER TO postgres;

--
-- TOC entry 5942 (class 0 OID 0)
-- Dependencies: 294
-- Name: COLUMN supply_chain_stage_sources.locator; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.supply_chain_stage_sources.locator IS 'Page, section, table, figure or dataset record supporting the associated observation.';


--
-- TOC entry 282 (class 1259 OID 26095)
-- Name: supply_chain_stage_technologies; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.supply_chain_stage_technologies (
    supply_chain_stage_id bigint NOT NULL,
    technology_id bigint NOT NULL
);


ALTER TABLE public.supply_chain_stage_technologies OWNER TO postgres;

--
-- TOC entry 236 (class 1259 OID 24938)
-- Name: supply_chain_stages; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.supply_chain_stages (
    id bigint NOT NULL,
    uuid uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    supply_chain_id bigint NOT NULL,
    resource_location_id bigint NOT NULL,
    stage_order integer NOT NULL,
    lifecycle_stage_id bigint,
    description text,
    process_type text,
    process_description text,
    annual_capacity_quantity numeric,
    capacity_unit text,
    capacity_utilisation_percentage numeric(7,4),
    process_yield_percentage numeric(7,4),
    environmental_impact_notes text,
    dependency_notes text,
    reference_year integer,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    stage_type text NOT NULL,
    operator_provider_id bigint,
    CONSTRAINT chk_stage_capacity CHECK ((annual_capacity_quantity >= (0)::numeric)),
    CONSTRAINT chk_stage_capacity_unit CHECK (((annual_capacity_quantity IS NULL) OR (capacity_unit IS NOT NULL))),
    CONSTRAINT chk_stage_utilisation CHECK (((capacity_utilisation_percentage >= (0)::numeric) AND (capacity_utilisation_percentage <= (100)::numeric))),
    CONSTRAINT chk_stage_yield CHECK (((process_yield_percentage >= (0)::numeric) AND (process_yield_percentage <= (100)::numeric))),
    CONSTRAINT chk_supply_chain_stage_order CHECK ((stage_order > 0)),
    CONSTRAINT chk_supply_chain_stages_name CHECK ((length(btrim(name)) > 0)),
    CONSTRAINT chk_supply_chain_stages_type CHECK ((stage_type = ANY (ARRAY['extraction'::text, 'processing'::text, 'refining'::text, 'material_manufacturing'::text, 'component_manufacturing'::text, 'cell_manufacturing'::text, 'pack_manufacturing'::text, 'vehicle_manufacturing'::text, 'distribution'::text, 'deployment'::text, 'collection'::text, 'recycling'::text])))
);


ALTER TABLE public.supply_chain_stages OWNER TO postgres;

--
-- TOC entry 260 (class 1259 OID 25559)
-- Name: supply_chain_stages_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.supply_chain_stages ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.supply_chain_stages_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 235 (class 1259 OID 24935)
-- Name: supply_chains; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.supply_chains (
    id bigint NOT NULL,
    uuid uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    description text,
    supply_chain_type text,
    system_boundary text,
    geographic_scope text,
    reference_year integer,
    dependency_notes text,
    risk_notes text,
    assumptions text,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT chk_supply_chain_type CHECK ((supply_chain_type = ANY (ARRAY['primary'::text, 'secondary'::text, 'mixed'::text]))),
    CONSTRAINT chk_supply_chains_name CHECK ((length(btrim(name)) > 0))
);


ALTER TABLE public.supply_chains OWNER TO postgres;

--
-- TOC entry 259 (class 1259 OID 25541)
-- Name: supply_chains_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.supply_chains ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.supply_chains_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 227 (class 1259 OID 24911)
-- Name: technology; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.technology (
    id bigint NOT NULL,
    uuid uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    description text,
    technology_variant text,
    operating_principle text,
    technology_readiness_level smallint,
    service_life_years numeric,
    commercial_status text,
    functional_unit text,
    technical_limitations text,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    technology_type text NOT NULL,
    specification text,
    CONSTRAINT chk_technology_commercial_status CHECK ((commercial_status = ANY (ARRAY['research'::text, 'prototype'::text, 'demonstration'::text, 'commercial'::text, 'discontinued'::text]))),
    CONSTRAINT chk_technology_name CHECK ((length(btrim(name)) > 0)),
    CONSTRAINT chk_technology_readiness_level CHECK (((technology_readiness_level >= 1) AND (technology_readiness_level <= 9))),
    CONSTRAINT chk_technology_service_life CHECK ((service_life_years > (0)::numeric)),
    CONSTRAINT chk_technology_type CHECK ((technology_type = ANY (ARRAY['product'::text, 'component'::text, 'infrastructure'::text, 'process'::text])))
);


ALTER TABLE public.technology OWNER TO postgres;

--
-- TOC entry 277 (class 1259 OID 25928)
-- Name: technology_eol_pathways; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.technology_eol_pathways (
    technology_id bigint NOT NULL,
    eol_pathway_id bigint NOT NULL,
    evidence_level text,
    sequence_order smallint,
    CONSTRAINT chk_technology_eol_pathways_evidence CHECK ((evidence_level = ANY (ARRAY['theoretical'::text, 'technically_feasible'::text, 'demonstrated'::text]))),
    CONSTRAINT chk_technology_eol_pathways_sequence CHECK ((sequence_order > 0))
);


ALTER TABLE public.technology_eol_pathways OWNER TO postgres;

--
-- TOC entry 5943 (class 0 OID 0)
-- Dependencies: 277
-- Name: TABLE technology_eol_pathways; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON TABLE public.technology_eol_pathways IS 'Technology-specific end-of-life pathways with circularity evidence classification.';


--
-- TOC entry 5944 (class 0 OID 0)
-- Dependencies: 277
-- Name: COLUMN technology_eol_pathways.evidence_level; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.technology_eol_pathways.evidence_level IS 'Evidence supporting applicability of an end-of-life pathway to the specified technology.';


--
-- TOC entry 5945 (class 0 OID 0)
-- Dependencies: 277
-- Name: COLUMN technology_eol_pathways.sequence_order; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.technology_eol_pathways.sequence_order IS 'Optional pathway ordering. Does not independently establish a mandatory sequential route.';


--
-- TOC entry 251 (class 1259 OID 25397)
-- Name: technology_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.technology ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.technology_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 272 (class 1259 OID 25783)
-- Name: technology_providers; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.technology_providers (
    technology_id bigint NOT NULL,
    provider_id bigint NOT NULL
);


ALTER TABLE public.technology_providers OWNER TO postgres;

--
-- TOC entry 273 (class 1259 OID 25800)
-- Name: technology_use_cases; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.technology_use_cases (
    technology_id bigint NOT NULL,
    use_case_id bigint NOT NULL
);


ALTER TABLE public.technology_use_cases OWNER TO postgres;

--
-- TOC entry 283 (class 1259 OID 26112)
-- Name: urban_deployment_asset_types; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.urban_deployment_asset_types (
    urban_deployment_id bigint NOT NULL,
    asset_type_id bigint NOT NULL
);


ALTER TABLE public.urban_deployment_asset_types OWNER TO postgres;

--
-- TOC entry 286 (class 1259 OID 26163)
-- Name: urban_deployment_energy_requirements; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.urban_deployment_energy_requirements (
    urban_deployment_id bigint CONSTRAINT urban_deployment_energy_requiremen_urban_deployment_id_not_null NOT NULL,
    energy_requirement_id bigint CONSTRAINT urban_deployment_energy_requirem_energy_requirement_id_not_null NOT NULL
);


ALTER TABLE public.urban_deployment_energy_requirements OWNER TO postgres;

--
-- TOC entry 287 (class 1259 OID 26180)
-- Name: urban_deployment_eol_pathways; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.urban_deployment_eol_pathways (
    urban_deployment_id bigint NOT NULL,
    eol_pathway_id bigint NOT NULL
);


ALTER TABLE public.urban_deployment_eol_pathways OWNER TO postgres;

--
-- TOC entry 285 (class 1259 OID 26146)
-- Name: urban_deployment_material_requirements; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.urban_deployment_material_requirements (
    urban_deployment_id bigint CONSTRAINT urban_deployment_material_requirem_urban_deployment_id_not_null NOT NULL,
    material_requirement_id bigint CONSTRAINT urban_deployment_material_requ_material_requirement_id_not_null NOT NULL
);


ALTER TABLE public.urban_deployment_material_requirements OWNER TO postgres;

--
-- TOC entry 297 (class 1259 OID 26468)
-- Name: urban_deployment_sources; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.urban_deployment_sources (
    urban_deployment_id bigint NOT NULL,
    resource_source_id bigint NOT NULL,
    locator text
);


ALTER TABLE public.urban_deployment_sources OWNER TO postgres;

--
-- TOC entry 5946 (class 0 OID 0)
-- Dependencies: 297
-- Name: COLUMN urban_deployment_sources.locator; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.urban_deployment_sources.locator IS 'Page, section, table, figure or dataset record supporting the associated observation.';


--
-- TOC entry 284 (class 1259 OID 26129)
-- Name: urban_deployment_technologies; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.urban_deployment_technologies (
    urban_deployment_id bigint NOT NULL,
    technology_id bigint NOT NULL
);


ALTER TABLE public.urban_deployment_technologies OWNER TO postgres;

--
-- TOC entry 238 (class 1259 OID 24944)
-- Name: urban_deployments; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.urban_deployments (
    id bigint NOT NULL,
    uuid uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    use_case_id bigint NOT NULL,
    resource_location_id bigint NOT NULL,
    description text,
    deployment_type text,
    deployment_status text NOT NULL,
    deployment_scale_quantity numeric,
    deployment_scale_unit text,
    annual_operating_hours numeric,
    annual_service_output numeric,
    service_output_unit text,
    expected_service_life_years numeric,
    infrastructure_requirements text,
    operating_conditions text,
    assumptions text,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    start_date date,
    end_date date,
    unit_count integer,
    observation_status text,
    operator_provider_id bigint,
    CONSTRAINT chk_deployment_operating_hours CHECK ((annual_operating_hours >= (0)::numeric)),
    CONSTRAINT chk_deployment_scale CHECK ((deployment_scale_quantity >= (0)::numeric)),
    CONSTRAINT chk_deployment_scale_unit CHECK (((deployment_scale_quantity IS NULL) OR (deployment_scale_unit IS NOT NULL))),
    CONSTRAINT chk_deployment_service_life CHECK ((expected_service_life_years > (0)::numeric)),
    CONSTRAINT chk_deployment_service_output CHECK ((annual_service_output >= (0)::numeric)),
    CONSTRAINT chk_deployment_service_unit CHECK (((annual_service_output IS NULL) OR (service_output_unit IS NOT NULL))),
    CONSTRAINT chk_urban_deployments_count_status CHECK (((unit_count IS NULL) OR (observation_status IS NOT NULL))),
    CONSTRAINT chk_urban_deployments_dates CHECK (((start_date IS NULL) OR (end_date IS NULL) OR (end_date >= start_date))),
    CONSTRAINT chk_urban_deployments_name CHECK ((length(btrim(name)) > 0)),
    CONSTRAINT chk_urban_deployments_observation_status CHECK ((observation_status = ANY (ARRAY['reported'::text, 'calculated'::text, 'estimated'::text, 'assumed'::text, 'illustrative'::text]))),
    CONSTRAINT chk_urban_deployments_status CHECK ((deployment_status = ANY (ARRAY['operational'::text, 'pilot'::text, 'planned'::text, 'hypothetical'::text, 'proposed'::text, 'suspended'::text, 'retired'::text, 'modelled'::text]))),
    CONSTRAINT chk_urban_deployments_unit_count CHECK ((unit_count >= 0))
);


ALTER TABLE public.urban_deployments OWNER TO postgres;

--
-- TOC entry 5947 (class 0 OID 0)
-- Dependencies: 238
-- Name: COLUMN urban_deployments.use_case_id; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.urban_deployments.use_case_id IS 'Mandatory application or purpose of the urban deployment.';


--
-- TOC entry 5948 (class 0 OID 0)
-- Dependencies: 238
-- Name: COLUMN urban_deployments.resource_location_id; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.urban_deployments.resource_location_id IS 'Mandatory geographic location of the urban deployment.';


--
-- TOC entry 5949 (class 0 OID 0)
-- Dependencies: 238
-- Name: COLUMN urban_deployments.unit_count; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.urban_deployments.unit_count IS 'Number of deployed units. The counted asset must be identified in the deployment description or asset-type association.';


--
-- TOC entry 262 (class 1259 OID 25595)
-- Name: urban_deployments_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.urban_deployments ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.urban_deployments_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 229 (class 1259 OID 24917)
-- Name: use_case; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.use_case (
    id bigint NOT NULL,
    uuid uuid DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL,
    description text,
    application_context text,
    functional_unit text,
    system_boundary text,
    operating_conditions text,
    intended_outcome text,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT chk_use_case_name CHECK ((length(btrim(name)) > 0))
);


ALTER TABLE public.use_case OWNER TO postgres;

--
-- TOC entry 253 (class 1259 OID 25433)
-- Name: use_case_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.use_case ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.use_case_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 5416 (class 2606 OID 25457)
-- Name: abatement_profile abatement_profile_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.abatement_profile
    ADD CONSTRAINT abatement_profile_pkey PRIMARY KEY (id);


--
-- TOC entry 5544 (class 2606 OID 26457)
-- Name: abatement_profile_sources abatement_profile_sources_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.abatement_profile_sources
    ADD CONSTRAINT abatement_profile_sources_pkey PRIMARY KEY (abatement_profile_id, resource_source_id);


--
-- TOC entry 5500 (class 2606 OID 25823)
-- Name: abatement_profile_technologies abatement_profile_technologies_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.abatement_profile_technologies
    ADD CONSTRAINT abatement_profile_technologies_pkey PRIMARY KEY (technology_id, abatement_profile_id);


--
-- TOC entry 5532 (class 2606 OID 26313)
-- Name: abatement_profile_urban_deployments abatement_profile_urban_deployments_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.abatement_profile_urban_deployments
    ADD CONSTRAINT abatement_profile_urban_deployments_pkey PRIMARY KEY (abatement_profile_id, urban_deployment_id);


--
-- TOC entry 5534 (class 2606 OID 26330)
-- Name: abatement_profile_use_cases abatement_profile_use_cases_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.abatement_profile_use_cases
    ADD CONSTRAINT abatement_profile_use_cases_pkey PRIMARY KEY (abatement_profile_id, use_case_id);


--
-- TOC entry 5418 (class 2606 OID 25459)
-- Name: abatement_profile abatement_profile_uuid_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.abatement_profile
    ADD CONSTRAINT abatement_profile_uuid_key UNIQUE (uuid);


--
-- TOC entry 5358 (class 2606 OID 26486)
-- Name: asset_class asset_class_classification_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.asset_class
    ADD CONSTRAINT asset_class_classification_code_key UNIQUE (classification_code);


--
-- TOC entry 5360 (class 2606 OID 25295)
-- Name: asset_class asset_class_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.asset_class
    ADD CONSTRAINT asset_class_pkey PRIMARY KEY (id);


--
-- TOC entry 5362 (class 2606 OID 25297)
-- Name: asset_class asset_class_uuid_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.asset_class
    ADD CONSTRAINT asset_class_uuid_key UNIQUE (uuid);


--
-- TOC entry 5366 (class 2606 OID 25313)
-- Name: asset_type asset_type_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.asset_type
    ADD CONSTRAINT asset_type_pkey PRIMARY KEY (id);


--
-- TOC entry 5502 (class 2606 OID 25840)
-- Name: asset_type_technologies asset_type_technologies_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.asset_type_technologies
    ADD CONSTRAINT asset_type_technologies_pkey PRIMARY KEY (asset_type_id, technology_id);


--
-- TOC entry 5368 (class 2606 OID 25315)
-- Name: asset_type asset_type_uuid_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.asset_type
    ADD CONSTRAINT asset_type_uuid_key UNIQUE (uuid);


--
-- TOC entry 5559 (class 2606 OID 26935)
-- Name: criticality_frameworks criticality_frameworks_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.criticality_frameworks
    ADD CONSTRAINT criticality_frameworks_pkey PRIMARY KEY (id);


--
-- TOC entry 5561 (class 2606 OID 26937)
-- Name: criticality_frameworks criticality_frameworks_uuid_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.criticality_frameworks
    ADD CONSTRAINT criticality_frameworks_uuid_key UNIQUE (uuid);


--
-- TOC entry 5538 (class 2606 OID 26406)
-- Name: energy_requirement_sources energy_requirement_sources_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.energy_requirement_sources
    ADD CONSTRAINT energy_requirement_sources_pkey PRIMARY KEY (energy_requirement_id, resource_source_id);


--
-- TOC entry 5438 (class 2606 OID 25529)
-- Name: energy_requirements energy_requirements_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.energy_requirements
    ADD CONSTRAINT energy_requirements_pkey PRIMARY KEY (id);


--
-- TOC entry 5440 (class 2606 OID 25531)
-- Name: energy_requirements energy_requirements_uuid_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.energy_requirements
    ADD CONSTRAINT energy_requirements_uuid_key UNIQUE (uuid);


--
-- TOC entry 5508 (class 2606 OID 25951)
-- Name: eol_pathway_recovery_methods eol_pathway_recovery_methods_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.eol_pathway_recovery_methods
    ADD CONSTRAINT eol_pathway_recovery_methods_pkey PRIMARY KEY (eol_pathway_id, recovery_method_id);


--
-- TOC entry 5463 (class 2606 OID 25619)
-- Name: eol_pathways eol_pathways_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.eol_pathways
    ADD CONSTRAINT eol_pathways_pkey PRIMARY KEY (id);


--
-- TOC entry 5465 (class 2606 OID 25621)
-- Name: eol_pathways eol_pathways_uuid_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.eol_pathways
    ADD CONSTRAINT eol_pathways_uuid_key UNIQUE (uuid);


--
-- TOC entry 5372 (class 2606 OID 25331)
-- Name: lifecycle_stage lifecycle_stage_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lifecycle_stage
    ADD CONSTRAINT lifecycle_stage_pkey PRIMARY KEY (id);


--
-- TOC entry 5374 (class 2606 OID 26493)
-- Name: lifecycle_stage lifecycle_stage_stage_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lifecycle_stage
    ADD CONSTRAINT lifecycle_stage_stage_code_key UNIQUE (stage_code);


--
-- TOC entry 5376 (class 2606 OID 25333)
-- Name: lifecycle_stage lifecycle_stage_uuid_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lifecycle_stage
    ADD CONSTRAINT lifecycle_stage_uuid_key UNIQUE (uuid);


--
-- TOC entry 5536 (class 2606 OID 26389)
-- Name: material_requirement_sources material_requirement_sources_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.material_requirement_sources
    ADD CONSTRAINT material_requirement_sources_pkey PRIMARY KEY (material_requirement_id, resource_source_id);


--
-- TOC entry 5432 (class 2606 OID 25511)
-- Name: material_requirements material_requirements_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.material_requirements
    ADD CONSTRAINT material_requirements_pkey PRIMARY KEY (id);


--
-- TOC entry 5434 (class 2606 OID 25513)
-- Name: material_requirements material_requirements_uuid_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.material_requirements
    ADD CONSTRAINT material_requirements_uuid_key UNIQUE (uuid);


--
-- TOC entry 5548 (class 2606 OID 26891)
-- Name: measurement_units measurement_units_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.measurement_units
    ADD CONSTRAINT measurement_units_pkey PRIMARY KEY (id);


--
-- TOC entry 5550 (class 2606 OID 26893)
-- Name: measurement_units measurement_units_uuid_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.measurement_units
    ADD CONSTRAINT measurement_units_uuid_key UNIQUE (uuid);


--
-- TOC entry 5382 (class 2606 OID 25349)
-- Name: problem problem_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.problem
    ADD CONSTRAINT problem_pkey PRIMARY KEY (id);


--
-- TOC entry 5384 (class 2606 OID 25351)
-- Name: problem problem_uuid_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.problem
    ADD CONSTRAINT problem_uuid_key UNIQUE (uuid);


--
-- TOC entry 5407 (class 2606 OID 25421)
-- Name: provider provider_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.provider
    ADD CONSTRAINT provider_pkey PRIMARY KEY (id);


--
-- TOC entry 5409 (class 2606 OID 25423)
-- Name: provider provider_uuid_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.provider
    ADD CONSTRAINT provider_uuid_key UNIQUE (uuid);


--
-- TOC entry 5530 (class 2606 OID 26275)
-- Name: recovered_material_input_flows recovered_material_input_flows_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.recovered_material_input_flows
    ADD CONSTRAINT recovered_material_input_flows_pkey PRIMARY KEY (recovered_material_id, resource_flow_id);


--
-- TOC entry 5542 (class 2606 OID 26440)
-- Name: recovered_material_sources recovered_material_sources_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.recovered_material_sources
    ADD CONSTRAINT recovered_material_sources_pkey PRIMARY KEY (recovered_material_id, resource_source_id);


--
-- TOC entry 5471 (class 2606 OID 25655)
-- Name: recovered_materials recovered_materials_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.recovered_materials
    ADD CONSTRAINT recovered_materials_pkey PRIMARY KEY (id);


--
-- TOC entry 5473 (class 2606 OID 25657)
-- Name: recovered_materials recovered_materials_uuid_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.recovered_materials
    ADD CONSTRAINT recovered_materials_uuid_key UNIQUE (uuid);


--
-- TOC entry 5528 (class 2606 OID 26208)
-- Name: recovery_method_technologies recovery_method_technologies_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.recovery_method_technologies
    ADD CONSTRAINT recovery_method_technologies_pkey PRIMARY KEY (recovery_method_id, technology_id);


--
-- TOC entry 5467 (class 2606 OID 25637)
-- Name: recovery_methods recovery_methods_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.recovery_methods
    ADD CONSTRAINT recovery_methods_pkey PRIMARY KEY (id);


--
-- TOC entry 5469 (class 2606 OID 25639)
-- Name: recovery_methods recovery_methods_uuid_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.recovery_methods
    ADD CONSTRAINT recovery_methods_uuid_key UNIQUE (uuid);


--
-- TOC entry 5424 (class 2606 OID 26522)
-- Name: resource_categories resource_categories_category_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_categories
    ADD CONSTRAINT resource_categories_category_code_key UNIQUE (category_code);


--
-- TOC entry 5426 (class 2606 OID 25493)
-- Name: resource_categories resource_categories_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_categories
    ADD CONSTRAINT resource_categories_pkey PRIMARY KEY (id);


--
-- TOC entry 5428 (class 2606 OID 25495)
-- Name: resource_categories resource_categories_uuid_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_categories
    ADD CONSTRAINT resource_categories_uuid_key UNIQUE (uuid);


--
-- TOC entry 5564 (class 2606 OID 26970)
-- Name: resource_criticality_assessments resource_criticality_assessments_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_criticality_assessments
    ADD CONSTRAINT resource_criticality_assessments_pkey PRIMARY KEY (id);


--
-- TOC entry 5566 (class 2606 OID 26972)
-- Name: resource_criticality_assessments resource_criticality_assessments_uuid_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_criticality_assessments
    ADD CONSTRAINT resource_criticality_assessments_uuid_key UNIQUE (uuid);


--
-- TOC entry 5512 (class 2606 OID 26044)
-- Name: resource_flow_sources resource_flow_sources_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_flow_sources
    ADD CONSTRAINT resource_flow_sources_pkey PRIMARY KEY (resource_flow_id, resource_source_id);


--
-- TOC entry 5477 (class 2606 OID 25673)
-- Name: resource_flows resource_flows_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_flows
    ADD CONSTRAINT resource_flows_pkey PRIMARY KEY (id);


--
-- TOC entry 5479 (class 2606 OID 25675)
-- Name: resource_flows resource_flows_uuid_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_flows
    ADD CONSTRAINT resource_flows_uuid_key UNIQUE (uuid);


--
-- TOC entry 5454 (class 2606 OID 25583)
-- Name: resource_locations resource_locations_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_locations
    ADD CONSTRAINT resource_locations_pkey PRIMARY KEY (id);


--
-- TOC entry 5456 (class 2606 OID 25585)
-- Name: resource_locations resource_locations_uuid_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_locations
    ADD CONSTRAINT resource_locations_uuid_key UNIQUE (uuid);


--
-- TOC entry 5510 (class 2606 OID 26027)
-- Name: resource_metric_sources resource_metric_sources_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_metric_sources
    ADD CONSTRAINT resource_metric_sources_pkey PRIMARY KEY (resource_metric_id, resource_source_id);


--
-- TOC entry 5481 (class 2606 OID 25691)
-- Name: resource_metrics resource_metrics_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_metrics
    ADD CONSTRAINT resource_metrics_pkey PRIMARY KEY (id);


--
-- TOC entry 5483 (class 2606 OID 25693)
-- Name: resource_metrics resource_metrics_uuid_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_metrics
    ADD CONSTRAINT resource_metrics_uuid_key UNIQUE (uuid);


--
-- TOC entry 5485 (class 2606 OID 25709)
-- Name: resource_sources resource_sources_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_sources
    ADD CONSTRAINT resource_sources_pkey PRIMARY KEY (id);


--
-- TOC entry 5487 (class 2606 OID 25711)
-- Name: resource_sources resource_sources_uuid_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_sources
    ADD CONSTRAINT resource_sources_uuid_key UNIQUE (uuid);


--
-- TOC entry 5420 (class 2606 OID 25475)
-- Name: resources resources_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resources
    ADD CONSTRAINT resources_pkey PRIMARY KEY (id);


--
-- TOC entry 5422 (class 2606 OID 25477)
-- Name: resources resources_uuid_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resources
    ADD CONSTRAINT resources_uuid_key UNIQUE (uuid);


--
-- TOC entry 5388 (class 2606 OID 26500)
-- Name: solution_category solution_category_classification_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.solution_category
    ADD CONSTRAINT solution_category_classification_code_key UNIQUE (classification_code);


--
-- TOC entry 5390 (class 2606 OID 25367)
-- Name: solution_category solution_category_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.solution_category
    ADD CONSTRAINT solution_category_pkey PRIMARY KEY (id);


--
-- TOC entry 5392 (class 2606 OID 25369)
-- Name: solution_category solution_category_uuid_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.solution_category
    ADD CONSTRAINT solution_category_uuid_key UNIQUE (uuid);


--
-- TOC entry 5492 (class 2606 OID 25755)
-- Name: solution_lifecycle_stages solution_lifecycle_stages_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.solution_lifecycle_stages
    ADD CONSTRAINT solution_lifecycle_stages_pkey PRIMARY KEY (solution_id, lifecycle_stage_id);


--
-- TOC entry 5396 (class 2606 OID 25385)
-- Name: solution solution_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.solution
    ADD CONSTRAINT solution_pkey PRIMARY KEY (id);


--
-- TOC entry 5490 (class 2606 OID 25738)
-- Name: solution_problems solution_problems_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.solution_problems
    ADD CONSTRAINT solution_problems_pkey PRIMARY KEY (solution_id, problem_id);


--
-- TOC entry 5494 (class 2606 OID 25772)
-- Name: solution_technologies solution_technologies_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.solution_technologies
    ADD CONSTRAINT solution_technologies_pkey PRIMARY KEY (solution_id, technology_id);


--
-- TOC entry 5398 (class 2606 OID 25387)
-- Name: solution solution_uuid_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.solution
    ADD CONSTRAINT solution_uuid_key UNIQUE (uuid);


--
-- TOC entry 5504 (class 2606 OID 25886)
-- Name: supply_chain_resources supply_chain_resources_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.supply_chain_resources
    ADD CONSTRAINT supply_chain_resources_pkey PRIMARY KEY (supply_chain_id, resource_id);


--
-- TOC entry 5514 (class 2606 OID 26084)
-- Name: supply_chain_stage_resources supply_chain_stage_resources_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.supply_chain_stage_resources
    ADD CONSTRAINT supply_chain_stage_resources_pkey PRIMARY KEY (supply_chain_stage_id, resource_id, flow_direction);


--
-- TOC entry 5540 (class 2606 OID 26423)
-- Name: supply_chain_stage_sources supply_chain_stage_sources_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.supply_chain_stage_sources
    ADD CONSTRAINT supply_chain_stage_sources_pkey PRIMARY KEY (supply_chain_stage_id, resource_source_id);


--
-- TOC entry 5516 (class 2606 OID 26101)
-- Name: supply_chain_stage_technologies supply_chain_stage_technologies_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.supply_chain_stage_technologies
    ADD CONSTRAINT supply_chain_stage_technologies_pkey PRIMARY KEY (supply_chain_stage_id, technology_id);


--
-- TOC entry 5448 (class 2606 OID 25565)
-- Name: supply_chain_stages supply_chain_stages_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.supply_chain_stages
    ADD CONSTRAINT supply_chain_stages_pkey PRIMARY KEY (id);


--
-- TOC entry 5450 (class 2606 OID 25567)
-- Name: supply_chain_stages supply_chain_stages_uuid_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.supply_chain_stages
    ADD CONSTRAINT supply_chain_stages_uuid_key UNIQUE (uuid);


--
-- TOC entry 5444 (class 2606 OID 25547)
-- Name: supply_chains supply_chains_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.supply_chains
    ADD CONSTRAINT supply_chains_pkey PRIMARY KEY (id);


--
-- TOC entry 5446 (class 2606 OID 25549)
-- Name: supply_chains supply_chains_uuid_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.supply_chains
    ADD CONSTRAINT supply_chains_uuid_key UNIQUE (uuid);


--
-- TOC entry 5506 (class 2606 OID 25934)
-- Name: technology_eol_pathways technology_eol_pathways_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.technology_eol_pathways
    ADD CONSTRAINT technology_eol_pathways_pkey PRIMARY KEY (technology_id, eol_pathway_id);


--
-- TOC entry 5403 (class 2606 OID 25403)
-- Name: technology technology_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.technology
    ADD CONSTRAINT technology_pkey PRIMARY KEY (id);


--
-- TOC entry 5496 (class 2606 OID 25789)
-- Name: technology_providers technology_providers_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.technology_providers
    ADD CONSTRAINT technology_providers_pkey PRIMARY KEY (technology_id, provider_id);


--
-- TOC entry 5498 (class 2606 OID 25806)
-- Name: technology_use_cases technology_use_cases_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.technology_use_cases
    ADD CONSTRAINT technology_use_cases_pkey PRIMARY KEY (technology_id, use_case_id);


--
-- TOC entry 5405 (class 2606 OID 25405)
-- Name: technology technology_uuid_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.technology
    ADD CONSTRAINT technology_uuid_key UNIQUE (uuid);


--
-- TOC entry 5364 (class 2606 OID 26488)
-- Name: asset_class uq_asset_class_name; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.asset_class
    ADD CONSTRAINT uq_asset_class_name UNIQUE (name);


--
-- TOC entry 5370 (class 2606 OID 26490)
-- Name: asset_type uq_asset_type_class_name; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.asset_type
    ADD CONSTRAINT uq_asset_type_class_name UNIQUE (asset_class_id, name);


--
-- TOC entry 5442 (class 2606 OID 26289)
-- Name: energy_requirements uq_energy_requirement_resource; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.energy_requirements
    ADD CONSTRAINT uq_energy_requirement_resource UNIQUE (id, resource_id);


--
-- TOC entry 5378 (class 2606 OID 26495)
-- Name: lifecycle_stage uq_lifecycle_stage_name; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lifecycle_stage
    ADD CONSTRAINT uq_lifecycle_stage_name UNIQUE (name);


--
-- TOC entry 5380 (class 2606 OID 26753)
-- Name: lifecycle_stage uq_lifecycle_stage_order; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.lifecycle_stage
    ADD CONSTRAINT uq_lifecycle_stage_order UNIQUE (stage_order);


--
-- TOC entry 5436 (class 2606 OID 26287)
-- Name: material_requirements uq_material_requirement_resource; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.material_requirements
    ADD CONSTRAINT uq_material_requirement_resource UNIQUE (id, resource_id);


--
-- TOC entry 5553 (class 2606 OID 26899)
-- Name: measurement_units uq_measurement_units_id_kind; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.measurement_units
    ADD CONSTRAINT uq_measurement_units_id_kind UNIQUE (id, quantity_kind);


--
-- TOC entry 5555 (class 2606 OID 26897)
-- Name: measurement_units uq_measurement_units_name; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.measurement_units
    ADD CONSTRAINT uq_measurement_units_name UNIQUE (name);


--
-- TOC entry 5557 (class 2606 OID 26895)
-- Name: measurement_units uq_measurement_units_symbol; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.measurement_units
    ADD CONSTRAINT uq_measurement_units_symbol UNIQUE (symbol);


--
-- TOC entry 5386 (class 2606 OID 26498)
-- Name: problem uq_problem_name; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.problem
    ADD CONSTRAINT uq_problem_name UNIQUE (name);


--
-- TOC entry 5475 (class 2606 OID 26291)
-- Name: recovered_materials uq_recovered_material_resource; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.recovered_materials
    ADD CONSTRAINT uq_recovered_material_resource UNIQUE (id, resource_id);


--
-- TOC entry 5430 (class 2606 OID 26524)
-- Name: resource_categories uq_resource_category_name; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_categories
    ADD CONSTRAINT uq_resource_category_name UNIQUE (name);


--
-- TOC entry 5568 (class 2606 OID 26974)
-- Name: resource_criticality_assessments uq_resource_criticality_assessment; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_criticality_assessments
    ADD CONSTRAINT uq_resource_criticality_assessment UNIQUE (resource_id, criticality_framework_id);


--
-- TOC entry 5394 (class 2606 OID 26502)
-- Name: solution_category uq_solution_category_name; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.solution_category
    ADD CONSTRAINT uq_solution_category_name UNIQUE (name);


--
-- TOC entry 5400 (class 2606 OID 26504)
-- Name: solution uq_solution_category_name_pair; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.solution
    ADD CONSTRAINT uq_solution_category_name_pair UNIQUE (solution_category_id, name);


--
-- TOC entry 5452 (class 2606 OID 25901)
-- Name: supply_chain_stages uq_supply_chain_stage_order; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.supply_chain_stages
    ADD CONSTRAINT uq_supply_chain_stage_order UNIQUE (supply_chain_id, stage_order);


--
-- TOC entry 5518 (class 2606 OID 26118)
-- Name: urban_deployment_asset_types urban_deployment_asset_types_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.urban_deployment_asset_types
    ADD CONSTRAINT urban_deployment_asset_types_pkey PRIMARY KEY (urban_deployment_id, asset_type_id);


--
-- TOC entry 5524 (class 2606 OID 26169)
-- Name: urban_deployment_energy_requirements urban_deployment_energy_requirements_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.urban_deployment_energy_requirements
    ADD CONSTRAINT urban_deployment_energy_requirements_pkey PRIMARY KEY (urban_deployment_id, energy_requirement_id);


--
-- TOC entry 5526 (class 2606 OID 26186)
-- Name: urban_deployment_eol_pathways urban_deployment_eol_pathways_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.urban_deployment_eol_pathways
    ADD CONSTRAINT urban_deployment_eol_pathways_pkey PRIMARY KEY (urban_deployment_id, eol_pathway_id);


--
-- TOC entry 5522 (class 2606 OID 26152)
-- Name: urban_deployment_material_requirements urban_deployment_material_requirements_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.urban_deployment_material_requirements
    ADD CONSTRAINT urban_deployment_material_requirements_pkey PRIMARY KEY (urban_deployment_id, material_requirement_id);


--
-- TOC entry 5546 (class 2606 OID 26474)
-- Name: urban_deployment_sources urban_deployment_sources_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.urban_deployment_sources
    ADD CONSTRAINT urban_deployment_sources_pkey PRIMARY KEY (urban_deployment_id, resource_source_id);


--
-- TOC entry 5520 (class 2606 OID 26135)
-- Name: urban_deployment_technologies urban_deployment_technologies_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.urban_deployment_technologies
    ADD CONSTRAINT urban_deployment_technologies_pkey PRIMARY KEY (urban_deployment_id, technology_id);


--
-- TOC entry 5459 (class 2606 OID 25601)
-- Name: urban_deployments urban_deployments_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.urban_deployments
    ADD CONSTRAINT urban_deployments_pkey PRIMARY KEY (id);


--
-- TOC entry 5461 (class 2606 OID 25603)
-- Name: urban_deployments urban_deployments_uuid_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.urban_deployments
    ADD CONSTRAINT urban_deployments_uuid_key UNIQUE (uuid);


--
-- TOC entry 5412 (class 2606 OID 25439)
-- Name: use_case use_case_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.use_case
    ADD CONSTRAINT use_case_pkey PRIMARY KEY (id);


--
-- TOC entry 5414 (class 2606 OID 25441)
-- Name: use_case use_case_uuid_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.use_case
    ADD CONSTRAINT use_case_uuid_key UNIQUE (uuid);


--
-- TOC entry 5562 (class 1259 OID 26943)
-- Name: uq_criticality_frameworks_identity; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX uq_criticality_frameworks_identity ON public.criticality_frameworks USING btree (lower(btrim(jurisdiction)), lower(btrim(issuing_authority)), lower(btrim(name)), lower(btrim(framework_version)));


--
-- TOC entry 5551 (class 1259 OID 26905)
-- Name: uq_measurement_units_canonical_kind; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX uq_measurement_units_canonical_kind ON public.measurement_units USING btree (quantity_kind) WHERE (canonical_unit_id IS NULL);


--
-- TOC entry 5457 (class 1259 OID 27051)
-- Name: uq_resource_locations_country; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX uq_resource_locations_country ON public.resource_locations USING btree (country_code) WHERE (location_type = 'country'::text);


--
-- TOC entry 5488 (class 1259 OID 27044)
-- Name: uq_resource_sources_doi_ci; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX uq_resource_sources_doi_ci ON public.resource_sources USING btree (lower(doi)) WHERE (doi IS NOT NULL);


--
-- TOC entry 5950 (class 0 OID 0)
-- Dependencies: 5488
-- Name: INDEX uq_resource_sources_doi_ci; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON INDEX public.uq_resource_sources_doi_ci IS 'Case-insensitive uniqueness of DOIs (DOIs are case-insensitive).';


--
-- TOC entry 5401 (class 1259 OID 26767)
-- Name: uq_solution_category_solution_name; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX uq_solution_category_solution_name ON public.solution USING btree (solution_category_id, lower(name));


--
-- TOC entry 5410 (class 1259 OID 26768)
-- Name: uq_use_case_name; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX uq_use_case_name ON public.use_case USING btree (lower(name));


--
-- TOC entry 5695 (class 2620 OID 26720)
-- Name: abatement_profile trg_abatement_profile_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_abatement_profile_updated_at BEFORE UPDATE ON public.abatement_profile FOR EACH ROW EXECUTE FUNCTION public.set_record_updated_at();


--
-- TOC entry 5686 (class 2620 OID 26711)
-- Name: asset_class trg_asset_class_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_asset_class_updated_at BEFORE UPDATE ON public.asset_class FOR EACH ROW EXECUTE FUNCTION public.set_record_updated_at();


--
-- TOC entry 5687 (class 2620 OID 26712)
-- Name: asset_type trg_asset_type_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_asset_type_updated_at BEFORE UPDATE ON public.asset_type FOR EACH ROW EXECUTE FUNCTION public.set_record_updated_at();


--
-- TOC entry 5717 (class 2620 OID 26991)
-- Name: criticality_frameworks trg_criticality_frameworks_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_criticality_frameworks_updated_at BEFORE UPDATE ON public.criticality_frameworks FOR EACH ROW EXECUTE FUNCTION public.set_record_updated_at();


--
-- TOC entry 5701 (class 2620 OID 26724)
-- Name: energy_requirements trg_energy_requirements_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_energy_requirements_updated_at BEFORE UPDATE ON public.energy_requirements FOR EACH ROW EXECUTE FUNCTION public.set_record_updated_at();


--
-- TOC entry 5702 (class 2620 OID 27025)
-- Name: energy_requirements trg_energy_requirements_validate_unit; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_energy_requirements_validate_unit BEFORE INSERT OR UPDATE OF unit_id, resource_id ON public.energy_requirements FOR EACH ROW EXECUTE FUNCTION public.validate_requirement_unit();


--
-- TOC entry 5707 (class 2620 OID 26729)
-- Name: eol_pathways trg_eol_pathways_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_eol_pathways_updated_at BEFORE UPDATE ON public.eol_pathways FOR EACH ROW EXECUTE FUNCTION public.set_record_updated_at();


--
-- TOC entry 5688 (class 2620 OID 26713)
-- Name: lifecycle_stage trg_lifecycle_stage_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_lifecycle_stage_updated_at BEFORE UPDATE ON public.lifecycle_stage FOR EACH ROW EXECUTE FUNCTION public.set_record_updated_at();


--
-- TOC entry 5699 (class 2620 OID 26723)
-- Name: material_requirements trg_material_requirements_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_material_requirements_updated_at BEFORE UPDATE ON public.material_requirements FOR EACH ROW EXECUTE FUNCTION public.set_record_updated_at();


--
-- TOC entry 5700 (class 2620 OID 27024)
-- Name: material_requirements trg_material_requirements_validate_unit; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_material_requirements_validate_unit BEFORE INSERT OR UPDATE OF unit_id, resource_id ON public.material_requirements FOR EACH ROW EXECUTE FUNCTION public.validate_requirement_unit();


--
-- TOC entry 5715 (class 2620 OID 26990)
-- Name: measurement_units trg_measurement_units_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_measurement_units_updated_at BEFORE UPDATE ON public.measurement_units FOR EACH ROW EXECUTE FUNCTION public.set_record_updated_at();


--
-- TOC entry 5716 (class 2620 OID 26907)
-- Name: measurement_units trg_measurement_units_validate; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_measurement_units_validate BEFORE INSERT OR UPDATE ON public.measurement_units FOR EACH ROW EXECUTE FUNCTION public.validate_measurement_unit();


--
-- TOC entry 5689 (class 2620 OID 26714)
-- Name: problem trg_problem_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_problem_updated_at BEFORE UPDATE ON public.problem FOR EACH ROW EXECUTE FUNCTION public.set_record_updated_at();


--
-- TOC entry 5693 (class 2620 OID 26718)
-- Name: provider trg_provider_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_provider_updated_at BEFORE UPDATE ON public.provider FOR EACH ROW EXECUTE FUNCTION public.set_record_updated_at();


--
-- TOC entry 5709 (class 2620 OID 26731)
-- Name: recovered_materials trg_recovered_materials_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_recovered_materials_updated_at BEFORE UPDATE ON public.recovered_materials FOR EACH ROW EXECUTE FUNCTION public.set_record_updated_at();


--
-- TOC entry 5708 (class 2620 OID 26730)
-- Name: recovery_methods trg_recovery_methods_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_recovery_methods_updated_at BEFORE UPDATE ON public.recovery_methods FOR EACH ROW EXECUTE FUNCTION public.set_record_updated_at();


--
-- TOC entry 5698 (class 2620 OID 26722)
-- Name: resource_categories trg_resource_categories_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_resource_categories_updated_at BEFORE UPDATE ON public.resource_categories FOR EACH ROW EXECUTE FUNCTION public.set_record_updated_at();


--
-- TOC entry 5718 (class 2620 OID 26992)
-- Name: resource_criticality_assessments trg_resource_criticality_assessments_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_resource_criticality_assessments_updated_at BEFORE UPDATE ON public.resource_criticality_assessments FOR EACH ROW EXECUTE FUNCTION public.set_record_updated_at();


--
-- TOC entry 5710 (class 2620 OID 26732)
-- Name: resource_flows trg_resource_flows_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_resource_flows_updated_at BEFORE UPDATE ON public.resource_flows FOR EACH ROW EXECUTE FUNCTION public.set_record_updated_at();


--
-- TOC entry 5711 (class 2620 OID 27027)
-- Name: resource_flows trg_resource_flows_validate_unit; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_resource_flows_validate_unit BEFORE INSERT OR UPDATE OF unit_id, resource_id ON public.resource_flows FOR EACH ROW EXECUTE FUNCTION public.validate_resource_flow_unit();


--
-- TOC entry 5705 (class 2620 OID 26727)
-- Name: resource_locations trg_resource_locations_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_resource_locations_updated_at BEFORE UPDATE ON public.resource_locations FOR EACH ROW EXECUTE FUNCTION public.set_record_updated_at();


--
-- TOC entry 5712 (class 2620 OID 26733)
-- Name: resource_metrics trg_resource_metrics_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_resource_metrics_updated_at BEFORE UPDATE ON public.resource_metrics FOR EACH ROW EXECUTE FUNCTION public.set_record_updated_at();


--
-- TOC entry 5713 (class 2620 OID 27034)
-- Name: resource_metrics trg_resource_metrics_validate_unit; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_resource_metrics_validate_unit BEFORE INSERT OR UPDATE OF unit_id, metric_kind, metric_value, value_min, value_max, price_reference_year, price_basis ON public.resource_metrics FOR EACH ROW EXECUTE FUNCTION public.validate_resource_metric_unit();


--
-- TOC entry 5714 (class 2620 OID 26734)
-- Name: resource_sources trg_resource_sources_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_resource_sources_updated_at BEFORE UPDATE ON public.resource_sources FOR EACH ROW EXECUTE FUNCTION public.set_record_updated_at();


--
-- TOC entry 5696 (class 2620 OID 26721)
-- Name: resources trg_resources_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_resources_updated_at BEFORE UPDATE ON public.resources FOR EACH ROW EXECUTE FUNCTION public.set_record_updated_at();


--
-- TOC entry 5697 (class 2620 OID 27029)
-- Name: resources trg_resources_validate_form_change; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_resources_validate_form_change BEFORE UPDATE OF resource_form ON public.resources FOR EACH ROW EXECUTE FUNCTION public.validate_resource_form_change();


--
-- TOC entry 5690 (class 2620 OID 26715)
-- Name: solution_category trg_solution_category_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_solution_category_updated_at BEFORE UPDATE ON public.solution_category FOR EACH ROW EXECUTE FUNCTION public.set_record_updated_at();


--
-- TOC entry 5691 (class 2620 OID 26716)
-- Name: solution trg_solution_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_solution_updated_at BEFORE UPDATE ON public.solution FOR EACH ROW EXECUTE FUNCTION public.set_record_updated_at();


--
-- TOC entry 5704 (class 2620 OID 26726)
-- Name: supply_chain_stages trg_supply_chain_stages_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_supply_chain_stages_updated_at BEFORE UPDATE ON public.supply_chain_stages FOR EACH ROW EXECUTE FUNCTION public.set_record_updated_at();


--
-- TOC entry 5703 (class 2620 OID 26725)
-- Name: supply_chains trg_supply_chains_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_supply_chains_updated_at BEFORE UPDATE ON public.supply_chains FOR EACH ROW EXECUTE FUNCTION public.set_record_updated_at();


--
-- TOC entry 5692 (class 2620 OID 26717)
-- Name: technology trg_technology_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_technology_updated_at BEFORE UPDATE ON public.technology FOR EACH ROW EXECUTE FUNCTION public.set_record_updated_at();


--
-- TOC entry 5706 (class 2620 OID 26728)
-- Name: urban_deployments trg_urban_deployments_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_urban_deployments_updated_at BEFORE UPDATE ON public.urban_deployments FOR EACH ROW EXECUTE FUNCTION public.set_record_updated_at();


--
-- TOC entry 5694 (class 2620 OID 26719)
-- Name: use_case trg_use_case_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_use_case_updated_at BEFORE UPDATE ON public.use_case FOR EACH ROW EXECUTE FUNCTION public.set_record_updated_at();


--
-- TOC entry 5677 (class 2606 OID 26458)
-- Name: abatement_profile_sources abatement_profile_sources_abatement_profile_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.abatement_profile_sources
    ADD CONSTRAINT abatement_profile_sources_abatement_profile_id_fkey FOREIGN KEY (abatement_profile_id) REFERENCES public.abatement_profile(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5678 (class 2606 OID 26463)
-- Name: abatement_profile_sources abatement_profile_sources_resource_source_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.abatement_profile_sources
    ADD CONSTRAINT abatement_profile_sources_resource_source_id_fkey FOREIGN KEY (resource_source_id) REFERENCES public.resource_sources(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5671 (class 2606 OID 26407)
-- Name: energy_requirement_sources energy_requirement_sources_energy_requirement_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.energy_requirement_sources
    ADD CONSTRAINT energy_requirement_sources_energy_requirement_id_fkey FOREIGN KEY (energy_requirement_id) REFERENCES public.energy_requirements(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5672 (class 2606 OID 26412)
-- Name: energy_requirement_sources energy_requirement_sources_resource_source_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.energy_requirement_sources
    ADD CONSTRAINT energy_requirement_sources_resource_source_id_fkey FOREIGN KEY (resource_source_id) REFERENCES public.resource_sources(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5665 (class 2606 OID 26319)
-- Name: abatement_profile_urban_deployments fk_abatement_deployments_deployment; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.abatement_profile_urban_deployments
    ADD CONSTRAINT fk_abatement_deployments_deployment FOREIGN KEY (urban_deployment_id) REFERENCES public.urban_deployments(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5666 (class 2606 OID 26314)
-- Name: abatement_profile_urban_deployments fk_abatement_deployments_profile; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.abatement_profile_urban_deployments
    ADD CONSTRAINT fk_abatement_deployments_profile FOREIGN KEY (abatement_profile_id) REFERENCES public.abatement_profile(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5633 (class 2606 OID 25829)
-- Name: abatement_profile_technologies fk_abatement_profile_technologies_abatement_profile; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.abatement_profile_technologies
    ADD CONSTRAINT fk_abatement_profile_technologies_abatement_profile FOREIGN KEY (abatement_profile_id) REFERENCES public.abatement_profile(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5634 (class 2606 OID 25824)
-- Name: abatement_profile_technologies fk_abatement_profile_technologies_technology; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.abatement_profile_technologies
    ADD CONSTRAINT fk_abatement_profile_technologies_technology FOREIGN KEY (technology_id) REFERENCES public.technology(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5667 (class 2606 OID 26331)
-- Name: abatement_profile_use_cases fk_abatement_use_cases_profile; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.abatement_profile_use_cases
    ADD CONSTRAINT fk_abatement_use_cases_profile FOREIGN KEY (abatement_profile_id) REFERENCES public.abatement_profile(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5668 (class 2606 OID 26336)
-- Name: abatement_profile_use_cases fk_abatement_use_cases_use_case; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.abatement_profile_use_cases
    ADD CONSTRAINT fk_abatement_use_cases_use_case FOREIGN KEY (use_case_id) REFERENCES public.use_case(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5569 (class 2606 OID 25722)
-- Name: asset_type fk_asset_type_asset_class; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.asset_type
    ADD CONSTRAINT fk_asset_type_asset_class FOREIGN KEY (asset_class_id) REFERENCES public.asset_class(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5635 (class 2606 OID 25841)
-- Name: asset_type_technologies fk_asset_type_technologies_asset_type; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.asset_type_technologies
    ADD CONSTRAINT fk_asset_type_technologies_asset_type FOREIGN KEY (asset_type_id) REFERENCES public.asset_type(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5636 (class 2606 OID 25846)
-- Name: asset_type_technologies fk_asset_type_technologies_technology; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.asset_type_technologies
    ADD CONSTRAINT fk_asset_type_technologies_technology FOREIGN KEY (technology_id) REFERENCES public.technology(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5682 (class 2606 OID 26938)
-- Name: criticality_frameworks fk_criticality_frameworks_source; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.criticality_frameworks
    ADD CONSTRAINT fk_criticality_frameworks_source FOREIGN KEY (resource_source_id) REFERENCES public.resource_sources(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5651 (class 2606 OID 26124)
-- Name: urban_deployment_asset_types fk_deployment_asset_types_asset_type; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.urban_deployment_asset_types
    ADD CONSTRAINT fk_deployment_asset_types_asset_type FOREIGN KEY (asset_type_id) REFERENCES public.asset_type(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5652 (class 2606 OID 26119)
-- Name: urban_deployment_asset_types fk_deployment_asset_types_deployment; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.urban_deployment_asset_types
    ADD CONSTRAINT fk_deployment_asset_types_deployment FOREIGN KEY (urban_deployment_id) REFERENCES public.urban_deployments(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5657 (class 2606 OID 26170)
-- Name: urban_deployment_energy_requirements fk_deployment_energy_requirements_deployment; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.urban_deployment_energy_requirements
    ADD CONSTRAINT fk_deployment_energy_requirements_deployment FOREIGN KEY (urban_deployment_id) REFERENCES public.urban_deployments(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5658 (class 2606 OID 26175)
-- Name: urban_deployment_energy_requirements fk_deployment_energy_requirements_requirement; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.urban_deployment_energy_requirements
    ADD CONSTRAINT fk_deployment_energy_requirements_requirement FOREIGN KEY (energy_requirement_id) REFERENCES public.energy_requirements(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5659 (class 2606 OID 26187)
-- Name: urban_deployment_eol_pathways fk_deployment_eol_pathways_deployment; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.urban_deployment_eol_pathways
    ADD CONSTRAINT fk_deployment_eol_pathways_deployment FOREIGN KEY (urban_deployment_id) REFERENCES public.urban_deployments(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5660 (class 2606 OID 26192)
-- Name: urban_deployment_eol_pathways fk_deployment_eol_pathways_pathway; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.urban_deployment_eol_pathways
    ADD CONSTRAINT fk_deployment_eol_pathways_pathway FOREIGN KEY (eol_pathway_id) REFERENCES public.eol_pathways(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5655 (class 2606 OID 26153)
-- Name: urban_deployment_material_requirements fk_deployment_material_requirements_deployment; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.urban_deployment_material_requirements
    ADD CONSTRAINT fk_deployment_material_requirements_deployment FOREIGN KEY (urban_deployment_id) REFERENCES public.urban_deployments(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5656 (class 2606 OID 26158)
-- Name: urban_deployment_material_requirements fk_deployment_material_requirements_requirement; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.urban_deployment_material_requirements
    ADD CONSTRAINT fk_deployment_material_requirements_requirement FOREIGN KEY (material_requirement_id) REFERENCES public.material_requirements(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5653 (class 2606 OID 26136)
-- Name: urban_deployment_technologies fk_deployment_technologies_deployment; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.urban_deployment_technologies
    ADD CONSTRAINT fk_deployment_technologies_deployment FOREIGN KEY (urban_deployment_id) REFERENCES public.urban_deployments(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5654 (class 2606 OID 26141)
-- Name: urban_deployment_technologies fk_deployment_technologies_technology; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.urban_deployment_technologies
    ADD CONSTRAINT fk_deployment_technologies_technology FOREIGN KEY (technology_id) REFERENCES public.technology(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5577 (class 2606 OID 26063)
-- Name: energy_requirements fk_energy_requirements_lifecycle_stage; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.energy_requirements
    ADD CONSTRAINT fk_energy_requirements_lifecycle_stage FOREIGN KEY (lifecycle_stage_id) REFERENCES public.lifecycle_stage(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5578 (class 2606 OID 25875)
-- Name: energy_requirements fk_energy_requirements_resource; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.energy_requirements
    ADD CONSTRAINT fk_energy_requirements_resource FOREIGN KEY (resource_id) REFERENCES public.resources(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5579 (class 2606 OID 25870)
-- Name: energy_requirements fk_energy_requirements_technology; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.energy_requirements
    ADD CONSTRAINT fk_energy_requirements_technology FOREIGN KEY (technology_id) REFERENCES public.technology(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5580 (class 2606 OID 26998)
-- Name: energy_requirements fk_energy_requirements_unit; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.energy_requirements
    ADD CONSTRAINT fk_energy_requirements_unit FOREIGN KEY (unit_id) REFERENCES public.measurement_units(id) ON UPDATE RESTRICT ON DELETE RESTRICT;


--
-- TOC entry 5641 (class 2606 OID 25952)
-- Name: eol_pathway_recovery_methods fk_eol_pathway_recovery_methods_eol_pathway; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.eol_pathway_recovery_methods
    ADD CONSTRAINT fk_eol_pathway_recovery_methods_eol_pathway FOREIGN KEY (eol_pathway_id) REFERENCES public.eol_pathways(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5642 (class 2606 OID 25957)
-- Name: eol_pathway_recovery_methods fk_eol_pathway_recovery_methods_recovery_method; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.eol_pathway_recovery_methods
    ADD CONSTRAINT fk_eol_pathway_recovery_methods_recovery_method FOREIGN KEY (recovery_method_id) REFERENCES public.recovery_methods(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5588 (class 2606 OID 26197)
-- Name: eol_pathways fk_eol_pathways_lifecycle_stage; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.eol_pathways
    ADD CONSTRAINT fk_eol_pathways_lifecycle_stage FOREIGN KEY (lifecycle_stage_id) REFERENCES public.lifecycle_stage(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5573 (class 2606 OID 26058)
-- Name: material_requirements fk_material_requirements_lifecycle_stage; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.material_requirements
    ADD CONSTRAINT fk_material_requirements_lifecycle_stage FOREIGN KEY (lifecycle_stage_id) REFERENCES public.lifecycle_stage(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5574 (class 2606 OID 25863)
-- Name: material_requirements fk_material_requirements_resource; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.material_requirements
    ADD CONSTRAINT fk_material_requirements_resource FOREIGN KEY (resource_id) REFERENCES public.resources(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5575 (class 2606 OID 25858)
-- Name: material_requirements fk_material_requirements_technology; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.material_requirements
    ADD CONSTRAINT fk_material_requirements_technology FOREIGN KEY (technology_id) REFERENCES public.technology(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5576 (class 2606 OID 26993)
-- Name: material_requirements fk_material_requirements_unit; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.material_requirements
    ADD CONSTRAINT fk_material_requirements_unit FOREIGN KEY (unit_id) REFERENCES public.measurement_units(id) ON UPDATE RESTRICT ON DELETE RESTRICT;


--
-- TOC entry 5681 (class 2606 OID 26900)
-- Name: measurement_units fk_measurement_units_canonical; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.measurement_units
    ADD CONSTRAINT fk_measurement_units_canonical FOREIGN KEY (canonical_unit_id, quantity_kind) REFERENCES public.measurement_units(id, quantity_kind) ON UPDATE RESTRICT ON DELETE RESTRICT;


--
-- TOC entry 5571 (class 2606 OID 26761)
-- Name: provider fk_provider_location; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.provider
    ADD CONSTRAINT fk_provider_location FOREIGN KEY (location_id) REFERENCES public.resource_locations(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5663 (class 2606 OID 26281)
-- Name: recovered_material_input_flows fk_recovered_material_inputs_flow; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.recovered_material_input_flows
    ADD CONSTRAINT fk_recovered_material_inputs_flow FOREIGN KEY (resource_flow_id) REFERENCES public.resource_flows(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5664 (class 2606 OID 26276)
-- Name: recovered_material_input_flows fk_recovered_material_inputs_material; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.recovered_material_input_flows
    ADD CONSTRAINT fk_recovered_material_inputs_material FOREIGN KEY (recovered_material_id) REFERENCES public.recovered_materials(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5589 (class 2606 OID 25975)
-- Name: recovered_materials fk_recovered_materials_eol_pathway; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.recovered_materials
    ADD CONSTRAINT fk_recovered_materials_eol_pathway FOREIGN KEY (eol_pathway_id) REFERENCES public.eol_pathways(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5590 (class 2606 OID 26219)
-- Name: recovered_materials fk_recovered_materials_pathway_method; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.recovered_materials
    ADD CONSTRAINT fk_recovered_materials_pathway_method FOREIGN KEY (eol_pathway_id, recovery_method_id) REFERENCES public.eol_pathway_recovery_methods(eol_pathway_id, recovery_method_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5591 (class 2606 OID 25970)
-- Name: recovered_materials fk_recovered_materials_recovery_method; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.recovered_materials
    ADD CONSTRAINT fk_recovered_materials_recovery_method FOREIGN KEY (recovery_method_id) REFERENCES public.recovery_methods(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5592 (class 2606 OID 25965)
-- Name: recovered_materials fk_recovered_materials_resource; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.recovered_materials
    ADD CONSTRAINT fk_recovered_materials_resource FOREIGN KEY (resource_id) REFERENCES public.resources(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5661 (class 2606 OID 26209)
-- Name: recovery_method_technologies fk_recovery_method_technologies_method; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.recovery_method_technologies
    ADD CONSTRAINT fk_recovery_method_technologies_method FOREIGN KEY (recovery_method_id) REFERENCES public.recovery_methods(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5662 (class 2606 OID 26214)
-- Name: recovery_method_technologies fk_recovery_method_technologies_technology; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.recovery_method_technologies
    ADD CONSTRAINT fk_recovery_method_technologies_technology FOREIGN KEY (technology_id) REFERENCES public.technology(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5683 (class 2606 OID 26980)
-- Name: resource_criticality_assessments fk_resource_criticality_framework; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_criticality_assessments
    ADD CONSTRAINT fk_resource_criticality_framework FOREIGN KEY (criticality_framework_id) REFERENCES public.criticality_frameworks(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5684 (class 2606 OID 26975)
-- Name: resource_criticality_assessments fk_resource_criticality_resource; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_criticality_assessments
    ADD CONSTRAINT fk_resource_criticality_resource FOREIGN KEY (resource_id) REFERENCES public.resources(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5685 (class 2606 OID 26985)
-- Name: resource_criticality_assessments fk_resource_criticality_source; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_criticality_assessments
    ADD CONSTRAINT fk_resource_criticality_source FOREIGN KEY (resource_source_id) REFERENCES public.resource_sources(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5645 (class 2606 OID 26045)
-- Name: resource_flow_sources fk_resource_flow_sources_resource_flow; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_flow_sources
    ADD CONSTRAINT fk_resource_flow_sources_resource_flow FOREIGN KEY (resource_flow_id) REFERENCES public.resource_flows(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5646 (class 2606 OID 26050)
-- Name: resource_flow_sources fk_resource_flow_sources_resource_source; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_flow_sources
    ADD CONSTRAINT fk_resource_flow_sources_resource_source FOREIGN KEY (resource_source_id) REFERENCES public.resource_sources(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5593 (class 2606 OID 26239)
-- Name: resource_flows fk_resource_flows_destination_deployment; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_flows
    ADD CONSTRAINT fk_resource_flows_destination_deployment FOREIGN KEY (destination_urban_deployment_id) REFERENCES public.urban_deployments(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5594 (class 2606 OID 25991)
-- Name: resource_flows fk_resource_flows_destination_location; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_flows
    ADD CONSTRAINT fk_resource_flows_destination_location FOREIGN KEY (destination_location_id) REFERENCES public.resource_locations(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5595 (class 2606 OID 26229)
-- Name: resource_flows fk_resource_flows_destination_stage; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_flows
    ADD CONSTRAINT fk_resource_flows_destination_stage FOREIGN KEY (destination_supply_chain_stage_id) REFERENCES public.supply_chain_stages(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5596 (class 2606 OID 26249)
-- Name: resource_flows fk_resource_flows_energy_requirement; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_flows
    ADD CONSTRAINT fk_resource_flows_energy_requirement FOREIGN KEY (energy_requirement_id) REFERENCES public.energy_requirements(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5597 (class 2606 OID 26297)
-- Name: resource_flows fk_resource_flows_energy_resource; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_flows
    ADD CONSTRAINT fk_resource_flows_energy_resource FOREIGN KEY (energy_requirement_id, resource_id) REFERENCES public.energy_requirements(id, resource_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5598 (class 2606 OID 26254)
-- Name: resource_flows fk_resource_flows_eol_pathway; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_flows
    ADD CONSTRAINT fk_resource_flows_eol_pathway FOREIGN KEY (eol_pathway_id) REFERENCES public.eol_pathways(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5599 (class 2606 OID 26244)
-- Name: resource_flows fk_resource_flows_material_requirement; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_flows
    ADD CONSTRAINT fk_resource_flows_material_requirement FOREIGN KEY (material_requirement_id) REFERENCES public.material_requirements(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5600 (class 2606 OID 26292)
-- Name: resource_flows fk_resource_flows_material_resource; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_flows
    ADD CONSTRAINT fk_resource_flows_material_resource FOREIGN KEY (material_requirement_id, resource_id) REFERENCES public.material_requirements(id, resource_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5601 (class 2606 OID 26234)
-- Name: resource_flows fk_resource_flows_origin_deployment; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_flows
    ADD CONSTRAINT fk_resource_flows_origin_deployment FOREIGN KEY (origin_urban_deployment_id) REFERENCES public.urban_deployments(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5602 (class 2606 OID 25986)
-- Name: resource_flows fk_resource_flows_origin_location; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_flows
    ADD CONSTRAINT fk_resource_flows_origin_location FOREIGN KEY (origin_location_id) REFERENCES public.resource_locations(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5603 (class 2606 OID 26224)
-- Name: resource_flows fk_resource_flows_origin_stage; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_flows
    ADD CONSTRAINT fk_resource_flows_origin_stage FOREIGN KEY (origin_supply_chain_stage_id) REFERENCES public.supply_chain_stages(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5604 (class 2606 OID 26006)
-- Name: resource_flows fk_resource_flows_recovered_material; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_flows
    ADD CONSTRAINT fk_resource_flows_recovered_material FOREIGN KEY (recovered_material_id) REFERENCES public.recovered_materials(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5605 (class 2606 OID 26302)
-- Name: resource_flows fk_resource_flows_recovered_resource; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_flows
    ADD CONSTRAINT fk_resource_flows_recovered_resource FOREIGN KEY (recovered_material_id, resource_id) REFERENCES public.recovered_materials(id, resource_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5606 (class 2606 OID 26259)
-- Name: resource_flows fk_resource_flows_recovery_method; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_flows
    ADD CONSTRAINT fk_resource_flows_recovery_method FOREIGN KEY (recovery_method_id) REFERENCES public.recovery_methods(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5607 (class 2606 OID 25981)
-- Name: resource_flows fk_resource_flows_resource; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_flows
    ADD CONSTRAINT fk_resource_flows_resource FOREIGN KEY (resource_id) REFERENCES public.resources(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5608 (class 2606 OID 25996)
-- Name: resource_flows fk_resource_flows_supply_chain_stage; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_flows
    ADD CONSTRAINT fk_resource_flows_supply_chain_stage FOREIGN KEY (supply_chain_stage_id) REFERENCES public.supply_chain_stages(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5609 (class 2606 OID 27003)
-- Name: resource_flows fk_resource_flows_unit; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_flows
    ADD CONSTRAINT fk_resource_flows_unit FOREIGN KEY (unit_id) REFERENCES public.measurement_units(id) ON UPDATE RESTRICT ON DELETE RESTRICT;


--
-- TOC entry 5610 (class 2606 OID 26001)
-- Name: resource_flows fk_resource_flows_urban_deployment; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_flows
    ADD CONSTRAINT fk_resource_flows_urban_deployment FOREIGN KEY (urban_deployment_id) REFERENCES public.urban_deployments(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5643 (class 2606 OID 26028)
-- Name: resource_metric_sources fk_resource_metric_sources_resource_metric; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_metric_sources
    ADD CONSTRAINT fk_resource_metric_sources_resource_metric FOREIGN KEY (resource_metric_id) REFERENCES public.resource_metrics(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5644 (class 2606 OID 26033)
-- Name: resource_metric_sources fk_resource_metric_sources_resource_source; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_metric_sources
    ADD CONSTRAINT fk_resource_metric_sources_resource_source FOREIGN KEY (resource_source_id) REFERENCES public.resource_sources(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5611 (class 2606 OID 26376)
-- Name: resource_metrics fk_resource_metrics_abatement_profile; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_metrics
    ADD CONSTRAINT fk_resource_metrics_abatement_profile FOREIGN KEY (abatement_profile_id) REFERENCES public.abatement_profile(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5612 (class 2606 OID 26351)
-- Name: resource_metrics fk_resource_metrics_energy_requirement; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_metrics
    ADD CONSTRAINT fk_resource_metrics_energy_requirement FOREIGN KEY (energy_requirement_id) REFERENCES public.energy_requirements(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5613 (class 2606 OID 26833)
-- Name: resource_metrics fk_resource_metrics_location; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_metrics
    ADD CONSTRAINT fk_resource_metrics_location FOREIGN KEY (location_id) REFERENCES public.resource_locations(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5614 (class 2606 OID 26346)
-- Name: resource_metrics fk_resource_metrics_material_requirement; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_metrics
    ADD CONSTRAINT fk_resource_metrics_material_requirement FOREIGN KEY (material_requirement_id) REFERENCES public.material_requirements(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5615 (class 2606 OID 26366)
-- Name: resource_metrics fk_resource_metrics_recovered_material; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_metrics
    ADD CONSTRAINT fk_resource_metrics_recovered_material FOREIGN KEY (recovered_material_id) REFERENCES public.recovered_materials(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5616 (class 2606 OID 26371)
-- Name: resource_metrics fk_resource_metrics_recovery_method; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_metrics
    ADD CONSTRAINT fk_resource_metrics_recovery_method FOREIGN KEY (recovery_method_id) REFERENCES public.recovery_methods(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5617 (class 2606 OID 26011)
-- Name: resource_metrics fk_resource_metrics_resource; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_metrics
    ADD CONSTRAINT fk_resource_metrics_resource FOREIGN KEY (resource_id) REFERENCES public.resources(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5618 (class 2606 OID 26016)
-- Name: resource_metrics fk_resource_metrics_resource_flow; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_metrics
    ADD CONSTRAINT fk_resource_metrics_resource_flow FOREIGN KEY (resource_flow_id) REFERENCES public.resource_flows(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5619 (class 2606 OID 26356)
-- Name: resource_metrics fk_resource_metrics_supply_chain_stage; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_metrics
    ADD CONSTRAINT fk_resource_metrics_supply_chain_stage FOREIGN KEY (supply_chain_stage_id) REFERENCES public.supply_chain_stages(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5620 (class 2606 OID 26341)
-- Name: resource_metrics fk_resource_metrics_technology; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_metrics
    ADD CONSTRAINT fk_resource_metrics_technology FOREIGN KEY (technology_id) REFERENCES public.technology(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5621 (class 2606 OID 27008)
-- Name: resource_metrics fk_resource_metrics_unit; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_metrics
    ADD CONSTRAINT fk_resource_metrics_unit FOREIGN KEY (unit_id) REFERENCES public.measurement_units(id) ON UPDATE RESTRICT ON DELETE RESTRICT;


--
-- TOC entry 5622 (class 2606 OID 26361)
-- Name: resource_metrics fk_resource_metrics_urban_deployment; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resource_metrics
    ADD CONSTRAINT fk_resource_metrics_urban_deployment FOREIGN KEY (urban_deployment_id) REFERENCES public.urban_deployments(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5572 (class 2606 OID 25851)
-- Name: resources fk_resources_resource_category; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.resources
    ADD CONSTRAINT fk_resources_resource_category FOREIGN KEY (resource_category_id) REFERENCES public.resource_categories(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5625 (class 2606 OID 25761)
-- Name: solution_lifecycle_stages fk_solution_lifecycle_stages_lifecycle_stage; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.solution_lifecycle_stages
    ADD CONSTRAINT fk_solution_lifecycle_stages_lifecycle_stage FOREIGN KEY (lifecycle_stage_id) REFERENCES public.lifecycle_stage(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5626 (class 2606 OID 25756)
-- Name: solution_lifecycle_stages fk_solution_lifecycle_stages_solution; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.solution_lifecycle_stages
    ADD CONSTRAINT fk_solution_lifecycle_stages_solution FOREIGN KEY (solution_id) REFERENCES public.solution(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5623 (class 2606 OID 25744)
-- Name: solution_problems fk_solution_problems_problem; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.solution_problems
    ADD CONSTRAINT fk_solution_problems_problem FOREIGN KEY (problem_id) REFERENCES public.problem(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5624 (class 2606 OID 25739)
-- Name: solution_problems fk_solution_problems_solution; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.solution_problems
    ADD CONSTRAINT fk_solution_problems_solution FOREIGN KEY (solution_id) REFERENCES public.solution(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5570 (class 2606 OID 25727)
-- Name: solution fk_solution_solution_category; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.solution
    ADD CONSTRAINT fk_solution_solution_category FOREIGN KEY (solution_category_id) REFERENCES public.solution_category(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5627 (class 2606 OID 25773)
-- Name: solution_technologies fk_solution_technologies_solution; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.solution_technologies
    ADD CONSTRAINT fk_solution_technologies_solution FOREIGN KEY (solution_id) REFERENCES public.solution(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5628 (class 2606 OID 25778)
-- Name: solution_technologies fk_solution_technologies_technology; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.solution_technologies
    ADD CONSTRAINT fk_solution_technologies_technology FOREIGN KEY (technology_id) REFERENCES public.technology(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5647 (class 2606 OID 26090)
-- Name: supply_chain_stage_resources fk_stage_resources_resource; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.supply_chain_stage_resources
    ADD CONSTRAINT fk_stage_resources_resource FOREIGN KEY (resource_id) REFERENCES public.resources(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5648 (class 2606 OID 26085)
-- Name: supply_chain_stage_resources fk_stage_resources_supply_chain_stage; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.supply_chain_stage_resources
    ADD CONSTRAINT fk_stage_resources_supply_chain_stage FOREIGN KEY (supply_chain_stage_id) REFERENCES public.supply_chain_stages(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5649 (class 2606 OID 26102)
-- Name: supply_chain_stage_technologies fk_stage_technologies_supply_chain_stage; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.supply_chain_stage_technologies
    ADD CONSTRAINT fk_stage_technologies_supply_chain_stage FOREIGN KEY (supply_chain_stage_id) REFERENCES public.supply_chain_stages(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5650 (class 2606 OID 26107)
-- Name: supply_chain_stage_technologies fk_stage_technologies_technology; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.supply_chain_stage_technologies
    ADD CONSTRAINT fk_stage_technologies_technology FOREIGN KEY (technology_id) REFERENCES public.technology(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5637 (class 2606 OID 25892)
-- Name: supply_chain_resources fk_supply_chain_resources_resource; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.supply_chain_resources
    ADD CONSTRAINT fk_supply_chain_resources_resource FOREIGN KEY (resource_id) REFERENCES public.resources(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5638 (class 2606 OID 25887)
-- Name: supply_chain_resources fk_supply_chain_resources_supply_chain; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.supply_chain_resources
    ADD CONSTRAINT fk_supply_chain_resources_supply_chain FOREIGN KEY (supply_chain_id) REFERENCES public.supply_chains(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5581 (class 2606 OID 26068)
-- Name: supply_chain_stages fk_supply_chain_stages_lifecycle_stage; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.supply_chain_stages
    ADD CONSTRAINT fk_supply_chain_stages_lifecycle_stage FOREIGN KEY (lifecycle_stage_id) REFERENCES public.lifecycle_stage(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5582 (class 2606 OID 26787)
-- Name: supply_chain_stages fk_supply_chain_stages_operator; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.supply_chain_stages
    ADD CONSTRAINT fk_supply_chain_stages_operator FOREIGN KEY (operator_provider_id) REFERENCES public.provider(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5583 (class 2606 OID 25907)
-- Name: supply_chain_stages fk_supply_chain_stages_resource_location; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.supply_chain_stages
    ADD CONSTRAINT fk_supply_chain_stages_resource_location FOREIGN KEY (resource_location_id) REFERENCES public.resource_locations(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5584 (class 2606 OID 25902)
-- Name: supply_chain_stages fk_supply_chain_stages_supply_chain; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.supply_chain_stages
    ADD CONSTRAINT fk_supply_chain_stages_supply_chain FOREIGN KEY (supply_chain_id) REFERENCES public.supply_chains(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5639 (class 2606 OID 25940)
-- Name: technology_eol_pathways fk_technology_eol_pathways_eol_pathway; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.technology_eol_pathways
    ADD CONSTRAINT fk_technology_eol_pathways_eol_pathway FOREIGN KEY (eol_pathway_id) REFERENCES public.eol_pathways(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5640 (class 2606 OID 25935)
-- Name: technology_eol_pathways fk_technology_eol_pathways_technology; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.technology_eol_pathways
    ADD CONSTRAINT fk_technology_eol_pathways_technology FOREIGN KEY (technology_id) REFERENCES public.technology(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5629 (class 2606 OID 25795)
-- Name: technology_providers fk_technology_providers_provider; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.technology_providers
    ADD CONSTRAINT fk_technology_providers_provider FOREIGN KEY (provider_id) REFERENCES public.provider(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5630 (class 2606 OID 25790)
-- Name: technology_providers fk_technology_providers_technology; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.technology_providers
    ADD CONSTRAINT fk_technology_providers_technology FOREIGN KEY (technology_id) REFERENCES public.technology(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5631 (class 2606 OID 25807)
-- Name: technology_use_cases fk_technology_use_cases_technology; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.technology_use_cases
    ADD CONSTRAINT fk_technology_use_cases_technology FOREIGN KEY (technology_id) REFERENCES public.technology(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5632 (class 2606 OID 25812)
-- Name: technology_use_cases fk_technology_use_cases_use_case; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.technology_use_cases
    ADD CONSTRAINT fk_technology_use_cases_use_case FOREIGN KEY (use_case_id) REFERENCES public.use_case(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5585 (class 2606 OID 26799)
-- Name: urban_deployments fk_urban_deployments_operator; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.urban_deployments
    ADD CONSTRAINT fk_urban_deployments_operator FOREIGN KEY (operator_provider_id) REFERENCES public.provider(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5586 (class 2606 OID 25923)
-- Name: urban_deployments fk_urban_deployments_resource_location; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.urban_deployments
    ADD CONSTRAINT fk_urban_deployments_resource_location FOREIGN KEY (resource_location_id) REFERENCES public.resource_locations(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5587 (class 2606 OID 25918)
-- Name: urban_deployments fk_urban_deployments_use_case; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.urban_deployments
    ADD CONSTRAINT fk_urban_deployments_use_case FOREIGN KEY (use_case_id) REFERENCES public.use_case(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5669 (class 2606 OID 26390)
-- Name: material_requirement_sources material_requirement_sources_material_requirement_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.material_requirement_sources
    ADD CONSTRAINT material_requirement_sources_material_requirement_id_fkey FOREIGN KEY (material_requirement_id) REFERENCES public.material_requirements(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5670 (class 2606 OID 26395)
-- Name: material_requirement_sources material_requirement_sources_resource_source_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.material_requirement_sources
    ADD CONSTRAINT material_requirement_sources_resource_source_id_fkey FOREIGN KEY (resource_source_id) REFERENCES public.resource_sources(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5675 (class 2606 OID 26441)
-- Name: recovered_material_sources recovered_material_sources_recovered_material_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.recovered_material_sources
    ADD CONSTRAINT recovered_material_sources_recovered_material_id_fkey FOREIGN KEY (recovered_material_id) REFERENCES public.recovered_materials(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5676 (class 2606 OID 26446)
-- Name: recovered_material_sources recovered_material_sources_resource_source_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.recovered_material_sources
    ADD CONSTRAINT recovered_material_sources_resource_source_id_fkey FOREIGN KEY (resource_source_id) REFERENCES public.resource_sources(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5673 (class 2606 OID 26429)
-- Name: supply_chain_stage_sources supply_chain_stage_sources_resource_source_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.supply_chain_stage_sources
    ADD CONSTRAINT supply_chain_stage_sources_resource_source_id_fkey FOREIGN KEY (resource_source_id) REFERENCES public.resource_sources(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5674 (class 2606 OID 26424)
-- Name: supply_chain_stage_sources supply_chain_stage_sources_supply_chain_stage_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.supply_chain_stage_sources
    ADD CONSTRAINT supply_chain_stage_sources_supply_chain_stage_id_fkey FOREIGN KEY (supply_chain_stage_id) REFERENCES public.supply_chain_stages(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5679 (class 2606 OID 26480)
-- Name: urban_deployment_sources urban_deployment_sources_resource_source_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.urban_deployment_sources
    ADD CONSTRAINT urban_deployment_sources_resource_source_id_fkey FOREIGN KEY (resource_source_id) REFERENCES public.resource_sources(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5680 (class 2606 OID 26475)
-- Name: urban_deployment_sources urban_deployment_sources_urban_deployment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.urban_deployment_sources
    ADD CONSTRAINT urban_deployment_sources_urban_deployment_id_fkey FOREIGN KEY (urban_deployment_id) REFERENCES public.urban_deployments(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5871 (class 0 OID 0)
-- Dependencies: 5
-- Name: SCHEMA public; Type: ACL; Schema: -; Owner: postgres
--

REVOKE USAGE ON SCHEMA public FROM PUBLIC;


-- Completed on 2026-12-19 14:28:01

--
-- PostgreSQL database dump complete
--

\unrestrict ivcIhf8e86bexxh0QVImwmA31efnMuZexfOqnBLNASeS6cyokhB1hME1K1gREUu

