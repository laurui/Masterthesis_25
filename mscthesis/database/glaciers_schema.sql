--
-- PostgreSQL database dump
--

-- Dumped from database version 17.4 (Postgres.app)
-- Dumped by pg_dump version 17.4 (Postgres.app)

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
-- Name: core; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA core;


--
-- Name: meta; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA meta;


--
-- Name: raw; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA raw;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: glacier_points; Type: TABLE; Schema: core; Owner: -
--

CREATE TABLE core.glacier_points (
    id text NOT NULL,
    source text NOT NULL,
    edition text,
    source_id text NOT NULL,
    name text,
    geom_wgs84 public.geometry(Point,4326) NOT NULL,
    attrs jsonb DEFAULT '{}'::jsonb,
    feature_id text,
    geom_moll public.geometry(Point,54009)
);


--
-- Name: glacier_polygons; Type: TABLE; Schema: core; Owner: -
--

CREATE TABLE core.glacier_polygons (
    id text NOT NULL,
    source text NOT NULL,
    source_id text NOT NULL,
    name text,
    geom_wgs84 public.geometry(MultiPolygon,4326) NOT NULL,
    area_m2 double precision,
    attrs jsonb DEFAULT '{}'::jsonb,
    edition text,
    feature_id text,
    geom_moll public.geometry(MultiPolygon,54009),
    CONSTRAINT core_geom_type CHECK (((public.geometrytype(geom_wgs84) = ANY (ARRAY['MULTIPOLYGON'::text, 'POLYGON'::text])) AND (public.st_srid(geom_wgs84) = 4326)))
);


--
-- Name: rgi_all; Type: TABLE; Schema: core; Owner: -
--

CREATE TABLE core.rgi_all (
    id text NOT NULL,
    rgi_id text NOT NULL,
    name text,
    o1region text,
    o2region text,
    source text DEFAULT 'rgi'::text,
    edition text DEFAULT 'v7.0'::text,
    geom_wgs84 public.geometry(MultiPolygon,4326) NOT NULL,
    area_m2 double precision,
    attrs jsonb DEFAULT '{}'::jsonb,
    name_norm text GENERATED ALWAYS AS (lower(btrim(regexp_replace(COALESCE(name, ''::text), '[<>]'::text, ''::text, 'g'::text)))) STORED,
    geom_moll public.geometry(MultiPolygon,54009),
    is_named boolean GENERATED ALWAYS AS (((lower(btrim(regexp_replace(COALESCE(name, ''::text), '[<>]'::text, ''::text, 'g'::text))) <> ALL (ARRAY[''::text, '-'::text, '—'::text, '.'::text, '_'::text, 'none'::text, 'null'::text, 'nan'::text, 'n/a'::text, 'na'::text, 's/n'::text, 'unknown'::text, 'unnamed'::text, 'namenlos'::text, 'namenlos-i'::text, 'namenlos-ii'::text, 'nn'::text, 'nn,'::text, 'n.n.'::text, 'ohne namen'::text, 'ohne name'::text, 'ohne bezeichnung'::text, 'keine'::text, 'keine angabe'::text, 'no name'::text, 'not named'::text, 'unknown glacier'::text, 'unnamed glacier'::text, 'ca'::text, 'co'::text, 'id'::text, 'mt'::text, 'or'::text, 'wa'::text, 'wy'::text])) AND (NOT (lower(btrim(regexp_replace(COALESCE(name, ''::text), '[<>]'::text, ''::text, 'g'::text))) ~ '^unnamed[_[:space:]]*[0-9]+$'::text)) AND (NOT (btrim(COALESCE(name, ''::text)) ~ '^\([^)]*\)$'::text)) AND (NOT ((lower(btrim(regexp_replace(COALESCE(name, ''::text), '[<>]'::text, ''::text, 'g'::text))) ~ '^(?=.*[0-9])[a-z0-9]{5,}$'::text) AND (lower(btrim(regexp_replace(COALESCE(name, ''::text), '[<>]'::text, ''::text, 'g'::text))) <> ALL (ARRAY['toklat1'::text, 'toklat3'::text, 'tungelgletscher09n'::text])))))) STORED
);


--
-- Name: rgi_all_named; Type: VIEW; Schema: core; Owner: -
--

CREATE VIEW core.rgi_all_named AS
 SELECT rgi_id,
    name,
    geom_wgs84,
    area_m2,
    name_norm
   FROM core.rgi_all
  WHERE ((geom_wgs84 IS NOT NULL) AND (is_named = true));


--
-- Name: rgi_all_named_moll; Type: MATERIALIZED VIEW; Schema: core; Owner: -
--

CREATE MATERIALIZED VIEW core.rgi_all_named_moll AS
 SELECT rgi_id,
    name,
    area_m2,
    (area_m2 / ('1000000'::numeric)::double precision) AS area_km2,
    geom_moll
   FROM core.rgi_all
  WHERE ((geom_moll IS NOT NULL) AND (is_named = true))
  WITH NO DATA;


--
-- Name: rgi_all_named_moll_v; Type: VIEW; Schema: core; Owner: -
--

CREATE VIEW core.rgi_all_named_moll_v AS
 SELECT rgi_id,
    name,
    area_m2,
    geom_moll AS geom
   FROM core.rgi_all_named_moll;


--
-- Name: rgi_all_unnamed; Type: VIEW; Schema: core; Owner: -
--

CREATE VIEW core.rgi_all_unnamed AS
 SELECT rgi_id,
    name,
    geom_wgs84,
    area_m2,
    name_norm
   FROM core.rgi_all
  WHERE ((geom_wgs84 IS NOT NULL) AND (is_named = false));


--
-- Name: rgi_all_unnamed_moll; Type: MATERIALIZED VIEW; Schema: core; Owner: -
--

CREATE MATERIALIZED VIEW core.rgi_all_unnamed_moll AS
 SELECT rgi_id,
    name,
    area_m2,
    (area_m2 / ('1000000'::numeric)::double precision) AS area_km2,
    geom_moll
   FROM core.rgi_all
  WHERE ((geom_moll IS NOT NULL) AND (is_named = false))
  WITH NO DATA;


--
-- Name: rgi_all_unnamed_moll_v; Type: VIEW; Schema: core; Owner: -
--

CREATE VIEW core.rgi_all_unnamed_moll_v AS
 SELECT rgi_id,
    name,
    area_m2,
    geom_moll AS geom
   FROM core.rgi_all_unnamed_moll;


--
-- Name: source; Type: TABLE; Schema: meta; Owner: -
--

CREATE TABLE meta.source (
    source text NOT NULL,
    version text,
    license text,
    url text,
    imported_at timestamp with time zone DEFAULT now(),
    etl_commit text
);


--
-- Name: validation_rgi_poly; Type: TABLE; Schema: meta; Owner: -
--

CREATE TABLE meta.validation_rgi_poly (
    country text,
    names text,
    latitude double precision,
    longitude double precision,
    outline_id text,
    rgi_id text,
    rgi_name text,
    geom_poly public.geometry(MultiPolygon,4326),
    geom_moll public.geometry(MultiPolygon,54009)
);


--
-- Name: argentina; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.argentina (
    id integer NOT NULL,
    geom public.geometry(MultiPolygon,4326),
    provincia character varying(254),
    cuenca character varying(254),
    subcuenca character varying(254),
    codigo_cue character varying(254),
    id_local character varying(254),
    tipo_geofo character varying(254),
    id_glims character varying(254),
    nombre_com character varying(254),
    clas_prima character varying(254),
    forma character varying(254),
    frente character varying(254),
    perf_long character varying(254),
    fuente_ali character varying(254),
    act_lengua character varying(254),
    morena_1 character varying(254),
    morena_2 character varying(254),
    cob_lengua character varying(254),
    origen_ge character varying(254),
    act_ge character varying(254),
    forma_ge character varying(254),
    estruct_i character varying(254),
    estruct_ii character varying(254),
    longitud numeric,
    latitud numeric,
    area numeric,
    largo_tota bigint,
    h_max_tota integer,
    h_media_to integer,
    h_min_tota integer,
    pendiente numeric,
    orientacio character varying(254),
    h_max_parc integer,
    h_media_pa integer,
    h_min_parc integer,
    img_ba_f character varying(254),
    img_ba_s character varying(254),
    img_ap_f character varying(254),
    img_ap_s character varying(254)
);


--
-- Name: argentina_id_seq; Type: SEQUENCE; Schema: raw; Owner: -
--

CREATE SEQUENCE raw.argentina_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: argentina_id_seq; Type: SEQUENCE OWNED BY; Schema: raw; Owner: -
--

ALTER SEQUENCE raw.argentina_id_seq OWNED BY raw.argentina.id;


--
-- Name: austria_glacier; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.austria_glacier (
    id integer NOT NULL,
    geom public.geometry(MultiPolygonZ,4326),
    objectid bigint,
    name character varying(254),
    nr bigint,
    shape_leng double precision,
    shape_area double precision,
    year bigint
);


--
-- Name: austria_glacier_2015_id_seq; Type: SEQUENCE; Schema: raw; Owner: -
--

CREATE SEQUENCE raw.austria_glacier_2015_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: austria_glacier_2015_id_seq; Type: SEQUENCE OWNED BY; Schema: raw; Owner: -
--

ALTER SEQUENCE raw.austria_glacier_2015_id_seq OWNED BY raw.austria_glacier.id;


--
-- Name: canada_cgn; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.canada_cgn (
    id integer NOT NULL,
    geom public.geometry(Point,4326),
    cgndb_id character varying(200),
    geoname character varying(200),
    lang_code character varying(200),
    language character varying(200),
    syllabic character varying(200),
    generic character varying(200),
    category character varying(200),
    concise character varying(200),
    feature_id character varying(200),
    location character varying(200),
    prov_terr character varying(200),
    rel_scale character varying(200),
    decision character varying(200),
    source character varying(200)
);


--
-- Name: canada_cgn_glacier; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.canada_cgn_glacier (
    id integer,
    geom public.geometry(Point,4326),
    cgndb_id character varying(200),
    geoname character varying(200),
    lang_code character varying(200),
    language character varying(200),
    syllabic character varying(200),
    generic character varying(200),
    category character varying(200),
    concise character varying(200),
    feature_id character varying(200),
    location character varying(200),
    prov_terr character varying(200),
    rel_scale character varying(200),
    decision character varying(200),
    source character varying(200)
);


--
-- Name: canada_cgn_id_seq; Type: SEQUENCE; Schema: raw; Owner: -
--

CREATE SEQUENCE raw.canada_cgn_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: canada_cgn_id_seq; Type: SEQUENCE OWNED BY; Schema: raw; Owner: -
--

ALTER SEQUENCE raw.canada_cgn_id_seq OWNED BY raw.canada_cgn.id;


--
-- Name: chile; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.chile (
    id integer NOT NULL,
    geom public.geometry(MultiPolygon,4326),
    objectid bigint,
    id_ide character varying(20),
    fuente character varying(50),
    fecha_actu date,
    levantamie character varying(50),
    cod_gla character varying(20),
    nom_gla character varying(50),
    nombre character varying(50),
    clasifica character varying(20),
    area_km2 double precision,
    cod_reg character varying(10),
    cod_prov character varying(10),
    cod_com character varying(10),
    region character varying(50),
    provincia character varying(50),
    comuna character varying(50),
    datum character varying(50),
    huso character varying(10),
    utm_norte bigint,
    utm_este bigint,
    fuente_dig character varying(50),
    fuen_fecha date,
    inve_fecha bigint,
    nom_cuen character varying(100),
    cod_cuen character varying(10),
    cod_scuen character varying(10),
    cod_sscuen character varying(10),
    mzon_glac character varying(20),
    ch_casq character varying(50),
    cubierto character varying(10),
    latitud character varying(20),
    longitud character varying(20),
    perimetro double precision,
    orienta character varying(10),
    hmedia double precision,
    hmax double precision,
    hmin double precision,
    pendiente double precision,
    esp_med double precision,
    f_esp_med character varying(50),
    vol_km3 double precision,
    eq_aguakm3 double precision,
    wgi_1 integer,
    wgi_2 integer,
    wgi_3 integer,
    frente_ter character varying(20),
    resol_img double precision,
    error double precision
);


--
-- Name: chile_id_seq; Type: SEQUENCE; Schema: raw; Owner: -
--

CREATE SEQUENCE raw.chile_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: chile_id_seq; Type: SEQUENCE OWNED BY; Schema: raw; Owner: -
--

ALTER SEQUENCE raw.chile_id_seq OWNED BY raw.chile.id;


--
-- Name: china_glacier; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.china_glacier (
    id integer NOT NULL,
    geom public.geometry(Polygon,4326),
    fid bigint,
    glc_name character varying,
    drng_code character varying,
    fcgi_id character varying,
    glims_id character varying,
    mtn_name character varying,
    pref_name character varying,
    glc_long double precision,
    glc_lati double precision,
    glc_area double precision,
    abs_accu double precision,
    rel_accu double precision,
    deb_area double precision,
    deb_a_accu double precision,
    deb_r_accu double precision,
    glc_vol_a double precision,
    glc_vol_b double precision,
    max_elev double precision,
    min_elev double precision,
    mean_elev double precision,
    ma_elev double precision,
    mean_slp double precision,
    mean_asp double precision,
    prm_image character varying,
    aux_image character varying,
    rep_date character varying,
    elev_src character varying,
    elev_date character varying,
    compiler character varying,
    verifier character varying
);


--
-- Name: china_glacier_id_seq; Type: SEQUENCE; Schema: raw; Owner: -
--

CREATE SEQUENCE raw.china_glacier_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: china_glacier_id_seq; Type: SEQUENCE OWNED BY; Schema: raw; Owner: -
--

ALTER SEQUENCE raw.china_glacier_id_seq OWNED BY raw.china_glacier.id;


--
-- Name: fog_glaciers; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.fog_glaciers (
    id character varying NOT NULL,
    short_name character varying,
    latitude character varying,
    longitude character varying
);


--
-- Name: geonames_all_countries; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.geonames_all_countries (
    gid integer NOT NULL,
    geom public.geometry(Point,4326),
    field_1 integer,
    field_2 character varying,
    field_3 character varying,
    field_4 character varying,
    field_5 double precision,
    field_6 double precision,
    field_7 character varying,
    field_8 character varying,
    field_9 character varying,
    field_10 character varying,
    field_11 character varying,
    field_12 character varying,
    field_13 character varying,
    field_14 character varying,
    field_15 bigint,
    field_16 integer,
    field_17 integer,
    field_18 character varying,
    field_19 date
);


--
-- Name: geonames_all_countries_gid_seq; Type: SEQUENCE; Schema: raw; Owner: -
--

CREATE SEQUENCE raw.geonames_all_countries_gid_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: geonames_all_countries_gid_seq; Type: SEQUENCE OWNED BY; Schema: raw; Owner: -
--

ALTER SEQUENCE raw.geonames_all_countries_gid_seq OWNED BY raw.geonames_all_countries.gid;


--
-- Name: geonames_glacier; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.geonames_glacier (
    gid integer,
    geom public.geometry(Point,4326),
    geonameid integer,
    name character varying,
    asciiname character varying,
    alternatenames character varying,
    latitude double precision,
    longitude double precision,
    "feature class" character varying,
    "feature code" character varying,
    "country code" character varying,
    cc2 character varying,
    "admin1 code" character varying,
    "admin2 code" character varying,
    "admin3 code" character varying,
    "admin4 code" character varying,
    population bigint,
    elevation integer,
    dem integer,
    timezone character varying,
    "modification date" date
);


--
-- Name: glims_names; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.glims_names (
    gid integer NOT NULL,
    geom public.geometry(MultiPolygon,4326),
    glac_name character varying,
    glac_name_fixed character varying
);


--
-- Name: glims_names_gid_seq; Type: SEQUENCE; Schema: raw; Owner: -
--

CREATE SEQUENCE raw.glims_names_gid_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: glims_names_gid_seq; Type: SEQUENCE OWNED BY; Schema: raw; Owner: -
--

ALTER SEQUENCE raw.glims_names_gid_seq OWNED BY raw.glims_names.gid;


--
-- Name: gns_hydrographic_glacier; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.gns_hydrographic_glacier (
    id integer NOT NULL,
    geom public.geometry(Point,4326),
    rk integer,
    ufi integer,
    uni integer,
    full_name character varying,
    nt character varying,
    lat_dd double precision,
    long_dd double precision,
    efctv_dt timestamp without time zone,
    term_dt_f timestamp without time zone,
    term_dt_n timestamp without time zone,
    desig_cd character varying,
    fc character varying,
    cc_ft character varying,
    adm1 character varying,
    ft_link integer,
    name_rank integer,
    lang_cd character varying,
    transl_cd character varying,
    script_cd character varying,
    name_link integer,
    cc_nm character varying,
    generic character varying,
    full_nm_nd character varying,
    sort_gen character varying,
    sort_name character varying,
    lat_dms character varying,
    long_dms character varying,
    mgrs character varying,
    mod_dt_ft timestamp without time zone,
    mod_dt_nm timestamp without time zone,
    dialect_cd character varying,
    display character varying,
    gis_notes character varying
);


--
-- Name: gns_hydrographic_glacier_id_seq; Type: SEQUENCE; Schema: raw; Owner: -
--

CREATE SEQUENCE raw.gns_hydrographic_glacier_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: gns_hydrographic_glacier_id_seq; Type: SEQUENCE OWNED BY; Schema: raw; Owner: -
--

ALTER SEQUENCE raw.gns_hydrographic_glacier_id_seq OWNED BY raw.gns_hydrographic_glacier.id;


--
-- Name: greenland_glacier_names; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.greenland_glacier_names (
    id character varying NOT NULL,
    geom public.geometry(Point,4326),
    lat double precision,
    lon double precision,
    new_greenl character varying(254),
    old_greenl character varying(254),
    foreign_na character varying(254),
    official_n character varying(254),
    alternativ character varying(254),
    rgi_id character varying(254),
    glims_id character varying(254),
    rgi_lon double precision,
    rgi_lat double precision,
    type character varying(254)
);


--
-- Name: iceland_glacier; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.iceland_glacier (
    id integer NOT NULL,
    geom public.geometry(Point,4326),
    glims_id character varying,
    parentglacier integer,
    fullname character varying,
    fullname7b character varying,
    lat double precision,
    lon double precision,
    iceflowbasin character varying,
    variationsmonitored boolean,
    glaciergroup_id integer,
    surgetype boolean,
    yearinfo integer,
    maximum_elevation integer,
    median_elevation integer,
    minimum_elevation integer,
    len character varying,
    frodleiksmoli character varying,
    historicalnote character varying,
    remarks character varying,
    sk_fng character varying,
    sk_timi character varying,
    br_fng character varying,
    br_timi character varying,
    mb_measurements_firstyear integer,
    mb_measurements_lastyear integer,
    surgetypeoutlet boolean,
    glaciergroup character varying,
    glgroup_fullname character varying,
    glgroup_fulltnafn character varying,
    pgl_glims_id character varying,
    pgl_fullname character varying,
    area double precision,
    area_yr integer
);


--
-- Name: italy_glaciers; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.italy_glaciers (
    id integer NOT NULL,
    geom public.geometry(Polygon,4326),
    glacier character varying,
    code character varying,
    sub_code integer,
    wgi_code character varying,
    time_step character varying,
    max_elev double precision,
    min_elev double precision,
    max_length double precision,
    mean_or character varying,
    mean_slope integer,
    group_numb integer,
    group_name character varying,
    sgroup character varying,
    sgroup_nam character varying,
    subsection character varying,
    section integer,
    part character varying,
    area_km double precision,
    lat double precision,
    long double precision,
    date character varying
);


--
-- Name: italy_glaciers_id_seq; Type: SEQUENCE; Schema: raw; Owner: -
--

CREATE SEQUENCE raw.italy_glaciers_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: italy_glaciers_id_seq; Type: SEQUENCE OWNED BY; Schema: raw; Owner: -
--

ALTER SEQUENCE raw.italy_glaciers_id_seq OWNED BY raw.italy_glaciers.id;


--
-- Name: norway_glacier_outline; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.norway_glacier_outline (
    gid integer NOT NULL,
    geom public.geometry(MultiPolygon,4326),
    objectid bigint,
    objekttype character varying(32),
    breid bigint,
    brenavn character varying(50),
    bretype integer,
    overflatet integer,
    hovedbreid integer,
    hovedbrena character varying(50),
    hovedbreak character varying(3),
    areal_km2 double precision,
    minhoyde_m integer,
    makshoyde_ bigint,
    snitthoyde integer,
    medianhoyd integer,
    helning_gr bigint,
    himmelretn bigint,
    lengde_m bigint,
    alternativ character varying(50),
    vassdragso character varying(3),
    glimsid character varying(25),
    breregioni integer,
    opphav character varying(36),
    lokalusikk integer,
    datakilde character varying(160),
    metode character varying(50),
    sceneid double precision,
    satellittn character varying(16),
    orgid character varying(100),
    kartbladop character varying(36),
    kartbladma character varying(15),
    kartbladko character varying(25),
    kartblad character varying(10),
    id integer,
    produktid character varying(20),
    bildenavn character varying(150),
    bilderefer character varying(150),
    kartlagtav character varying(100),
    forstedata date,
    oppdaterin date,
    malemetode integer,
    noyaktighe bigint,
    globalid character varying(40),
    shape_leng double precision,
    shape_area double precision
);


--
-- Name: norway_glacier_gid_seq; Type: SEQUENCE; Schema: raw; Owner: -
--

CREATE SEQUENCE raw.norway_glacier_gid_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: norway_glacier_gid_seq; Type: SEQUENCE OWNED BY; Schema: raw; Owner: -
--

ALTER SEQUENCE raw.norway_glacier_gid_seq OWNED BY raw.norway_glacier_outline.gid;


--
-- Name: nz_glacier; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.nz_glacier (
    id integer,
    geom public.geometry(MultiPolygon,4326),
    name_id integer,
    feat_id integer,
    name character varying(69),
    status character varying(38),
    feat_type character varying(26),
    nzgb_ref character varying(17),
    nzgb_sub_r character varying(17),
    land_distr character varying(49),
    crd_projec character varying(4),
    crd_north numeric,
    crd_east numeric,
    crd_datum character varying(9),
    crd_latitu numeric,
    crd_longit numeric,
    info_ref character varying(254),
    info_origi character varying(254),
    info_note character varying(254),
    feat_note character varying(254),
    info_descr character varying(254),
    maori_name character varying(11),
    label_hier character varying(2),
    cpa_legisl character varying(254),
    conservanc character varying(62),
    doc_cons_u character varying(24),
    doc_gaz_re character varying(17),
    doc_gaz_su character varying(17),
    treaty_leg character varying(254),
    geom_type character varying(7),
    accuracy character varying(4),
    gebco character varying(2),
    region character varying(4),
    scufn character varying(14),
    height character varying(32),
    ant_pn_ref character varying(28),
    ant_pgaz_r character varying(32),
    scar_id character varying(5),
    scar_rec_b character varying(7),
    accuracy_r character varying(2),
    desc_code character varying(4),
    rev_gaz_re character varying(17),
    rev_gaz_su character varying(15),
    rev_treaty character varying(254)
);


--
-- Name: nz_place_names; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.nz_place_names (
    id integer NOT NULL,
    geom public.geometry(MultiPolygon,4326),
    name_id integer,
    feat_id integer,
    name character varying(69),
    status character varying(38),
    feat_type character varying(26),
    nzgb_ref character varying(17),
    nzgb_sub_r character varying(17),
    land_distr character varying(49),
    crd_projec character varying(4),
    crd_north numeric,
    crd_east numeric,
    crd_datum character varying(9),
    crd_latitu numeric,
    crd_longit numeric,
    info_ref character varying(254),
    info_origi character varying(254),
    info_note character varying(254),
    feat_note character varying(254),
    info_descr character varying(254),
    maori_name character varying(11),
    label_hier character varying(2),
    cpa_legisl character varying(254),
    conservanc character varying(62),
    doc_cons_u character varying(24),
    doc_gaz_re character varying(17),
    doc_gaz_su character varying(17),
    treaty_leg character varying(254),
    geom_type character varying(7),
    accuracy character varying(4),
    gebco character varying(2),
    region character varying(4),
    scufn character varying(14),
    height character varying(32),
    ant_pn_ref character varying(28),
    ant_pgaz_r character varying(32),
    scar_id character varying(5),
    scar_rec_b character varying(7),
    accuracy_r character varying(2),
    desc_code character varying(4),
    rev_gaz_re character varying(17),
    rev_gaz_su character varying(15),
    rev_treaty character varying(254)
);


--
-- Name: nz_place_names_id_seq; Type: SEQUENCE; Schema: raw; Owner: -
--

CREATE SEQUENCE raw.nz_place_names_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: nz_place_names_id_seq; Type: SEQUENCE OWNED BY; Schema: raw; Owner: -
--

ALTER SEQUENCE raw.nz_place_names_id_seq OWNED BY raw.nz_place_names.id;


--
-- Name: osm_glacier_ply; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.osm_glacier_ply (
    id bigint NOT NULL,
    geom public.geometry(MultiPolygon,4326),
    type character varying,
    "tags.clc:code" character varying,
    "tags.clc:id" character varying,
    "tags.clc:year" character varying,
    "tags.fixme" character varying,
    "tags.gns:id" character varying,
    "tags.linz:layer" character varying,
    "tags.linz:source_version" character varying,
    "tags.nhd:comid" character varying,
    "tags.nhd:fcode" character varying,
    "tags.nhd:fdate" character varying,
    "tags.nhd:ftype" character varying,
    "tags.nhd:gnis_name" character varying,
    "tags.nhd:permanent_" character varying,
    "tags.nhd:resolution" character varying,
    "tags.official" character varying,
    "tags.addr:city" character varying,
    "tags.addr:country" character varying,
    "tags.addr:housenumber" character varying,
    "tags.addr:postcode" character varying,
    "tags.addr:state" character varying,
    "tags.addr:street" character varying,
    "tags.alt_int_name" character varying,
    "tags.alt_name" character varying,
    "tags.alt_name:de" character varying,
    "tags.alt_name:en" character varying,
    "tags.alt_name:fr" character varying,
    "tags.alt_name:gsw" character varying,
    "tags.alt_name:ky" character varying,
    "tags.alt_name:ru" character varying,
    "tags.alt_name:se" character varying,
    "tags.alt_name:zh" character varying,
    "tags.alt_ref" character varying,
    "tags.amenity" character varying,
    "tags.area" character varying,
    "tags.attribution" character varying,
    "tags.check_date" character varying,
    "tags.comment" character varying,
    "tags.complete" character varying,
    "tags.contact:website" character varying,
    "tags.country" character varying,
    "tags.denomination" character varying,
    "tags.description" character varying,
    "tags.description:bg" character varying,
    "tags.description:en" character varying,
    "tags.description:kk" character varying,
    "tags.description:ky" character varying,
    "tags.direction" character varying,
    "tags.ele" character varying,
    "tags.fid" character varying,
    "tags.fixme2" character varying,
    "tags.geological" character varying,
    "tags.glacial" character varying,
    "tags.glacier" character varying,
    "tags.glacier:debris_cover" character varying,
    "tags.glacier:ele_bottom" character varying,
    "tags.glacier:ele_top" character varying,
    "tags.glacier:slope" character varying,
    "tags.glacier:status" character varying,
    "tags.glacier:type" character varying,
    "tags.gnis:fcode" character varying,
    "tags.gnis:feature_id" character varying,
    "tags.gnis:ftype" character varying,
    "tags.gns:dsg" character varying,
    "tags.gns:ufi" character varying,
    "tags.image" character varying,
    "tags.int_name" character varying,
    "tags.intermittent" character varying,
    "tags.is_in" character varying,
    "tags.is_in:country" character varying,
    "tags.layer" character varying,
    "tags.length" character varying,
    "tags.loc_name" character varying,
    "tags.magic_wand" character varying,
    "tags.name" character varying,
    "tags.name:ab" character varying,
    "tags.name:alt" character varying,
    "tags.name:ar" character varying,
    "tags.name:ba" character varying,
    "tags.name:bg" character varying,
    "tags.name:bn" character varying,
    "tags.name:bo" character varying,
    "tags.name:bo-latn" character varying,
    "tags.name:bo-latn-thl" character varying,
    "tags.name:bo-latn-wylie" character varying,
    "tags.name:br" character varying,
    "tags.name:ca" character varying,
    "tags.name:ceb" character varying,
    "tags.name:cs" character varying,
    "tags.name:da" character varying,
    "tags.name:de" character varying,
    "tags.name:dz" character varying,
    "tags.name:en" character varying,
    "tags.name:en1" character varying,
    "tags.name:es" character varying,
    "tags.name:etymology" character varying,
    "tags.name:etymology:wikidata" character varying,
    "tags.name:eu" character varying,
    "tags.name:fa" character varying,
    "tags.name:fo" character varying,
    "tags.name:fr" character varying,
    "tags.name:ga" character varying,
    "tags.name:gsw" character varying,
    "tags.name:he" character varying,
    "tags.name:hi" character varying,
    "tags.name:hu" character varying,
    "tags.name:int" character varying,
    "tags.name:is" character varying,
    "tags.name:it" character varying,
    "tags.name:ja" character varying,
    "tags.name:ka" character varying,
    "tags.name:kk" character varying,
    "tags.name:kk-arab" character varying,
    "tags.name:kk-cyrl" character varying,
    "tags.name:kl" character varying,
    "tags.name:ks" character varying,
    "tags.name:ky" character varying,
    "tags.name:lld" character varying,
    "tags.name:lt" character varying,
    "tags.name:mi" character varying,
    "tags.name:mk" character varying,
    "tags.name:ne" character varying,
    "tags.name:nl" character varying,
    "tags.name:no" character varying,
    "tags.name:oc" character varying,
    "tags.name:os" character varying,
    "tags.name:os-dig" character varying,
    "tags.name:pl" character varying,
    "tags.name:ps" character varying,
    "tags.name:pt" character varying,
    "tags.name:qu" character varying,
    "tags.name:rm" character varying,
    "tags.name:ru" character varying,
    "tags.name:se" character varying,
    "tags.name:sje" character varying,
    "tags.name:sk" character varying,
    "tags.name:sma" character varying,
    "tags.name:smj" character varying,
    "tags.name:sr" character varying,
    "tags.name:sv" character varying,
    "tags.name:tfn" character varying,
    "tags.name:tg" character varying,
    "tags.name:tk" character varying,
    "tags.name:tr" character varying,
    "tags.name:ug" character varying,
    "tags.name:uk" character varying,
    "tags.name:ur" character varying,
    "tags.name:uz" character varying,
    "tags.name:zh" character varying,
    "tags.name:zh-hans" character varying,
    "tags.name:zh-hant" character varying,
    "tags.name:zh-latn-pinyin" character varying,
    "tags.name_1" character varying,
    "tags.name_en" character varying,
    "tags.natural" character varying,
    "tags.nhd:com_id" character varying,
    "tags.nhd:fdate2" character varying,
    "tags.no-kartverket-ssr:date" character varying,
    "tags.no-kartverket-ssr:id" character varying,
    "tags.no-kartverket-ssr:objid" character varying,
    "tags.no-kartverket-ssr:url" character varying,
    "tags.note" character varying,
    "tags.notes" character varying,
    "tags.official_name" character varying,
    "tags.old_name" character varying,
    "tags.old_name:de" character varying,
    "tags.old_name:en" character varying,
    "tags.old_name:etymology" character varying,
    "tags.old_name:etymology:wikidata" character varying,
    "tags.old_name:ru" character varying,
    "tags.old_name:se" character varying,
    "tags.old_name:smj" character varying,
    "tags.piste:difficulty" character varying,
    "tags.piste:grooming" character varying,
    "tags.place" character varying,
    "tags.previously" character varying,
    "tags.ref" character varying,
    "tags.ref:cuenca" character varying,
    "tags.ref:linz:place_id" character varying,
    "tags.ref:pat:cat" character varying,
    "tags.ref:pat:id" character varying,
    "tags.ref:wgi_id" character varying,
    "tags.seasonal" character varying,
    "tags.short_name" character varying,
    "tags.short_name:ru" character varying,
    "tags.sorting_name:cs" character varying,
    "tags.source" character varying,
    "tags.source:alt_name" character varying,
    "tags.source:date" character varying,
    "tags.source:geometry" character varying,
    "tags.source:glacier:status" character varying,
    "tags.source:name" character varying,
    "tags.source:name:url" character varying,
    "tags.source:name:zh" character varying,
    "tags.source:old" character varying,
    "tags.source:old_name" character varying,
    "tags.source:position" character varying,
    "tags.source_ref" character varying,
    "tags.ssr:date" character varying,
    "tags.ssr:gruppe" character varying,
    "tags.ssr:hovedgruppe" character varying,
    "tags.ssr:stedsnr" character varying,
    "tags.ssr:type" character varying,
    "tags.start_date" character varying,
    "tags.state" character varying,
    "tags.surface" character varying,
    "tags.total area" character varying,
    "tags.tourism" character varying,
    "tags.type" character varying,
    "tags.url" character varying,
    "tags.website" character varying,
    "tags.width" character varying,
    "tags.wikidata" character varying,
    "tags.wikimedia_commons" character varying,
    "tags.wikipedia" character varying,
    "tags.wikipedia:de" character varying,
    "tags.wikipedia:qu" character varying,
    "tags.wikipedia:tg" character varying
);


--
-- Name: osm_glacier_pnt; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.osm_glacier_pnt (
    id bigint NOT NULL,
    geom public.geometry(Point,4326),
    type character varying,
    "tags.clc:code" character varying,
    "tags.clc:id" character varying,
    "tags.clc:year" character varying,
    "tags.fixme" character varying,
    "tags.gns:id" character varying,
    "tags.linz:layer" character varying,
    "tags.linz:source_version" character varying,
    "tags.nhd:comid" character varying,
    "tags.nhd:fcode" character varying,
    "tags.nhd:fdate" character varying,
    "tags.nhd:ftype" character varying,
    "tags.nhd:gnis_name" character varying,
    "tags.nhd:permanent_" character varying,
    "tags.nhd:resolution" character varying,
    "tags.official" character varying,
    "tags.addr:city" character varying,
    "tags.addr:country" character varying,
    "tags.addr:housenumber" character varying,
    "tags.addr:postcode" character varying,
    "tags.addr:state" character varying,
    "tags.addr:street" character varying,
    "tags.alt_int_name" character varying,
    "tags.alt_name" character varying,
    "tags.alt_name:de" character varying,
    "tags.alt_name:en" character varying,
    "tags.alt_name:fr" character varying,
    "tags.alt_name:gsw" character varying,
    "tags.alt_name:ky" character varying,
    "tags.alt_name:ru" character varying,
    "tags.alt_name:se" character varying,
    "tags.alt_name:zh" character varying,
    "tags.alt_ref" character varying,
    "tags.amenity" character varying,
    "tags.area" character varying,
    "tags.attribution" character varying,
    "tags.check_date" character varying,
    "tags.comment" character varying,
    "tags.complete" character varying,
    "tags.contact:website" character varying,
    "tags.country" character varying,
    "tags.denomination" character varying,
    "tags.description" character varying,
    "tags.description:bg" character varying,
    "tags.description:en" character varying,
    "tags.description:kk" character varying,
    "tags.description:ky" character varying,
    "tags.direction" character varying,
    "tags.ele" character varying,
    "tags.fid" character varying,
    "tags.fixme2" character varying,
    "tags.geological" character varying,
    "tags.glacial" character varying,
    "tags.glacier" character varying,
    "tags.glacier:debris_cover" character varying,
    "tags.glacier:ele_bottom" character varying,
    "tags.glacier:ele_top" character varying,
    "tags.glacier:slope" character varying,
    "tags.glacier:status" character varying,
    "tags.glacier:type" character varying,
    "tags.gnis:fcode" character varying,
    "tags.gnis:feature_id" character varying,
    "tags.gnis:ftype" character varying,
    "tags.gns:dsg" character varying,
    "tags.gns:ufi" character varying,
    "tags.image" character varying,
    "tags.int_name" character varying,
    "tags.intermittent" character varying,
    "tags.is_in" character varying,
    "tags.is_in:country" character varying,
    "tags.layer" character varying,
    "tags.length" character varying,
    "tags.loc_name" character varying,
    "tags.magic_wand" character varying,
    "tags.name" character varying,
    "tags.name:ab" character varying,
    "tags.name:alt" character varying,
    "tags.name:ar" character varying,
    "tags.name:ba" character varying,
    "tags.name:bg" character varying,
    "tags.name:bn" character varying,
    "tags.name:bo" character varying,
    "tags.name:bo-latn" character varying,
    "tags.name:bo-latn-thl" character varying,
    "tags.name:bo-latn-wylie" character varying,
    "tags.name:br" character varying,
    "tags.name:ca" character varying,
    "tags.name:ceb" character varying,
    "tags.name:cs" character varying,
    "tags.name:da" character varying,
    "tags.name:de" character varying,
    "tags.name:dz" character varying,
    "tags.name:en" character varying,
    "tags.name:en1" character varying,
    "tags.name:es" character varying,
    "tags.name:etymology" character varying,
    "tags.name:etymology:wikidata" character varying,
    "tags.name:eu" character varying,
    "tags.name:fa" character varying,
    "tags.name:fo" character varying,
    "tags.name:fr" character varying,
    "tags.name:ga" character varying,
    "tags.name:gsw" character varying,
    "tags.name:he" character varying,
    "tags.name:hi" character varying,
    "tags.name:hu" character varying,
    "tags.name:int" character varying,
    "tags.name:is" character varying,
    "tags.name:it" character varying,
    "tags.name:ja" character varying,
    "tags.name:ka" character varying,
    "tags.name:kk" character varying,
    "tags.name:kk-arab" character varying,
    "tags.name:kk-cyrl" character varying,
    "tags.name:kl" character varying,
    "tags.name:ks" character varying,
    "tags.name:ky" character varying,
    "tags.name:lld" character varying,
    "tags.name:lt" character varying,
    "tags.name:mi" character varying,
    "tags.name:mk" character varying,
    "tags.name:ne" character varying,
    "tags.name:nl" character varying,
    "tags.name:no" character varying,
    "tags.name:oc" character varying,
    "tags.name:os" character varying,
    "tags.name:os-dig" character varying,
    "tags.name:pl" character varying,
    "tags.name:ps" character varying,
    "tags.name:pt" character varying,
    "tags.name:qu" character varying,
    "tags.name:rm" character varying,
    "tags.name:ru" character varying,
    "tags.name:se" character varying,
    "tags.name:sje" character varying,
    "tags.name:sk" character varying,
    "tags.name:sma" character varying,
    "tags.name:smj" character varying,
    "tags.name:sr" character varying,
    "tags.name:sv" character varying,
    "tags.name:tfn" character varying,
    "tags.name:tg" character varying,
    "tags.name:tk" character varying,
    "tags.name:tr" character varying,
    "tags.name:ug" character varying,
    "tags.name:uk" character varying,
    "tags.name:ur" character varying,
    "tags.name:uz" character varying,
    "tags.name:zh" character varying,
    "tags.name:zh-hans" character varying,
    "tags.name:zh-hant" character varying,
    "tags.name:zh-latn-pinyin" character varying,
    "tags.name_1" character varying,
    "tags.name_en" character varying,
    "tags.natural" character varying,
    "tags.nhd:com_id" character varying,
    "tags.nhd:fdate2" character varying,
    "tags.no-kartverket-ssr:date" character varying,
    "tags.no-kartverket-ssr:id" character varying,
    "tags.no-kartverket-ssr:objid" character varying,
    "tags.no-kartverket-ssr:url" character varying,
    "tags.note" character varying,
    "tags.notes" character varying,
    "tags.official_name" character varying,
    "tags.old_name" character varying,
    "tags.old_name:de" character varying,
    "tags.old_name:en" character varying,
    "tags.old_name:etymology" character varying,
    "tags.old_name:etymology:wikidata" character varying,
    "tags.old_name:ru" character varying,
    "tags.old_name:se" character varying,
    "tags.old_name:smj" character varying,
    "tags.piste:difficulty" character varying,
    "tags.piste:grooming" character varying,
    "tags.place" character varying,
    "tags.previously" character varying,
    "tags.ref" character varying,
    "tags.ref:cuenca" character varying,
    "tags.ref:linz:place_id" character varying,
    "tags.ref:pat:cat" character varying,
    "tags.ref:pat:id" character varying,
    "tags.ref:wgi_id" character varying,
    "tags.seasonal" character varying,
    "tags.short_name" character varying,
    "tags.short_name:ru" character varying,
    "tags.sorting_name:cs" character varying,
    "tags.source" character varying,
    "tags.source:alt_name" character varying,
    "tags.source:date" character varying,
    "tags.source:geometry" character varying,
    "tags.source:glacier:status" character varying,
    "tags.source:name" character varying,
    "tags.source:name:url" character varying,
    "tags.source:name:zh" character varying,
    "tags.source:old" character varying,
    "tags.source:old_name" character varying,
    "tags.source:position" character varying,
    "tags.source_ref" character varying,
    "tags.ssr:date" character varying,
    "tags.ssr:gruppe" character varying,
    "tags.ssr:hovedgruppe" character varying,
    "tags.ssr:stedsnr" character varying,
    "tags.ssr:type" character varying,
    "tags.start_date" character varying,
    "tags.state" character varying,
    "tags.surface" character varying,
    "tags.total area" character varying,
    "tags.tourism" character varying,
    "tags.type" character varying,
    "tags.url" character varying,
    "tags.website" character varying,
    "tags.width" character varying,
    "tags.wikidata" character varying,
    "tags.wikimedia_commons" character varying,
    "tags.wikipedia" character varying,
    "tags.wikipedia:de" character varying,
    "tags.wikipedia:qu" character varying,
    "tags.wikipedia:tg" character varying
);


--
-- Name: pakistan_karakoram; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.pakistan_karakoram (
    id bigint NOT NULL,
    geom public.geometry(MultiPolygon,4326),
    objectid bigint,
    name character varying(254),
    shape_area double precision,
    shape_len double precision
);


--
-- Name: peru_glaciers_2020; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.peru_glaciers_2020 (
    id integer NOT NULL,
    geom public.geometry(MultiPolygon,4326),
    objectid_12 bigint,
    cond_lag integer,
    nombre character varying(100),
    pf_n7 character varying(10),
    cod_lag character varying(20),
    cordillera character varying(60),
    vertiente character varying(50),
    dep character varying(100),
    prov character varying(100),
    distr character varying(100),
    nom_hid_pf character varying(50),
    cuenca character varying(100),
    scuenca character varying(100),
    mcuenca character varying(100),
    x integer,
    y integer,
    lat character varying(20),
    long character varying(20),
    altitud double precision,
    area_m2 double precision,
    area_km2 double precision,
    largo double precision,
    ancho double precision,
    tipo_lagun integer,
    clor_prom double precision,
    imagen character varying(200),
    id_glims character varying(20),
    shape_length double precision,
    shape_area double precision
);


--
-- Name: peru_glaciers_2020_id_seq; Type: SEQUENCE; Schema: raw; Owner: -
--

CREATE SEQUENCE raw.peru_glaciers_2020_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: peru_glaciers_2020_id_seq; Type: SEQUENCE OWNED BY; Schema: raw; Owner: -
--

ALTER SEQUENCE raw.peru_glaciers_2020_id_seq OWNED BY raw.peru_glaciers_2020.id;


--
-- Name: rgi_v7_g01_alaska; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.rgi_v7_g01_alaska (
    rgi_id character varying NOT NULL,
    geom public.geometry(MultiPolygonZ,4326),
    o1region character varying(80),
    o2region character varying(80),
    glims_id character varying(80),
    anlys_id bigint,
    subm_id bigint,
    src_date character varying(80),
    cenlon numeric,
    cenlat numeric,
    utm_zone bigint,
    area_km2 numeric,
    primeclass bigint,
    conn_lvl bigint,
    surge_type bigint,
    term_type bigint,
    glac_name character varying(80),
    is_rgi6 bigint,
    termlon numeric,
    termlat numeric,
    zmin_m numeric,
    zmax_m numeric,
    zmed_m numeric,
    zmean_m numeric,
    slope_deg numeric,
    aspect_deg numeric,
    aspect_sec bigint,
    dem_source character varying(80),
    lmax_m bigint
);


--
-- Name: rgi_v7_g02_western_canada_usa; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.rgi_v7_g02_western_canada_usa (
    rgi_id character varying NOT NULL,
    geom public.geometry(MultiPolygonZ,4326),
    o1region character varying(80),
    o2region character varying(80),
    glims_id character varying(80),
    anlys_id bigint,
    subm_id bigint,
    src_date character varying(80),
    cenlon numeric,
    cenlat numeric,
    utm_zone bigint,
    area_km2 numeric,
    primeclass bigint,
    conn_lvl bigint,
    surge_type bigint,
    term_type bigint,
    glac_name character varying(80),
    is_rgi6 bigint,
    termlon numeric,
    termlat numeric,
    zmin_m numeric,
    zmax_m numeric,
    zmed_m numeric,
    zmean_m numeric,
    slope_deg numeric,
    aspect_deg numeric,
    aspect_sec bigint,
    dem_source character varying(80),
    lmax_m bigint
);


--
-- Name: rgi_v7_g03_arctic_canada_north; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.rgi_v7_g03_arctic_canada_north (
    rgi_id character varying NOT NULL,
    geom public.geometry(MultiPolygonZ,4326),
    o1region character varying(80),
    o2region character varying(80),
    glims_id character varying(80),
    anlys_id bigint,
    subm_id bigint,
    src_date character varying(80),
    cenlon numeric,
    cenlat numeric,
    utm_zone bigint,
    area_km2 numeric,
    primeclass bigint,
    conn_lvl bigint,
    surge_type bigint,
    term_type bigint,
    glac_name character varying(80),
    is_rgi6 bigint,
    termlon numeric,
    termlat numeric,
    zmin_m numeric,
    zmax_m numeric,
    zmed_m numeric,
    zmean_m numeric,
    slope_deg numeric,
    aspect_deg numeric,
    aspect_sec bigint,
    dem_source character varying(80),
    lmax_m bigint
);


--
-- Name: rgi_v7_g04_arctic_canada_south; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.rgi_v7_g04_arctic_canada_south (
    rgi_id character varying NOT NULL,
    geom public.geometry(MultiPolygonZ,4326),
    o1region character varying(80),
    o2region character varying(80),
    glims_id character varying(80),
    anlys_id bigint,
    subm_id bigint,
    src_date character varying(80),
    cenlon numeric,
    cenlat numeric,
    utm_zone bigint,
    area_km2 numeric,
    primeclass bigint,
    conn_lvl bigint,
    surge_type bigint,
    term_type bigint,
    glac_name character varying(80),
    is_rgi6 bigint,
    termlon numeric,
    termlat numeric,
    zmin_m numeric,
    zmax_m numeric,
    zmed_m numeric,
    zmean_m numeric,
    slope_deg numeric,
    aspect_deg numeric,
    aspect_sec numeric,
    dem_source character varying(80),
    lmax_m bigint
);


--
-- Name: rgi_v7_g05_greenland_periphery; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.rgi_v7_g05_greenland_periphery (
    rgi_id character varying NOT NULL,
    geom public.geometry(MultiPolygonZ,4326),
    o1region character varying(80),
    o2region character varying(80),
    glims_id character varying(80),
    anlys_id bigint,
    subm_id bigint,
    src_date character varying(80),
    cenlon numeric,
    cenlat numeric,
    utm_zone bigint,
    area_km2 numeric,
    primeclass bigint,
    conn_lvl bigint,
    surge_type bigint,
    term_type bigint,
    glac_name character varying(80),
    is_rgi6 bigint,
    termlon numeric,
    termlat numeric,
    zmin_m numeric,
    zmax_m numeric,
    zmed_m numeric,
    zmean_m numeric,
    slope_deg numeric,
    aspect_deg numeric,
    aspect_sec bigint,
    dem_source character varying(80),
    lmax_m bigint
);


--
-- Name: rgi_v7_g06_iceland; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.rgi_v7_g06_iceland (
    rgi_id character varying NOT NULL,
    geom public.geometry(MultiPolygonZ,4326),
    o1region character varying(80),
    o2region character varying(80),
    glims_id character varying(80),
    anlys_id bigint,
    subm_id bigint,
    src_date character varying(80),
    cenlon numeric,
    cenlat numeric,
    utm_zone bigint,
    area_km2 numeric,
    primeclass bigint,
    conn_lvl bigint,
    surge_type bigint,
    term_type bigint,
    glac_name character varying(80),
    is_rgi6 bigint,
    termlon numeric,
    termlat numeric,
    zmin_m numeric,
    zmax_m numeric,
    zmed_m numeric,
    zmean_m numeric,
    slope_deg numeric,
    aspect_deg numeric,
    aspect_sec bigint,
    dem_source character varying(80),
    lmax_m bigint
);


--
-- Name: rgi_v7_g07_svalbard_jan_mayen; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.rgi_v7_g07_svalbard_jan_mayen (
    rgi_id character varying NOT NULL,
    geom public.geometry(MultiPolygonZ,4326),
    o1region character varying(80),
    o2region character varying(80),
    glims_id character varying(80),
    anlys_id bigint,
    subm_id bigint,
    src_date character varying(80),
    cenlon numeric,
    cenlat numeric,
    utm_zone bigint,
    area_km2 numeric,
    primeclass bigint,
    conn_lvl bigint,
    surge_type bigint,
    term_type bigint,
    glac_name character varying(80),
    is_rgi6 bigint,
    termlon numeric,
    termlat numeric,
    zmin_m numeric,
    zmax_m numeric,
    zmed_m numeric,
    zmean_m numeric,
    slope_deg numeric,
    aspect_deg numeric,
    aspect_sec bigint,
    dem_source character varying(80),
    lmax_m bigint
);


--
-- Name: rgi_v7_g08_scandinavia; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.rgi_v7_g08_scandinavia (
    rgi_id character varying NOT NULL,
    geom public.geometry(MultiPolygonZ,4326),
    o1region character varying(80),
    o2region character varying(80),
    glims_id character varying(80),
    anlys_id bigint,
    subm_id bigint,
    src_date character varying(80),
    cenlon numeric,
    cenlat numeric,
    utm_zone bigint,
    area_km2 numeric,
    primeclass bigint,
    conn_lvl bigint,
    surge_type bigint,
    term_type bigint,
    glac_name character varying(80),
    is_rgi6 bigint,
    termlon numeric,
    termlat numeric,
    zmin_m numeric,
    zmax_m numeric,
    zmed_m numeric,
    zmean_m numeric,
    slope_deg numeric,
    aspect_deg numeric,
    aspect_sec bigint,
    dem_source character varying(80),
    lmax_m bigint
);


--
-- Name: rgi_v7_g09_russian_arctic; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.rgi_v7_g09_russian_arctic (
    rgi_id character varying NOT NULL,
    geom public.geometry(MultiPolygonZ,4326),
    o1region character varying(80),
    o2region character varying(80),
    glims_id character varying(80),
    anlys_id bigint,
    subm_id bigint,
    src_date character varying(80),
    cenlon numeric,
    cenlat numeric,
    utm_zone bigint,
    area_km2 numeric,
    primeclass bigint,
    conn_lvl bigint,
    surge_type bigint,
    term_type bigint,
    glac_name character varying(80),
    is_rgi6 bigint,
    termlon numeric,
    termlat numeric,
    zmin_m numeric,
    zmax_m numeric,
    zmed_m numeric,
    zmean_m numeric,
    slope_deg numeric,
    aspect_deg numeric,
    aspect_sec bigint,
    dem_source character varying(80),
    lmax_m bigint
);


--
-- Name: rgi_v7_g10_north_asia; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.rgi_v7_g10_north_asia (
    rgi_id character varying NOT NULL,
    geom public.geometry(MultiPolygonZ,4326),
    o1region character varying(80),
    o2region character varying(80),
    glims_id character varying(80),
    anlys_id bigint,
    subm_id bigint,
    src_date character varying(80),
    cenlon numeric,
    cenlat numeric,
    utm_zone bigint,
    area_km2 numeric,
    primeclass bigint,
    conn_lvl bigint,
    surge_type bigint,
    term_type bigint,
    glac_name character varying(80),
    is_rgi6 bigint,
    termlon numeric,
    termlat numeric,
    zmin_m numeric,
    zmax_m numeric,
    zmed_m numeric,
    zmean_m numeric,
    slope_deg numeric,
    aspect_deg numeric,
    aspect_sec bigint,
    dem_source character varying(80),
    lmax_m bigint
);


--
-- Name: rgi_v7_g11_central_europe; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.rgi_v7_g11_central_europe (
    rgi_id character varying NOT NULL,
    geom public.geometry(MultiPolygonZ,4326),
    o1region character varying(80),
    o2region character varying(80),
    glims_id character varying(80),
    anlys_id bigint,
    subm_id bigint,
    src_date character varying(80),
    cenlon numeric,
    cenlat numeric,
    utm_zone bigint,
    area_km2 numeric,
    primeclass bigint,
    conn_lvl bigint,
    surge_type bigint,
    term_type bigint,
    glac_name character varying(80),
    is_rgi6 bigint,
    termlon numeric,
    termlat numeric,
    zmin_m numeric,
    zmax_m numeric,
    zmed_m numeric,
    zmean_m numeric,
    slope_deg numeric,
    aspect_deg numeric,
    aspect_sec bigint,
    dem_source character varying(80),
    lmax_m bigint
);


--
-- Name: rgi_v7_g12_caucasus_middle_east; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.rgi_v7_g12_caucasus_middle_east (
    rgi_id character varying NOT NULL,
    geom public.geometry(MultiPolygonZ,4326),
    o1region character varying(80),
    o2region character varying(80),
    glims_id character varying(80),
    anlys_id bigint,
    subm_id bigint,
    src_date character varying(80),
    cenlon numeric,
    cenlat numeric,
    utm_zone bigint,
    area_km2 numeric,
    primeclass bigint,
    conn_lvl bigint,
    surge_type bigint,
    term_type bigint,
    glac_name character varying(80),
    is_rgi6 bigint,
    termlon numeric,
    termlat numeric,
    zmin_m numeric,
    zmax_m numeric,
    zmed_m numeric,
    zmean_m numeric,
    slope_deg numeric,
    aspect_deg numeric,
    aspect_sec numeric,
    dem_source character varying(80),
    lmax_m bigint
);


--
-- Name: rgi_v7_g13_central_asia; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.rgi_v7_g13_central_asia (
    rgi_id character varying NOT NULL,
    geom public.geometry(MultiPolygonZ,4326),
    o1region character varying(80),
    o2region character varying(80),
    glims_id character varying(80),
    anlys_id bigint,
    subm_id bigint,
    src_date character varying(80),
    cenlon numeric,
    cenlat numeric,
    utm_zone bigint,
    area_km2 numeric,
    primeclass bigint,
    conn_lvl bigint,
    surge_type bigint,
    term_type bigint,
    glac_name character varying(80),
    is_rgi6 bigint,
    termlon numeric,
    termlat numeric,
    zmin_m numeric,
    zmax_m numeric,
    zmed_m numeric,
    zmean_m numeric,
    slope_deg numeric,
    aspect_deg numeric,
    aspect_sec bigint,
    dem_source character varying(80),
    lmax_m bigint
);


--
-- Name: rgi_v7_g14_south_asia_west; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.rgi_v7_g14_south_asia_west (
    rgi_id character varying NOT NULL,
    geom public.geometry(MultiPolygonZ,4326),
    o1region character varying(80),
    o2region character varying(80),
    glims_id character varying(80),
    anlys_id bigint,
    subm_id bigint,
    src_date character varying(80),
    cenlon numeric,
    cenlat numeric,
    utm_zone bigint,
    area_km2 numeric,
    primeclass bigint,
    conn_lvl bigint,
    surge_type bigint,
    term_type bigint,
    glac_name character varying(80),
    is_rgi6 bigint,
    termlon numeric,
    termlat numeric,
    zmin_m numeric,
    zmax_m numeric,
    zmed_m numeric,
    zmean_m numeric,
    slope_deg numeric,
    aspect_deg numeric,
    aspect_sec bigint,
    dem_source character varying(80),
    lmax_m bigint
);


--
-- Name: rgi_v7_g15_south_asia_east; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.rgi_v7_g15_south_asia_east (
    rgi_id character varying NOT NULL,
    geom public.geometry(MultiPolygonZ,4326),
    o1region character varying(80),
    o2region character varying(80),
    glims_id character varying(80),
    anlys_id bigint,
    subm_id bigint,
    src_date character varying(80),
    cenlon numeric,
    cenlat numeric,
    utm_zone bigint,
    area_km2 numeric,
    primeclass bigint,
    conn_lvl bigint,
    surge_type bigint,
    term_type bigint,
    glac_name character varying(80),
    is_rgi6 bigint,
    termlon numeric,
    termlat numeric,
    zmin_m numeric,
    zmax_m numeric,
    zmed_m numeric,
    zmean_m numeric,
    slope_deg numeric,
    aspect_deg numeric,
    aspect_sec bigint,
    dem_source character varying(80),
    lmax_m bigint
);


--
-- Name: rgi_v7_g16_low_latitudes; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.rgi_v7_g16_low_latitudes (
    rgi_id character varying NOT NULL,
    geom public.geometry(MultiPolygonZ,4326),
    o1region character varying(80),
    o2region character varying(80),
    glims_id character varying(80),
    anlys_id bigint,
    subm_id bigint,
    src_date character varying(80),
    cenlon numeric,
    cenlat numeric,
    utm_zone bigint,
    area_km2 numeric,
    primeclass bigint,
    conn_lvl bigint,
    surge_type bigint,
    term_type bigint,
    glac_name character varying(80),
    is_rgi6 bigint,
    termlon numeric,
    termlat numeric,
    zmin_m numeric,
    zmax_m numeric,
    zmed_m numeric,
    zmean_m numeric,
    slope_deg numeric,
    aspect_deg numeric,
    aspect_sec bigint,
    dem_source character varying(80),
    lmax_m bigint
);


--
-- Name: rgi_v7_g17_southern_andes; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.rgi_v7_g17_southern_andes (
    rgi_id character varying NOT NULL,
    geom public.geometry(MultiPolygonZ,4326),
    o1region character varying(80),
    o2region character varying(80),
    glims_id character varying(80),
    anlys_id bigint,
    subm_id bigint,
    src_date character varying(80),
    cenlon numeric,
    cenlat numeric,
    utm_zone bigint,
    area_km2 numeric,
    primeclass bigint,
    conn_lvl bigint,
    surge_type bigint,
    term_type bigint,
    glac_name character varying(80),
    is_rgi6 bigint,
    termlon numeric,
    termlat numeric,
    zmin_m numeric,
    zmax_m numeric,
    zmed_m numeric,
    zmean_m numeric,
    slope_deg numeric,
    aspect_deg numeric,
    aspect_sec bigint,
    dem_source character varying(80),
    lmax_m bigint
);


--
-- Name: rgi_v7_g18_new_zealand; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.rgi_v7_g18_new_zealand (
    rgi_id character varying NOT NULL,
    geom public.geometry(MultiPolygonZ,4326),
    o1region character varying(80),
    o2region character varying(80),
    glims_id character varying(80),
    anlys_id bigint,
    subm_id bigint,
    src_date character varying(80),
    cenlon numeric,
    cenlat numeric,
    utm_zone bigint,
    area_km2 numeric,
    primeclass bigint,
    conn_lvl bigint,
    surge_type bigint,
    term_type bigint,
    glac_name character varying(80),
    is_rgi6 bigint,
    termlon numeric,
    termlat numeric,
    zmin_m numeric,
    zmax_m numeric,
    zmed_m numeric,
    zmean_m numeric,
    slope_deg numeric,
    aspect_deg numeric,
    aspect_sec bigint,
    dem_source character varying(80),
    lmax_m bigint
);


--
-- Name: rgi_v7_g19_subantarctic_antarctic_islands; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.rgi_v7_g19_subantarctic_antarctic_islands (
    rgi_id character varying NOT NULL,
    geom public.geometry(MultiPolygonZ,4326),
    o1region character varying(80),
    o2region character varying(80),
    glims_id character varying(80),
    anlys_id bigint,
    subm_id bigint,
    src_date character varying(80),
    cenlon numeric,
    cenlat numeric,
    utm_zone bigint,
    area_km2 numeric,
    primeclass bigint,
    conn_lvl bigint,
    surge_type bigint,
    term_type bigint,
    glac_name character varying(80),
    is_rgi6 bigint,
    termlon numeric,
    termlat numeric,
    zmin_m numeric,
    zmax_m numeric,
    zmed_m numeric,
    zmean_m numeric,
    slope_deg numeric,
    aspect_deg numeric,
    aspect_sec numeric,
    dem_source character varying(80),
    lmax_m bigint
);


--
-- Name: russia_glacier; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.russia_glacier (
    id character varying NOT NULL,
    geom public.geometry(MultiPolygonZ,4326),
    fid bigint,
    wgi_id character varying,
    par_wgi_id character varying,
    cen_lon double precision,
    cen_lat double precision,
    area double precision,
    perimeter bigint,
    exp character varying,
    exp_deg double precision,
    m_type character varying,
    name character varying,
    name_ru character varying,
    length double precision,
    length_ac double precision,
    length_ab double precision,
    elev_min bigint,
    elev_max bigint,
    elev_mean bigint,
    elev_med bigint,
    elev_fl bigint,
    data character varying,
    data_id character varying,
    date character varying,
    data_ad character varying,
    data_id_ad character varying,
    date_ad character varying,
    dem character varying,
    type_s bigint,
    type_m bigint,
    type_l bigint,
    lenght double precision,
    lenght_ac double precision,
    lenght_ab double precision,
    date_id_ad character varying
);


--
-- Name: scar_glacier_names; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.scar_glacier_names (
    gaz_id integer NOT NULL,
    geom public.geometry(Point,4326),
    place_name_mapping character varying,
    place_name_gazetteer character varying,
    altitude integer,
    comments character varying,
    country_name character varying,
    feature_type_name character varying,
    gazetteer character varying,
    latitude double precision,
    longitude double precision,
    named_for character varying,
    narrative character varying,
    scar_common_id integer,
    scar_map_cat_id boolean,
    source_country_code character varying,
    source_identifier character varying,
    source_name character varying,
    source_publisher character varying,
    source_scale character varying,
    relic_flag boolean,
    aus_display_scale_20m boolean,
    aus_display_scale_10m boolean,
    aus_display_scale_5m boolean,
    aus_display_scale_2m boolean,
    aus_display_scale_1m boolean,
    aus_display_scale_500k boolean,
    aus_display_scale_250k boolean,
    aus_display_scale_100k boolean,
    aus_display_scale_50k boolean,
    aus_display_scale_25k boolean,
    aus_display_scale_10k boolean,
    aus_display_scale_5k boolean,
    aus_display_scale_1k boolean
);


--
-- Name: svalbard_glacier_2020_utf8; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.svalbard_glacier_2020_utf8 (
    gid integer NOT NULL,
    geom public.geometry(MultiPolygon,4326),
    x_cent double precision,
    y_cent double precision,
    ident double precision,
    name character varying(25),
    year integer,
    analyst character varying(30),
    source character varying(22),
    tidewater integer,
    area double precision,
    xglims integer,
    yglims integer,
    glimsid integer
);


--
-- Name: svalbard_glacier_2020_utf8_gid_seq; Type: SEQUENCE; Schema: raw; Owner: -
--

CREATE SEQUENCE raw.svalbard_glacier_2020_utf8_gid_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: svalbard_glacier_2020_utf8_gid_seq; Type: SEQUENCE OWNED BY; Schema: raw; Owner: -
--

ALTER SEQUENCE raw.svalbard_glacier_2020_utf8_gid_seq OWNED BY raw.svalbard_glacier_2020_utf8.gid;


--
-- Name: svalbard_glacier_2023; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.svalbard_glacier_2023 (
    gid integer NOT NULL,
    geom public.geometry(PointZ,4326),
    id character varying,
    "@language" character varying,
    area character varying,
    beginlifespanversion integer,
    cases character varying,
    country character varying,
    country_of_authority character varying,
    created timestamp without time zone,
    created_by character varying,
    definition character varying(1000),
    editor character varying,
    ident integer,
    name character varying,
    note character varying(1000),
    origin character varying(1000),
    proposer character varying,
    "references" character varying(1000),
    replaced_by character varying(255),
    replaces character varying,
    same_as character varying(255),
    status character varying,
    terrain character varying,
    terrain_type character varying,
    updated timestamp without time zone,
    updated_by character varying,
    endlifespanversion integer,
    scar_place_id integer,
    ident_replaced_by integer
);


--
-- Name: svalbard_glacier_2023_gid_seq; Type: SEQUENCE; Schema: raw; Owner: -
--

CREATE SEQUENCE raw.svalbard_glacier_2023_gid_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: svalbard_glacier_2023_gid_seq; Type: SEQUENCE OWNED BY; Schema: raw; Owner: -
--

ALTER SEQUENCE raw.svalbard_glacier_2023_gid_seq OWNED BY raw.svalbard_glacier_2023.gid;


--
-- Name: sweden_glacier; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.sweden_glacier (
    id integer NOT NULL,
    geom public.geometry(Polygon,4326),
    fid bigint,
    index bigint,
    name character varying,
    alternate_name character varying
);


--
-- Name: sweden_glaciers_id_seq; Type: SEQUENCE; Schema: raw; Owner: -
--

CREATE SEQUENCE raw.sweden_glaciers_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: sweden_glaciers_id_seq; Type: SEQUENCE OWNED BY; Schema: raw; Owner: -
--

ALTER SEQUENCE raw.sweden_glaciers_id_seq OWNED BY raw.sweden_glacier.id;


--
-- Name: switzerland_toponyms; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.switzerland_toponyms (
    id integer NOT NULL,
    geom public.geometry(MultiPolygonZ,4326),
    uuid character varying(38),
    objektart character varying(50),
    objektklas character varying(50),
    einwohnerk character varying(20),
    name_uuid character varying(38),
    name character varying(250),
    status character varying(10),
    sprachcode character varying(50),
    namen_typ character varying(20),
    namengrupp character varying(38),
    isced character varying(10)
);


--
-- Name: swissnames25_ply_id_seq; Type: SEQUENCE; Schema: raw; Owner: -
--

CREATE SEQUENCE raw.swissnames25_ply_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: swissnames25_ply_id_seq; Type: SEQUENCE OWNED BY; Schema: raw; Owner: -
--

ALTER SEQUENCE raw.swissnames25_ply_id_seq OWNED BY raw.switzerland_toponyms.id;


--
-- Name: switzerland_glacier25; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.switzerland_glacier25 (
    id integer,
    geom public.geometry(MultiPolygonZ,4326),
    uuid character varying(38),
    objektart character varying(50),
    objektklas character varying(50),
    einwohnerk character varying(20),
    name_uuid character varying(38),
    name character varying(250),
    status character varying(10),
    sprachcode character varying(50),
    namen_typ character varying(20),
    namengrupp character varying(38),
    isced character varying(10)
);


--
-- Name: switzerland_sgi2016; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.switzerland_sgi2016 (
    id integer NOT NULL,
    geom public.geometry(MultiPolygon,4326),
    gid numeric,
    pk_glacier character varying(36),
    "sgi-id" character varying(8),
    name character varying(100),
    rl_0 character varying(1),
    rl_1 integer,
    rl_2 integer,
    rl_3 character varying(1),
    i_code character varying(3),
    year_acq integer,
    year_rel integer,
    area_km2 double precision,
    length_km double precision,
    masl_min integer,
    masl_med integer,
    masl_mean integer,
    masl_max integer,
    slope_deg double precision,
    aspect_deg integer
);


--
-- Name: switzerland_sgi2016_id_seq; Type: SEQUENCE; Schema: raw; Owner: -
--

CREATE SEQUENCE raw.switzerland_sgi2016_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: switzerland_sgi2016_id_seq; Type: SEQUENCE OWNED BY; Schema: raw; Owner: -
--

ALTER SEQUENCE raw.switzerland_sgi2016_id_seq OWNED BY raw.switzerland_sgi2016.id;


--
-- Name: usa_glacier; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.usa_glacier (
    id integer NOT NULL,
    geom public.geometry(PolygonZ,4326),
    objectid integer,
    inv_id character varying,
    x_coord double precision,
    y_coord double precision,
    easting integer,
    northing integer,
    utm_zone character varying,
    recno character varying,
    gnis_id integer,
    glacname character varying,
    class character varying,
    adm_region character varying,
    adm_name character varying,
    unit_name character varying,
    geo_region character varying,
    statename character varying,
    year integer,
    source_mat character varying,
    area_km2 double precision,
    u_perc integer,
    comment character varying,
    shape_length double precision,
    shape_area double precision,
    landowner character varying
);


--
-- Name: usa_glacier_id_seq; Type: SEQUENCE; Schema: raw; Owner: -
--

CREATE SEQUENCE raw.usa_glacier_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: usa_glacier_id_seq; Type: SEQUENCE OWNED BY; Schema: raw; Owner: -
--

ALTER SEQUENCE raw.usa_glacier_id_seq OWNED BY raw.usa_glacier.id;


--
-- Name: wgi_glacier; Type: TABLE; Schema: raw; Owner: -
--

CREATE TABLE raw.wgi_glacier (
    id character varying NOT NULL,
    geom public.geometry(Point,4326),
    name character varying,
    latitude double precision,
    longitude double precision
);


--
-- Name: argentina id; Type: DEFAULT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.argentina ALTER COLUMN id SET DEFAULT nextval('raw.argentina_id_seq'::regclass);


--
-- Name: austria_glacier id; Type: DEFAULT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.austria_glacier ALTER COLUMN id SET DEFAULT nextval('raw.austria_glacier_2015_id_seq'::regclass);


--
-- Name: canada_cgn id; Type: DEFAULT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.canada_cgn ALTER COLUMN id SET DEFAULT nextval('raw.canada_cgn_id_seq'::regclass);


--
-- Name: chile id; Type: DEFAULT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.chile ALTER COLUMN id SET DEFAULT nextval('raw.chile_id_seq'::regclass);


--
-- Name: china_glacier id; Type: DEFAULT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.china_glacier ALTER COLUMN id SET DEFAULT nextval('raw.china_glacier_id_seq'::regclass);


--
-- Name: geonames_all_countries gid; Type: DEFAULT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.geonames_all_countries ALTER COLUMN gid SET DEFAULT nextval('raw.geonames_all_countries_gid_seq'::regclass);


--
-- Name: glims_names gid; Type: DEFAULT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.glims_names ALTER COLUMN gid SET DEFAULT nextval('raw.glims_names_gid_seq'::regclass);


--
-- Name: gns_hydrographic_glacier id; Type: DEFAULT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.gns_hydrographic_glacier ALTER COLUMN id SET DEFAULT nextval('raw.gns_hydrographic_glacier_id_seq'::regclass);


--
-- Name: italy_glaciers id; Type: DEFAULT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.italy_glaciers ALTER COLUMN id SET DEFAULT nextval('raw.italy_glaciers_id_seq'::regclass);


--
-- Name: norway_glacier_outline gid; Type: DEFAULT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.norway_glacier_outline ALTER COLUMN gid SET DEFAULT nextval('raw.norway_glacier_gid_seq'::regclass);


--
-- Name: nz_place_names id; Type: DEFAULT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.nz_place_names ALTER COLUMN id SET DEFAULT nextval('raw.nz_place_names_id_seq'::regclass);


--
-- Name: peru_glaciers_2020 id; Type: DEFAULT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.peru_glaciers_2020 ALTER COLUMN id SET DEFAULT nextval('raw.peru_glaciers_2020_id_seq'::regclass);


--
-- Name: svalbard_glacier_2020_utf8 gid; Type: DEFAULT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.svalbard_glacier_2020_utf8 ALTER COLUMN gid SET DEFAULT nextval('raw.svalbard_glacier_2020_utf8_gid_seq'::regclass);


--
-- Name: svalbard_glacier_2023 gid; Type: DEFAULT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.svalbard_glacier_2023 ALTER COLUMN gid SET DEFAULT nextval('raw.svalbard_glacier_2023_gid_seq'::regclass);


--
-- Name: sweden_glacier id; Type: DEFAULT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.sweden_glacier ALTER COLUMN id SET DEFAULT nextval('raw.sweden_glaciers_id_seq'::regclass);


--
-- Name: switzerland_sgi2016 id; Type: DEFAULT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.switzerland_sgi2016 ALTER COLUMN id SET DEFAULT nextval('raw.switzerland_sgi2016_id_seq'::regclass);


--
-- Name: switzerland_toponyms id; Type: DEFAULT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.switzerland_toponyms ALTER COLUMN id SET DEFAULT nextval('raw.swissnames25_ply_id_seq'::regclass);


--
-- Name: usa_glacier id; Type: DEFAULT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.usa_glacier ALTER COLUMN id SET DEFAULT nextval('raw.usa_glacier_id_seq'::regclass);


--
-- Name: glacier_points glacier_points_pkey; Type: CONSTRAINT; Schema: core; Owner: -
--

ALTER TABLE ONLY core.glacier_points
    ADD CONSTRAINT glacier_points_pkey PRIMARY KEY (id);


--
-- Name: glacier_polygons glaciers_pkey; Type: CONSTRAINT; Schema: core; Owner: -
--

ALTER TABLE ONLY core.glacier_polygons
    ADD CONSTRAINT glaciers_pkey PRIMARY KEY (id);


--
-- Name: rgi_all rgi_all_pkey; Type: CONSTRAINT; Schema: core; Owner: -
--

ALTER TABLE ONLY core.rgi_all
    ADD CONSTRAINT rgi_all_pkey PRIMARY KEY (id);


--
-- Name: rgi_all rgi_all_rgi_id_key; Type: CONSTRAINT; Schema: core; Owner: -
--

ALTER TABLE ONLY core.rgi_all
    ADD CONSTRAINT rgi_all_rgi_id_key UNIQUE (rgi_id);


--
-- Name: source source_pkey; Type: CONSTRAINT; Schema: meta; Owner: -
--

ALTER TABLE ONLY meta.source
    ADD CONSTRAINT source_pkey PRIMARY KEY (source);


--
-- Name: argentina argentina_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.argentina
    ADD CONSTRAINT argentina_pkey PRIMARY KEY (id);


--
-- Name: austria_glacier austria_glacier_2015_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.austria_glacier
    ADD CONSTRAINT austria_glacier_2015_pkey PRIMARY KEY (id);


--
-- Name: canada_cgn canada_cgn_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.canada_cgn
    ADD CONSTRAINT canada_cgn_pkey PRIMARY KEY (id);


--
-- Name: chile chile_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.chile
    ADD CONSTRAINT chile_pkey PRIMARY KEY (id);


--
-- Name: china_glacier china_glacier_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.china_glacier
    ADD CONSTRAINT china_glacier_pkey PRIMARY KEY (id);


--
-- Name: fog_glaciers fog_glaciers_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.fog_glaciers
    ADD CONSTRAINT fog_glaciers_pkey PRIMARY KEY (id);


--
-- Name: geonames_all_countries geonames_all_countries_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.geonames_all_countries
    ADD CONSTRAINT geonames_all_countries_pkey PRIMARY KEY (gid);


--
-- Name: glims_names glims_names_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.glims_names
    ADD CONSTRAINT glims_names_pkey PRIMARY KEY (gid);


--
-- Name: gns_hydrographic_glacier gns_hydrographic_glacier_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.gns_hydrographic_glacier
    ADD CONSTRAINT gns_hydrographic_glacier_pkey PRIMARY KEY (id);


--
-- Name: greenland_glacier_names greenland_glacier_names_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.greenland_glacier_names
    ADD CONSTRAINT greenland_glacier_names_pkey PRIMARY KEY (id);


--
-- Name: iceland_glacier iceland_glaciers_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.iceland_glacier
    ADD CONSTRAINT iceland_glaciers_pkey PRIMARY KEY (id);


--
-- Name: italy_glaciers italy_glaciers_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.italy_glaciers
    ADD CONSTRAINT italy_glaciers_pkey PRIMARY KEY (id);


--
-- Name: norway_glacier_outline norway_glacier_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.norway_glacier_outline
    ADD CONSTRAINT norway_glacier_pkey PRIMARY KEY (gid);


--
-- Name: nz_place_names nz_place_names_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.nz_place_names
    ADD CONSTRAINT nz_place_names_pkey PRIMARY KEY (id);


--
-- Name: osm_glacier_ply osm_glacier_ply_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.osm_glacier_ply
    ADD CONSTRAINT osm_glacier_ply_pkey PRIMARY KEY (id);


--
-- Name: osm_glacier_pnt osm_glacier_pnt_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.osm_glacier_pnt
    ADD CONSTRAINT osm_glacier_pnt_pkey PRIMARY KEY (id);


--
-- Name: pakistan_karakoram pakistan_karakoram_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.pakistan_karakoram
    ADD CONSTRAINT pakistan_karakoram_pkey PRIMARY KEY (id);


--
-- Name: peru_glaciers_2020 peru_glaciers_2020_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.peru_glaciers_2020
    ADD CONSTRAINT peru_glaciers_2020_pkey PRIMARY KEY (id);


--
-- Name: rgi_v7_g02_western_canada_usa rgi_v7_G02_western_canada_usa_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.rgi_v7_g02_western_canada_usa
    ADD CONSTRAINT "rgi_v7_G02_western_canada_usa_pkey" PRIMARY KEY (rgi_id);


--
-- Name: rgi_v7_g01_alaska rgi_v7_g01_alaska_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.rgi_v7_g01_alaska
    ADD CONSTRAINT rgi_v7_g01_alaska_pkey PRIMARY KEY (rgi_id);


--
-- Name: rgi_v7_g03_arctic_canada_north rgi_v7_g03_arctic_canada_north_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.rgi_v7_g03_arctic_canada_north
    ADD CONSTRAINT rgi_v7_g03_arctic_canada_north_pkey PRIMARY KEY (rgi_id);


--
-- Name: rgi_v7_g04_arctic_canada_south rgi_v7_g04_arctic_canada_south_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.rgi_v7_g04_arctic_canada_south
    ADD CONSTRAINT rgi_v7_g04_arctic_canada_south_pkey PRIMARY KEY (rgi_id);


--
-- Name: rgi_v7_g05_greenland_periphery rgi_v7_g05_greenland_periphery_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.rgi_v7_g05_greenland_periphery
    ADD CONSTRAINT rgi_v7_g05_greenland_periphery_pkey PRIMARY KEY (rgi_id);


--
-- Name: rgi_v7_g06_iceland rgi_v7_g06_iceland_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.rgi_v7_g06_iceland
    ADD CONSTRAINT rgi_v7_g06_iceland_pkey PRIMARY KEY (rgi_id);


--
-- Name: rgi_v7_g07_svalbard_jan_mayen rgi_v7_g07_svalbard_jan_mayen_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.rgi_v7_g07_svalbard_jan_mayen
    ADD CONSTRAINT rgi_v7_g07_svalbard_jan_mayen_pkey PRIMARY KEY (rgi_id);


--
-- Name: rgi_v7_g08_scandinavia rgi_v7_g08_scandinavia_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.rgi_v7_g08_scandinavia
    ADD CONSTRAINT rgi_v7_g08_scandinavia_pkey PRIMARY KEY (rgi_id);


--
-- Name: rgi_v7_g09_russian_arctic rgi_v7_g09_russian_arctic_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.rgi_v7_g09_russian_arctic
    ADD CONSTRAINT rgi_v7_g09_russian_arctic_pkey PRIMARY KEY (rgi_id);


--
-- Name: rgi_v7_g10_north_asia rgi_v7_g10_north_asia_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.rgi_v7_g10_north_asia
    ADD CONSTRAINT rgi_v7_g10_north_asia_pkey PRIMARY KEY (rgi_id);


--
-- Name: rgi_v7_g11_central_europe rgi_v7_g11_central_europe_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.rgi_v7_g11_central_europe
    ADD CONSTRAINT rgi_v7_g11_central_europe_pkey PRIMARY KEY (rgi_id);


--
-- Name: rgi_v7_g12_caucasus_middle_east rgi_v7_g12_caucasus_middle_east_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.rgi_v7_g12_caucasus_middle_east
    ADD CONSTRAINT rgi_v7_g12_caucasus_middle_east_pkey PRIMARY KEY (rgi_id);


--
-- Name: rgi_v7_g13_central_asia rgi_v7_g13_central_asia_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.rgi_v7_g13_central_asia
    ADD CONSTRAINT rgi_v7_g13_central_asia_pkey PRIMARY KEY (rgi_id);


--
-- Name: rgi_v7_g14_south_asia_west rgi_v7_g14_south_asia_west_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.rgi_v7_g14_south_asia_west
    ADD CONSTRAINT rgi_v7_g14_south_asia_west_pkey PRIMARY KEY (rgi_id);


--
-- Name: rgi_v7_g15_south_asia_east rgi_v7_g15_south_asia_east_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.rgi_v7_g15_south_asia_east
    ADD CONSTRAINT rgi_v7_g15_south_asia_east_pkey PRIMARY KEY (rgi_id);


--
-- Name: rgi_v7_g16_low_latitudes rgi_v7_g16_low_latitudes_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.rgi_v7_g16_low_latitudes
    ADD CONSTRAINT rgi_v7_g16_low_latitudes_pkey PRIMARY KEY (rgi_id);


--
-- Name: rgi_v7_g17_southern_andes rgi_v7_g17_southern_andes_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.rgi_v7_g17_southern_andes
    ADD CONSTRAINT rgi_v7_g17_southern_andes_pkey PRIMARY KEY (rgi_id);


--
-- Name: rgi_v7_g18_new_zealand rgi_v7_g18_new_zealand_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.rgi_v7_g18_new_zealand
    ADD CONSTRAINT rgi_v7_g18_new_zealand_pkey PRIMARY KEY (rgi_id);


--
-- Name: rgi_v7_g19_subantarctic_antarctic_islands rgi_v7_g19_subantarctic_antarctic_islands_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.rgi_v7_g19_subantarctic_antarctic_islands
    ADD CONSTRAINT rgi_v7_g19_subantarctic_antarctic_islands_pkey PRIMARY KEY (rgi_id);


--
-- Name: russia_glacier russia_glacier_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.russia_glacier
    ADD CONSTRAINT russia_glacier_pkey PRIMARY KEY (id);


--
-- Name: scar_glacier_names scar_glacier_names_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.scar_glacier_names
    ADD CONSTRAINT scar_glacier_names_pkey PRIMARY KEY (gaz_id);


--
-- Name: svalbard_glacier_2020_utf8 svalbard_glacier_2020_utf8_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.svalbard_glacier_2020_utf8
    ADD CONSTRAINT svalbard_glacier_2020_utf8_pkey PRIMARY KEY (gid);


--
-- Name: svalbard_glacier_2023 svalbard_glacier_2023_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.svalbard_glacier_2023
    ADD CONSTRAINT svalbard_glacier_2023_pkey PRIMARY KEY (gid);


--
-- Name: sweden_glacier sweden_glaciers_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.sweden_glacier
    ADD CONSTRAINT sweden_glaciers_pkey PRIMARY KEY (id);


--
-- Name: switzerland_toponyms swissnames25_ply_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.switzerland_toponyms
    ADD CONSTRAINT swissnames25_ply_pkey PRIMARY KEY (id);


--
-- Name: switzerland_sgi2016 switzerland_sgi2016_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.switzerland_sgi2016
    ADD CONSTRAINT switzerland_sgi2016_pkey PRIMARY KEY (id);


--
-- Name: usa_glacier usa_glacier_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.usa_glacier
    ADD CONSTRAINT usa_glacier_pkey PRIMARY KEY (id);


--
-- Name: wgi_glacier wgi_glacier_pkey; Type: CONSTRAINT; Schema: raw; Owner: -
--

ALTER TABLE ONLY raw.wgi_glacier
    ADD CONSTRAINT wgi_glacier_pkey PRIMARY KEY (id);


--
-- Name: core_glacier_points_geom_moll_gix; Type: INDEX; Schema: core; Owner: -
--

CREATE INDEX core_glacier_points_geom_moll_gix ON core.glacier_points USING gist (geom_moll);


--
-- Name: core_glacier_points_geom_wgs84_gix; Type: INDEX; Schema: core; Owner: -
--

CREATE INDEX core_glacier_points_geom_wgs84_gix ON core.glacier_points USING gist (geom_wgs84);


--
-- Name: core_glacier_points_gix; Type: INDEX; Schema: core; Owner: -
--

CREATE INDEX core_glacier_points_gix ON core.glacier_points USING gist (geom_wgs84);


--
-- Name: core_glacier_points_name_trgm; Type: INDEX; Schema: core; Owner: -
--

CREATE INDEX core_glacier_points_name_trgm ON core.glacier_points USING gin (name public.gin_trgm_ops);


--
-- Name: core_glacier_points_src_edition_id_uq; Type: INDEX; Schema: core; Owner: -
--

CREATE UNIQUE INDEX core_glacier_points_src_edition_id_uq ON core.glacier_points USING btree (source, edition, source_id);


--
-- Name: core_glacier_polygons_geom_moll_gix; Type: INDEX; Schema: core; Owner: -
--

CREATE INDEX core_glacier_polygons_geom_moll_gix ON core.glacier_polygons USING gist (geom_moll);


--
-- Name: core_glacier_polygons_geom_wgs84_gix; Type: INDEX; Schema: core; Owner: -
--

CREATE INDEX core_glacier_polygons_geom_wgs84_gix ON core.glacier_polygons USING gist (geom_wgs84);


--
-- Name: core_glacier_polygons_gix; Type: INDEX; Schema: core; Owner: -
--

CREATE INDEX core_glacier_polygons_gix ON core.glacier_polygons USING gist (geom_wgs84);


--
-- Name: core_glacier_polygons_name_trgm; Type: INDEX; Schema: core; Owner: -
--

CREATE INDEX core_glacier_polygons_name_trgm ON core.glacier_polygons USING gin (name public.gin_trgm_ops);


--
-- Name: core_glacier_polygons_src_edition_id_uq; Type: INDEX; Schema: core; Owner: -
--

CREATE UNIQUE INDEX core_glacier_polygons_src_edition_id_uq ON core.glacier_polygons USING btree (source, edition, source_id);


--
-- Name: core_glaciers_id_uq; Type: INDEX; Schema: core; Owner: -
--

CREATE UNIQUE INDEX core_glaciers_id_uq ON core.glacier_polygons USING btree (id);


--
-- Name: core_glaciers_src_edition_feature_idx; Type: INDEX; Schema: core; Owner: -
--

CREATE INDEX core_glaciers_src_edition_feature_idx ON core.glacier_polygons USING btree (source, edition, feature_id);


--
-- Name: core_glaciers_srcid_uq; Type: INDEX; Schema: core; Owner: -
--

CREATE UNIQUE INDEX core_glaciers_srcid_uq ON core.glacier_polygons USING btree (source, source_id);


--
-- Name: core_rgi_all_geom_wgs84_gix; Type: INDEX; Schema: core; Owner: -
--

CREATE INDEX core_rgi_all_geom_wgs84_gix ON core.rgi_all USING gist (geom_wgs84);


--
-- Name: core_rgi_all_gix; Type: INDEX; Schema: core; Owner: -
--

CREATE INDEX core_rgi_all_gix ON core.rgi_all USING gist (geom_wgs84);


--
-- Name: core_rgi_all_name_trgm; Type: INDEX; Schema: core; Owner: -
--

CREATE INDEX core_rgi_all_name_trgm ON core.rgi_all USING gin (name public.gin_trgm_ops);


--
-- Name: core_rgi_all_o1_o2; Type: INDEX; Schema: core; Owner: -
--

CREATE INDEX core_rgi_all_o1_o2 ON core.rgi_all USING btree (o1region, o2region);


--
-- Name: rgi_all_named_moll_area_idx; Type: INDEX; Schema: core; Owner: -
--

CREATE INDEX rgi_all_named_moll_area_idx ON core.rgi_all_named_moll USING btree (area_m2);


--
-- Name: rgi_all_named_moll_gix; Type: INDEX; Schema: core; Owner: -
--

CREATE INDEX rgi_all_named_moll_gix ON core.rgi_all_named_moll USING gist (geom_moll);


--
-- Name: rgi_all_named_moll_uidx; Type: INDEX; Schema: core; Owner: -
--

CREATE UNIQUE INDEX rgi_all_named_moll_uidx ON core.rgi_all_named_moll USING btree (rgi_id);


--
-- Name: rgi_all_unnamed_moll_area_idx; Type: INDEX; Schema: core; Owner: -
--

CREATE INDEX rgi_all_unnamed_moll_area_idx ON core.rgi_all_unnamed_moll USING btree (area_m2);


--
-- Name: rgi_all_unnamed_moll_gix; Type: INDEX; Schema: core; Owner: -
--

CREATE INDEX rgi_all_unnamed_moll_gix ON core.rgi_all_unnamed_moll USING gist (geom_moll);


--
-- Name: rgi_all_unnamed_moll_uidx; Type: INDEX; Schema: core; Owner: -
--

CREATE UNIQUE INDEX rgi_all_unnamed_moll_uidx ON core.rgi_all_unnamed_moll USING btree (rgi_id);


--
-- Name: idx_validation_rgi_poly_geom_poly; Type: INDEX; Schema: meta; Owner: -
--

CREATE INDEX idx_validation_rgi_poly_geom_poly ON meta.validation_rgi_poly USING gist (geom_poly);


--
-- Name: meta_validation_rgi_poly_geom_moll_gix; Type: INDEX; Schema: meta; Owner: -
--

CREATE INDEX meta_validation_rgi_poly_geom_moll_gix ON meta.validation_rgi_poly USING gist (geom_moll);


--
-- Name: sidx_argentina_geom; Type: INDEX; Schema: raw; Owner: -
--

CREATE INDEX sidx_argentina_geom ON raw.argentina USING gist (geom);


--
-- Name: sidx_austria_glacier_2015_geom; Type: INDEX; Schema: raw; Owner: -
--

CREATE INDEX sidx_austria_glacier_2015_geom ON raw.austria_glacier USING gist (geom);


--
-- Name: sidx_canada_cgn_geom; Type: INDEX; Schema: raw; Owner: -
--

CREATE INDEX sidx_canada_cgn_geom ON raw.canada_cgn USING gist (geom);


--
-- Name: sidx_chile_geom; Type: INDEX; Schema: raw; Owner: -
--

CREATE INDEX sidx_chile_geom ON raw.chile USING gist (geom);


--
-- Name: sidx_china_glacier_geom; Type: INDEX; Schema: raw; Owner: -
--

CREATE INDEX sidx_china_glacier_geom ON raw.china_glacier USING gist (geom);


--
-- Name: sidx_geonames_all_countries_geom; Type: INDEX; Schema: raw; Owner: -
--

CREATE INDEX sidx_geonames_all_countries_geom ON raw.geonames_all_countries USING gist (geom);


--
-- Name: sidx_glims_names_geom; Type: INDEX; Schema: raw; Owner: -
--

CREATE INDEX sidx_glims_names_geom ON raw.glims_names USING gist (geom);


--
-- Name: sidx_gns_hydrographic_glacier_geom; Type: INDEX; Schema: raw; Owner: -
--

CREATE INDEX sidx_gns_hydrographic_glacier_geom ON raw.gns_hydrographic_glacier USING gist (geom);


--
-- Name: sidx_greenland_glacier_names_geom; Type: INDEX; Schema: raw; Owner: -
--

CREATE INDEX sidx_greenland_glacier_names_geom ON raw.greenland_glacier_names USING gist (geom);


--
-- Name: sidx_iceland_glaciers_geom; Type: INDEX; Schema: raw; Owner: -
--

CREATE INDEX sidx_iceland_glaciers_geom ON raw.iceland_glacier USING gist (geom);


--
-- Name: sidx_italy_glaciers_geom; Type: INDEX; Schema: raw; Owner: -
--

CREATE INDEX sidx_italy_glaciers_geom ON raw.italy_glaciers USING gist (geom);


--
-- Name: sidx_norway_glacier_geom; Type: INDEX; Schema: raw; Owner: -
--

CREATE INDEX sidx_norway_glacier_geom ON raw.norway_glacier_outline USING gist (geom);


--
-- Name: sidx_nz_place_names_geom; Type: INDEX; Schema: raw; Owner: -
--

CREATE INDEX sidx_nz_place_names_geom ON raw.nz_place_names USING gist (geom);


--
-- Name: sidx_osm_glacier_ply_geom; Type: INDEX; Schema: raw; Owner: -
--

CREATE INDEX sidx_osm_glacier_ply_geom ON raw.osm_glacier_ply USING gist (geom);


--
-- Name: sidx_osm_glacier_pnt_geom; Type: INDEX; Schema: raw; Owner: -
--

CREATE INDEX sidx_osm_glacier_pnt_geom ON raw.osm_glacier_pnt USING gist (geom);


--
-- Name: sidx_pakistan_karakoram_geom; Type: INDEX; Schema: raw; Owner: -
--

CREATE INDEX sidx_pakistan_karakoram_geom ON raw.pakistan_karakoram USING gist (geom);


--
-- Name: sidx_peru_glaciers_2020_geom; Type: INDEX; Schema: raw; Owner: -
--

CREATE INDEX sidx_peru_glaciers_2020_geom ON raw.peru_glaciers_2020 USING gist (geom);


--
-- Name: sidx_rgi_v7_G02_western_canada_usa_geom; Type: INDEX; Schema: raw; Owner: -
--

CREATE INDEX "sidx_rgi_v7_G02_western_canada_usa_geom" ON raw.rgi_v7_g02_western_canada_usa USING gist (geom);


--
-- Name: sidx_rgi_v7_g01_alaska_geom; Type: INDEX; Schema: raw; Owner: -
--

CREATE INDEX sidx_rgi_v7_g01_alaska_geom ON raw.rgi_v7_g01_alaska USING gist (geom);


--
-- Name: sidx_rgi_v7_g03_arctic_canada_north_geom; Type: INDEX; Schema: raw; Owner: -
--

CREATE INDEX sidx_rgi_v7_g03_arctic_canada_north_geom ON raw.rgi_v7_g03_arctic_canada_north USING gist (geom);


--
-- Name: sidx_rgi_v7_g04_arctic_canada_south_geom; Type: INDEX; Schema: raw; Owner: -
--

CREATE INDEX sidx_rgi_v7_g04_arctic_canada_south_geom ON raw.rgi_v7_g04_arctic_canada_south USING gist (geom);


--
-- Name: sidx_rgi_v7_g05_greenland_periphery_geom; Type: INDEX; Schema: raw; Owner: -
--

CREATE INDEX sidx_rgi_v7_g05_greenland_periphery_geom ON raw.rgi_v7_g05_greenland_periphery USING gist (geom);


--
-- Name: sidx_rgi_v7_g06_iceland_geom; Type: INDEX; Schema: raw; Owner: -
--

CREATE INDEX sidx_rgi_v7_g06_iceland_geom ON raw.rgi_v7_g06_iceland USING gist (geom);


--
-- Name: sidx_rgi_v7_g07_svalbard_jan_mayen_geom; Type: INDEX; Schema: raw; Owner: -
--

CREATE INDEX sidx_rgi_v7_g07_svalbard_jan_mayen_geom ON raw.rgi_v7_g07_svalbard_jan_mayen USING gist (geom);


--
-- Name: sidx_rgi_v7_g08_scandinavia_geom; Type: INDEX; Schema: raw; Owner: -
--

CREATE INDEX sidx_rgi_v7_g08_scandinavia_geom ON raw.rgi_v7_g08_scandinavia USING gist (geom);


--
-- Name: sidx_rgi_v7_g09_russian_arctic_geom; Type: INDEX; Schema: raw; Owner: -
--

CREATE INDEX sidx_rgi_v7_g09_russian_arctic_geom ON raw.rgi_v7_g09_russian_arctic USING gist (geom);


--
-- Name: sidx_rgi_v7_g10_north_asia_geom; Type: INDEX; Schema: raw; Owner: -
--

CREATE INDEX sidx_rgi_v7_g10_north_asia_geom ON raw.rgi_v7_g10_north_asia USING gist (geom);


--
-- Name: sidx_rgi_v7_g11_central_europe_geom; Type: INDEX; Schema: raw; Owner: -
--

CREATE INDEX sidx_rgi_v7_g11_central_europe_geom ON raw.rgi_v7_g11_central_europe USING gist (geom);


--
-- Name: sidx_rgi_v7_g12_caucasus_middle_east_geom; Type: INDEX; Schema: raw; Owner: -
--

CREATE INDEX sidx_rgi_v7_g12_caucasus_middle_east_geom ON raw.rgi_v7_g12_caucasus_middle_east USING gist (geom);


--
-- Name: sidx_rgi_v7_g13_central_asia_geom; Type: INDEX; Schema: raw; Owner: -
--

CREATE INDEX sidx_rgi_v7_g13_central_asia_geom ON raw.rgi_v7_g13_central_asia USING gist (geom);


--
-- Name: sidx_rgi_v7_g14_south_asia_west_geom; Type: INDEX; Schema: raw; Owner: -
--

CREATE INDEX sidx_rgi_v7_g14_south_asia_west_geom ON raw.rgi_v7_g14_south_asia_west USING gist (geom);


--
-- Name: sidx_rgi_v7_g15_south_asia_east_geom; Type: INDEX; Schema: raw; Owner: -
--

CREATE INDEX sidx_rgi_v7_g15_south_asia_east_geom ON raw.rgi_v7_g15_south_asia_east USING gist (geom);


--
-- Name: sidx_rgi_v7_g16_low_latitudes_geom; Type: INDEX; Schema: raw; Owner: -
--

CREATE INDEX sidx_rgi_v7_g16_low_latitudes_geom ON raw.rgi_v7_g16_low_latitudes USING gist (geom);


--
-- Name: sidx_rgi_v7_g17_southern_andes_geom; Type: INDEX; Schema: raw; Owner: -
--

CREATE INDEX sidx_rgi_v7_g17_southern_andes_geom ON raw.rgi_v7_g17_southern_andes USING gist (geom);


--
-- Name: sidx_rgi_v7_g18_new_zealand_geom; Type: INDEX; Schema: raw; Owner: -
--

CREATE INDEX sidx_rgi_v7_g18_new_zealand_geom ON raw.rgi_v7_g18_new_zealand USING gist (geom);


--
-- Name: sidx_rgi_v7_g19_subantarctic_antarctic_islands_geom; Type: INDEX; Schema: raw; Owner: -
--

CREATE INDEX sidx_rgi_v7_g19_subantarctic_antarctic_islands_geom ON raw.rgi_v7_g19_subantarctic_antarctic_islands USING gist (geom);


--
-- Name: sidx_russia_glacier_geom; Type: INDEX; Schema: raw; Owner: -
--

CREATE INDEX sidx_russia_glacier_geom ON raw.russia_glacier USING gist (geom);


--
-- Name: sidx_scar_glacier_names_geom; Type: INDEX; Schema: raw; Owner: -
--

CREATE INDEX sidx_scar_glacier_names_geom ON raw.scar_glacier_names USING gist (geom);


--
-- Name: sidx_svalbard_glacier_2020_utf8_geom; Type: INDEX; Schema: raw; Owner: -
--

CREATE INDEX sidx_svalbard_glacier_2020_utf8_geom ON raw.svalbard_glacier_2020_utf8 USING gist (geom);


--
-- Name: sidx_svalbard_glacier_2023_geom; Type: INDEX; Schema: raw; Owner: -
--

CREATE INDEX sidx_svalbard_glacier_2023_geom ON raw.svalbard_glacier_2023 USING gist (geom);


--
-- Name: sidx_sweden_glaciers_geom; Type: INDEX; Schema: raw; Owner: -
--

CREATE INDEX sidx_sweden_glaciers_geom ON raw.sweden_glacier USING gist (geom);


--
-- Name: sidx_swissnames25_ply_geom; Type: INDEX; Schema: raw; Owner: -
--

CREATE INDEX sidx_swissnames25_ply_geom ON raw.switzerland_toponyms USING gist (geom);


--
-- Name: sidx_switzerland_sgi2016_geom; Type: INDEX; Schema: raw; Owner: -
--

CREATE INDEX sidx_switzerland_sgi2016_geom ON raw.switzerland_sgi2016 USING gist (geom);


--
-- Name: sidx_usa_glacier_geom; Type: INDEX; Schema: raw; Owner: -
--

CREATE INDEX sidx_usa_glacier_geom ON raw.usa_glacier USING gist (geom);


--
-- Name: sidx_wgi_glacier_geom; Type: INDEX; Schema: raw; Owner: -
--

CREATE INDEX sidx_wgi_glacier_geom ON raw.wgi_glacier USING gist (geom);


--
-- PostgreSQL database dump complete
--

