--
-- PostgreSQL database dump
--

\restrict GWvfklslrYkvp1r24d4v4IhiF983JMi25qdF7ViKS1JWnl4j6kd9a4asZ37vetS

-- Dumped from database version 16.13
-- Dumped by pg_dump version 16.13

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: health; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA health;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: biomarker_dictionary; Type: TABLE; Schema: health; Owner: -
--

CREATE TABLE health.biomarker_dictionary (
    id integer NOT NULL,
    name character varying(120) NOT NULL,
    unit character varying(30) NOT NULL,
    range_min numeric(10,4),
    range_max numeric(10,4),
    category character varying(60),
    notes text,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: biomarker_dictionary_id_seq; Type: SEQUENCE; Schema: health; Owner: -
--

CREATE SEQUENCE health.biomarker_dictionary_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: biomarker_dictionary_id_seq; Type: SEQUENCE OWNED BY; Schema: health; Owner: -
--

ALTER SEQUENCE health.biomarker_dictionary_id_seq OWNED BY health.biomarker_dictionary.id;


--
-- Name: biomarker_results; Type: TABLE; Schema: health; Owner: -
--

CREATE TABLE health.biomarker_results (
    id integer NOT NULL,
    event_id integer NOT NULL,
    biomarker_id integer NOT NULL,
    value numeric(12,4) NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: biomarker_results_id_seq; Type: SEQUENCE; Schema: health; Owner: -
--

CREATE SEQUENCE health.biomarker_results_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: biomarker_results_id_seq; Type: SEQUENCE OWNED BY; Schema: health; Owner: -
--

ALTER SEQUENCE health.biomarker_results_id_seq OWNED BY health.biomarker_results.id;


--
-- Name: blood_test_events; Type: TABLE; Schema: health; Owner: -
--

CREATE TABLE health.blood_test_events (
    id integer NOT NULL,
    user_id integer DEFAULT 1 NOT NULL,
    test_date date NOT NULL,
    lab_name character varying(120),
    notes text,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: blood_test_events_id_seq; Type: SEQUENCE; Schema: health; Owner: -
--

CREATE SEQUENCE health.blood_test_events_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: blood_test_events_id_seq; Type: SEQUENCE OWNED BY; Schema: health; Owner: -
--

ALTER SEQUENCE health.blood_test_events_id_seq OWNED BY health.blood_test_events.id;


--
-- Name: checkins; Type: TABLE; Schema: health; Owner: -
--

CREATE TABLE health.checkins (
    id integer NOT NULL,
    user_id integer DEFAULT 1 NOT NULL,
    date date NOT NULL,
    notes text,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: checkins_id_seq; Type: SEQUENCE; Schema: health; Owner: -
--

CREATE SEQUENCE health.checkins_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: checkins_id_seq; Type: SEQUENCE OWNED BY; Schema: health; Owner: -
--

ALTER SEQUENCE health.checkins_id_seq OWNED BY health.checkins.id;


--
-- Name: exercises; Type: TABLE; Schema: health; Owner: -
--

CREATE TABLE health.exercises (
    id integer NOT NULL,
    name character varying(200) NOT NULL,
    muscle_group character varying(100),
    equipment character varying(100),
    notes text,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: exercises_id_seq; Type: SEQUENCE; Schema: health; Owner: -
--

CREATE SEQUENCE health.exercises_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: exercises_id_seq; Type: SEQUENCE OWNED BY; Schema: health; Owner: -
--

ALTER SEQUENCE health.exercises_id_seq OWNED BY health.exercises.id;


--
-- Name: goals; Type: TABLE; Schema: health; Owner: -
--

CREATE TABLE health.goals (
    id integer NOT NULL,
    user_id integer DEFAULT 1 NOT NULL,
    title text NOT NULL,
    category text,
    target text,
    deadline date,
    status text DEFAULT 'active'::text NOT NULL,
    notes text,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: goals_id_seq; Type: SEQUENCE; Schema: health; Owner: -
--

CREATE SEQUENCE health.goals_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: goals_id_seq; Type: SEQUENCE OWNED BY; Schema: health; Owner: -
--

ALTER SEQUENCE health.goals_id_seq OWNED BY health.goals.id;


--
-- Name: ingredients; Type: TABLE; Schema: health; Owner: -
--

CREATE TABLE health.ingredients (
    id integer NOT NULL,
    name character varying(200) NOT NULL,
    barcode character varying(50),
    brand character varying(200),
    serving_size_g numeric(6,2) DEFAULT 100 NOT NULL,
    kcal numeric(7,2),
    protein_g numeric(6,2),
    carbs_g numeric(6,2),
    fat_g numeric(6,2),
    fibre_g numeric(6,2),
    source character varying(50) DEFAULT 'manual'::character varying NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: ingredients_id_seq; Type: SEQUENCE; Schema: health; Owner: -
--

CREATE SEQUENCE health.ingredients_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: ingredients_id_seq; Type: SEQUENCE OWNED BY; Schema: health; Owner: -
--

ALTER SEQUENCE health.ingredients_id_seq OWNED BY health.ingredients.id;


--
-- Name: meal_logs; Type: TABLE; Schema: health; Owner: -
--

CREATE TABLE health.meal_logs (
    id integer NOT NULL,
    user_id integer DEFAULT 1 NOT NULL,
    recipe_id integer,
    meal_name character varying(200),
    meal_type character varying(20) DEFAULT 'meal'::character varying NOT NULL,
    consumed_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: meal_logs_id_seq; Type: SEQUENCE; Schema: health; Owner: -
--

CREATE SEQUENCE health.meal_logs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: meal_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: health; Owner: -
--

ALTER SEQUENCE health.meal_logs_id_seq OWNED BY health.meal_logs.id;


--
-- Name: meal_plan_entries; Type: TABLE; Schema: health; Owner: -
--

CREATE TABLE health.meal_plan_entries (
    id integer NOT NULL,
    plan_id integer NOT NULL,
    day_of_week smallint NOT NULL,
    meal_type character varying(20) NOT NULL,
    recipe_id integer,
    custom_name character varying(200),
    servings numeric(5,2) DEFAULT 1 NOT NULL,
    kcal integer,
    protein_g numeric(7,2),
    carbs_g numeric(7,2),
    fat_g numeric(7,2),
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: meal_plan_entries_id_seq; Type: SEQUENCE; Schema: health; Owner: -
--

CREATE SEQUENCE health.meal_plan_entries_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: meal_plan_entries_id_seq; Type: SEQUENCE OWNED BY; Schema: health; Owner: -
--

ALTER SEQUENCE health.meal_plan_entries_id_seq OWNED BY health.meal_plan_entries.id;


--
-- Name: meal_plans; Type: TABLE; Schema: health; Owner: -
--

CREATE TABLE health.meal_plans (
    id integer NOT NULL,
    user_id integer DEFAULT 1 NOT NULL,
    name character varying(120) DEFAULT 'My Meal Plan'::character varying NOT NULL,
    week_start date NOT NULL,
    notes text,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: meal_plans_id_seq; Type: SEQUENCE; Schema: health; Owner: -
--

CREATE SEQUENCE health.meal_plans_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: meal_plans_id_seq; Type: SEQUENCE OWNED BY; Schema: health; Owner: -
--

ALTER SEQUENCE health.meal_plans_id_seq OWNED BY health.meal_plans.id;


--
-- Name: mesocycles; Type: TABLE; Schema: health; Owner: -
--

CREATE TABLE health.mesocycles (
    id integer NOT NULL,
    user_id integer DEFAULT 1 NOT NULL,
    name character varying(200) NOT NULL,
    start_date date NOT NULL,
    end_date date NOT NULL,
    objective text,
    notes text,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: mesocycles_id_seq; Type: SEQUENCE; Schema: health; Owner: -
--

CREATE SEQUENCE health.mesocycles_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: mesocycles_id_seq; Type: SEQUENCE OWNED BY; Schema: health; Owner: -
--

ALTER SEQUENCE health.mesocycles_id_seq OWNED BY health.mesocycles.id;


--
-- Name: metrics; Type: TABLE; Schema: health; Owner: -
--

CREATE TABLE health.metrics (
    id integer NOT NULL,
    user_id integer DEFAULT 1 NOT NULL,
    metric_type character varying(50) NOT NULL,
    value numeric(8,2) NOT NULL,
    unit character varying(20) NOT NULL,
    note text,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: metrics_id_seq; Type: SEQUENCE; Schema: health; Owner: -
--

CREATE SEQUENCE health.metrics_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: metrics_id_seq; Type: SEQUENCE OWNED BY; Schema: health; Owner: -
--

ALTER SEQUENCE health.metrics_id_seq OWNED BY health.metrics.id;


--
-- Name: oauth_tokens; Type: TABLE; Schema: health; Owner: -
--

CREATE TABLE health.oauth_tokens (
    id integer NOT NULL,
    user_id integer DEFAULT 1 NOT NULL,
    provider character varying(50) NOT NULL,
    access_token text NOT NULL,
    refresh_token text NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    scope text,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: oauth_tokens_id_seq; Type: SEQUENCE; Schema: health; Owner: -
--

CREATE SEQUENCE health.oauth_tokens_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: oauth_tokens_id_seq; Type: SEQUENCE OWNED BY; Schema: health; Owner: -
--

ALTER SEQUENCE health.oauth_tokens_id_seq OWNED BY health.oauth_tokens.id;


--
-- Name: progress_photos; Type: TABLE; Schema: health; Owner: -
--

CREATE TABLE health.progress_photos (
    id integer NOT NULL,
    user_id integer DEFAULT 1 NOT NULL,
    date date DEFAULT CURRENT_DATE NOT NULL,
    filepath text NOT NULL,
    weight_kg numeric(5,2),
    notes text,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: progress_photos_id_seq; Type: SEQUENCE; Schema: health; Owner: -
--

CREATE SEQUENCE health.progress_photos_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: progress_photos_id_seq; Type: SEQUENCE OWNED BY; Schema: health; Owner: -
--

ALTER SEQUENCE health.progress_photos_id_seq OWNED BY health.progress_photos.id;


--
-- Name: recipe_ingredients; Type: TABLE; Schema: health; Owner: -
--

CREATE TABLE health.recipe_ingredients (
    id integer NOT NULL,
    recipe_id integer NOT NULL,
    ingredient_id integer NOT NULL,
    quantity_g numeric(7,2) NOT NULL
);


--
-- Name: recipe_ingredients_id_seq; Type: SEQUENCE; Schema: health; Owner: -
--

CREATE SEQUENCE health.recipe_ingredients_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: recipe_ingredients_id_seq; Type: SEQUENCE OWNED BY; Schema: health; Owner: -
--

ALTER SEQUENCE health.recipe_ingredients_id_seq OWNED BY health.recipe_ingredients.id;


--
-- Name: recipes; Type: TABLE; Schema: health; Owner: -
--

CREATE TABLE health.recipes (
    id integer NOT NULL,
    user_id integer DEFAULT 1 NOT NULL,
    name character varying(200) NOT NULL,
    notes text,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: recipes_id_seq; Type: SEQUENCE; Schema: health; Owner: -
--

CREATE SEQUENCE health.recipes_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: recipes_id_seq; Type: SEQUENCE OWNED BY; Schema: health; Owner: -
--

ALTER SEQUENCE health.recipes_id_seq OWNED BY health.recipes.id;


--
-- Name: routine_logs; Type: TABLE; Schema: health; Owner: -
--

CREATE TABLE health.routine_logs (
    id integer NOT NULL,
    routine_id integer NOT NULL,
    completed_at timestamp with time zone DEFAULT now() NOT NULL,
    notes text
);


--
-- Name: routine_logs_id_seq; Type: SEQUENCE; Schema: health; Owner: -
--

CREATE SEQUENCE health.routine_logs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: routine_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: health; Owner: -
--

ALTER SEQUENCE health.routine_logs_id_seq OWNED BY health.routine_logs.id;


--
-- Name: routines; Type: TABLE; Schema: health; Owner: -
--

CREATE TABLE health.routines (
    id integer NOT NULL,
    user_id integer DEFAULT 1 NOT NULL,
    title character varying(200) NOT NULL,
    category character varying(50) NOT NULL,
    frequency character varying(50) NOT NULL,
    interval_days integer DEFAULT 1,
    days_of_week smallint[],
    notes text,
    active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: routines_id_seq; Type: SEQUENCE; Schema: health; Owner: -
--

CREATE SEQUENCE health.routines_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: routines_id_seq; Type: SEQUENCE OWNED BY; Schema: health; Owner: -
--

ALTER SEQUENCE health.routines_id_seq OWNED BY health.routines.id;


--
-- Name: template_exercises; Type: TABLE; Schema: health; Owner: -
--

CREATE TABLE health.template_exercises (
    id integer NOT NULL,
    template_id integer NOT NULL,
    exercise_id integer NOT NULL,
    order_index integer DEFAULT 0 NOT NULL,
    target_sets integer,
    target_reps character varying(20),
    target_weight numeric(6,2)
);


--
-- Name: template_exercises_id_seq; Type: SEQUENCE; Schema: health; Owner: -
--

CREATE SEQUENCE health.template_exercises_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: template_exercises_id_seq; Type: SEQUENCE OWNED BY; Schema: health; Owner: -
--

ALTER SEQUENCE health.template_exercises_id_seq OWNED BY health.template_exercises.id;


--
-- Name: user_targets; Type: TABLE; Schema: health; Owner: -
--

CREATE TABLE health.user_targets (
    id integer NOT NULL,
    user_id integer DEFAULT 1 NOT NULL,
    kcal integer,
    protein_g numeric(6,2),
    carbs_g numeric(6,2),
    fat_g numeric(6,2),
    water_ml integer DEFAULT 2500 NOT NULL,
    effective_from date DEFAULT CURRENT_DATE NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: user_targets_id_seq; Type: SEQUENCE; Schema: health; Owner: -
--

CREATE SEQUENCE health.user_targets_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: user_targets_id_seq; Type: SEQUENCE OWNED BY; Schema: health; Owner: -
--

ALTER SEQUENCE health.user_targets_id_seq OWNED BY health.user_targets.id;


--
-- Name: workout_logs; Type: TABLE; Schema: health; Owner: -
--

CREATE TABLE health.workout_logs (
    id integer NOT NULL,
    user_id integer DEFAULT 1 NOT NULL,
    template_id integer,
    name character varying(200),
    started_at timestamp with time zone DEFAULT now() NOT NULL,
    finished_at timestamp with time zone,
    notes text
);


--
-- Name: workout_logs_id_seq; Type: SEQUENCE; Schema: health; Owner: -
--

CREATE SEQUENCE health.workout_logs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: workout_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: health; Owner: -
--

ALTER SEQUENCE health.workout_logs_id_seq OWNED BY health.workout_logs.id;


--
-- Name: workout_plan_slots; Type: TABLE; Schema: health; Owner: -
--

CREATE TABLE health.workout_plan_slots (
    id integer NOT NULL,
    user_id integer DEFAULT 1 NOT NULL,
    week_start date NOT NULL,
    day_of_week smallint NOT NULL,
    template_id integer,
    label character varying(80),
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: workout_plan_slots_id_seq; Type: SEQUENCE; Schema: health; Owner: -
--

CREATE SEQUENCE health.workout_plan_slots_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: workout_plan_slots_id_seq; Type: SEQUENCE OWNED BY; Schema: health; Owner: -
--

ALTER SEQUENCE health.workout_plan_slots_id_seq OWNED BY health.workout_plan_slots.id;


--
-- Name: workout_sets; Type: TABLE; Schema: health; Owner: -
--

CREATE TABLE health.workout_sets (
    id integer NOT NULL,
    log_id integer NOT NULL,
    exercise_id integer NOT NULL,
    set_number integer NOT NULL,
    weight numeric(6,2),
    reps integer,
    rir smallint,
    volume numeric(8,2) GENERATED ALWAYS AS ((weight * (reps)::numeric)) STORED,
    logged_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: workout_sets_id_seq; Type: SEQUENCE; Schema: health; Owner: -
--

CREATE SEQUENCE health.workout_sets_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: workout_sets_id_seq; Type: SEQUENCE OWNED BY; Schema: health; Owner: -
--

ALTER SEQUENCE health.workout_sets_id_seq OWNED BY health.workout_sets.id;


--
-- Name: workout_templates; Type: TABLE; Schema: health; Owner: -
--

CREATE TABLE health.workout_templates (
    id integer NOT NULL,
    user_id integer DEFAULT 1 NOT NULL,
    name character varying(200) NOT NULL,
    notes text,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: workout_templates_id_seq; Type: SEQUENCE; Schema: health; Owner: -
--

CREATE SEQUENCE health.workout_templates_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: workout_templates_id_seq; Type: SEQUENCE OWNED BY; Schema: health; Owner: -
--

ALTER SEQUENCE health.workout_templates_id_seq OWNED BY health.workout_templates.id;


--
-- Name: workouts; Type: TABLE; Schema: health; Owner: -
--

CREATE TABLE health.workouts (
    id integer NOT NULL,
    user_id integer DEFAULT 1 NOT NULL,
    date date NOT NULL,
    workout_type text NOT NULL,
    duration_mins integer,
    distance_km numeric(8,2),
    calories integer,
    heart_rate_avg integer,
    notes text,
    source text,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: workouts_id_seq; Type: SEQUENCE; Schema: health; Owner: -
--

CREATE SEQUENCE health.workouts_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: workouts_id_seq; Type: SEQUENCE OWNED BY; Schema: health; Owner: -
--

ALTER SEQUENCE health.workouts_id_seq OWNED BY health.workouts.id;


--
-- Name: biomarker_dictionary id; Type: DEFAULT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.biomarker_dictionary ALTER COLUMN id SET DEFAULT nextval('health.biomarker_dictionary_id_seq'::regclass);


--
-- Name: biomarker_results id; Type: DEFAULT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.biomarker_results ALTER COLUMN id SET DEFAULT nextval('health.biomarker_results_id_seq'::regclass);


--
-- Name: blood_test_events id; Type: DEFAULT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.blood_test_events ALTER COLUMN id SET DEFAULT nextval('health.blood_test_events_id_seq'::regclass);


--
-- Name: checkins id; Type: DEFAULT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.checkins ALTER COLUMN id SET DEFAULT nextval('health.checkins_id_seq'::regclass);


--
-- Name: exercises id; Type: DEFAULT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.exercises ALTER COLUMN id SET DEFAULT nextval('health.exercises_id_seq'::regclass);


--
-- Name: goals id; Type: DEFAULT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.goals ALTER COLUMN id SET DEFAULT nextval('health.goals_id_seq'::regclass);


--
-- Name: ingredients id; Type: DEFAULT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.ingredients ALTER COLUMN id SET DEFAULT nextval('health.ingredients_id_seq'::regclass);


--
-- Name: meal_logs id; Type: DEFAULT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.meal_logs ALTER COLUMN id SET DEFAULT nextval('health.meal_logs_id_seq'::regclass);


--
-- Name: meal_plan_entries id; Type: DEFAULT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.meal_plan_entries ALTER COLUMN id SET DEFAULT nextval('health.meal_plan_entries_id_seq'::regclass);


--
-- Name: meal_plans id; Type: DEFAULT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.meal_plans ALTER COLUMN id SET DEFAULT nextval('health.meal_plans_id_seq'::regclass);


--
-- Name: mesocycles id; Type: DEFAULT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.mesocycles ALTER COLUMN id SET DEFAULT nextval('health.mesocycles_id_seq'::regclass);


--
-- Name: metrics id; Type: DEFAULT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.metrics ALTER COLUMN id SET DEFAULT nextval('health.metrics_id_seq'::regclass);


--
-- Name: oauth_tokens id; Type: DEFAULT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.oauth_tokens ALTER COLUMN id SET DEFAULT nextval('health.oauth_tokens_id_seq'::regclass);


--
-- Name: progress_photos id; Type: DEFAULT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.progress_photos ALTER COLUMN id SET DEFAULT nextval('health.progress_photos_id_seq'::regclass);


--
-- Name: recipe_ingredients id; Type: DEFAULT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.recipe_ingredients ALTER COLUMN id SET DEFAULT nextval('health.recipe_ingredients_id_seq'::regclass);


--
-- Name: recipes id; Type: DEFAULT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.recipes ALTER COLUMN id SET DEFAULT nextval('health.recipes_id_seq'::regclass);


--
-- Name: routine_logs id; Type: DEFAULT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.routine_logs ALTER COLUMN id SET DEFAULT nextval('health.routine_logs_id_seq'::regclass);


--
-- Name: routines id; Type: DEFAULT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.routines ALTER COLUMN id SET DEFAULT nextval('health.routines_id_seq'::regclass);


--
-- Name: template_exercises id; Type: DEFAULT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.template_exercises ALTER COLUMN id SET DEFAULT nextval('health.template_exercises_id_seq'::regclass);


--
-- Name: user_targets id; Type: DEFAULT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.user_targets ALTER COLUMN id SET DEFAULT nextval('health.user_targets_id_seq'::regclass);


--
-- Name: workout_logs id; Type: DEFAULT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.workout_logs ALTER COLUMN id SET DEFAULT nextval('health.workout_logs_id_seq'::regclass);


--
-- Name: workout_plan_slots id; Type: DEFAULT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.workout_plan_slots ALTER COLUMN id SET DEFAULT nextval('health.workout_plan_slots_id_seq'::regclass);


--
-- Name: workout_sets id; Type: DEFAULT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.workout_sets ALTER COLUMN id SET DEFAULT nextval('health.workout_sets_id_seq'::regclass);


--
-- Name: workout_templates id; Type: DEFAULT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.workout_templates ALTER COLUMN id SET DEFAULT nextval('health.workout_templates_id_seq'::regclass);


--
-- Name: workouts id; Type: DEFAULT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.workouts ALTER COLUMN id SET DEFAULT nextval('health.workouts_id_seq'::regclass);


--
-- Data for Name: biomarker_dictionary; Type: TABLE DATA; Schema: health; Owner: -
--

COPY health.biomarker_dictionary (id, name, unit, range_min, range_max, category, notes, created_at) FROM stdin;
1	Vitamin D (25-OH)	nmol/L	75.0000	200.0000	Vitamins	\N	2026-05-03 15:17:32.048402+00
2	Free Testosterone	pmol/L	174.0000	729.0000	Hormones	\N	2026-05-03 15:17:32.048402+00
3	Total Testosterone	nmol/L	8.6400	29.0000	Hormones	\N	2026-05-03 15:17:32.048402+00
4	SHBG	nmol/L	18.3000	54.1000	Hormones	\N	2026-05-03 15:17:32.048402+00
5	Ferritin	µg/L	30.0000	400.0000	Iron	\N	2026-05-03 15:17:32.048402+00
6	Serum Iron	µmol/L	11.0000	30.0000	Iron	\N	2026-05-03 15:17:32.048402+00
7	TSH	mIU/L	0.2700	4.2000	Thyroid	\N	2026-05-03 15:17:32.048402+00
8	Free T4	pmol/L	12.0000	22.0000	Thyroid	\N	2026-05-03 15:17:32.048402+00
9	HbA1c	%	4.0000	5.6000	Glucose	\N	2026-05-03 15:17:32.048402+00
10	Fasting Glucose	mmol/L	3.9000	5.6000	Glucose	\N	2026-05-03 15:17:32.048402+00
11	Total Cholesterol	mmol/L	0.0000	5.2000	Lipids	\N	2026-05-03 15:17:32.048402+00
12	LDL Cholesterol	mmol/L	0.0000	3.0000	Lipids	\N	2026-05-03 15:17:32.048402+00
13	HDL Cholesterol	mmol/L	1.0000	99.0000	Lipids	\N	2026-05-03 15:17:32.048402+00
14	Triglycerides	mmol/L	0.0000	1.7000	Lipids	\N	2026-05-03 15:17:32.048402+00
15	CRP (hsCRP)	mg/L	0.0000	1.0000	Inflammation	\N	2026-05-03 15:17:32.048402+00
16	Creatinine	µmol/L	62.0000	115.0000	Kidney	\N	2026-05-03 15:17:32.048402+00
17	eGFR	mL/min	90.0000	999.0000	Kidney	\N	2026-05-03 15:17:32.048402+00
18	ALT	U/L	7.0000	56.0000	Liver	\N	2026-05-03 15:17:32.048402+00
19	AST	U/L	10.0000	40.0000	Liver	\N	2026-05-03 15:17:32.048402+00
20	Haemoglobin	g/dL	13.5000	17.5000	Haematology	\N	2026-05-03 15:17:32.048402+00
21	Cortisol (AM)	nmol/L	140.0000	700.0000	Hormones	\N	2026-05-03 15:17:32.048402+00
22	IGF-1	nmol/L	11.0000	36.0000	Hormones	\N	2026-05-03 15:17:32.048402+00
44	Insulin-like Growth Factor 1 (IGF-1)	nmol/L	11.0000	36.0000	Hormones	\N	2026-05-03 15:22:17.094397+00
\.


--
-- Data for Name: biomarker_results; Type: TABLE DATA; Schema: health; Owner: -
--

COPY health.biomarker_results (id, event_id, biomarker_id, value, created_at) FROM stdin;
\.


--
-- Data for Name: blood_test_events; Type: TABLE DATA; Schema: health; Owner: -
--

COPY health.blood_test_events (id, user_id, test_date, lab_name, notes, created_at) FROM stdin;
\.


--
-- Data for Name: checkins; Type: TABLE DATA; Schema: health; Owner: -
--

COPY health.checkins (id, user_id, date, notes, created_at) FROM stdin;
\.


--
-- Data for Name: exercises; Type: TABLE DATA; Schema: health; Owner: -
--

COPY health.exercises (id, name, muscle_group, equipment, notes, created_at) FROM stdin;
1	Bench Press	Chest	Barbell	\N	2026-05-03 13:50:00.115938+00
2	Barbell Squat	Legs	Barbell	Ass to grass	2026-05-03 20:06:53.181139+00
3	Bench Press	Chest	Barbell	Touch the chest	2026-05-03 20:06:53.181139+00
4	Deadlift	Back	Barbell	Keep back straight	2026-05-03 20:06:53.181139+00
5	Pull-up	Back	Bodyweight	Full range of motion	2026-05-03 20:06:53.181139+00
6	Overhead Press	Shoulders	Barbell	Strict press	2026-05-03 20:06:53.181139+00
7	Dumbbell Curl	Biceps	Dumbbell	Control the eccentric	2026-05-03 20:06:53.181139+00
8	Running (Treadmill)	Cardio	Machine	Zone 2 cardio	2026-05-03 20:06:53.181139+00
9	Cycling	Cardio	Machine	Interval training	2026-05-03 20:06:53.181139+00
10	Barbell Squat	Legs	Barbell	Ass to grass	2026-05-03 20:13:22.973771+00
11	Bench Press	Chest	Barbell	Touch the chest	2026-05-03 20:13:22.973771+00
12	Deadlift	Back	Barbell	Keep back straight	2026-05-03 20:13:22.973771+00
13	Pull-up	Back	Bodyweight	Full range of motion	2026-05-03 20:13:22.973771+00
14	Overhead Press	Shoulders	Barbell	Strict press	2026-05-03 20:13:22.973771+00
15	Dumbbell Curl	Biceps	Dumbbell	Control the eccentric	2026-05-03 20:13:22.973771+00
16	Running (Treadmill)	Cardio	Machine	Zone 2 cardio	2026-05-03 20:13:22.973771+00
17	Cycling	Cardio	Machine	Interval training	2026-05-03 20:13:22.973771+00
\.


--
-- Data for Name: goals; Type: TABLE DATA; Schema: health; Owner: -
--

COPY health.goals (id, user_id, title, category, target, deadline, status, notes, created_at) FROM stdin;
\.


--
-- Data for Name: ingredients; Type: TABLE DATA; Schema: health; Owner: -
--

COPY health.ingredients (id, name, barcode, brand, serving_size_g, kcal, protein_g, carbs_g, fat_g, fibre_g, source, created_at) FROM stdin;
1	Oats	\N	\N	100.00	370.00	13.00	67.00	7.00	\N	manual	2026-05-03 13:50:00.134831+00
2	Coca-Cola	5449000000996	Coca-Cola	330.00	42.00	0.00	10.60	0.00	\N	openfoodfacts	2026-05-03 13:52:03.02327+00
3	Chicken Breast (Raw)	\N	Generic	100.00	165.00	31.00	0.00	3.60	0.00	manual	2026-05-03 20:06:53.181139+00
4	White Rice (Uncooked)	\N	Generic	100.00	365.00	7.00	80.00	0.70	1.30	manual	2026-05-03 20:06:53.181139+00
5	Broccoli	\N	Generic	100.00	34.00	2.80	6.60	0.40	2.60	manual	2026-05-03 20:06:53.181139+00
6	Large Egg	\N	Generic	50.00	72.00	6.00	0.40	4.80	0.00	manual	2026-05-03 20:06:53.181139+00
7	Rolled Oats	\N	Quaker	100.00	379.00	13.00	68.00	6.50	10.00	manual	2026-05-03 20:06:53.181139+00
8	Whey Protein Isolate	\N	Optimum Nutrition	30.00	120.00	24.00	3.00	1.00	0.00	manual	2026-05-03 20:06:53.181139+00
9	Olive Oil	\N	Generic	15.00	119.00	0.00	0.00	13.50	0.00	manual	2026-05-03 20:06:53.181139+00
10	Avocado	\N	Generic	100.00	160.00	2.00	8.50	14.70	6.70	manual	2026-05-03 20:06:53.181139+00
11	Chicken Breast (Raw)	\N	Generic	100.00	165.00	31.00	0.00	3.60	0.00	manual	2026-05-03 20:13:22.973771+00
12	White Rice (Uncooked)	\N	Generic	100.00	365.00	7.00	80.00	0.70	1.30	manual	2026-05-03 20:13:22.973771+00
13	Broccoli	\N	Generic	100.00	34.00	2.80	6.60	0.40	2.60	manual	2026-05-03 20:13:22.973771+00
14	Large Egg	\N	Generic	50.00	72.00	6.00	0.40	4.80	0.00	manual	2026-05-03 20:13:22.973771+00
15	Rolled Oats	\N	Quaker	100.00	379.00	13.00	68.00	6.50	10.00	manual	2026-05-03 20:13:22.973771+00
16	Whey Protein Isolate	\N	Optimum Nutrition	30.00	120.00	24.00	3.00	1.00	0.00	manual	2026-05-03 20:13:22.973771+00
17	Olive Oil	\N	Generic	15.00	119.00	0.00	0.00	13.50	0.00	manual	2026-05-03 20:13:22.973771+00
18	Avocado	\N	Generic	100.00	160.00	2.00	8.50	14.70	6.70	manual	2026-05-03 20:13:22.973771+00
\.


--
-- Data for Name: meal_logs; Type: TABLE DATA; Schema: health; Owner: -
--

COPY health.meal_logs (id, user_id, recipe_id, meal_name, meal_type, consumed_at) FROM stdin;
1	1	\N	Oats + banana	breakfast	2026-05-03 14:03:20.33269+00
\.


--
-- Data for Name: meal_plan_entries; Type: TABLE DATA; Schema: health; Owner: -
--

COPY health.meal_plan_entries (id, plan_id, day_of_week, meal_type, recipe_id, custom_name, servings, kcal, protein_g, carbs_g, fat_g, created_at) FROM stdin;
1	1	0	breakfast	1	\N	1.00	296	10.40	53.60	5.60	2026-05-03 15:35:15.941613+00
3	1	1	breakfast	6	\N	1.00	339	17.60	55.30	5.50	2026-05-03 20:28:38.926343+00
6	1	0	lunch	4	\N	1.00	268	11.00	9.10	21.90	2026-05-03 20:28:55.892491+00
7	1	0	snack	2	\N	1.00	764	73.20	89.90	10.50	2026-05-03 20:29:05.063379+00
8	1	0	dinner	5	\N	1.00	764	73.20	89.90	10.50	2026-05-03 20:29:57.307232+00
\.


--
-- Data for Name: meal_plans; Type: TABLE DATA; Schema: health; Owner: -
--

COPY health.meal_plans (id, user_id, name, week_start, notes, created_at) FROM stdin;
1	1	My Meal Plan	2026-04-26	\N	2026-05-03 15:35:02.335673+00
11	1	My Meal Plan	2026-05-17	\N	2026-05-03 20:29:47.907845+00
13	1	My Meal Plan	2026-05-03	\N	2026-05-04 17:47:33.317142+00
\.


--
-- Data for Name: mesocycles; Type: TABLE DATA; Schema: health; Owner: -
--

COPY health.mesocycles (id, user_id, name, start_date, end_date, objective, notes, created_at) FROM stdin;
\.


--
-- Data for Name: metrics; Type: TABLE DATA; Schema: health; Owner: -
--

COPY health.metrics (id, user_id, metric_type, value, unit, note, created_at) FROM stdin;
1	1	water_ml	500.00	ml	\N	2026-05-03 14:03:20.352997+00
2	1	water_ml	330.00	ml	\N	2026-05-03 14:03:20.362617+00
3	1	water_ml	250.00	ml	\N	2026-05-03 14:07:06.528242+00
4	1	water_ml	250.00	ml	\N	2026-05-03 14:07:11.235491+00
5	1	water_ml	330.00	ml	\N	2026-05-03 14:07:13.567978+00
6	1	water_ml	750.00	ml	\N	2026-05-03 14:07:15.435017+00
7	1	water_ml	750.00	ml	\N	2026-05-03 14:07:16.041852+00
8	1	water_ml	500.00	ml	\N	2026-05-03 15:34:07.123454+00
9	1	steps	412.00	count	fitbit_backfill	2026-05-03 00:00:00+00
10	1	steps	2051.00	count	fitbit_backfill	2026-05-02 00:00:00+00
11	1	steps	6591.00	count	fitbit_backfill	2026-05-01 00:00:00+00
12	1	steps	3419.00	count	fitbit_backfill	2026-04-30 00:00:00+00
13	1	steps	5621.00	count	fitbit_backfill	2026-04-29 00:00:00+00
14	1	steps	3856.00	count	fitbit_backfill	2026-04-28 00:00:00+00
15	1	steps	3981.00	count	fitbit_backfill	2026-04-27 00:00:00+00
16	1	steps	1494.00	count	fitbit_backfill	2026-04-26 00:00:00+00
17	1	steps	5482.00	count	fitbit_backfill	2026-04-25 00:00:00+00
18	1	steps	3751.00	count	fitbit_backfill	2026-04-24 00:00:00+00
19	1	steps	4004.00	count	fitbit_backfill	2026-04-23 00:00:00+00
20	1	steps	3178.00	count	fitbit_backfill	2026-04-22 00:00:00+00
21	1	steps	4865.00	count	fitbit_backfill	2026-04-21 00:00:00+00
22	1	steps	4339.00	count	fitbit_backfill	2026-04-20 00:00:00+00
23	1	steps	2521.00	count	fitbit_backfill	2026-04-19 00:00:00+00
24	1	steps	3436.00	count	fitbit_backfill	2026-04-18 00:00:00+00
25	1	steps	5155.00	count	fitbit_backfill	2026-04-17 00:00:00+00
26	1	steps	10856.00	count	fitbit_backfill	2026-04-16 00:00:00+00
27	1	sleep_hrs	6.57	hours	fitbit_backfill	2026-04-15 00:00:00+00
28	1	resting_hr	48.00	bpm	fitbit_backfill	2026-04-15 00:00:00+00
29	1	steps	8740.00	count	fitbit_backfill	2026-04-15 00:00:00+00
30	1	sleep_hrs	1.88	hours	fitbit_backfill	2026-04-14 00:00:00+00
31	1	resting_hr	48.00	bpm	fitbit_backfill	2026-04-14 00:00:00+00
32	1	steps	8449.00	count	fitbit_backfill	2026-04-14 00:00:00+00
33	1	sleep_hrs	6.47	hours	fitbit_backfill	2026-04-13 00:00:00+00
34	1	resting_hr	47.00	bpm	fitbit_backfill	2026-04-13 00:00:00+00
35	1	steps	3155.00	count	fitbit_backfill	2026-04-13 00:00:00+00
36	1	resting_hr	48.00	bpm	fitbit_backfill	2026-04-12 00:00:00+00
37	1	steps	1118.00	count	fitbit_backfill	2026-04-12 00:00:00+00
38	1	steps	1192.00	count	fitbit_backfill	2026-04-11 00:00:00+00
39	1	steps	2890.00	count	fitbit_backfill	2026-04-10 00:00:00+00
40	1	steps	6806.00	count	fitbit_backfill	2026-04-09 00:00:00+00
41	1	sleep_hrs	5.48	hours	fitbit_backfill	2026-04-08 00:00:00+00
42	1	resting_hr	47.00	bpm	fitbit_backfill	2026-04-08 00:00:00+00
43	1	steps	8439.00	count	fitbit_backfill	2026-04-08 00:00:00+00
44	1	sleep_hrs	5.65	hours	fitbit_backfill	2026-04-07 00:00:00+00
45	1	resting_hr	48.00	bpm	fitbit_backfill	2026-04-07 00:00:00+00
46	1	steps	3312.00	count	fitbit_backfill	2026-04-07 00:00:00+00
47	1	resting_hr	51.00	bpm	fitbit_backfill	2026-04-06 00:00:00+00
48	1	steps	2139.00	count	fitbit_backfill	2026-04-06 00:00:00+00
49	1	sleep_hrs	10.97	hours	fitbit_backfill	2026-04-05 00:00:00+00
50	1	resting_hr	51.00	bpm	fitbit_backfill	2026-04-05 00:00:00+00
51	1	steps	2324.00	count	fitbit_backfill	2026-04-05 00:00:00+00
52	1	sleep_hrs	0.98	hours	fitbit_backfill	2026-04-04 00:00:00+00
53	1	resting_hr	52.00	bpm	fitbit_backfill	2026-04-04 00:00:00+00
54	1	steps	4509.00	count	fitbit_backfill	2026-04-04 00:00:00+00
55	1	sleep_hrs	8.83	hours	fitbit_backfill	2024-05-10 00:00:00+00
56	1	resting_hr	70.00	bpm	fitbit_backfill	2024-05-10 00:00:00+00
57	1	steps	5639.00	count	fitbit_backfill	2024-05-10 00:00:00+00
58	1	sleep_hrs	8.05	hours	fitbit_backfill	2024-05-11 00:00:00+00
59	1	resting_hr	65.00	bpm	fitbit_backfill	2024-05-11 00:00:00+00
60	1	steps	1543.00	count	fitbit_backfill	2024-05-11 00:00:00+00
61	1	sleep_hrs	8.05	hours	fitbit_backfill	2024-05-11 00:00:00+00
62	1	resting_hr	65.00	bpm	fitbit_backfill	2024-05-11 00:00:00+00
63	1	steps	1543.00	count	fitbit_backfill	2024-05-11 00:00:00+00
64	1	sleep_hrs	10.33	hours	fitbit_backfill	2024-05-12 00:00:00+00
65	1	resting_hr	61.00	bpm	fitbit_backfill	2024-05-12 00:00:00+00
66	1	steps	6424.00	count	fitbit_backfill	2024-05-12 00:00:00+00
67	1	sleep_hrs	9.40	hours	fitbit_backfill	2024-05-13 00:00:00+00
68	1	resting_hr	58.00	bpm	fitbit_backfill	2024-05-13 00:00:00+00
69	1	steps	4384.00	count	fitbit_backfill	2024-05-13 00:00:00+00
70	1	sleep_hrs	6.87	hours	fitbit_backfill	2024-05-14 00:00:00+00
71	1	resting_hr	56.00	bpm	fitbit_backfill	2024-05-14 00:00:00+00
72	1	steps	5381.00	count	fitbit_backfill	2024-05-14 00:00:00+00
73	1	sleep_hrs	8.17	hours	fitbit_backfill	2024-05-15 00:00:00+00
74	1	resting_hr	55.00	bpm	fitbit_backfill	2024-05-15 00:00:00+00
75	1	steps	4482.00	count	fitbit_backfill	2024-05-15 00:00:00+00
76	1	sleep_hrs	8.13	hours	fitbit_backfill	2024-05-16 00:00:00+00
77	1	resting_hr	57.00	bpm	fitbit_backfill	2024-05-16 00:00:00+00
78	1	steps	4879.00	count	fitbit_backfill	2024-05-16 00:00:00+00
79	1	sleep_hrs	6.73	hours	fitbit_backfill	2024-05-17 00:00:00+00
80	1	resting_hr	58.00	bpm	fitbit_backfill	2024-05-17 00:00:00+00
81	1	steps	4816.00	count	fitbit_backfill	2024-05-17 00:00:00+00
82	1	sleep_hrs	8.73	hours	fitbit_backfill	2024-05-18 00:00:00+00
83	1	resting_hr	58.00	bpm	fitbit_backfill	2024-05-18 00:00:00+00
84	1	steps	1445.00	count	fitbit_backfill	2024-05-18 00:00:00+00
85	1	sleep_hrs	11.92	hours	fitbit_backfill	2024-05-19 00:00:00+00
86	1	resting_hr	59.00	bpm	fitbit_backfill	2024-05-19 00:00:00+00
87	1	steps	3974.00	count	fitbit_backfill	2024-05-19 00:00:00+00
88	1	sleep_hrs	8.03	hours	fitbit_backfill	2024-05-20 00:00:00+00
89	1	resting_hr	57.00	bpm	fitbit_backfill	2024-05-20 00:00:00+00
90	1	steps	9079.00	count	fitbit_backfill	2024-05-20 00:00:00+00
91	1	sleep_hrs	9.13	hours	fitbit_backfill	2024-05-21 00:00:00+00
92	1	resting_hr	56.00	bpm	fitbit_backfill	2024-05-21 00:00:00+00
93	1	steps	5337.00	count	fitbit_backfill	2024-05-21 00:00:00+00
94	1	sleep_hrs	7.87	hours	fitbit_backfill	2024-05-22 00:00:00+00
95	1	resting_hr	56.00	bpm	fitbit_backfill	2024-05-22 00:00:00+00
96	1	steps	5157.00	count	fitbit_backfill	2024-05-22 00:00:00+00
97	1	body_fat	2.00	%	apple_health_import	2023-06-06 23:00:00+00
98	1	cycling_distance	1.39	km	apple_health_import	2022-07-25 23:00:00+00
99	1	cycling_distance	2.17	km	apple_health_import	2022-07-28 23:00:00+00
100	1	cycling_distance	5.10	km	apple_health_import	2022-07-30 23:00:00+00
101	1	cycling_distance	2.45	km	apple_health_import	2022-07-31 23:00:00+00
102	1	cycling_distance	8.24	km	apple_health_import	2022-08-01 23:00:00+00
103	1	cycling_distance	1.29	km	apple_health_import	2022-08-03 23:00:00+00
104	1	cycling_distance	1.46	km	apple_health_import	2022-08-04 23:00:00+00
105	1	cycling_distance	5.98	km	apple_health_import	2022-08-05 23:00:00+00
106	1	cycling_distance	1.31	km	apple_health_import	2022-08-07 23:00:00+00
107	1	cycling_distance	1.28	km	apple_health_import	2022-08-11 23:00:00+00
108	1	cycling_distance	1.05	km	apple_health_import	2022-08-14 23:00:00+00
109	1	cycling_distance	2.39	km	apple_health_import	2022-08-15 23:00:00+00
110	1	cycling_distance	1.20	km	apple_health_import	2022-08-19 23:00:00+00
111	1	cycling_distance	1.14	km	apple_health_import	2022-08-30 23:00:00+00
112	1	cycling_distance	1.22	km	apple_health_import	2022-09-21 23:00:00+00
113	1	cycling_distance	1.97	km	apple_health_import	2022-09-22 23:00:00+00
114	1	cycling_distance	2.93	km	apple_health_import	2023-06-04 23:00:00+00
115	1	cycling_distance	0.00	km	apple_health_import	2023-06-05 23:00:00+00
116	1	cycling_distance	1.46	km	apple_health_import	2023-06-06 23:00:00+00
117	1	cycling_distance	3.61	km	apple_health_import	2023-06-07 23:00:00+00
118	1	cycling_distance	1.21	km	apple_health_import	2023-06-08 23:00:00+00
119	1	cycling_distance	2.38	km	apple_health_import	2023-06-11 23:00:00+00
120	1	cycling_distance	1.07	km	apple_health_import	2023-06-12 23:00:00+00
121	1	cycling_distance	2.92	km	apple_health_import	2023-06-15 23:00:00+00
122	1	cycling_distance	5.35	km	apple_health_import	2023-06-16 23:00:00+00
123	1	cycling_distance	0.89	km	apple_health_import	2023-06-18 23:00:00+00
124	1	cycling_distance	9.29	km	apple_health_import	2023-06-19 23:00:00+00
125	1	cycling_distance	11.27	km	apple_health_import	2023-06-20 23:00:00+00
126	1	cycling_distance	8.53	km	apple_health_import	2023-06-21 23:00:00+00
127	1	cycling_distance	0.82	km	apple_health_import	2023-06-22 23:00:00+00
128	1	cycling_distance	2.03	km	apple_health_import	2023-06-25 23:00:00+00
129	1	cycling_distance	2.78	km	apple_health_import	2023-06-26 23:00:00+00
130	1	cycling_distance	3.42	km	apple_health_import	2023-06-27 23:00:00+00
131	1	cycling_distance	3.28	km	apple_health_import	2023-06-28 23:00:00+00
132	1	cycling_distance	2.56	km	apple_health_import	2023-06-29 23:00:00+00
133	1	cycling_distance	1.30	km	apple_health_import	2023-07-03 23:00:00+00
134	1	cycling_distance	1.33	km	apple_health_import	2023-07-04 23:00:00+00
135	1	cycling_distance	4.51	km	apple_health_import	2023-07-24 23:00:00+00
136	1	cycling_distance	1.33	km	apple_health_import	2023-07-27 23:00:00+00
137	1	cycling_distance	7.71	km	apple_health_import	2023-08-01 23:00:00+00
138	1	cycling_distance	1.26	km	apple_health_import	2023-08-06 23:00:00+00
139	1	cycling_distance	73.07	km	apple_health_import	2023-08-07 23:00:00+00
140	1	cycling_distance	6.99	km	apple_health_import	2023-08-08 23:00:00+00
141	1	cycling_distance	1.12	km	apple_health_import	2023-08-09 23:00:00+00
142	1	cycling_distance	1.39	km	apple_health_import	2023-08-16 23:00:00+00
143	1	cycling_distance	2.62	km	apple_health_import	2023-08-17 23:00:00+00
144	1	cycling_distance	2.91	km	apple_health_import	2023-08-18 23:00:00+00
145	1	cycling_distance	2.53	km	apple_health_import	2023-08-20 23:00:00+00
146	1	cycling_distance	3.11	km	apple_health_import	2023-08-21 23:00:00+00
147	1	cycling_distance	2.87	km	apple_health_import	2023-08-22 23:00:00+00
148	1	cycling_distance	2.49	km	apple_health_import	2023-08-23 23:00:00+00
149	1	cycling_distance	2.42	km	apple_health_import	2023-08-24 23:00:00+00
150	1	cycling_distance	0.91	km	apple_health_import	2023-08-27 23:00:00+00
151	1	cycling_distance	1.76	km	apple_health_import	2023-08-28 23:00:00+00
152	1	cycling_distance	3.58	km	apple_health_import	2023-08-29 23:00:00+00
153	1	cycling_distance	4.62	km	apple_health_import	2023-08-30 23:00:00+00
154	1	cycling_distance	10.25	km	apple_health_import	2023-09-01 23:00:00+00
155	1	cycling_distance	2.45	km	apple_health_import	2023-09-03 23:00:00+00
156	1	cycling_distance	10.13	km	apple_health_import	2023-09-05 23:00:00+00
157	1	cycling_distance	6.01	km	apple_health_import	2023-09-06 23:00:00+00
158	1	cycling_distance	2.58	km	apple_health_import	2023-09-07 23:00:00+00
159	1	cycling_distance	2.27	km	apple_health_import	2023-09-10 23:00:00+00
160	1	cycling_distance	1.70	km	apple_health_import	2023-09-11 23:00:00+00
161	1	cycling_distance	4.04	km	apple_health_import	2023-09-12 23:00:00+00
162	1	cycling_distance	1.22	km	apple_health_import	2023-09-13 23:00:00+00
163	1	cycling_distance	6.78	km	apple_health_import	2023-09-17 23:00:00+00
164	1	cycling_distance	7.95	km	apple_health_import	2023-09-19 23:00:00+00
165	1	cycling_distance	2.09	km	apple_health_import	2023-09-20 23:00:00+00
166	1	cycling_distance	4.61	km	apple_health_import	2023-09-24 23:00:00+00
167	1	cycling_distance	2.10	km	apple_health_import	2023-09-25 23:00:00+00
168	1	cycling_distance	2.09	km	apple_health_import	2023-09-26 23:00:00+00
169	1	cycling_distance	4.58	km	apple_health_import	2023-10-01 23:00:00+00
170	1	cycling_distance	2.57	km	apple_health_import	2023-10-10 23:00:00+00
171	1	cycling_distance	2.42	km	apple_health_import	2023-10-11 23:00:00+00
172	1	cycling_distance	2.08	km	apple_health_import	2023-10-15 23:00:00+00
173	1	cycling_distance	2.18	km	apple_health_import	2023-10-16 23:00:00+00
174	1	cycling_distance	3.95	km	apple_health_import	2023-10-17 23:00:00+00
175	1	cycling_distance	10.39	km	apple_health_import	2023-10-23 23:00:00+00
176	1	cycling_distance	1.61	km	apple_health_import	2023-10-24 23:00:00+00
177	1	cycling_distance	2.73	km	apple_health_import	2023-11-07 00:00:00+00
178	1	cycling_distance	3.20	km	apple_health_import	2023-11-12 00:00:00+00
179	1	cycling_distance	4.72	km	apple_health_import	2023-11-18 00:00:00+00
180	1	cycling_distance	2.91	km	apple_health_import	2023-11-19 00:00:00+00
181	1	cycling_distance	7.79	km	apple_health_import	2023-11-21 00:00:00+00
182	1	cycling_distance	2.56	km	apple_health_import	2023-11-24 00:00:00+00
183	1	cycling_distance	5.60	km	apple_health_import	2023-11-29 00:00:00+00
184	1	cycling_distance	8.84	km	apple_health_import	2023-12-04 00:00:00+00
185	1	cycling_distance	5.44	km	apple_health_import	2023-12-05 00:00:00+00
186	1	cycling_distance	9.24	km	apple_health_import	2023-12-06 00:00:00+00
187	1	cycling_distance	7.45	km	apple_health_import	2023-12-12 00:00:00+00
188	1	cycling_distance	6.66	km	apple_health_import	2023-12-14 00:00:00+00
189	1	cycling_distance	1.62	km	apple_health_import	2023-12-15 00:00:00+00
190	1	cycling_distance	0.97	km	apple_health_import	2023-12-16 00:00:00+00
191	1	cycling_distance	2.68	km	apple_health_import	2023-12-18 00:00:00+00
192	1	cycling_distance	6.11	km	apple_health_import	2023-12-22 00:00:00+00
193	1	cycling_distance	1.43	km	apple_health_import	2023-12-23 00:00:00+00
194	1	cycling_distance	30.85	km	apple_health_import	2023-12-25 00:00:00+00
195	1	cycling_distance	14.06	km	apple_health_import	2023-12-26 00:00:00+00
196	1	cycling_distance	3.05	km	apple_health_import	2023-12-27 00:00:00+00
197	1	cycling_distance	1.27	km	apple_health_import	2023-12-30 00:00:00+00
198	1	cycling_distance	5.33	km	apple_health_import	2024-01-05 00:00:00+00
199	1	cycling_distance	3.08	km	apple_health_import	2024-01-06 00:00:00+00
200	1	cycling_distance	4.93	km	apple_health_import	2024-01-08 00:00:00+00
201	1	cycling_distance	2.77	km	apple_health_import	2024-01-09 00:00:00+00
202	1	basal_energy	2991.34	kJ	apple_health_import	2022-07-19 23:00:00+00
203	1	basal_energy	7070.86	kJ	apple_health_import	2022-07-20 23:00:00+00
204	1	basal_energy	6978.65	kJ	apple_health_import	2022-07-21 23:00:00+00
205	1	basal_energy	7134.43	kJ	apple_health_import	2022-07-22 23:00:00+00
206	1	basal_energy	7162.61	kJ	apple_health_import	2022-07-23 23:00:00+00
207	1	basal_energy	2070.37	kJ	apple_health_import	2022-07-24 23:00:00+00
208	1	basal_energy	3011.78	kJ	apple_health_import	2022-07-25 23:00:00+00
209	1	basal_energy	7100.19	kJ	apple_health_import	2022-07-26 23:00:00+00
210	1	basal_energy	1564.25	kJ	apple_health_import	2022-07-27 23:00:00+00
211	1	basal_energy	3397.63	kJ	apple_health_import	2022-07-28 23:00:00+00
212	1	basal_energy	7164.74	kJ	apple_health_import	2022-07-29 23:00:00+00
213	1	basal_energy	7337.99	kJ	apple_health_import	2022-07-30 23:00:00+00
214	1	basal_energy	7659.42	kJ	apple_health_import	2022-07-31 23:00:00+00
215	1	basal_energy	7776.36	kJ	apple_health_import	2022-08-01 23:00:00+00
216	1	basal_energy	7135.65	kJ	apple_health_import	2022-08-02 23:00:00+00
217	1	basal_energy	7202.83	kJ	apple_health_import	2022-08-03 23:00:00+00
218	1	basal_energy	4078.21	kJ	apple_health_import	2022-08-04 23:00:00+00
219	1	basal_energy	2799.29	kJ	apple_health_import	2022-08-05 23:00:00+00
220	1	basal_energy	7357.14	kJ	apple_health_import	2022-08-06 23:00:00+00
221	1	basal_energy	7136.41	kJ	apple_health_import	2022-08-07 23:00:00+00
222	1	basal_energy	7088.54	kJ	apple_health_import	2022-08-08 23:00:00+00
223	1	basal_energy	1972.39	kJ	apple_health_import	2022-08-09 23:00:00+00
224	1	basal_energy	6584.82	kJ	apple_health_import	2022-08-10 23:00:00+00
225	1	basal_energy	7432.10	kJ	apple_health_import	2022-08-11 23:00:00+00
226	1	basal_energy	7046.83	kJ	apple_health_import	2022-08-12 23:00:00+00
227	1	basal_energy	7225.64	kJ	apple_health_import	2022-08-13 23:00:00+00
228	1	basal_energy	7242.65	kJ	apple_health_import	2022-08-14 23:00:00+00
229	1	basal_energy	4312.95	kJ	apple_health_import	2022-08-15 23:00:00+00
230	1	basal_energy	5104.02	kJ	apple_health_import	2022-08-17 23:00:00+00
231	1	basal_energy	7096.04	kJ	apple_health_import	2022-08-18 23:00:00+00
232	1	basal_energy	6092.80	kJ	apple_health_import	2022-08-19 23:00:00+00
233	1	basal_energy	3101.98	kJ	apple_health_import	2022-08-24 23:00:00+00
234	1	basal_energy	7464.62	kJ	apple_health_import	2022-08-25 23:00:00+00
235	1	basal_energy	2172.47	kJ	apple_health_import	2022-08-26 23:00:00+00
236	1	basal_energy	160.27	kJ	apple_health_import	2022-08-28 23:00:00+00
237	1	basal_energy	7551.19	kJ	apple_health_import	2022-08-29 23:00:00+00
238	1	basal_energy	4365.34	kJ	apple_health_import	2022-08-30 23:00:00+00
239	1	basal_energy	159.20	kJ	apple_health_import	2022-09-04 23:00:00+00
240	1	basal_energy	7348.94	kJ	apple_health_import	2022-09-05 23:00:00+00
241	1	basal_energy	2699.38	kJ	apple_health_import	2022-09-06 23:00:00+00
242	1	basal_energy	3471.39	kJ	apple_health_import	2022-09-08 23:00:00+00
243	1	basal_energy	7099.58	kJ	apple_health_import	2022-09-09 23:00:00+00
244	1	basal_energy	7174.81	kJ	apple_health_import	2022-09-10 23:00:00+00
245	1	basal_energy	7223.30	kJ	apple_health_import	2022-09-11 23:00:00+00
246	1	basal_energy	7577.37	kJ	apple_health_import	2022-09-12 23:00:00+00
247	1	basal_energy	4310.63	kJ	apple_health_import	2022-09-13 23:00:00+00
248	1	basal_energy	5162.99	kJ	apple_health_import	2022-09-16 23:00:00+00
249	1	basal_energy	7475.24	kJ	apple_health_import	2022-09-17 23:00:00+00
250	1	basal_energy	7180.77	kJ	apple_health_import	2022-09-18 23:00:00+00
251	1	basal_energy	7587.19	kJ	apple_health_import	2022-09-19 23:00:00+00
252	1	basal_energy	681.96	kJ	apple_health_import	2022-09-20 23:00:00+00
253	1	basal_energy	3490.52	kJ	apple_health_import	2022-09-21 23:00:00+00
254	1	basal_energy	7641.17	kJ	apple_health_import	2022-09-22 23:00:00+00
255	1	basal_energy	5925.34	kJ	apple_health_import	2022-09-23 23:00:00+00
256	1	basal_energy	1853.51	kJ	apple_health_import	2022-09-25 23:00:00+00
257	1	basal_energy	7125.43	kJ	apple_health_import	2022-09-26 23:00:00+00
258	1	basal_energy	7193.35	kJ	apple_health_import	2022-09-27 23:00:00+00
259	1	basal_energy	7214.84	kJ	apple_health_import	2022-09-28 23:00:00+00
260	1	basal_energy	5468.18	kJ	apple_health_import	2022-09-29 23:00:00+00
261	1	basal_energy	3587.60	kJ	apple_health_import	2022-10-01 23:00:00+00
262	1	basal_energy	7564.13	kJ	apple_health_import	2022-10-02 23:00:00+00
263	1	basal_energy	7600.19	kJ	apple_health_import	2022-10-03 23:00:00+00
264	1	basal_energy	7508.57	kJ	apple_health_import	2022-10-04 23:00:00+00
265	1	basal_energy	7450.32	kJ	apple_health_import	2022-10-05 23:00:00+00
266	1	basal_energy	6867.82	kJ	apple_health_import	2022-10-06 23:00:00+00
267	1	basal_energy	3891.96	kJ	apple_health_import	2022-10-08 23:00:00+00
268	1	basal_energy	1718.13	kJ	apple_health_import	2022-10-09 23:00:00+00
269	1	basal_energy	7721.65	kJ	apple_health_import	2022-10-10 23:00:00+00
270	1	basal_energy	6918.80	kJ	apple_health_import	2022-10-11 23:00:00+00
271	1	basal_energy	7577.07	kJ	apple_health_import	2022-10-12 23:00:00+00
272	1	basal_energy	7058.70	kJ	apple_health_import	2022-10-13 23:00:00+00
273	1	basal_energy	7137.21	kJ	apple_health_import	2022-10-14 23:00:00+00
274	1	basal_energy	7312.94	kJ	apple_health_import	2022-10-15 23:00:00+00
275	1	basal_energy	7274.24	kJ	apple_health_import	2022-10-16 23:00:00+00
276	1	basal_energy	7283.75	kJ	apple_health_import	2022-10-17 23:00:00+00
277	1	basal_energy	7184.42	kJ	apple_health_import	2022-10-18 23:00:00+00
278	1	basal_energy	7303.49	kJ	apple_health_import	2022-10-19 23:00:00+00
279	1	basal_energy	7132.90	kJ	apple_health_import	2022-10-20 23:00:00+00
280	1	basal_energy	5781.23	kJ	apple_health_import	2022-10-28 23:00:00+00
281	1	basal_energy	4401.35	kJ	apple_health_import	2022-10-29 23:00:00+00
282	1	basal_energy	6097.11	kJ	apple_health_import	2022-11-02 00:00:00+00
283	1	basal_energy	7599.72	kJ	apple_health_import	2022-11-03 00:00:00+00
284	1	basal_energy	7675.31	kJ	apple_health_import	2022-11-04 00:00:00+00
285	1	basal_energy	4342.91	kJ	apple_health_import	2022-11-05 00:00:00+00
286	1	basal_energy	345.00	kJ	apple_health_import	2022-11-06 00:00:00+00
287	1	basal_energy	7632.19	kJ	apple_health_import	2022-11-07 00:00:00+00
288	1	basal_energy	6834.90	kJ	apple_health_import	2022-11-08 00:00:00+00
289	1	basal_energy	7657.66	kJ	apple_health_import	2022-11-09 00:00:00+00
290	1	basal_energy	5705.68	kJ	apple_health_import	2022-11-10 00:00:00+00
291	1	basal_energy	2789.89	kJ	apple_health_import	2022-11-14 00:00:00+00
292	1	basal_energy	7694.52	kJ	apple_health_import	2022-11-15 00:00:00+00
293	1	basal_energy	7298.54	kJ	apple_health_import	2022-11-16 00:00:00+00
294	1	basal_energy	7339.89	kJ	apple_health_import	2022-11-17 00:00:00+00
295	1	basal_energy	7274.23	kJ	apple_health_import	2022-11-18 00:00:00+00
296	1	basal_energy	7279.11	kJ	apple_health_import	2022-11-19 00:00:00+00
297	1	basal_energy	7434.15	kJ	apple_health_import	2022-11-20 00:00:00+00
298	1	basal_energy	7701.46	kJ	apple_health_import	2022-11-21 00:00:00+00
299	1	basal_energy	7611.70	kJ	apple_health_import	2022-11-22 00:00:00+00
300	1	basal_energy	7725.59	kJ	apple_health_import	2022-11-23 00:00:00+00
301	1	basal_energy	7234.72	kJ	apple_health_import	2022-11-24 00:00:00+00
302	1	basal_energy	7444.88	kJ	apple_health_import	2022-11-25 00:00:00+00
303	1	basal_energy	7242.07	kJ	apple_health_import	2022-11-26 00:00:00+00
304	1	basal_energy	7281.66	kJ	apple_health_import	2022-11-27 00:00:00+00
305	1	basal_energy	7419.03	kJ	apple_health_import	2022-11-28 00:00:00+00
306	1	basal_energy	7148.42	kJ	apple_health_import	2022-11-29 00:00:00+00
307	1	basal_energy	7582.45	kJ	apple_health_import	2022-11-30 00:00:00+00
308	1	basal_energy	7668.80	kJ	apple_health_import	2022-12-01 00:00:00+00
309	1	basal_energy	7578.35	kJ	apple_health_import	2022-12-02 00:00:00+00
310	1	basal_energy	6709.69	kJ	apple_health_import	2022-12-03 00:00:00+00
311	1	basal_energy	2009.78	kJ	apple_health_import	2022-12-05 00:00:00+00
312	1	basal_energy	7204.77	kJ	apple_health_import	2022-12-06 00:00:00+00
313	1	basal_energy	7652.94	kJ	apple_health_import	2022-12-07 00:00:00+00
314	1	basal_energy	7638.75	kJ	apple_health_import	2022-12-08 00:00:00+00
315	1	basal_energy	6859.85	kJ	apple_health_import	2022-12-09 00:00:00+00
316	1	basal_energy	7048.67	kJ	apple_health_import	2022-12-11 00:00:00+00
317	1	basal_energy	7290.48	kJ	apple_health_import	2022-12-12 00:00:00+00
318	1	basal_energy	7701.26	kJ	apple_health_import	2022-12-13 00:00:00+00
319	1	basal_energy	7415.05	kJ	apple_health_import	2022-12-14 00:00:00+00
320	1	basal_energy	7542.99	kJ	apple_health_import	2022-12-15 00:00:00+00
321	1	basal_energy	3195.17	kJ	apple_health_import	2022-12-16 00:00:00+00
322	1	basal_energy	6422.01	kJ	apple_health_import	2022-12-18 00:00:00+00
323	1	basal_energy	7190.28	kJ	apple_health_import	2022-12-19 00:00:00+00
324	1	basal_energy	7179.79	kJ	apple_health_import	2022-12-20 00:00:00+00
325	1	basal_energy	7433.06	kJ	apple_health_import	2022-12-21 00:00:00+00
326	1	basal_energy	7276.88	kJ	apple_health_import	2022-12-22 00:00:00+00
327	1	basal_energy	7130.06	kJ	apple_health_import	2022-12-23 00:00:00+00
328	1	basal_energy	7268.18	kJ	apple_health_import	2022-12-24 00:00:00+00
329	1	basal_energy	7199.97	kJ	apple_health_import	2022-12-25 00:00:00+00
330	1	basal_energy	7360.10	kJ	apple_health_import	2022-12-26 00:00:00+00
331	1	basal_energy	7247.49	kJ	apple_health_import	2022-12-27 00:00:00+00
332	1	basal_energy	7361.55	kJ	apple_health_import	2022-12-28 00:00:00+00
333	1	basal_energy	7351.78	kJ	apple_health_import	2022-12-29 00:00:00+00
334	1	basal_energy	7236.83	kJ	apple_health_import	2022-12-30 00:00:00+00
335	1	basal_energy	6889.92	kJ	apple_health_import	2022-12-31 00:00:00+00
336	1	basal_energy	7146.85	kJ	apple_health_import	2023-01-01 00:00:00+00
337	1	basal_energy	7344.27	kJ	apple_health_import	2023-01-02 00:00:00+00
338	1	basal_energy	7578.83	kJ	apple_health_import	2023-01-03 00:00:00+00
339	1	basal_energy	7670.53	kJ	apple_health_import	2023-01-04 00:00:00+00
340	1	basal_energy	7196.38	kJ	apple_health_import	2023-01-05 00:00:00+00
341	1	basal_energy	7288.67	kJ	apple_health_import	2023-01-06 00:00:00+00
342	1	basal_energy	7375.73	kJ	apple_health_import	2023-01-07 00:00:00+00
343	1	basal_energy	7087.77	kJ	apple_health_import	2023-01-08 00:00:00+00
344	1	basal_energy	7636.28	kJ	apple_health_import	2023-01-09 00:00:00+00
345	1	basal_energy	7550.94	kJ	apple_health_import	2023-01-10 00:00:00+00
346	1	basal_energy	7624.66	kJ	apple_health_import	2023-01-11 00:00:00+00
347	1	basal_energy	7550.27	kJ	apple_health_import	2023-01-12 00:00:00+00
348	1	basal_energy	7534.99	kJ	apple_health_import	2023-01-13 00:00:00+00
349	1	basal_energy	5934.61	kJ	apple_health_import	2023-01-14 00:00:00+00
350	1	basal_energy	5912.98	kJ	apple_health_import	2023-01-16 00:00:00+00
351	1	basal_energy	7657.54	kJ	apple_health_import	2023-01-17 00:00:00+00
352	1	basal_energy	7451.21	kJ	apple_health_import	2023-01-18 00:00:00+00
353	1	basal_energy	7586.38	kJ	apple_health_import	2023-01-19 00:00:00+00
354	1	basal_energy	7133.80	kJ	apple_health_import	2023-01-20 00:00:00+00
355	1	basal_energy	7589.30	kJ	apple_health_import	2023-01-21 00:00:00+00
356	1	basal_energy	7315.98	kJ	apple_health_import	2023-01-22 00:00:00+00
357	1	basal_energy	7665.09	kJ	apple_health_import	2023-01-23 00:00:00+00
358	1	basal_energy	7607.47	kJ	apple_health_import	2023-01-24 00:00:00+00
359	1	basal_energy	7567.98	kJ	apple_health_import	2023-01-25 00:00:00+00
360	1	basal_energy	7421.68	kJ	apple_health_import	2023-01-26 00:00:00+00
361	1	basal_energy	7571.16	kJ	apple_health_import	2023-01-27 00:00:00+00
362	1	basal_energy	2077.54	kJ	apple_health_import	2023-01-28 00:00:00+00
363	1	basal_energy	7114.01	kJ	apple_health_import	2023-01-29 00:00:00+00
364	1	basal_energy	7533.24	kJ	apple_health_import	2023-01-30 00:00:00+00
365	1	basal_energy	7630.51	kJ	apple_health_import	2023-01-31 00:00:00+00
366	1	basal_energy	7481.13	kJ	apple_health_import	2023-02-01 00:00:00+00
367	1	basal_energy	7452.46	kJ	apple_health_import	2023-02-02 00:00:00+00
368	1	basal_energy	7538.41	kJ	apple_health_import	2023-02-03 00:00:00+00
369	1	basal_energy	7448.53	kJ	apple_health_import	2023-02-04 00:00:00+00
370	1	basal_energy	7343.98	kJ	apple_health_import	2023-02-05 00:00:00+00
371	1	basal_energy	7268.95	kJ	apple_health_import	2023-02-06 00:00:00+00
372	1	basal_energy	7490.18	kJ	apple_health_import	2023-02-07 00:00:00+00
373	1	basal_energy	7569.54	kJ	apple_health_import	2023-02-08 00:00:00+00
374	1	basal_energy	7633.78	kJ	apple_health_import	2023-02-09 00:00:00+00
375	1	basal_energy	7324.71	kJ	apple_health_import	2023-02-10 00:00:00+00
376	1	basal_energy	7387.77	kJ	apple_health_import	2023-02-11 00:00:00+00
377	1	basal_energy	7299.23	kJ	apple_health_import	2023-02-12 00:00:00+00
378	1	basal_energy	7296.33	kJ	apple_health_import	2023-02-13 00:00:00+00
379	1	basal_energy	7409.25	kJ	apple_health_import	2023-02-14 00:00:00+00
380	1	basal_energy	7269.14	kJ	apple_health_import	2023-02-15 00:00:00+00
381	1	basal_energy	7281.25	kJ	apple_health_import	2023-02-16 00:00:00+00
382	1	basal_energy	7512.01	kJ	apple_health_import	2023-02-17 00:00:00+00
383	1	basal_energy	7426.37	kJ	apple_health_import	2023-02-18 00:00:00+00
384	1	basal_energy	7163.34	kJ	apple_health_import	2023-02-19 00:00:00+00
385	1	basal_energy	7403.52	kJ	apple_health_import	2023-02-20 00:00:00+00
386	1	basal_energy	7556.16	kJ	apple_health_import	2023-02-21 00:00:00+00
387	1	basal_energy	7727.03	kJ	apple_health_import	2023-02-22 00:00:00+00
388	1	basal_energy	7488.11	kJ	apple_health_import	2023-02-23 00:00:00+00
389	1	basal_energy	7673.49	kJ	apple_health_import	2023-02-24 00:00:00+00
390	1	basal_energy	7405.01	kJ	apple_health_import	2023-02-25 00:00:00+00
391	1	basal_energy	7195.33	kJ	apple_health_import	2023-02-26 00:00:00+00
392	1	basal_energy	7398.91	kJ	apple_health_import	2023-02-27 00:00:00+00
393	1	basal_energy	7580.58	kJ	apple_health_import	2023-02-28 00:00:00+00
394	1	basal_energy	7534.18	kJ	apple_health_import	2023-03-01 00:00:00+00
395	1	basal_energy	7295.34	kJ	apple_health_import	2023-03-02 00:00:00+00
396	1	basal_energy	7592.29	kJ	apple_health_import	2023-03-03 00:00:00+00
397	1	basal_energy	7438.27	kJ	apple_health_import	2023-03-04 00:00:00+00
398	1	basal_energy	7184.31	kJ	apple_health_import	2023-03-05 00:00:00+00
399	1	basal_energy	7335.37	kJ	apple_health_import	2023-03-06 00:00:00+00
400	1	basal_energy	7539.98	kJ	apple_health_import	2023-03-07 00:00:00+00
401	1	basal_energy	7232.57	kJ	apple_health_import	2023-03-08 00:00:00+00
402	1	basal_energy	7534.25	kJ	apple_health_import	2023-03-09 00:00:00+00
403	1	basal_energy	7648.12	kJ	apple_health_import	2023-03-10 00:00:00+00
404	1	basal_energy	7379.54	kJ	apple_health_import	2023-03-11 00:00:00+00
405	1	basal_energy	7354.02	kJ	apple_health_import	2023-03-12 00:00:00+00
406	1	basal_energy	4017.50	kJ	apple_health_import	2023-03-13 00:00:00+00
407	1	basal_energy	413.21	kJ	apple_health_import	2023-03-15 00:00:00+00
408	1	basal_energy	7400.56	kJ	apple_health_import	2023-03-16 00:00:00+00
409	1	basal_energy	7329.12	kJ	apple_health_import	2023-03-17 00:00:00+00
410	1	basal_energy	7375.22	kJ	apple_health_import	2023-03-18 00:00:00+00
411	1	basal_energy	7278.39	kJ	apple_health_import	2023-03-19 00:00:00+00
412	1	basal_energy	7365.53	kJ	apple_health_import	2023-03-20 00:00:00+00
413	1	basal_energy	7510.73	kJ	apple_health_import	2023-03-21 00:00:00+00
414	1	basal_energy	7437.99	kJ	apple_health_import	2023-03-22 00:00:00+00
415	1	basal_energy	7345.41	kJ	apple_health_import	2023-03-23 00:00:00+00
416	1	basal_energy	4626.70	kJ	apple_health_import	2023-03-24 00:00:00+00
417	1	basal_energy	7179.09	kJ	apple_health_import	2023-03-25 00:00:00+00
418	1	basal_energy	6896.84	kJ	apple_health_import	2023-03-26 00:00:00+00
419	1	basal_energy	7407.02	kJ	apple_health_import	2023-03-26 23:00:00+00
420	1	basal_energy	7497.38	kJ	apple_health_import	2023-03-27 23:00:00+00
421	1	basal_energy	7485.24	kJ	apple_health_import	2023-03-28 23:00:00+00
422	1	basal_energy	1978.44	kJ	apple_health_import	2023-03-29 23:00:00+00
423	1	basal_energy	698.16	kJ	apple_health_import	2023-04-01 23:00:00+00
424	1	basal_energy	7172.02	kJ	apple_health_import	2023-04-02 23:00:00+00
425	1	basal_energy	7402.22	kJ	apple_health_import	2023-04-03 23:00:00+00
426	1	basal_energy	6900.76	kJ	apple_health_import	2023-04-04 23:00:00+00
427	1	basal_energy	7477.77	kJ	apple_health_import	2023-04-05 23:00:00+00
428	1	basal_energy	7446.83	kJ	apple_health_import	2023-04-06 23:00:00+00
429	1	basal_energy	4457.05	kJ	apple_health_import	2023-04-07 23:00:00+00
430	1	basal_energy	6708.22	kJ	apple_health_import	2023-04-10 23:00:00+00
431	1	basal_energy	7094.61	kJ	apple_health_import	2023-04-11 23:00:00+00
432	1	basal_energy	3076.80	kJ	apple_health_import	2023-04-12 23:00:00+00
433	1	basal_energy	7052.65	kJ	apple_health_import	2023-04-13 23:00:00+00
434	1	basal_energy	7092.98	kJ	apple_health_import	2023-04-14 23:00:00+00
435	1	basal_energy	5789.94	kJ	apple_health_import	2023-04-15 23:00:00+00
436	1	basal_energy	6.05	kJ	apple_health_import	2023-04-21 23:00:00+00
437	1	basal_energy	3273.61	kJ	apple_health_import	2023-06-04 23:00:00+00
438	1	basal_energy	7249.02	kJ	apple_health_import	2023-06-05 23:00:00+00
439	1	basal_energy	7529.23	kJ	apple_health_import	2023-06-06 23:00:00+00
440	1	basal_energy	7518.77	kJ	apple_health_import	2023-06-07 23:00:00+00
441	1	basal_energy	7443.26	kJ	apple_health_import	2023-06-08 23:00:00+00
442	1	basal_energy	7360.44	kJ	apple_health_import	2023-06-09 23:00:00+00
443	1	basal_energy	7131.20	kJ	apple_health_import	2023-06-10 23:00:00+00
444	1	basal_energy	7553.20	kJ	apple_health_import	2023-06-11 23:00:00+00
445	1	basal_energy	7062.02	kJ	apple_health_import	2023-06-12 23:00:00+00
446	1	basal_energy	6292.21	kJ	apple_health_import	2023-06-13 23:00:00+00
447	1	basal_energy	5668.08	kJ	apple_health_import	2023-06-15 23:00:00+00
448	1	basal_energy	7246.96	kJ	apple_health_import	2023-06-16 23:00:00+00
449	1	basal_energy	7222.27	kJ	apple_health_import	2023-06-17 23:00:00+00
450	1	basal_energy	7095.45	kJ	apple_health_import	2023-06-18 23:00:00+00
451	1	basal_energy	7472.78	kJ	apple_health_import	2023-06-19 23:00:00+00
452	1	basal_energy	7463.97	kJ	apple_health_import	2023-06-20 23:00:00+00
453	1	basal_energy	7169.07	kJ	apple_health_import	2023-06-21 23:00:00+00
454	1	basal_energy	7232.78	kJ	apple_health_import	2023-06-22 23:00:00+00
455	1	basal_energy	7371.04	kJ	apple_health_import	2023-06-23 23:00:00+00
456	1	basal_energy	6843.01	kJ	apple_health_import	2023-06-24 23:00:00+00
457	1	basal_energy	7289.71	kJ	apple_health_import	2023-06-25 23:00:00+00
458	1	basal_energy	7416.94	kJ	apple_health_import	2023-06-26 23:00:00+00
459	1	basal_energy	7613.26	kJ	apple_health_import	2023-06-27 23:00:00+00
460	1	basal_energy	7379.64	kJ	apple_health_import	2023-06-28 23:00:00+00
461	1	basal_energy	7596.25	kJ	apple_health_import	2023-06-29 23:00:00+00
462	1	basal_energy	7223.66	kJ	apple_health_import	2023-06-30 23:00:00+00
463	1	basal_energy	7345.17	kJ	apple_health_import	2023-07-01 23:00:00+00
464	1	basal_energy	4010.88	kJ	apple_health_import	2023-07-02 23:00:00+00
465	1	basal_energy	7414.64	kJ	apple_health_import	2023-07-03 23:00:00+00
466	1	basal_energy	6937.69	kJ	apple_health_import	2023-07-04 23:00:00+00
467	1	basal_energy	2877.39	kJ	apple_health_import	2023-07-08 23:00:00+00
468	1	basal_energy	7509.84	kJ	apple_health_import	2023-07-09 23:00:00+00
469	1	basal_energy	7578.02	kJ	apple_health_import	2023-07-10 23:00:00+00
470	1	basal_energy	7054.78	kJ	apple_health_import	2023-07-11 23:00:00+00
471	1	basal_energy	6212.94	kJ	apple_health_import	2023-07-12 23:00:00+00
472	1	basal_energy	3040.27	kJ	apple_health_import	2023-07-13 23:00:00+00
473	1	basal_energy	7002.45	kJ	apple_health_import	2023-07-14 23:00:00+00
474	1	basal_energy	6228.40	kJ	apple_health_import	2023-07-15 23:00:00+00
475	1	basal_energy	4517.07	kJ	apple_health_import	2023-07-17 23:00:00+00
476	1	basal_energy	7243.29	kJ	apple_health_import	2023-07-18 23:00:00+00
477	1	basal_energy	7350.64	kJ	apple_health_import	2023-07-19 23:00:00+00
478	1	basal_energy	7310.50	kJ	apple_health_import	2023-07-20 23:00:00+00
479	1	basal_energy	2757.79	kJ	apple_health_import	2023-07-21 23:00:00+00
480	1	basal_energy	2353.74	kJ	apple_health_import	2023-07-23 23:00:00+00
481	1	basal_energy	7322.04	kJ	apple_health_import	2023-07-24 23:00:00+00
482	1	basal_energy	5934.05	kJ	apple_health_import	2023-07-25 23:00:00+00
483	1	basal_energy	7359.35	kJ	apple_health_import	2023-07-26 23:00:00+00
484	1	basal_energy	7553.31	kJ	apple_health_import	2023-07-27 23:00:00+00
485	1	basal_energy	5856.92	kJ	apple_health_import	2023-07-28 23:00:00+00
486	1	basal_energy	5806.28	kJ	apple_health_import	2023-07-30 23:00:00+00
487	1	basal_energy	7045.53	kJ	apple_health_import	2023-07-31 23:00:00+00
488	1	basal_energy	7625.99	kJ	apple_health_import	2023-08-01 23:00:00+00
489	1	basal_energy	1583.03	kJ	apple_health_import	2023-08-02 23:00:00+00
490	1	basal_energy	963.85	kJ	apple_health_import	2023-08-04 23:00:00+00
491	1	basal_energy	7341.58	kJ	apple_health_import	2023-08-05 23:00:00+00
492	1	basal_energy	7381.99	kJ	apple_health_import	2023-08-06 23:00:00+00
493	1	basal_energy	7705.70	kJ	apple_health_import	2023-08-07 23:00:00+00
494	1	basal_energy	7393.36	kJ	apple_health_import	2023-08-08 23:00:00+00
495	1	basal_energy	7119.19	kJ	apple_health_import	2023-08-09 23:00:00+00
496	1	basal_energy	7314.53	kJ	apple_health_import	2023-08-10 23:00:00+00
497	1	basal_energy	2058.05	kJ	apple_health_import	2023-08-11 23:00:00+00
498	1	basal_energy	2948.31	kJ	apple_health_import	2023-08-13 23:00:00+00
499	1	basal_energy	7116.40	kJ	apple_health_import	2023-08-14 23:00:00+00
500	1	basal_energy	7530.43	kJ	apple_health_import	2023-08-15 23:00:00+00
501	1	basal_energy	7567.73	kJ	apple_health_import	2023-08-16 23:00:00+00
502	1	basal_energy	7508.40	kJ	apple_health_import	2023-08-17 23:00:00+00
503	1	basal_energy	7340.91	kJ	apple_health_import	2023-08-18 23:00:00+00
504	1	basal_energy	6845.54	kJ	apple_health_import	2023-08-19 23:00:00+00
505	1	basal_energy	7512.08	kJ	apple_health_import	2023-08-20 23:00:00+00
506	1	basal_energy	7408.28	kJ	apple_health_import	2023-08-21 23:00:00+00
507	1	basal_energy	7683.98	kJ	apple_health_import	2023-08-22 23:00:00+00
508	1	basal_energy	7525.62	kJ	apple_health_import	2023-08-23 23:00:00+00
509	1	basal_energy	7235.56	kJ	apple_health_import	2023-08-24 23:00:00+00
510	1	basal_energy	7314.48	kJ	apple_health_import	2023-08-25 23:00:00+00
511	1	basal_energy	6857.27	kJ	apple_health_import	2023-08-26 23:00:00+00
512	1	basal_energy	7158.04	kJ	apple_health_import	2023-08-27 23:00:00+00
513	1	basal_energy	7196.76	kJ	apple_health_import	2023-08-28 23:00:00+00
514	1	basal_energy	7324.79	kJ	apple_health_import	2023-08-29 23:00:00+00
515	1	basal_energy	7248.06	kJ	apple_health_import	2023-08-30 23:00:00+00
516	1	basal_energy	7049.26	kJ	apple_health_import	2023-08-31 23:00:00+00
517	1	basal_energy	7218.16	kJ	apple_health_import	2023-09-01 23:00:00+00
518	1	basal_energy	7082.40	kJ	apple_health_import	2023-09-02 23:00:00+00
519	1	basal_energy	7231.82	kJ	apple_health_import	2023-09-03 23:00:00+00
520	1	basal_energy	7220.36	kJ	apple_health_import	2023-09-04 23:00:00+00
521	1	basal_energy	7104.99	kJ	apple_health_import	2023-09-05 23:00:00+00
522	1	basal_energy	7483.00	kJ	apple_health_import	2023-09-06 23:00:00+00
523	1	basal_energy	7418.09	kJ	apple_health_import	2023-09-07 23:00:00+00
524	1	basal_energy	6508.34	kJ	apple_health_import	2023-09-08 23:00:00+00
525	1	basal_energy	7001.34	kJ	apple_health_import	2023-09-09 23:00:00+00
526	1	basal_energy	7555.96	kJ	apple_health_import	2023-09-10 23:00:00+00
527	1	basal_energy	7184.79	kJ	apple_health_import	2023-09-11 23:00:00+00
528	1	basal_energy	7134.53	kJ	apple_health_import	2023-09-12 23:00:00+00
529	1	basal_energy	6874.24	kJ	apple_health_import	2023-09-13 23:00:00+00
530	1	basal_energy	1690.80	kJ	apple_health_import	2023-09-16 23:00:00+00
531	1	basal_energy	7068.47	kJ	apple_health_import	2023-09-17 23:00:00+00
532	1	basal_energy	6932.12	kJ	apple_health_import	2023-09-18 23:00:00+00
533	1	basal_energy	6930.97	kJ	apple_health_import	2023-09-19 23:00:00+00
534	1	basal_energy	6821.40	kJ	apple_health_import	2023-09-20 23:00:00+00
535	1	basal_energy	6741.04	kJ	apple_health_import	2023-09-21 23:00:00+00
536	1	basal_energy	6851.79	kJ	apple_health_import	2023-09-22 23:00:00+00
537	1	basal_energy	6847.61	kJ	apple_health_import	2023-09-23 23:00:00+00
538	1	basal_energy	6854.81	kJ	apple_health_import	2023-09-24 23:00:00+00
539	1	basal_energy	6940.72	kJ	apple_health_import	2023-09-25 23:00:00+00
540	1	basal_energy	6867.45	kJ	apple_health_import	2023-09-26 23:00:00+00
541	1	basal_energy	6781.24	kJ	apple_health_import	2023-09-27 23:00:00+00
542	1	basal_energy	6950.34	kJ	apple_health_import	2023-09-28 23:00:00+00
543	1	basal_energy	6792.33	kJ	apple_health_import	2023-09-29 23:00:00+00
544	1	basal_energy	6769.51	kJ	apple_health_import	2023-09-30 23:00:00+00
545	1	basal_energy	6901.69	kJ	apple_health_import	2023-10-01 23:00:00+00
546	1	basal_energy	4605.53	kJ	apple_health_import	2023-10-02 23:00:00+00
547	1	basal_energy	4036.84	kJ	apple_health_import	2023-10-04 23:00:00+00
548	1	basal_energy	1146.08	kJ	apple_health_import	2023-10-05 23:00:00+00
549	1	basal_energy	1564.18	kJ	apple_health_import	2023-10-07 23:00:00+00
550	1	basal_energy	6843.36	kJ	apple_health_import	2023-10-08 23:00:00+00
551	1	basal_energy	6856.91	kJ	apple_health_import	2023-10-09 23:00:00+00
552	1	basal_energy	6859.46	kJ	apple_health_import	2023-10-10 23:00:00+00
553	1	basal_energy	6908.45	kJ	apple_health_import	2023-10-11 23:00:00+00
554	1	basal_energy	1389.54	kJ	apple_health_import	2023-10-12 23:00:00+00
555	1	basal_energy	2586.14	kJ	apple_health_import	2023-10-13 23:00:00+00
556	1	basal_energy	1281.84	kJ	apple_health_import	2023-10-14 23:00:00+00
557	1	basal_energy	5032.71	kJ	apple_health_import	2023-10-15 23:00:00+00
558	1	basal_energy	6891.00	kJ	apple_health_import	2023-10-16 23:00:00+00
559	1	basal_energy	2448.35	kJ	apple_health_import	2023-10-17 23:00:00+00
560	1	basal_energy	3360.78	kJ	apple_health_import	2023-10-21 23:00:00+00
561	1	basal_energy	7062.48	kJ	apple_health_import	2023-10-22 23:00:00+00
562	1	basal_energy	6686.51	kJ	apple_health_import	2023-10-23 23:00:00+00
563	1	basal_energy	6967.19	kJ	apple_health_import	2023-10-24 23:00:00+00
564	1	basal_energy	7044.15	kJ	apple_health_import	2023-10-25 23:00:00+00
565	1	basal_energy	3707.48	kJ	apple_health_import	2023-10-26 23:00:00+00
566	1	basal_energy	3448.86	kJ	apple_health_import	2023-10-31 00:00:00+00
567	1	basal_energy	6845.29	kJ	apple_health_import	2023-11-01 00:00:00+00
568	1	basal_energy	6795.15	kJ	apple_health_import	2023-11-02 00:00:00+00
569	1	basal_energy	6883.45	kJ	apple_health_import	2023-11-03 00:00:00+00
570	1	basal_energy	6703.62	kJ	apple_health_import	2023-11-04 00:00:00+00
571	1	basal_energy	6861.38	kJ	apple_health_import	2023-11-05 00:00:00+00
572	1	basal_energy	6776.76	kJ	apple_health_import	2023-11-06 00:00:00+00
573	1	basal_energy	6798.05	kJ	apple_health_import	2023-11-07 00:00:00+00
574	1	basal_energy	6852.09	kJ	apple_health_import	2023-11-08 00:00:00+00
575	1	basal_energy	3120.73	kJ	apple_health_import	2023-11-09 00:00:00+00
576	1	basal_energy	15.74	kJ	apple_health_import	2023-11-10 00:00:00+00
577	1	basal_energy	6818.58	kJ	apple_health_import	2023-11-11 00:00:00+00
578	1	basal_energy	6698.58	kJ	apple_health_import	2023-11-12 00:00:00+00
579	1	basal_energy	6850.01	kJ	apple_health_import	2023-11-13 00:00:00+00
580	1	basal_energy	5983.22	kJ	apple_health_import	2023-11-14 00:00:00+00
581	1	basal_energy	3334.82	kJ	apple_health_import	2023-11-16 00:00:00+00
582	1	basal_energy	6827.21	kJ	apple_health_import	2023-11-17 00:00:00+00
583	1	basal_energy	6833.40	kJ	apple_health_import	2023-11-18 00:00:00+00
584	1	basal_energy	6824.52	kJ	apple_health_import	2023-11-19 00:00:00+00
585	1	basal_energy	6803.84	kJ	apple_health_import	2023-11-20 00:00:00+00
586	1	basal_energy	6961.17	kJ	apple_health_import	2023-11-21 00:00:00+00
587	1	basal_energy	6852.20	kJ	apple_health_import	2023-11-22 00:00:00+00
588	1	basal_energy	6868.11	kJ	apple_health_import	2023-11-23 00:00:00+00
589	1	basal_energy	6814.80	kJ	apple_health_import	2023-11-24 00:00:00+00
590	1	basal_energy	6870.97	kJ	apple_health_import	2023-11-25 00:00:00+00
591	1	basal_energy	6900.38	kJ	apple_health_import	2023-11-26 00:00:00+00
592	1	basal_energy	6944.18	kJ	apple_health_import	2023-11-27 00:00:00+00
593	1	basal_energy	6739.29	kJ	apple_health_import	2023-11-28 00:00:00+00
594	1	basal_energy	6849.68	kJ	apple_health_import	2023-11-29 00:00:00+00
595	1	basal_energy	6849.73	kJ	apple_health_import	2023-11-30 00:00:00+00
596	1	basal_energy	6815.07	kJ	apple_health_import	2023-12-01 00:00:00+00
597	1	basal_energy	6925.15	kJ	apple_health_import	2023-12-02 00:00:00+00
598	1	basal_energy	6824.31	kJ	apple_health_import	2023-12-03 00:00:00+00
599	1	basal_energy	7005.62	kJ	apple_health_import	2023-12-04 00:00:00+00
600	1	basal_energy	7101.69	kJ	apple_health_import	2023-12-05 00:00:00+00
601	1	basal_energy	8976.95	kJ	apple_health_import	2023-12-06 00:00:00+00
602	1	basal_energy	19677.93	kJ	apple_health_import	2023-12-07 00:00:00+00
603	1	basal_energy	15626.37	kJ	apple_health_import	2023-12-08 00:00:00+00
604	1	basal_energy	15612.23	kJ	apple_health_import	2023-12-09 00:00:00+00
605	1	basal_energy	16126.74	kJ	apple_health_import	2023-12-10 00:00:00+00
606	1	basal_energy	19807.58	kJ	apple_health_import	2023-12-11 00:00:00+00
607	1	basal_energy	18438.88	kJ	apple_health_import	2023-12-12 00:00:00+00
608	1	basal_energy	16612.19	kJ	apple_health_import	2023-12-13 00:00:00+00
609	1	basal_energy	18855.16	kJ	apple_health_import	2023-12-14 00:00:00+00
610	1	basal_energy	16194.61	kJ	apple_health_import	2023-12-15 00:00:00+00
611	1	basal_energy	11529.87	kJ	apple_health_import	2023-12-16 00:00:00+00
612	1	basal_energy	17060.67	kJ	apple_health_import	2023-12-17 00:00:00+00
613	1	basal_energy	18947.71	kJ	apple_health_import	2023-12-18 00:00:00+00
614	1	basal_energy	20699.22	kJ	apple_health_import	2023-12-19 00:00:00+00
615	1	basal_energy	16163.30	kJ	apple_health_import	2023-12-20 00:00:00+00
616	1	basal_energy	18810.21	kJ	apple_health_import	2023-12-21 00:00:00+00
617	1	basal_energy	19244.39	kJ	apple_health_import	2023-12-22 00:00:00+00
618	1	basal_energy	18650.47	kJ	apple_health_import	2023-12-23 00:00:00+00
619	1	basal_energy	14858.92	kJ	apple_health_import	2023-12-24 00:00:00+00
620	1	basal_energy	17109.04	kJ	apple_health_import	2023-12-25 00:00:00+00
621	1	basal_energy	19620.18	kJ	apple_health_import	2023-12-26 00:00:00+00
622	1	basal_energy	18309.99	kJ	apple_health_import	2023-12-27 00:00:00+00
623	1	basal_energy	20331.56	kJ	apple_health_import	2023-12-28 00:00:00+00
624	1	basal_energy	19205.93	kJ	apple_health_import	2023-12-29 00:00:00+00
625	1	basal_energy	20667.31	kJ	apple_health_import	2023-12-30 00:00:00+00
626	1	basal_energy	17622.60	kJ	apple_health_import	2023-12-31 00:00:00+00
627	1	basal_energy	15032.70	kJ	apple_health_import	2024-01-01 00:00:00+00
628	1	basal_energy	17040.40	kJ	apple_health_import	2024-01-02 00:00:00+00
629	1	basal_energy	19685.50	kJ	apple_health_import	2024-01-03 00:00:00+00
630	1	basal_energy	14700.23	kJ	apple_health_import	2024-01-04 00:00:00+00
631	1	basal_energy	19903.81	kJ	apple_health_import	2024-01-05 00:00:00+00
632	1	basal_energy	19535.83	kJ	apple_health_import	2024-01-06 00:00:00+00
633	1	basal_energy	15586.82	kJ	apple_health_import	2024-01-07 00:00:00+00
634	1	basal_energy	19313.40	kJ	apple_health_import	2024-01-08 00:00:00+00
635	1	basal_energy	16919.50	kJ	apple_health_import	2024-01-09 00:00:00+00
636	1	basal_energy	14488.75	kJ	apple_health_import	2024-01-10 00:00:00+00
637	1	basal_energy	13054.01	kJ	apple_health_import	2024-01-11 00:00:00+00
638	1	basal_energy	16710.90	kJ	apple_health_import	2024-01-12 00:00:00+00
639	1	basal_energy	5376.18	kJ	apple_health_import	2024-01-13 00:00:00+00
640	1	active_energy	313.19	kJ	apple_health_import	2022-07-19 23:00:00+00
641	1	active_energy	291.53	kJ	apple_health_import	2022-07-20 23:00:00+00
642	1	active_energy	5.70	kJ	apple_health_import	2022-07-21 23:00:00+00
643	1	active_energy	225.14	kJ	apple_health_import	2022-07-22 23:00:00+00
644	1	active_energy	745.20	kJ	apple_health_import	2022-07-23 23:00:00+00
645	1	active_energy	125.82	kJ	apple_health_import	2022-07-24 23:00:00+00
646	1	active_energy	129.86	kJ	apple_health_import	2022-07-25 23:00:00+00
647	1	active_energy	18.83	kJ	apple_health_import	2022-07-26 23:00:00+00
648	1	active_energy	223.17	kJ	apple_health_import	2022-07-27 23:00:00+00
649	1	active_energy	2011.86	kJ	apple_health_import	2022-07-28 23:00:00+00
650	1	active_energy	170.28	kJ	apple_health_import	2022-07-29 23:00:00+00
651	1	active_energy	1030.29	kJ	apple_health_import	2022-07-30 23:00:00+00
652	1	active_energy	2597.38	kJ	apple_health_import	2022-07-31 23:00:00+00
653	1	active_energy	4010.07	kJ	apple_health_import	2022-08-01 23:00:00+00
654	1	active_energy	314.37	kJ	apple_health_import	2022-08-02 23:00:00+00
655	1	active_energy	504.66	kJ	apple_health_import	2022-08-03 23:00:00+00
656	1	active_energy	1022.13	kJ	apple_health_import	2022-08-04 23:00:00+00
657	1	active_energy	888.80	kJ	apple_health_import	2022-08-05 23:00:00+00
658	1	active_energy	904.08	kJ	apple_health_import	2022-08-06 23:00:00+00
659	1	active_energy	337.46	kJ	apple_health_import	2022-08-07 23:00:00+00
660	1	active_energy	6.37	kJ	apple_health_import	2022-08-08 23:00:00+00
661	1	active_energy	3.65	kJ	apple_health_import	2022-08-09 23:00:00+00
662	1	active_energy	1226.01	kJ	apple_health_import	2022-08-11 23:00:00+00
663	1	active_energy	212.17	kJ	apple_health_import	2022-08-12 23:00:00+00
664	1	active_energy	482.92	kJ	apple_health_import	2022-08-13 23:00:00+00
665	1	active_energy	1209.98	kJ	apple_health_import	2022-08-14 23:00:00+00
666	1	active_energy	284.56	kJ	apple_health_import	2022-08-15 23:00:00+00
667	1	active_energy	812.85	kJ	apple_health_import	2022-08-18 23:00:00+00
668	1	active_energy	746.75	kJ	apple_health_import	2022-08-19 23:00:00+00
669	1	active_energy	178.54	kJ	apple_health_import	2022-08-24 23:00:00+00
670	1	active_energy	1216.02	kJ	apple_health_import	2022-08-25 23:00:00+00
671	1	active_energy	100.99	kJ	apple_health_import	2022-08-26 23:00:00+00
672	1	active_energy	28.39	kJ	apple_health_import	2022-08-28 23:00:00+00
673	1	active_energy	1637.16	kJ	apple_health_import	2022-08-29 23:00:00+00
674	1	active_energy	553.30	kJ	apple_health_import	2022-08-30 23:00:00+00
675	1	active_energy	51.77	kJ	apple_health_import	2022-09-04 23:00:00+00
676	1	active_energy	1155.90	kJ	apple_health_import	2022-09-05 23:00:00+00
677	1	active_energy	376.55	kJ	apple_health_import	2022-09-06 23:00:00+00
678	1	active_energy	1433.44	kJ	apple_health_import	2022-09-08 23:00:00+00
679	1	active_energy	514.99	kJ	apple_health_import	2022-09-09 23:00:00+00
680	1	active_energy	768.26	kJ	apple_health_import	2022-09-10 23:00:00+00
681	1	active_energy	1694.52	kJ	apple_health_import	2022-09-11 23:00:00+00
682	1	active_energy	2891.44	kJ	apple_health_import	2022-09-12 23:00:00+00
683	1	active_energy	728.08	kJ	apple_health_import	2022-09-13 23:00:00+00
684	1	active_energy	1665.76	kJ	apple_health_import	2022-09-17 23:00:00+00
685	1	active_energy	527.29	kJ	apple_health_import	2022-09-18 23:00:00+00
686	1	active_energy	2346.51	kJ	apple_health_import	2022-09-19 23:00:00+00
687	1	active_energy	387.95	kJ	apple_health_import	2022-09-20 23:00:00+00
688	1	active_energy	2520.59	kJ	apple_health_import	2022-09-21 23:00:00+00
689	1	active_energy	3033.94	kJ	apple_health_import	2022-09-22 23:00:00+00
690	1	active_energy	650.28	kJ	apple_health_import	2022-09-23 23:00:00+00
691	1	active_energy	171.21	kJ	apple_health_import	2022-09-25 23:00:00+00
692	1	active_energy	391.76	kJ	apple_health_import	2022-09-26 23:00:00+00
693	1	active_energy	617.47	kJ	apple_health_import	2022-09-27 23:00:00+00
694	1	active_energy	649.21	kJ	apple_health_import	2022-09-28 23:00:00+00
695	1	active_energy	1802.47	kJ	apple_health_import	2022-09-29 23:00:00+00
696	1	active_energy	547.42	kJ	apple_health_import	2022-10-01 23:00:00+00
697	1	active_energy	2388.10	kJ	apple_health_import	2022-10-02 23:00:00+00
698	1	active_energy	2577.53	kJ	apple_health_import	2022-10-03 23:00:00+00
699	1	active_energy	2196.01	kJ	apple_health_import	2022-10-04 23:00:00+00
700	1	active_energy	1915.61	kJ	apple_health_import	2022-10-05 23:00:00+00
701	1	active_energy	1337.57	kJ	apple_health_import	2022-10-06 23:00:00+00
702	1	active_energy	84.07	kJ	apple_health_import	2022-10-08 23:00:00+00
703	1	active_energy	477.01	kJ	apple_health_import	2022-10-09 23:00:00+00
704	1	active_energy	2764.87	kJ	apple_health_import	2022-10-10 23:00:00+00
705	1	active_energy	275.45	kJ	apple_health_import	2022-10-11 23:00:00+00
706	1	active_energy	3084.72	kJ	apple_health_import	2022-10-12 23:00:00+00
707	1	active_energy	1487.04	kJ	apple_health_import	2022-10-13 23:00:00+00
708	1	active_energy	782.92	kJ	apple_health_import	2022-10-14 23:00:00+00
709	1	active_energy	684.28	kJ	apple_health_import	2022-10-15 23:00:00+00
710	1	active_energy	1696.88	kJ	apple_health_import	2022-10-16 23:00:00+00
711	1	active_energy	1167.29	kJ	apple_health_import	2022-10-17 23:00:00+00
712	1	active_energy	1402.27	kJ	apple_health_import	2022-10-18 23:00:00+00
713	1	active_energy	952.63	kJ	apple_health_import	2022-10-19 23:00:00+00
714	1	active_energy	2389.22	kJ	apple_health_import	2022-10-20 23:00:00+00
715	1	active_energy	2136.56	kJ	apple_health_import	2022-10-28 23:00:00+00
716	1	active_energy	293.72	kJ	apple_health_import	2022-10-29 23:00:00+00
717	1	active_energy	1861.97	kJ	apple_health_import	2022-11-02 00:00:00+00
718	1	active_energy	2681.81	kJ	apple_health_import	2022-11-03 00:00:00+00
719	1	active_energy	2764.75	kJ	apple_health_import	2022-11-04 00:00:00+00
720	1	active_energy	197.96	kJ	apple_health_import	2022-11-05 00:00:00+00
721	1	active_energy	22.74	kJ	apple_health_import	2022-11-06 00:00:00+00
722	1	active_energy	3038.99	kJ	apple_health_import	2022-11-07 00:00:00+00
723	1	active_energy	200.75	kJ	apple_health_import	2022-11-08 00:00:00+00
724	1	active_energy	2775.39	kJ	apple_health_import	2022-11-09 00:00:00+00
725	1	active_energy	2919.25	kJ	apple_health_import	2022-11-10 00:00:00+00
726	1	active_energy	1547.82	kJ	apple_health_import	2022-11-14 00:00:00+00
727	1	active_energy	2974.57	kJ	apple_health_import	2022-11-15 00:00:00+00
728	1	active_energy	1848.06	kJ	apple_health_import	2022-11-16 00:00:00+00
729	1	active_energy	1562.13	kJ	apple_health_import	2022-11-17 00:00:00+00
730	1	active_energy	2091.43	kJ	apple_health_import	2022-11-18 00:00:00+00
731	1	active_energy	542.22	kJ	apple_health_import	2022-11-19 00:00:00+00
732	1	active_energy	965.79	kJ	apple_health_import	2022-11-20 00:00:00+00
733	1	active_energy	2562.15	kJ	apple_health_import	2022-11-21 00:00:00+00
734	1	active_energy	2787.60	kJ	apple_health_import	2022-11-22 00:00:00+00
735	1	active_energy	3760.75	kJ	apple_health_import	2022-11-23 00:00:00+00
736	1	active_energy	2218.16	kJ	apple_health_import	2022-11-24 00:00:00+00
737	1	active_energy	2131.91	kJ	apple_health_import	2022-11-25 00:00:00+00
738	1	active_energy	952.76	kJ	apple_health_import	2022-11-26 00:00:00+00
739	1	active_energy	509.80	kJ	apple_health_import	2022-11-27 00:00:00+00
740	1	active_energy	2517.14	kJ	apple_health_import	2022-11-28 00:00:00+00
741	1	active_energy	280.77	kJ	apple_health_import	2022-11-29 00:00:00+00
742	1	active_energy	2779.55	kJ	apple_health_import	2022-11-30 00:00:00+00
743	1	active_energy	3664.11	kJ	apple_health_import	2022-12-01 00:00:00+00
744	1	active_energy	2711.03	kJ	apple_health_import	2022-12-02 00:00:00+00
745	1	active_energy	523.04	kJ	apple_health_import	2022-12-03 00:00:00+00
746	1	active_energy	768.66	kJ	apple_health_import	2022-12-05 00:00:00+00
747	1	active_energy	389.22	kJ	apple_health_import	2022-12-06 00:00:00+00
748	1	active_energy	2719.22	kJ	apple_health_import	2022-12-07 00:00:00+00
749	1	active_energy	2603.46	kJ	apple_health_import	2022-12-08 00:00:00+00
750	1	active_energy	2685.25	kJ	apple_health_import	2022-12-09 00:00:00+00
751	1	active_energy	1381.67	kJ	apple_health_import	2022-12-11 00:00:00+00
752	1	active_energy	1317.45	kJ	apple_health_import	2022-12-12 00:00:00+00
753	1	active_energy	2719.12	kJ	apple_health_import	2022-12-13 00:00:00+00
754	1	active_energy	2039.80	kJ	apple_health_import	2022-12-14 00:00:00+00
755	1	active_energy	2371.38	kJ	apple_health_import	2022-12-15 00:00:00+00
756	1	active_energy	188.35	kJ	apple_health_import	2022-12-16 00:00:00+00
757	1	active_energy	356.07	kJ	apple_health_import	2022-12-19 00:00:00+00
758	1	active_energy	318.09	kJ	apple_health_import	2022-12-20 00:00:00+00
759	1	active_energy	2847.97	kJ	apple_health_import	2022-12-21 00:00:00+00
760	1	active_energy	566.17	kJ	apple_health_import	2022-12-22 00:00:00+00
761	1	active_energy	120.56	kJ	apple_health_import	2022-12-23 00:00:00+00
762	1	active_energy	513.38	kJ	apple_health_import	2022-12-24 00:00:00+00
763	1	active_energy	405.27	kJ	apple_health_import	2022-12-25 00:00:00+00
764	1	active_energy	678.67	kJ	apple_health_import	2022-12-26 00:00:00+00
765	1	active_energy	1241.38	kJ	apple_health_import	2022-12-27 00:00:00+00
766	1	active_energy	718.83	kJ	apple_health_import	2022-12-28 00:00:00+00
767	1	active_energy	666.21	kJ	apple_health_import	2022-12-29 00:00:00+00
768	1	active_energy	520.79	kJ	apple_health_import	2022-12-30 00:00:00+00
769	1	active_energy	121.70	kJ	apple_health_import	2022-12-31 00:00:00+00
770	1	active_energy	138.06	kJ	apple_health_import	2023-01-01 00:00:00+00
771	1	active_energy	690.65	kJ	apple_health_import	2023-01-02 00:00:00+00
772	1	active_energy	2437.41	kJ	apple_health_import	2023-01-03 00:00:00+00
773	1	active_energy	2802.27	kJ	apple_health_import	2023-01-04 00:00:00+00
774	1	active_energy	393.18	kJ	apple_health_import	2023-01-05 00:00:00+00
775	1	active_energy	1379.68	kJ	apple_health_import	2023-01-06 00:00:00+00
776	1	active_energy	806.51	kJ	apple_health_import	2023-01-07 00:00:00+00
777	1	active_energy	59.32	kJ	apple_health_import	2023-01-08 00:00:00+00
778	1	active_energy	2332.52	kJ	apple_health_import	2023-01-09 00:00:00+00
779	1	active_energy	2640.40	kJ	apple_health_import	2023-01-10 00:00:00+00
780	1	active_energy	2406.41	kJ	apple_health_import	2023-01-11 00:00:00+00
781	1	active_energy	2555.77	kJ	apple_health_import	2023-01-12 00:00:00+00
782	1	active_energy	2003.64	kJ	apple_health_import	2023-01-13 00:00:00+00
783	1	active_energy	2012.75	kJ	apple_health_import	2023-01-14 00:00:00+00
784	1	active_energy	3236.75	kJ	apple_health_import	2023-01-17 00:00:00+00
785	1	active_energy	2043.78	kJ	apple_health_import	2023-01-18 00:00:00+00
786	1	active_energy	2662.59	kJ	apple_health_import	2023-01-19 00:00:00+00
787	1	active_energy	404.61	kJ	apple_health_import	2023-01-20 00:00:00+00
788	1	active_energy	2859.18	kJ	apple_health_import	2023-01-21 00:00:00+00
789	1	active_energy	961.71	kJ	apple_health_import	2023-01-22 00:00:00+00
790	1	active_energy	2113.09	kJ	apple_health_import	2023-01-23 00:00:00+00
791	1	active_energy	2223.81	kJ	apple_health_import	2023-01-24 00:00:00+00
792	1	active_energy	1862.71	kJ	apple_health_import	2023-01-25 00:00:00+00
793	1	active_energy	1556.59	kJ	apple_health_import	2023-01-26 00:00:00+00
794	1	active_energy	2344.82	kJ	apple_health_import	2023-01-27 00:00:00+00
795	1	active_energy	140.73	kJ	apple_health_import	2023-01-28 00:00:00+00
796	1	active_energy	60.76	kJ	apple_health_import	2023-01-29 00:00:00+00
797	1	active_energy	2020.33	kJ	apple_health_import	2023-01-30 00:00:00+00
798	1	active_energy	2725.54	kJ	apple_health_import	2023-01-31 00:00:00+00
799	1	active_energy	2895.85	kJ	apple_health_import	2023-02-01 00:00:00+00
800	1	active_energy	2698.60	kJ	apple_health_import	2023-02-02 00:00:00+00
801	1	active_energy	3351.33	kJ	apple_health_import	2023-02-03 00:00:00+00
802	1	active_energy	2346.10	kJ	apple_health_import	2023-02-04 00:00:00+00
803	1	active_energy	687.47	kJ	apple_health_import	2023-02-05 00:00:00+00
804	1	active_energy	2225.86	kJ	apple_health_import	2023-02-06 00:00:00+00
805	1	active_energy	2603.02	kJ	apple_health_import	2023-02-07 00:00:00+00
806	1	active_energy	2933.43	kJ	apple_health_import	2023-02-08 00:00:00+00
807	1	active_energy	2879.25	kJ	apple_health_import	2023-02-09 00:00:00+00
808	1	active_energy	2006.62	kJ	apple_health_import	2023-02-10 00:00:00+00
809	1	active_energy	1755.86	kJ	apple_health_import	2023-02-11 00:00:00+00
810	1	active_energy	746.82	kJ	apple_health_import	2023-02-12 00:00:00+00
811	1	active_energy	1330.16	kJ	apple_health_import	2023-02-13 00:00:00+00
812	1	active_energy	3162.59	kJ	apple_health_import	2023-02-14 00:00:00+00
813	1	active_energy	1848.74	kJ	apple_health_import	2023-02-15 00:00:00+00
814	1	active_energy	2541.07	kJ	apple_health_import	2023-02-16 00:00:00+00
815	1	active_energy	1856.81	kJ	apple_health_import	2023-02-17 00:00:00+00
816	1	active_energy	1632.53	kJ	apple_health_import	2023-02-18 00:00:00+00
817	1	active_energy	380.74	kJ	apple_health_import	2023-02-19 00:00:00+00
818	1	active_energy	1945.18	kJ	apple_health_import	2023-02-20 00:00:00+00
819	1	active_energy	2766.12	kJ	apple_health_import	2023-02-21 00:00:00+00
820	1	active_energy	2995.81	kJ	apple_health_import	2023-02-22 00:00:00+00
821	1	active_energy	1939.97	kJ	apple_health_import	2023-02-23 00:00:00+00
822	1	active_energy	2540.28	kJ	apple_health_import	2023-02-24 00:00:00+00
823	1	active_energy	1129.49	kJ	apple_health_import	2023-02-25 00:00:00+00
824	1	active_energy	340.99	kJ	apple_health_import	2023-02-26 00:00:00+00
825	1	active_energy	2175.85	kJ	apple_health_import	2023-02-27 00:00:00+00
826	1	active_energy	2731.53	kJ	apple_health_import	2023-02-28 00:00:00+00
827	1	active_energy	2781.25	kJ	apple_health_import	2023-03-01 00:00:00+00
828	1	active_energy	1153.38	kJ	apple_health_import	2023-03-02 00:00:00+00
829	1	active_energy	2517.55	kJ	apple_health_import	2023-03-03 00:00:00+00
830	1	active_energy	1875.64	kJ	apple_health_import	2023-03-04 00:00:00+00
831	1	active_energy	428.94	kJ	apple_health_import	2023-03-05 00:00:00+00
832	1	active_energy	2089.24	kJ	apple_health_import	2023-03-06 00:00:00+00
833	1	active_energy	2403.57	kJ	apple_health_import	2023-03-07 00:00:00+00
834	1	active_energy	2370.32	kJ	apple_health_import	2023-03-08 00:00:00+00
835	1	active_energy	2783.93	kJ	apple_health_import	2023-03-09 00:00:00+00
836	1	active_energy	3999.11	kJ	apple_health_import	2023-03-10 00:00:00+00
837	1	active_energy	1527.85	kJ	apple_health_import	2023-03-11 00:00:00+00
838	1	active_energy	3931.73	kJ	apple_health_import	2023-03-12 00:00:00+00
839	1	active_energy	262.27	kJ	apple_health_import	2023-03-13 00:00:00+00
840	1	active_energy	719.65	kJ	apple_health_import	2023-03-14 00:00:00+00
841	1	active_energy	2330.83	kJ	apple_health_import	2023-03-15 00:00:00+00
842	1	active_energy	1434.86	kJ	apple_health_import	2023-03-16 00:00:00+00
843	1	active_energy	1840.38	kJ	apple_health_import	2023-03-17 00:00:00+00
844	1	active_energy	1328.64	kJ	apple_health_import	2023-03-18 00:00:00+00
845	1	active_energy	543.88	kJ	apple_health_import	2023-03-19 00:00:00+00
846	1	active_energy	2359.78	kJ	apple_health_import	2023-03-20 00:00:00+00
847	1	active_energy	1952.93	kJ	apple_health_import	2023-03-21 00:00:00+00
848	1	active_energy	2274.44	kJ	apple_health_import	2023-03-22 00:00:00+00
849	1	active_energy	2420.89	kJ	apple_health_import	2023-03-23 00:00:00+00
850	1	active_energy	1051.91	kJ	apple_health_import	2023-03-24 00:00:00+00
851	1	active_energy	290.77	kJ	apple_health_import	2023-03-25 00:00:00+00
852	1	active_energy	510.94	kJ	apple_health_import	2023-03-26 00:00:00+00
853	1	active_energy	2277.73	kJ	apple_health_import	2023-03-26 23:00:00+00
854	1	active_energy	2726.61	kJ	apple_health_import	2023-03-27 23:00:00+00
855	1	active_energy	1738.63	kJ	apple_health_import	2023-03-28 23:00:00+00
856	1	active_energy	2738.71	kJ	apple_health_import	2023-03-29 23:00:00+00
857	1	active_energy	2334.67	kJ	apple_health_import	2023-03-30 23:00:00+00
858	1	active_energy	1451.85	kJ	apple_health_import	2023-03-31 23:00:00+00
859	1	active_energy	985.72	kJ	apple_health_import	2023-04-02 23:00:00+00
860	1	active_energy	2111.96	kJ	apple_health_import	2023-04-03 23:00:00+00
861	1	active_energy	2452.09	kJ	apple_health_import	2023-04-04 23:00:00+00
862	1	active_energy	1946.12	kJ	apple_health_import	2023-04-05 23:00:00+00
863	1	active_energy	1893.39	kJ	apple_health_import	2023-04-06 23:00:00+00
864	1	active_energy	526.62	kJ	apple_health_import	2023-04-07 23:00:00+00
865	1	active_energy	514.63	kJ	apple_health_import	2023-04-08 23:00:00+00
866	1	active_energy	497.90	kJ	apple_health_import	2023-04-09 23:00:00+00
867	1	active_energy	2301.20	kJ	apple_health_import	2023-04-10 23:00:00+00
868	1	active_energy	2805.81	kJ	apple_health_import	2023-04-11 23:00:00+00
869	1	active_energy	3472.72	kJ	apple_health_import	2023-04-12 23:00:00+00
870	1	active_energy	2521.86	kJ	apple_health_import	2023-04-13 23:00:00+00
871	1	active_energy	338.57	kJ	apple_health_import	2023-04-14 23:00:00+00
872	1	active_energy	34.31	kJ	apple_health_import	2023-04-15 23:00:00+00
873	1	active_energy	1355.62	kJ	apple_health_import	2023-04-16 23:00:00+00
874	1	active_energy	3029.22	kJ	apple_health_import	2023-04-17 23:00:00+00
875	1	active_energy	1962.30	kJ	apple_health_import	2023-04-18 23:00:00+00
876	1	active_energy	2213.34	kJ	apple_health_import	2023-04-19 23:00:00+00
877	1	active_energy	3472.72	kJ	apple_health_import	2023-04-20 23:00:00+00
878	1	active_energy	935.48	kJ	apple_health_import	2023-04-21 23:00:00+00
879	1	active_energy	564.84	kJ	apple_health_import	2023-04-22 23:00:00+00
880	1	active_energy	1246.83	kJ	apple_health_import	2023-04-23 23:00:00+00
881	1	active_energy	1815.86	kJ	apple_health_import	2023-04-24 23:00:00+00
882	1	active_energy	3610.79	kJ	apple_health_import	2023-04-25 23:00:00+00
883	1	active_energy	1874.43	kJ	apple_health_import	2023-04-26 23:00:00+00
884	1	active_energy	2004.14	kJ	apple_health_import	2023-04-27 23:00:00+00
885	1	active_energy	2476.93	kJ	apple_health_import	2023-04-28 23:00:00+00
886	1	active_energy	987.42	kJ	apple_health_import	2023-04-29 23:00:00+00
887	1	active_energy	1991.58	kJ	apple_health_import	2023-04-30 23:00:00+00
888	1	active_energy	1736.36	kJ	apple_health_import	2023-05-01 23:00:00+00
889	1	active_energy	2393.25	kJ	apple_health_import	2023-05-03 23:00:00+00
890	1	active_energy	2899.51	kJ	apple_health_import	2023-05-04 23:00:00+00
891	1	active_energy	1602.47	kJ	apple_health_import	2023-05-05 23:00:00+00
892	1	active_energy	3363.94	kJ	apple_health_import	2023-05-06 23:00:00+00
893	1	active_energy	234.30	kJ	apple_health_import	2023-05-07 23:00:00+00
894	1	active_energy	2497.85	kJ	apple_health_import	2023-05-08 23:00:00+00
895	1	active_energy	1912.09	kJ	apple_health_import	2023-05-09 23:00:00+00
896	1	active_energy	1736.36	kJ	apple_health_import	2023-05-10 23:00:00+00
897	1	active_energy	2397.43	kJ	apple_health_import	2023-05-11 23:00:00+00
898	1	active_energy	878.64	kJ	apple_health_import	2023-05-12 23:00:00+00
899	1	active_energy	2962.27	kJ	apple_health_import	2023-05-15 23:00:00+00
900	1	active_energy	3230.05	kJ	apple_health_import	2023-05-16 23:00:00+00
901	1	active_energy	2430.90	kJ	apple_health_import	2023-05-17 23:00:00+00
902	1	active_energy	2389.06	kJ	apple_health_import	2023-05-18 23:00:00+00
903	1	active_energy	2615.00	kJ	apple_health_import	2023-05-19 23:00:00+00
904	1	active_energy	1527.16	kJ	apple_health_import	2023-05-20 23:00:00+00
905	1	active_energy	2359.78	kJ	apple_health_import	2023-05-21 23:00:00+00
906	1	active_energy	2857.67	kJ	apple_health_import	2023-05-22 23:00:00+00
907	1	active_energy	1962.30	kJ	apple_health_import	2023-05-23 23:00:00+00
908	1	active_energy	1439.30	kJ	apple_health_import	2023-05-24 23:00:00+00
909	1	active_energy	2870.22	kJ	apple_health_import	2023-05-25 23:00:00+00
910	1	active_energy	384.93	kJ	apple_health_import	2023-05-26 23:00:00+00
911	1	active_energy	1251.02	kJ	apple_health_import	2023-05-27 23:00:00+00
912	1	active_energy	1092.02	kJ	apple_health_import	2023-05-28 23:00:00+00
913	1	active_energy	2050.16	kJ	apple_health_import	2023-05-29 23:00:00+00
914	1	active_energy	1958.11	kJ	apple_health_import	2023-05-30 23:00:00+00
915	1	active_energy	1560.63	kJ	apple_health_import	2023-05-31 23:00:00+00
916	1	active_energy	1418.38	kJ	apple_health_import	2023-06-01 23:00:00+00
917	1	active_energy	1949.74	kJ	apple_health_import	2023-06-02 23:00:00+00
918	1	active_energy	782.41	kJ	apple_health_import	2023-06-03 23:00:00+00
919	1	active_energy	1192.08	kJ	apple_health_import	2023-06-04 23:00:00+00
920	1	active_energy	2159.47	kJ	apple_health_import	2023-06-05 23:00:00+00
921	1	active_energy	2436.62	kJ	apple_health_import	2023-06-06 23:00:00+00
922	1	active_energy	2225.21	kJ	apple_health_import	2023-06-07 23:00:00+00
923	1	active_energy	2243.74	kJ	apple_health_import	2023-06-08 23:00:00+00
924	1	active_energy	1756.55	kJ	apple_health_import	2023-06-09 23:00:00+00
925	1	active_energy	413.35	kJ	apple_health_import	2023-06-10 23:00:00+00
926	1	active_energy	2171.03	kJ	apple_health_import	2023-06-11 23:00:00+00
927	1	active_energy	1152.49	kJ	apple_health_import	2023-06-12 23:00:00+00
928	1	active_energy	1665.02	kJ	apple_health_import	2023-06-13 23:00:00+00
929	1	active_energy	1937.19	kJ	apple_health_import	2023-06-14 23:00:00+00
930	1	active_energy	2243.19	kJ	apple_health_import	2023-06-15 23:00:00+00
931	1	active_energy	1092.13	kJ	apple_health_import	2023-06-16 23:00:00+00
932	1	active_energy	667.08	kJ	apple_health_import	2023-06-17 23:00:00+00
933	1	active_energy	339.86	kJ	apple_health_import	2023-06-18 23:00:00+00
934	1	active_energy	3788.94	kJ	apple_health_import	2023-06-19 23:00:00+00
935	1	active_energy	2782.68	kJ	apple_health_import	2023-06-20 23:00:00+00
936	1	active_energy	1400.15	kJ	apple_health_import	2023-06-21 23:00:00+00
937	1	active_energy	700.13	kJ	apple_health_import	2023-06-22 23:00:00+00
938	1	active_energy	2696.68	kJ	apple_health_import	2023-06-23 23:00:00+00
939	1	active_energy	1291.29	kJ	apple_health_import	2023-06-24 23:00:00+00
940	1	active_energy	1335.28	kJ	apple_health_import	2023-06-25 23:00:00+00
941	1	active_energy	3044.47	kJ	apple_health_import	2023-06-26 23:00:00+00
942	1	active_energy	3199.54	kJ	apple_health_import	2023-06-27 23:00:00+00
943	1	active_energy	2365.35	kJ	apple_health_import	2023-06-28 23:00:00+00
944	1	active_energy	2624.95	kJ	apple_health_import	2023-06-29 23:00:00+00
945	1	active_energy	1465.19	kJ	apple_health_import	2023-06-30 23:00:00+00
946	1	active_energy	1521.29	kJ	apple_health_import	2023-07-01 23:00:00+00
947	1	active_energy	1722.26	kJ	apple_health_import	2023-07-02 23:00:00+00
948	1	active_energy	2694.74	kJ	apple_health_import	2023-07-03 23:00:00+00
949	1	active_energy	2396.55	kJ	apple_health_import	2023-07-04 23:00:00+00
950	1	active_energy	12.55	kJ	apple_health_import	2023-07-05 23:00:00+00
951	1	active_energy	861.90	kJ	apple_health_import	2023-07-06 23:00:00+00
952	1	active_energy	2012.50	kJ	apple_health_import	2023-07-07 23:00:00+00
953	1	active_energy	957.67	kJ	apple_health_import	2023-07-08 23:00:00+00
954	1	active_energy	2786.97	kJ	apple_health_import	2023-07-09 23:00:00+00
955	1	active_energy	2751.00	kJ	apple_health_import	2023-07-10 23:00:00+00
956	1	active_energy	612.82	kJ	apple_health_import	2023-07-11 23:00:00+00
957	1	active_energy	1513.33	kJ	apple_health_import	2023-07-12 23:00:00+00
958	1	active_energy	2702.51	kJ	apple_health_import	2023-07-13 23:00:00+00
959	1	active_energy	1431.02	kJ	apple_health_import	2023-07-14 23:00:00+00
960	1	active_energy	2861.50	kJ	apple_health_import	2023-07-15 23:00:00+00
961	1	active_energy	1040.60	kJ	apple_health_import	2023-07-16 23:00:00+00
962	1	active_energy	2371.00	kJ	apple_health_import	2023-07-17 23:00:00+00
963	1	active_energy	1948.88	kJ	apple_health_import	2023-07-18 23:00:00+00
964	1	active_energy	3203.02	kJ	apple_health_import	2023-07-19 23:00:00+00
965	1	active_energy	1669.85	kJ	apple_health_import	2023-07-20 23:00:00+00
966	1	active_energy	610.67	kJ	apple_health_import	2023-07-21 23:00:00+00
967	1	active_energy	548.10	kJ	apple_health_import	2023-07-22 23:00:00+00
968	1	active_energy	1953.93	kJ	apple_health_import	2023-07-23 23:00:00+00
969	1	active_energy	2868.87	kJ	apple_health_import	2023-07-24 23:00:00+00
970	1	active_energy	1559.26	kJ	apple_health_import	2023-07-25 23:00:00+00
971	1	active_energy	2459.60	kJ	apple_health_import	2023-07-26 23:00:00+00
972	1	active_energy	2493.54	kJ	apple_health_import	2023-07-27 23:00:00+00
973	1	active_energy	1075.61	kJ	apple_health_import	2023-07-28 23:00:00+00
974	1	active_energy	782.41	kJ	apple_health_import	2023-07-29 23:00:00+00
975	1	active_energy	2427.73	kJ	apple_health_import	2023-07-30 23:00:00+00
976	1	active_energy	1318.77	kJ	apple_health_import	2023-07-31 23:00:00+00
977	1	active_energy	2792.36	kJ	apple_health_import	2023-08-01 23:00:00+00
978	1	active_energy	1733.38	kJ	apple_health_import	2023-08-02 23:00:00+00
979	1	active_energy	1857.70	kJ	apple_health_import	2023-08-03 23:00:00+00
980	1	active_energy	229.39	kJ	apple_health_import	2023-08-04 23:00:00+00
981	1	active_energy	1212.83	kJ	apple_health_import	2023-08-05 23:00:00+00
982	1	active_energy	2137.50	kJ	apple_health_import	2023-08-06 23:00:00+00
983	1	active_energy	3889.41	kJ	apple_health_import	2023-08-07 23:00:00+00
984	1	active_energy	2444.61	kJ	apple_health_import	2023-08-08 23:00:00+00
985	1	active_energy	2109.66	kJ	apple_health_import	2023-08-09 23:00:00+00
986	1	active_energy	1967.69	kJ	apple_health_import	2023-08-10 23:00:00+00
987	1	active_energy	3168.78	kJ	apple_health_import	2023-08-11 23:00:00+00
988	1	active_energy	686.18	kJ	apple_health_import	2023-08-12 23:00:00+00
989	1	active_energy	1005.68	kJ	apple_health_import	2023-08-13 23:00:00+00
990	1	active_energy	2224.06	kJ	apple_health_import	2023-08-14 23:00:00+00
991	1	active_energy	2510.77	kJ	apple_health_import	2023-08-15 23:00:00+00
992	1	active_energy	2788.07	kJ	apple_health_import	2023-08-16 23:00:00+00
993	1	active_energy	2844.23	kJ	apple_health_import	2023-08-17 23:00:00+00
994	1	active_energy	1454.82	kJ	apple_health_import	2023-08-18 23:00:00+00
995	1	active_energy	639.98	kJ	apple_health_import	2023-08-19 23:00:00+00
996	1	active_energy	3057.52	kJ	apple_health_import	2023-08-20 23:00:00+00
997	1	active_energy	2858.98	kJ	apple_health_import	2023-08-21 23:00:00+00
998	1	active_energy	3524.19	kJ	apple_health_import	2023-08-22 23:00:00+00
999	1	active_energy	2578.97	kJ	apple_health_import	2023-08-23 23:00:00+00
1000	1	active_energy	1478.48	kJ	apple_health_import	2023-08-24 23:00:00+00
1001	1	active_energy	1204.65	kJ	apple_health_import	2023-08-25 23:00:00+00
1002	1	active_energy	376.04	kJ	apple_health_import	2023-08-26 23:00:00+00
1003	1	active_energy	683.61	kJ	apple_health_import	2023-08-27 23:00:00+00
1004	1	active_energy	776.90	kJ	apple_health_import	2023-08-28 23:00:00+00
1005	1	active_energy	1149.39	kJ	apple_health_import	2023-08-29 23:00:00+00
1006	1	active_energy	1212.41	kJ	apple_health_import	2023-08-30 23:00:00+00
1007	1	active_energy	327.92	kJ	apple_health_import	2023-08-31 23:00:00+00
1008	1	active_energy	1794.88	kJ	apple_health_import	2023-09-01 23:00:00+00
1009	1	active_energy	945.48	kJ	apple_health_import	2023-09-02 23:00:00+00
1010	1	active_energy	1136.79	kJ	apple_health_import	2023-09-03 23:00:00+00
1011	1	active_energy	594.76	kJ	apple_health_import	2023-09-04 23:00:00+00
1012	1	active_energy	1476.18	kJ	apple_health_import	2023-09-05 23:00:00+00
1013	1	active_energy	2244.51	kJ	apple_health_import	2023-09-06 23:00:00+00
1014	1	active_energy	1804.33	kJ	apple_health_import	2023-09-07 23:00:00+00
1015	1	active_energy	739.64	kJ	apple_health_import	2023-09-08 23:00:00+00
1016	1	active_energy	1179.89	kJ	apple_health_import	2023-09-09 23:00:00+00
1017	1	active_energy	3252.24	kJ	apple_health_import	2023-09-10 23:00:00+00
1018	1	active_energy	759.84	kJ	apple_health_import	2023-09-11 23:00:00+00
1019	1	active_energy	779.27	kJ	apple_health_import	2023-09-12 23:00:00+00
1020	1	active_energy	886.32	kJ	apple_health_import	2023-09-13 23:00:00+00
1021	1	active_energy	326.35	kJ	apple_health_import	2023-09-14 23:00:00+00
1022	1	active_energy	238.49	kJ	apple_health_import	2023-09-15 23:00:00+00
1023	1	active_energy	16.74	kJ	apple_health_import	2023-09-16 23:00:00+00
1024	1	active_energy	1433.59	kJ	apple_health_import	2023-09-17 23:00:00+00
1025	1	active_energy	1148.22	kJ	apple_health_import	2023-09-18 23:00:00+00
1026	1	active_energy	1331.33	kJ	apple_health_import	2023-09-19 23:00:00+00
1027	1	active_energy	587.21	kJ	apple_health_import	2023-09-20 23:00:00+00
1028	1	active_energy	323.90	kJ	apple_health_import	2023-09-21 23:00:00+00
1029	1	active_energy	1482.20	kJ	apple_health_import	2023-09-22 23:00:00+00
1030	1	active_energy	706.58	kJ	apple_health_import	2023-09-23 23:00:00+00
1031	1	active_energy	952.21	kJ	apple_health_import	2023-09-24 23:00:00+00
1032	1	active_energy	916.33	kJ	apple_health_import	2023-09-25 23:00:00+00
1033	1	active_energy	817.70	kJ	apple_health_import	2023-09-26 23:00:00+00
1034	1	active_energy	456.79	kJ	apple_health_import	2023-09-27 23:00:00+00
1035	1	active_energy	1158.24	kJ	apple_health_import	2023-09-28 23:00:00+00
1036	1	active_energy	429.25	kJ	apple_health_import	2023-09-29 23:00:00+00
1037	1	active_energy	586.46	kJ	apple_health_import	2023-09-30 23:00:00+00
1038	1	active_energy	1421.51	kJ	apple_health_import	2023-10-01 23:00:00+00
1039	1	active_energy	1465.94	kJ	apple_health_import	2023-10-02 23:00:00+00
1040	1	active_energy	502.08	kJ	apple_health_import	2023-10-03 23:00:00+00
1041	1	active_energy	633.28	kJ	apple_health_import	2023-10-04 23:00:00+00
1042	1	active_energy	266.60	kJ	apple_health_import	2023-10-05 23:00:00+00
1043	1	active_energy	1456.03	kJ	apple_health_import	2023-10-06 23:00:00+00
1044	1	active_energy	464.42	kJ	apple_health_import	2023-10-07 23:00:00+00
1045	1	active_energy	3284.71	kJ	apple_health_import	2023-10-08 23:00:00+00
1046	1	active_energy	531.88	kJ	apple_health_import	2023-10-09 23:00:00+00
1047	1	active_energy	1071.53	kJ	apple_health_import	2023-10-10 23:00:00+00
1048	1	active_energy	1581.18	kJ	apple_health_import	2023-10-11 23:00:00+00
1049	1	active_energy	1169.87	kJ	apple_health_import	2023-10-12 23:00:00+00
1050	1	active_energy	698.86	kJ	apple_health_import	2023-10-13 23:00:00+00
1051	1	active_energy	211.74	kJ	apple_health_import	2023-10-14 23:00:00+00
1052	1	active_energy	500.71	kJ	apple_health_import	2023-10-15 23:00:00+00
1053	1	active_energy	1007.01	kJ	apple_health_import	2023-10-16 23:00:00+00
1054	1	active_energy	1006.90	kJ	apple_health_import	2023-10-17 23:00:00+00
1055	1	active_energy	1171.52	kJ	apple_health_import	2023-10-18 23:00:00+00
1056	1	active_energy	1104.58	kJ	apple_health_import	2023-10-19 23:00:00+00
1057	1	active_energy	1225.91	kJ	apple_health_import	2023-10-20 23:00:00+00
1058	1	active_energy	2545.68	kJ	apple_health_import	2023-10-21 23:00:00+00
1059	1	active_energy	2618.42	kJ	apple_health_import	2023-10-22 23:00:00+00
1060	1	active_energy	1669.53	kJ	apple_health_import	2023-10-23 23:00:00+00
1061	1	active_energy	1712.86	kJ	apple_health_import	2023-10-24 23:00:00+00
1062	1	active_energy	2830.22	kJ	apple_health_import	2023-10-25 23:00:00+00
1063	1	active_energy	1105.68	kJ	apple_health_import	2023-10-26 23:00:00+00
1064	1	active_energy	2393.25	kJ	apple_health_import	2023-10-27 23:00:00+00
1065	1	active_energy	3029.22	kJ	apple_health_import	2023-10-28 23:00:00+00
1066	1	active_energy	1953.93	kJ	apple_health_import	2023-10-30 00:00:00+00
1067	1	active_energy	683.69	kJ	apple_health_import	2023-10-31 00:00:00+00
1068	1	active_energy	787.69	kJ	apple_health_import	2023-11-01 00:00:00+00
1069	1	active_energy	385.97	kJ	apple_health_import	2023-11-02 00:00:00+00
1070	1	active_energy	943.66	kJ	apple_health_import	2023-11-03 00:00:00+00
1071	1	active_energy	336.18	kJ	apple_health_import	2023-11-04 00:00:00+00
1072	1	active_energy	592.68	kJ	apple_health_import	2023-11-05 00:00:00+00
1073	1	active_energy	499.62	kJ	apple_health_import	2023-11-06 00:00:00+00
1074	1	active_energy	723.20	kJ	apple_health_import	2023-11-07 00:00:00+00
1075	1	active_energy	564.20	kJ	apple_health_import	2023-11-08 00:00:00+00
1076	1	active_energy	208.64	kJ	apple_health_import	2023-11-09 00:00:00+00
1077	1	active_energy	597.58	kJ	apple_health_import	2023-11-10 00:00:00+00
1078	1	active_energy	599.13	kJ	apple_health_import	2023-11-11 00:00:00+00
1079	1	active_energy	1043.64	kJ	apple_health_import	2023-11-12 00:00:00+00
1080	1	active_energy	837.57	kJ	apple_health_import	2023-11-13 00:00:00+00
1081	1	active_energy	733.16	kJ	apple_health_import	2023-11-14 00:00:00+00
1082	1	active_energy	548.10	kJ	apple_health_import	2023-11-15 00:00:00+00
1083	1	active_energy	999.76	kJ	apple_health_import	2023-11-16 00:00:00+00
1084	1	active_energy	641.92	kJ	apple_health_import	2023-11-17 00:00:00+00
1085	1	active_energy	1319.87	kJ	apple_health_import	2023-11-18 00:00:00+00
1086	1	active_energy	824.44	kJ	apple_health_import	2023-11-19 00:00:00+00
1087	1	active_energy	818.43	kJ	apple_health_import	2023-11-20 00:00:00+00
1088	1	active_energy	1866.56	kJ	apple_health_import	2023-11-21 00:00:00+00
1089	1	active_energy	947.33	kJ	apple_health_import	2023-11-22 00:00:00+00
1090	1	active_energy	881.16	kJ	apple_health_import	2023-11-23 00:00:00+00
1091	1	active_energy	688.29	kJ	apple_health_import	2023-11-24 00:00:00+00
1092	1	active_energy	1040.27	kJ	apple_health_import	2023-11-25 00:00:00+00
1093	1	active_energy	1206.28	kJ	apple_health_import	2023-11-26 00:00:00+00
1094	1	active_energy	850.39	kJ	apple_health_import	2023-11-27 00:00:00+00
1095	1	active_energy	784.61	kJ	apple_health_import	2023-11-28 00:00:00+00
1096	1	active_energy	1142.10	kJ	apple_health_import	2023-11-29 00:00:00+00
1097	1	active_energy	1262.11	kJ	apple_health_import	2023-11-30 00:00:00+00
1098	1	active_energy	489.61	kJ	apple_health_import	2023-12-01 00:00:00+00
1099	1	active_energy	1083.94	kJ	apple_health_import	2023-12-02 00:00:00+00
1100	1	active_energy	830.08	kJ	apple_health_import	2023-12-03 00:00:00+00
1101	1	active_energy	3284.15	kJ	apple_health_import	2023-12-04 00:00:00+00
1102	1	active_energy	3701.56	kJ	apple_health_import	2023-12-05 00:00:00+00
1103	1	active_energy	4998.43	kJ	apple_health_import	2023-12-06 00:00:00+00
1104	1	active_energy	12748.73	kJ	apple_health_import	2023-12-07 00:00:00+00
1105	1	active_energy	2643.13	kJ	apple_health_import	2023-12-08 00:00:00+00
1106	1	active_energy	2454.15	kJ	apple_health_import	2023-12-09 00:00:00+00
1107	1	active_energy	2409.31	kJ	apple_health_import	2023-12-10 00:00:00+00
1108	1	active_energy	11548.71	kJ	apple_health_import	2023-12-11 00:00:00+00
1109	1	active_energy	10950.93	kJ	apple_health_import	2023-12-12 00:00:00+00
1110	1	active_energy	4553.54	kJ	apple_health_import	2023-12-13 00:00:00+00
1111	1	active_energy	15844.83	kJ	apple_health_import	2023-12-14 00:00:00+00
1112	1	active_energy	4677.54	kJ	apple_health_import	2023-12-15 00:00:00+00
1113	1	active_energy	11438.65	kJ	apple_health_import	2023-12-16 00:00:00+00
1114	1	active_energy	7312.07	kJ	apple_health_import	2023-12-17 00:00:00+00
1115	1	active_energy	12892.00	kJ	apple_health_import	2023-12-18 00:00:00+00
1116	1	active_energy	16527.75	kJ	apple_health_import	2023-12-19 00:00:00+00
1117	1	active_energy	5203.98	kJ	apple_health_import	2023-12-20 00:00:00+00
1118	1	active_energy	10086.68	kJ	apple_health_import	2023-12-21 00:00:00+00
1119	1	active_energy	9012.63	kJ	apple_health_import	2023-12-22 00:00:00+00
1120	1	active_energy	9945.81	kJ	apple_health_import	2023-12-23 00:00:00+00
1121	1	active_energy	920.08	kJ	apple_health_import	2023-12-24 00:00:00+00
1122	1	active_energy	9709.72	kJ	apple_health_import	2023-12-25 00:00:00+00
1123	1	active_energy	10228.09	kJ	apple_health_import	2023-12-26 00:00:00+00
1124	1	active_energy	9971.06	kJ	apple_health_import	2023-12-27 00:00:00+00
1125	1	active_energy	10433.15	kJ	apple_health_import	2023-12-28 00:00:00+00
1126	1	active_energy	9392.60	kJ	apple_health_import	2023-12-29 00:00:00+00
1127	1	active_energy	12175.31	kJ	apple_health_import	2023-12-30 00:00:00+00
1128	1	active_energy	6799.96	kJ	apple_health_import	2023-12-31 00:00:00+00
1129	1	active_energy	3052.17	kJ	apple_health_import	2024-01-01 00:00:00+00
1130	1	active_energy	9289.04	kJ	apple_health_import	2024-01-02 00:00:00+00
1131	1	active_energy	10614.94	kJ	apple_health_import	2024-01-03 00:00:00+00
1132	1	active_energy	1899.73	kJ	apple_health_import	2024-01-04 00:00:00+00
1133	1	active_energy	10716.85	kJ	apple_health_import	2024-01-05 00:00:00+00
1134	1	active_energy	12952.53	kJ	apple_health_import	2024-01-06 00:00:00+00
1135	1	active_energy	2915.92	kJ	apple_health_import	2024-01-07 00:00:00+00
1136	1	active_energy	10775.59	kJ	apple_health_import	2024-01-08 00:00:00+00
1137	1	active_energy	3965.87	kJ	apple_health_import	2024-01-09 00:00:00+00
1138	1	active_energy	2053.72	kJ	apple_health_import	2024-01-10 00:00:00+00
1139	1	active_energy	3357.92	kJ	apple_health_import	2024-01-11 00:00:00+00
1140	1	active_energy	3664.23	kJ	apple_health_import	2024-01-12 00:00:00+00
1141	1	active_energy	1229.61	kJ	apple_health_import	2024-01-13 00:00:00+00
1142	1	vo2_max	34.32	mL/kg/min	apple_health_import	2022-08-01 23:00:00+00
1143	1	vo2_max	35.61	mL/kg/min	apple_health_import	2022-08-18 23:00:00+00
1144	1	vo2_max	35.64	mL/kg/min	apple_health_import	2022-08-29 23:00:00+00
1145	1	vo2_max	37.08	mL/kg/min	apple_health_import	2022-09-05 23:00:00+00
1146	1	vo2_max	41.56	mL/kg/min	apple_health_import	2022-09-11 23:00:00+00
1147	1	vo2_max	41.77	mL/kg/min	apple_health_import	2022-09-12 23:00:00+00
1148	1	vo2_max	41.86	mL/kg/min	apple_health_import	2022-09-13 23:00:00+00
1149	1	vo2_max	42.19	mL/kg/min	apple_health_import	2022-09-17 23:00:00+00
1150	1	vo2_max	42.59	mL/kg/min	apple_health_import	2022-09-19 23:00:00+00
1151	1	vo2_max	42.45	mL/kg/min	apple_health_import	2022-09-21 23:00:00+00
1152	1	vo2_max	41.49	mL/kg/min	apple_health_import	2022-09-22 23:00:00+00
1153	1	vo2_max	42.31	mL/kg/min	apple_health_import	2022-09-26 23:00:00+00
1154	1	vo2_max	42.19	mL/kg/min	apple_health_import	2022-09-28 23:00:00+00
1155	1	vo2_max	42.20	mL/kg/min	apple_health_import	2022-09-29 23:00:00+00
1156	1	vo2_max	41.41	mL/kg/min	apple_health_import	2022-10-03 23:00:00+00
1157	1	vo2_max	39.19	mL/kg/min	apple_health_import	2022-10-04 23:00:00+00
1158	1	vo2_max	39.58	mL/kg/min	apple_health_import	2022-10-05 23:00:00+00
1159	1	vo2_max	39.63	mL/kg/min	apple_health_import	2022-10-06 23:00:00+00
1160	1	vo2_max	39.08	mL/kg/min	apple_health_import	2022-10-09 23:00:00+00
1161	1	vo2_max	39.05	mL/kg/min	apple_health_import	2022-10-10 23:00:00+00
1162	1	vo2_max	38.80	mL/kg/min	apple_health_import	2022-10-12 23:00:00+00
1163	1	vo2_max	39.21	mL/kg/min	apple_health_import	2022-10-14 23:00:00+00
1164	1	vo2_max	39.03	mL/kg/min	apple_health_import	2022-10-16 23:00:00+00
1165	1	vo2_max	39.25	mL/kg/min	apple_health_import	2022-10-18 23:00:00+00
1166	1	vo2_max	39.19	mL/kg/min	apple_health_import	2022-10-19 23:00:00+00
1167	1	vo2_max	38.96	mL/kg/min	apple_health_import	2022-10-20 23:00:00+00
1168	1	vo2_max	38.80	mL/kg/min	apple_health_import	2022-11-14 00:00:00+00
1169	1	vo2_max	38.88	mL/kg/min	apple_health_import	2022-11-15 00:00:00+00
1170	1	vo2_max	39.81	mL/kg/min	apple_health_import	2022-11-16 00:00:00+00
1171	1	vo2_max	39.96	mL/kg/min	apple_health_import	2022-11-18 00:00:00+00
1172	1	vo2_max	39.89	mL/kg/min	apple_health_import	2022-11-21 00:00:00+00
1173	1	vo2_max	40.11	mL/kg/min	apple_health_import	2022-11-22 00:00:00+00
1174	1	vo2_max	40.04	mL/kg/min	apple_health_import	2022-11-23 00:00:00+00
1175	1	vo2_max	39.99	mL/kg/min	apple_health_import	2022-11-24 00:00:00+00
1176	1	vo2_max	40.00	mL/kg/min	apple_health_import	2022-11-25 00:00:00+00
1177	1	vo2_max	40.31	mL/kg/min	apple_health_import	2022-11-26 00:00:00+00
1178	1	vo2_max	40.25	mL/kg/min	apple_health_import	2022-11-28 00:00:00+00
1179	1	vo2_max	40.10	mL/kg/min	apple_health_import	2022-11-30 00:00:00+00
1180	1	vo2_max	40.02	mL/kg/min	apple_health_import	2022-12-01 00:00:00+00
1181	1	vo2_max	40.24	mL/kg/min	apple_health_import	2022-12-02 00:00:00+00
1182	1	vo2_max	40.29	mL/kg/min	apple_health_import	2022-12-07 00:00:00+00
1183	1	vo2_max	40.31	mL/kg/min	apple_health_import	2022-12-08 00:00:00+00
1184	1	vo2_max	40.62	mL/kg/min	apple_health_import	2022-12-09 00:00:00+00
1185	1	vo2_max	41.08	mL/kg/min	apple_health_import	2022-12-11 00:00:00+00
1186	1	vo2_max	40.81	mL/kg/min	apple_health_import	2022-12-13 00:00:00+00
1187	1	vo2_max	40.82	mL/kg/min	apple_health_import	2022-12-14 00:00:00+00
1188	1	vo2_max	40.91	mL/kg/min	apple_health_import	2022-12-15 00:00:00+00
1189	1	vo2_max	41.01	mL/kg/min	apple_health_import	2022-12-21 00:00:00+00
1190	1	vo2_max	40.59	mL/kg/min	apple_health_import	2022-12-27 00:00:00+00
1191	1	vo2_max	40.13	mL/kg/min	apple_health_import	2023-01-03 00:00:00+00
1192	1	vo2_max	40.19	mL/kg/min	apple_health_import	2023-01-04 00:00:00+00
1193	1	vo2_max	39.31	mL/kg/min	apple_health_import	2023-01-06 00:00:00+00
1194	1	vo2_max	38.70	mL/kg/min	apple_health_import	2023-01-10 00:00:00+00
1195	1	vo2_max	38.72	mL/kg/min	apple_health_import	2023-01-11 00:00:00+00
1196	1	vo2_max	38.66	mL/kg/min	apple_health_import	2023-01-12 00:00:00+00
1197	1	vo2_max	38.77	mL/kg/min	apple_health_import	2023-01-13 00:00:00+00
1198	1	vo2_max	38.97	mL/kg/min	apple_health_import	2023-01-14 00:00:00+00
1199	1	vo2_max	39.07	mL/kg/min	apple_health_import	2023-01-17 00:00:00+00
1200	1	vo2_max	39.11	mL/kg/min	apple_health_import	2023-01-18 00:00:00+00
1201	1	vo2_max	39.59	mL/kg/min	apple_health_import	2023-01-19 00:00:00+00
1202	1	vo2_max	40.10	mL/kg/min	apple_health_import	2023-01-21 00:00:00+00
1203	1	vo2_max	40.51	mL/kg/min	apple_health_import	2023-01-26 00:00:00+00
1204	1	vo2_max	40.39	mL/kg/min	apple_health_import	2023-01-27 00:00:00+00
1205	1	vo2_max	40.37	mL/kg/min	apple_health_import	2023-01-30 00:00:00+00
1206	1	vo2_max	40.76	mL/kg/min	apple_health_import	2023-01-31 00:00:00+00
1207	1	vo2_max	40.57	mL/kg/min	apple_health_import	2023-02-01 00:00:00+00
1208	1	vo2_max	40.39	mL/kg/min	apple_health_import	2023-02-02 00:00:00+00
1209	1	vo2_max	40.46	mL/kg/min	apple_health_import	2023-02-03 00:00:00+00
1210	1	vo2_max	40.75	mL/kg/min	apple_health_import	2023-02-04 00:00:00+00
1211	1	vo2_max	40.32	mL/kg/min	apple_health_import	2023-02-07 00:00:00+00
1212	1	vo2_max	40.34	mL/kg/min	apple_health_import	2023-02-08 00:00:00+00
1213	1	vo2_max	40.39	mL/kg/min	apple_health_import	2023-02-09 00:00:00+00
1214	1	vo2_max	40.83	mL/kg/min	apple_health_import	2023-02-10 00:00:00+00
1215	1	vo2_max	40.61	mL/kg/min	apple_health_import	2023-02-14 00:00:00+00
1216	1	vo2_max	40.76	mL/kg/min	apple_health_import	2023-02-15 00:00:00+00
1217	1	vo2_max	40.85	mL/kg/min	apple_health_import	2023-02-16 00:00:00+00
1218	1	vo2_max	41.09	mL/kg/min	apple_health_import	2023-02-17 00:00:00+00
1219	1	vo2_max	41.06	mL/kg/min	apple_health_import	2023-02-20 00:00:00+00
1220	1	vo2_max	41.29	mL/kg/min	apple_health_import	2023-02-23 00:00:00+00
1221	1	vo2_max	41.59	mL/kg/min	apple_health_import	2023-02-27 00:00:00+00
1222	1	vo2_max	41.32	mL/kg/min	apple_health_import	2023-02-28 00:00:00+00
1223	1	vo2_max	41.83	mL/kg/min	apple_health_import	2023-03-02 00:00:00+00
1224	1	vo2_max	41.73	mL/kg/min	apple_health_import	2023-03-06 00:00:00+00
1225	1	vo2_max	41.75	mL/kg/min	apple_health_import	2023-03-07 00:00:00+00
1226	1	vo2_max	41.80	mL/kg/min	apple_health_import	2023-03-08 00:00:00+00
1227	1	vo2_max	41.72	mL/kg/min	apple_health_import	2023-03-09 00:00:00+00
1228	1	vo2_max	41.36	mL/kg/min	apple_health_import	2023-03-12 00:00:00+00
1229	1	vo2_max	40.97	mL/kg/min	apple_health_import	2023-03-17 00:00:00+00
1230	1	vo2_max	41.41	mL/kg/min	apple_health_import	2023-03-20 00:00:00+00
1231	1	vo2_max	41.55	mL/kg/min	apple_health_import	2023-03-21 00:00:00+00
1232	1	vo2_max	41.54	mL/kg/min	apple_health_import	2023-03-22 00:00:00+00
1233	1	vo2_max	41.55	mL/kg/min	apple_health_import	2023-03-26 23:00:00+00
1234	1	vo2_max	41.78	mL/kg/min	apple_health_import	2023-03-27 23:00:00+00
1235	1	vo2_max	41.84	mL/kg/min	apple_health_import	2023-03-28 23:00:00+00
1236	1	vo2_max	42.34	mL/kg/min	apple_health_import	2023-04-02 23:00:00+00
1237	1	vo2_max	42.52	mL/kg/min	apple_health_import	2023-04-03 23:00:00+00
1238	1	vo2_max	42.69	mL/kg/min	apple_health_import	2023-04-04 23:00:00+00
1239	1	vo2_max	42.35	mL/kg/min	apple_health_import	2023-04-05 23:00:00+00
1240	1	vo2_max	42.02	mL/kg/min	apple_health_import	2023-06-23 23:00:00+00
1241	1	vo2_max	42.06	mL/kg/min	apple_health_import	2023-07-01 23:00:00+00
1242	1	vo2_max	41.39	mL/kg/min	apple_health_import	2023-07-09 23:00:00+00
1243	1	vo2_max	41.47	mL/kg/min	apple_health_import	2023-07-10 23:00:00+00
1244	1	vo2_max	41.04	mL/kg/min	apple_health_import	2023-07-17 23:00:00+00
1245	1	vo2_max	40.97	mL/kg/min	apple_health_import	2023-08-05 23:00:00+00
1246	1	vo2_max	41.08	mL/kg/min	apple_health_import	2023-08-25 23:00:00+00
1247	1	vo2_max	41.70	mL/kg/min	apple_health_import	2023-09-22 23:00:00+00
1248	1	vo2_max	42.11	mL/kg/min	apple_health_import	2023-09-30 23:00:00+00
1249	1	vo2_max	42.37	mL/kg/min	apple_health_import	2023-10-08 23:00:00+00
1250	1	vo2_max	41.70	mL/kg/min	apple_health_import	2023-10-11 23:00:00+00
1251	1	vo2_max	40.90	mL/kg/min	apple_health_import	2023-10-21 23:00:00+00
1252	1	vo2_max	39.08	mL/kg/min	apple_health_import	2023-10-22 23:00:00+00
1253	1	vo2_max	38.92	mL/kg/min	apple_health_import	2023-10-25 23:00:00+00
1254	1	vo2_max	39.93	mL/kg/min	apple_health_import	2023-11-03 00:00:00+00
1255	1	vo2_max	40.05	mL/kg/min	apple_health_import	2023-11-11 00:00:00+00
1256	1	vo2_max	40.43	mL/kg/min	apple_health_import	2023-11-12 00:00:00+00
1257	1	vo2_max	40.71	mL/kg/min	apple_health_import	2023-11-17 00:00:00+00
1258	1	vo2_max	41.09	mL/kg/min	apple_health_import	2023-11-18 00:00:00+00
1259	1	vo2_max	42.40	mL/kg/min	apple_health_import	2023-11-25 00:00:00+00
1260	1	vo2_max	42.64	mL/kg/min	apple_health_import	2023-11-26 00:00:00+00
1261	1	vo2_max	42.82	mL/kg/min	apple_health_import	2023-11-30 00:00:00+00
1262	1	vo2_max	42.28	mL/kg/min	apple_health_import	2023-12-02 00:00:00+00
1263	1	vo2_max	38.47	mL/kg/min	apple_health_import	2023-12-07 00:00:00+00
1264	1	vo2_max	37.59	mL/kg/min	apple_health_import	2023-12-17 00:00:00+00
1265	1	vo2_max	37.65	mL/kg/min	apple_health_import	2023-12-21 00:00:00+00
1266	1	vo2_max	37.37	mL/kg/min	apple_health_import	2023-12-26 00:00:00+00
1267	1	vo2_max	36.78	mL/kg/min	apple_health_import	2023-12-28 00:00:00+00
1268	1	vo2_max	36.84	mL/kg/min	apple_health_import	2023-12-29 00:00:00+00
1269	1	vo2_max	37.02	mL/kg/min	apple_health_import	2023-12-30 00:00:00+00
1270	1	vo2_max	37.52	mL/kg/min	apple_health_import	2023-12-31 00:00:00+00
1271	1	vo2_max	37.62	mL/kg/min	apple_health_import	2024-01-01 00:00:00+00
1272	1	vo2_max	37.53	mL/kg/min	apple_health_import	2024-01-02 00:00:00+00
1273	1	vo2_max	37.34	mL/kg/min	apple_health_import	2024-01-07 00:00:00+00
1274	1	flights_climbed	1.00	count	apple_health_import	2017-08-06 23:00:00+00
1275	1	flights_climbed	17.00	count	apple_health_import	2017-08-20 23:00:00+00
1276	1	flights_climbed	11.00	count	apple_health_import	2017-08-21 23:00:00+00
1277	1	flights_climbed	6.00	count	apple_health_import	2017-08-30 23:00:00+00
1278	1	flights_climbed	2.00	count	apple_health_import	2017-09-02 23:00:00+00
1279	1	flights_climbed	2.00	count	apple_health_import	2017-09-03 23:00:00+00
1280	1	flights_climbed	3.00	count	apple_health_import	2017-09-04 23:00:00+00
1281	1	flights_climbed	4.00	count	apple_health_import	2017-09-06 23:00:00+00
1282	1	flights_climbed	13.00	count	apple_health_import	2017-09-11 23:00:00+00
1283	1	flights_climbed	35.00	count	apple_health_import	2017-09-13 23:00:00+00
1284	1	flights_climbed	43.00	count	apple_health_import	2017-09-18 23:00:00+00
1285	1	flights_climbed	1.00	count	apple_health_import	2017-09-19 23:00:00+00
1286	1	flights_climbed	6.00	count	apple_health_import	2017-09-20 23:00:00+00
1287	1	flights_climbed	10.00	count	apple_health_import	2017-09-25 23:00:00+00
1288	1	flights_climbed	4.00	count	apple_health_import	2017-09-26 23:00:00+00
1289	1	flights_climbed	6.00	count	apple_health_import	2017-09-27 23:00:00+00
1290	1	flights_climbed	5.00	count	apple_health_import	2017-10-04 23:00:00+00
1291	1	flights_climbed	128.00	count	apple_health_import	2017-10-09 23:00:00+00
1292	1	flights_climbed	12.00	count	apple_health_import	2017-10-10 23:00:00+00
1293	1	flights_climbed	74.00	count	apple_health_import	2017-10-11 23:00:00+00
1294	1	flights_climbed	40.00	count	apple_health_import	2017-10-16 23:00:00+00
1295	1	flights_climbed	28.00	count	apple_health_import	2017-10-17 23:00:00+00
1296	1	flights_climbed	44.00	count	apple_health_import	2017-10-18 23:00:00+00
1297	1	flights_climbed	15.00	count	apple_health_import	2017-10-30 00:00:00+00
1298	1	flights_climbed	32.00	count	apple_health_import	2017-10-31 00:00:00+00
1299	1	flights_climbed	29.00	count	apple_health_import	2017-11-01 00:00:00+00
1300	1	flights_climbed	112.00	count	apple_health_import	2017-11-02 00:00:00+00
1301	1	flights_climbed	12.00	count	apple_health_import	2017-12-05 00:00:00+00
1302	1	flights_climbed	1.00	count	apple_health_import	2017-12-07 00:00:00+00
1303	1	flights_climbed	1.00	count	apple_health_import	2017-12-13 00:00:00+00
1304	1	flights_climbed	1.00	count	apple_health_import	2017-12-14 00:00:00+00
1305	1	flights_climbed	16.00	count	apple_health_import	2018-06-13 23:00:00+00
1306	1	flights_climbed	6.00	count	apple_health_import	2018-06-19 23:00:00+00
1307	1	flights_climbed	17.00	count	apple_health_import	2018-06-25 23:00:00+00
1308	1	flights_climbed	6.00	count	apple_health_import	2018-07-04 23:00:00+00
1309	1	flights_climbed	7.00	count	apple_health_import	2018-07-11 23:00:00+00
1310	1	flights_climbed	34.00	count	apple_health_import	2018-07-14 23:00:00+00
1311	1	flights_climbed	5.00	count	apple_health_import	2018-08-10 23:00:00+00
1312	1	flights_climbed	28.00	count	apple_health_import	2018-09-09 23:00:00+00
1313	1	flights_climbed	25.00	count	apple_health_import	2018-09-12 23:00:00+00
1314	1	flights_climbed	29.00	count	apple_health_import	2018-09-18 23:00:00+00
1315	1	flights_climbed	6.00	count	apple_health_import	2018-09-19 23:00:00+00
1316	1	flights_climbed	68.00	count	apple_health_import	2018-09-20 23:00:00+00
1317	1	flights_climbed	90.00	count	apple_health_import	2018-09-21 23:00:00+00
1318	1	flights_climbed	89.00	count	apple_health_import	2018-09-22 23:00:00+00
1319	1	flights_climbed	21.00	count	apple_health_import	2018-09-23 23:00:00+00
1320	1	flights_climbed	129.00	count	apple_health_import	2018-09-24 23:00:00+00
1321	1	flights_climbed	32.00	count	apple_health_import	2018-09-25 23:00:00+00
1322	1	flights_climbed	14.00	count	apple_health_import	2018-09-26 23:00:00+00
1323	1	flights_climbed	14.00	count	apple_health_import	2018-09-27 23:00:00+00
1324	1	flights_climbed	80.72	count	apple_health_import	2018-09-29 23:00:00+00
1325	1	flights_climbed	117.10	count	apple_health_import	2018-09-30 23:00:00+00
1326	1	flights_climbed	117.10	count	apple_health_import	2018-10-01 23:00:00+00
1327	1	flights_climbed	105.09	count	apple_health_import	2018-10-02 23:00:00+00
1328	1	flights_climbed	18.00	count	apple_health_import	2018-10-03 23:00:00+00
1329	1	flights_climbed	15.00	count	apple_health_import	2018-10-04 23:00:00+00
1330	1	flights_climbed	39.00	count	apple_health_import	2018-10-05 23:00:00+00
1331	1	flights_climbed	52.94	count	apple_health_import	2018-10-06 23:00:00+00
1332	1	flights_climbed	87.06	count	apple_health_import	2018-10-07 23:00:00+00
1333	1	flights_climbed	3.00	count	apple_health_import	2018-10-08 23:00:00+00
1334	1	flights_climbed	73.00	count	apple_health_import	2018-10-09 23:00:00+00
1335	1	flights_climbed	85.07	count	apple_health_import	2018-10-10 23:00:00+00
1336	1	flights_climbed	39.45	count	apple_health_import	2018-10-11 23:00:00+00
1337	1	flights_climbed	39.45	count	apple_health_import	2018-10-12 23:00:00+00
1338	1	flights_climbed	39.04	count	apple_health_import	2018-10-13 23:00:00+00
1339	1	flights_climbed	40.83	count	apple_health_import	2018-10-14 23:00:00+00
1340	1	flights_climbed	3.84	count	apple_health_import	2018-10-15 23:00:00+00
1341	1	flights_climbed	107.33	count	apple_health_import	2018-10-16 23:00:00+00
1342	1	flights_climbed	7.00	count	apple_health_import	2018-10-17 23:00:00+00
1343	1	flights_climbed	14.00	count	apple_health_import	2018-10-20 23:00:00+00
1344	1	flights_climbed	91.00	count	apple_health_import	2018-10-21 23:00:00+00
1345	1	flights_climbed	57.28	count	apple_health_import	2018-10-22 23:00:00+00
1346	1	flights_climbed	69.16	count	apple_health_import	2018-10-23 23:00:00+00
1347	1	flights_climbed	69.16	count	apple_health_import	2018-10-24 23:00:00+00
1348	1	flights_climbed	50.40	count	apple_health_import	2018-10-25 23:00:00+00
1349	1	flights_climbed	58.73	count	apple_health_import	2018-10-29 00:00:00+00
1350	1	flights_climbed	43.27	count	apple_health_import	2018-10-30 00:00:00+00
1351	1	flights_climbed	48.00	count	apple_health_import	2018-10-31 00:00:00+00
1352	1	flights_climbed	4.00	count	apple_health_import	2018-11-01 00:00:00+00
1353	1	flights_climbed	41.10	count	apple_health_import	2018-11-02 00:00:00+00
1354	1	flights_climbed	45.91	count	apple_health_import	2018-11-03 00:00:00+00
1355	1	flights_climbed	45.91	count	apple_health_import	2018-11-04 00:00:00+00
1356	1	flights_climbed	45.91	count	apple_health_import	2018-11-05 00:00:00+00
1357	1	flights_climbed	45.91	count	apple_health_import	2018-11-06 00:00:00+00
1358	1	flights_climbed	33.27	count	apple_health_import	2018-11-07 00:00:00+00
1359	1	flights_climbed	8.00	count	apple_health_import	2018-11-08 00:00:00+00
1360	1	flights_climbed	23.00	count	apple_health_import	2018-11-09 00:00:00+00
1361	1	flights_climbed	15.00	count	apple_health_import	2018-11-10 00:00:00+00
1362	1	flights_climbed	409.00	count	apple_health_import	2018-11-11 00:00:00+00
1363	1	flights_climbed	13.00	count	apple_health_import	2018-11-12 00:00:00+00
1364	1	flights_climbed	67.00	count	apple_health_import	2018-11-13 00:00:00+00
1365	1	flights_climbed	19.00	count	apple_health_import	2018-11-14 00:00:00+00
1366	1	flights_climbed	32.00	count	apple_health_import	2018-11-16 00:00:00+00
1367	1	flights_climbed	6.00	count	apple_health_import	2018-11-17 00:00:00+00
1368	1	flights_climbed	58.00	count	apple_health_import	2018-11-18 00:00:00+00
1369	1	flights_climbed	63.00	count	apple_health_import	2018-11-19 00:00:00+00
1370	1	flights_climbed	13.00	count	apple_health_import	2018-11-20 00:00:00+00
1371	1	flights_climbed	109.00	count	apple_health_import	2018-11-21 00:00:00+00
1372	1	flights_climbed	80.00	count	apple_health_import	2018-11-22 00:00:00+00
1373	1	flights_climbed	28.00	count	apple_health_import	2018-11-23 00:00:00+00
1374	1	flights_climbed	48.00	count	apple_health_import	2018-11-24 00:00:00+00
1375	1	flights_climbed	20.00	count	apple_health_import	2018-11-26 00:00:00+00
1376	1	flights_climbed	15.00	count	apple_health_import	2018-11-27 00:00:00+00
1377	1	flights_climbed	14.00	count	apple_health_import	2018-11-28 00:00:00+00
1378	1	flights_climbed	17.00	count	apple_health_import	2018-11-29 00:00:00+00
1379	1	flights_climbed	21.00	count	apple_health_import	2018-11-30 00:00:00+00
1380	1	flights_climbed	31.00	count	apple_health_import	2018-12-01 00:00:00+00
1381	1	flights_climbed	26.00	count	apple_health_import	2018-12-02 00:00:00+00
1382	1	flights_climbed	8.00	count	apple_health_import	2018-12-03 00:00:00+00
1383	1	flights_climbed	1.00	count	apple_health_import	2018-12-05 00:00:00+00
1384	1	flights_climbed	4.00	count	apple_health_import	2018-12-06 00:00:00+00
1385	1	flights_climbed	1.00	count	apple_health_import	2018-12-07 00:00:00+00
1386	1	flights_climbed	4.00	count	apple_health_import	2018-12-08 00:00:00+00
1387	1	flights_climbed	8.00	count	apple_health_import	2018-12-09 00:00:00+00
1388	1	flights_climbed	14.00	count	apple_health_import	2018-12-10 00:00:00+00
1389	1	flights_climbed	11.00	count	apple_health_import	2018-12-11 00:00:00+00
1390	1	flights_climbed	16.46	count	apple_health_import	2018-12-12 00:00:00+00
1391	1	flights_climbed	9.54	count	apple_health_import	2018-12-13 00:00:00+00
1392	1	flights_climbed	43.00	count	apple_health_import	2018-12-14 00:00:00+00
1393	1	flights_climbed	35.00	count	apple_health_import	2018-12-15 00:00:00+00
1394	1	flights_climbed	26.00	count	apple_health_import	2018-12-16 00:00:00+00
1395	1	flights_climbed	10.00	count	apple_health_import	2018-12-17 00:00:00+00
1396	1	flights_climbed	13.00	count	apple_health_import	2018-12-18 00:00:00+00
1397	1	flights_climbed	17.00	count	apple_health_import	2018-12-19 00:00:00+00
1398	1	flights_climbed	10.00	count	apple_health_import	2018-12-20 00:00:00+00
1399	1	flights_climbed	22.00	count	apple_health_import	2018-12-21 00:00:00+00
1400	1	flights_climbed	33.00	count	apple_health_import	2018-12-22 00:00:00+00
1401	1	flights_climbed	25.00	count	apple_health_import	2018-12-23 00:00:00+00
1402	1	flights_climbed	3.00	count	apple_health_import	2018-12-24 00:00:00+00
1403	1	flights_climbed	47.00	count	apple_health_import	2018-12-27 00:00:00+00
1404	1	flights_climbed	29.00	count	apple_health_import	2018-12-28 00:00:00+00
1405	1	flights_climbed	15.00	count	apple_health_import	2018-12-29 00:00:00+00
1406	1	flights_climbed	8.00	count	apple_health_import	2018-12-30 00:00:00+00
1407	1	flights_climbed	2.00	count	apple_health_import	2019-01-01 00:00:00+00
1408	1	flights_climbed	16.00	count	apple_health_import	2019-01-02 00:00:00+00
1409	1	flights_climbed	3.00	count	apple_health_import	2019-01-03 00:00:00+00
1410	1	flights_climbed	2.00	count	apple_health_import	2019-01-04 00:00:00+00
1411	1	flights_climbed	4.00	count	apple_health_import	2019-01-05 00:00:00+00
1412	1	flights_climbed	7.00	count	apple_health_import	2019-01-06 00:00:00+00
1413	1	flights_climbed	0.81	count	apple_health_import	2019-01-08 00:00:00+00
1414	1	flights_climbed	1.19	count	apple_health_import	2019-01-09 00:00:00+00
1415	1	flights_climbed	1.00	count	apple_health_import	2019-01-10 00:00:00+00
1416	1	flights_climbed	11.00	count	apple_health_import	2019-01-11 00:00:00+00
1417	1	flights_climbed	1.00	count	apple_health_import	2019-01-12 00:00:00+00
1418	1	flights_climbed	9.00	count	apple_health_import	2019-01-13 00:00:00+00
1419	1	flights_climbed	15.00	count	apple_health_import	2019-01-14 00:00:00+00
1420	1	flights_climbed	10.16	count	apple_health_import	2019-01-15 00:00:00+00
1421	1	flights_climbed	12.84	count	apple_health_import	2019-01-16 00:00:00+00
1422	1	flights_climbed	18.00	count	apple_health_import	2019-01-17 00:00:00+00
1423	1	flights_climbed	15.00	count	apple_health_import	2019-01-18 00:00:00+00
1424	1	flights_climbed	1.00	count	apple_health_import	2019-01-19 00:00:00+00
1425	1	flights_climbed	5.00	count	apple_health_import	2019-01-20 00:00:00+00
1426	1	flights_climbed	10.00	count	apple_health_import	2019-01-21 00:00:00+00
1427	1	flights_climbed	10.00	count	apple_health_import	2019-01-22 00:00:00+00
1428	1	flights_climbed	3.00	count	apple_health_import	2019-01-24 00:00:00+00
1429	1	flights_climbed	23.00	count	apple_health_import	2019-01-25 00:00:00+00
1430	1	flights_climbed	11.00	count	apple_health_import	2019-01-26 00:00:00+00
1431	1	flights_climbed	21.00	count	apple_health_import	2019-01-27 00:00:00+00
1432	1	flights_climbed	11.00	count	apple_health_import	2019-01-28 00:00:00+00
1433	1	flights_climbed	3.00	count	apple_health_import	2019-01-29 00:00:00+00
1434	1	flights_climbed	16.18	count	apple_health_import	2019-01-30 00:00:00+00
1435	1	flights_climbed	10.82	count	apple_health_import	2019-01-31 00:00:00+00
1436	1	flights_climbed	5.00	count	apple_health_import	2019-02-01 00:00:00+00
1437	1	flights_climbed	17.00	count	apple_health_import	2019-02-02 00:00:00+00
1438	1	flights_climbed	11.00	count	apple_health_import	2019-02-04 00:00:00+00
1439	1	flights_climbed	14.00	count	apple_health_import	2019-02-05 00:00:00+00
1440	1	flights_climbed	9.00	count	apple_health_import	2019-02-06 00:00:00+00
1441	1	flights_climbed	14.00	count	apple_health_import	2019-02-07 00:00:00+00
1442	1	flights_climbed	15.00	count	apple_health_import	2019-02-08 00:00:00+00
1443	1	flights_climbed	10.00	count	apple_health_import	2019-02-09 00:00:00+00
1444	1	flights_climbed	6.00	count	apple_health_import	2019-02-10 00:00:00+00
1445	1	flights_climbed	5.00	count	apple_health_import	2019-02-11 00:00:00+00
1446	1	flights_climbed	20.00	count	apple_health_import	2019-02-12 00:00:00+00
1447	1	flights_climbed	6.00	count	apple_health_import	2019-02-13 00:00:00+00
1448	1	flights_climbed	9.00	count	apple_health_import	2019-02-14 00:00:00+00
1449	1	flights_climbed	19.86	count	apple_health_import	2019-02-15 00:00:00+00
1450	1	flights_climbed	15.14	count	apple_health_import	2019-02-16 00:00:00+00
1451	1	flights_climbed	12.15	count	apple_health_import	2019-02-17 00:00:00+00
1452	1	flights_climbed	9.85	count	apple_health_import	2019-02-18 00:00:00+00
1453	1	flights_climbed	18.00	count	apple_health_import	2019-02-20 00:00:00+00
1454	1	flights_climbed	27.00	count	apple_health_import	2019-02-22 00:00:00+00
1455	1	flights_climbed	5.00	count	apple_health_import	2019-02-23 00:00:00+00
1456	1	flights_climbed	2.00	count	apple_health_import	2019-02-25 00:00:00+00
1457	1	flights_climbed	6.00	count	apple_health_import	2019-02-26 00:00:00+00
1458	1	flights_climbed	2.00	count	apple_health_import	2019-02-27 00:00:00+00
1459	1	flights_climbed	1.30	count	apple_health_import	2019-02-28 00:00:00+00
1460	1	flights_climbed	0.70	count	apple_health_import	2019-03-01 00:00:00+00
1461	1	flights_climbed	74.00	count	apple_health_import	2019-03-02 00:00:00+00
1462	1	flights_climbed	40.00	count	apple_health_import	2019-03-03 00:00:00+00
1463	1	flights_climbed	5.00	count	apple_health_import	2019-03-04 00:00:00+00
1464	1	flights_climbed	20.00	count	apple_health_import	2019-03-05 00:00:00+00
1465	1	flights_climbed	19.00	count	apple_health_import	2019-03-06 00:00:00+00
1466	1	flights_climbed	15.00	count	apple_health_import	2019-03-08 00:00:00+00
1467	1	flights_climbed	8.00	count	apple_health_import	2019-03-09 00:00:00+00
1468	1	flights_climbed	26.00	count	apple_health_import	2019-03-10 00:00:00+00
1469	1	flights_climbed	1.00	count	apple_health_import	2019-03-11 00:00:00+00
1470	1	flights_climbed	17.00	count	apple_health_import	2019-03-12 00:00:00+00
1471	1	flights_climbed	8.00	count	apple_health_import	2019-03-13 00:00:00+00
1472	1	flights_climbed	26.00	count	apple_health_import	2019-03-14 00:00:00+00
1473	1	flights_climbed	42.00	count	apple_health_import	2019-03-15 00:00:00+00
1474	1	flights_climbed	47.98	count	apple_health_import	2019-03-16 00:00:00+00
1475	1	flights_climbed	5.02	count	apple_health_import	2019-03-17 00:00:00+00
1476	1	flights_climbed	11.00	count	apple_health_import	2019-03-18 00:00:00+00
1477	1	flights_climbed	22.00	count	apple_health_import	2019-03-19 00:00:00+00
1478	1	flights_climbed	5.00	count	apple_health_import	2019-03-20 00:00:00+00
1479	1	flights_climbed	10.00	count	apple_health_import	2019-03-21 00:00:00+00
1480	1	flights_climbed	25.00	count	apple_health_import	2019-03-22 00:00:00+00
1481	1	flights_climbed	1.00	count	apple_health_import	2019-03-23 00:00:00+00
1482	1	flights_climbed	8.00	count	apple_health_import	2019-03-24 00:00:00+00
1483	1	flights_climbed	13.00	count	apple_health_import	2019-03-25 00:00:00+00
1484	1	flights_climbed	14.00	count	apple_health_import	2019-03-26 00:00:00+00
1485	1	flights_climbed	4.00	count	apple_health_import	2019-03-27 00:00:00+00
1486	1	flights_climbed	13.00	count	apple_health_import	2019-03-28 00:00:00+00
1487	1	flights_climbed	25.00	count	apple_health_import	2019-03-29 00:00:00+00
1488	1	flights_climbed	18.00	count	apple_health_import	2019-03-30 00:00:00+00
1489	1	flights_climbed	3.00	count	apple_health_import	2019-03-31 00:00:00+00
1490	1	flights_climbed	8.00	count	apple_health_import	2019-03-31 23:00:00+00
1491	1	flights_climbed	6.06	count	apple_health_import	2019-04-02 23:00:00+00
1492	1	flights_climbed	0.94	count	apple_health_import	2019-04-03 23:00:00+00
1493	1	flights_climbed	17.00	count	apple_health_import	2019-04-04 23:00:00+00
1494	1	flights_climbed	34.00	count	apple_health_import	2019-04-05 23:00:00+00
1495	1	flights_climbed	13.00	count	apple_health_import	2019-04-06 23:00:00+00
1496	1	flights_climbed	22.00	count	apple_health_import	2019-04-07 23:00:00+00
1497	1	flights_climbed	29.00	count	apple_health_import	2019-04-09 23:00:00+00
1498	1	flights_climbed	1.00	count	apple_health_import	2019-04-10 23:00:00+00
1499	1	flights_climbed	18.00	count	apple_health_import	2019-04-11 23:00:00+00
1500	1	flights_climbed	21.00	count	apple_health_import	2019-04-12 23:00:00+00
1501	1	flights_climbed	24.00	count	apple_health_import	2019-04-13 23:00:00+00
1502	1	flights_climbed	27.00	count	apple_health_import	2019-04-14 23:00:00+00
1503	1	flights_climbed	0.53	count	apple_health_import	2019-04-18 23:00:00+00
1504	1	flights_climbed	2.47	count	apple_health_import	2019-04-19 23:00:00+00
1505	1	flights_climbed	1.00	count	apple_health_import	2019-04-21 23:00:00+00
1506	1	flights_climbed	15.70	count	apple_health_import	2019-04-22 23:00:00+00
1507	1	flights_climbed	10.30	count	apple_health_import	2019-04-23 23:00:00+00
1508	1	flights_climbed	1.00	count	apple_health_import	2019-04-24 23:00:00+00
1509	1	flights_climbed	33.00	count	apple_health_import	2019-04-25 23:00:00+00
1510	1	flights_climbed	43.45	count	apple_health_import	2019-04-26 23:00:00+00
1511	1	flights_climbed	23.55	count	apple_health_import	2019-04-27 23:00:00+00
1512	1	flights_climbed	14.00	count	apple_health_import	2019-04-28 23:00:00+00
1513	1	flights_climbed	12.00	count	apple_health_import	2019-04-29 23:00:00+00
1514	1	flights_climbed	34.00	count	apple_health_import	2019-05-02 23:00:00+00
1515	1	flights_climbed	3.00	count	apple_health_import	2019-05-04 23:00:00+00
1516	1	flights_climbed	0.23	count	apple_health_import	2019-05-05 23:00:00+00
1517	1	flights_climbed	2.77	count	apple_health_import	2019-05-06 23:00:00+00
1518	1	flights_climbed	7.00	count	apple_health_import	2019-05-07 23:00:00+00
1519	1	flights_climbed	15.00	count	apple_health_import	2019-05-08 23:00:00+00
1520	1	flights_climbed	10.00	count	apple_health_import	2019-05-09 23:00:00+00
1521	1	flights_climbed	8.00	count	apple_health_import	2019-05-12 23:00:00+00
1522	1	flights_climbed	1.00	count	apple_health_import	2019-05-13 23:00:00+00
1523	1	flights_climbed	13.00	count	apple_health_import	2019-05-14 23:00:00+00
1524	1	flights_climbed	2.00	count	apple_health_import	2019-05-15 23:00:00+00
1525	1	flights_climbed	7.00	count	apple_health_import	2019-05-16 23:00:00+00
1526	1	flights_climbed	1.00	count	apple_health_import	2019-05-17 23:00:00+00
1527	1	flights_climbed	1.00	count	apple_health_import	2019-05-19 23:00:00+00
1528	1	flights_climbed	2.00	count	apple_health_import	2019-05-23 23:00:00+00
1529	1	flights_climbed	0.13	count	apple_health_import	2019-05-24 23:00:00+00
1530	1	flights_climbed	1.87	count	apple_health_import	2019-05-25 23:00:00+00
1531	1	flights_climbed	12.00	count	apple_health_import	2019-05-27 23:00:00+00
1532	1	flights_climbed	6.00	count	apple_health_import	2019-05-28 23:00:00+00
1533	1	flights_climbed	6.00	count	apple_health_import	2019-05-29 23:00:00+00
1534	1	flights_climbed	1.21	count	apple_health_import	2019-05-30 23:00:00+00
1535	1	flights_climbed	0.43	count	apple_health_import	2019-05-31 23:00:00+00
1536	1	flights_climbed	0.35	count	apple_health_import	2019-06-01 23:00:00+00
1537	1	flights_climbed	23.00	count	apple_health_import	2019-06-02 23:00:00+00
1538	1	flights_climbed	11.00	count	apple_health_import	2019-06-03 23:00:00+00
1539	1	flights_climbed	2.00	count	apple_health_import	2019-06-04 23:00:00+00
1540	1	flights_climbed	4.00	count	apple_health_import	2019-06-06 23:00:00+00
1541	1	flights_climbed	2.00	count	apple_health_import	2019-06-07 23:00:00+00
1542	1	flights_climbed	8.00	count	apple_health_import	2019-06-08 23:00:00+00
1543	1	flights_climbed	2.00	count	apple_health_import	2019-06-09 23:00:00+00
1544	1	flights_climbed	1.00	count	apple_health_import	2019-06-10 23:00:00+00
1545	1	flights_climbed	5.00	count	apple_health_import	2019-06-11 23:00:00+00
1546	1	flights_climbed	6.00	count	apple_health_import	2019-06-14 23:00:00+00
1547	1	flights_climbed	10.00	count	apple_health_import	2019-06-16 23:00:00+00
1548	1	flights_climbed	13.00	count	apple_health_import	2019-06-17 23:00:00+00
1549	1	flights_climbed	5.00	count	apple_health_import	2019-06-18 23:00:00+00
1550	1	flights_climbed	47.00	count	apple_health_import	2019-06-19 23:00:00+00
1551	1	flights_climbed	4.00	count	apple_health_import	2019-06-20 23:00:00+00
1552	1	flights_climbed	12.00	count	apple_health_import	2019-06-23 23:00:00+00
1553	1	flights_climbed	1.00	count	apple_health_import	2019-06-26 23:00:00+00
1554	1	flights_climbed	1.00	count	apple_health_import	2019-06-30 23:00:00+00
1555	1	flights_climbed	10.00	count	apple_health_import	2019-07-01 23:00:00+00
1556	1	flights_climbed	4.00	count	apple_health_import	2019-07-02 23:00:00+00
1557	1	flights_climbed	10.00	count	apple_health_import	2019-07-03 23:00:00+00
1558	1	flights_climbed	6.00	count	apple_health_import	2019-07-04 23:00:00+00
1559	1	flights_climbed	1.00	count	apple_health_import	2019-07-07 23:00:00+00
1560	1	flights_climbed	9.00	count	apple_health_import	2019-07-09 23:00:00+00
1561	1	flights_climbed	2.85	count	apple_health_import	2019-07-10 23:00:00+00
1562	1	flights_climbed	0.15	count	apple_health_import	2019-07-11 23:00:00+00
1563	1	flights_climbed	5.00	count	apple_health_import	2019-07-14 23:00:00+00
1564	1	flights_climbed	2.00	count	apple_health_import	2019-07-15 23:00:00+00
1565	1	flights_climbed	2.00	count	apple_health_import	2019-07-16 23:00:00+00
1566	1	flights_climbed	3.03	count	apple_health_import	2019-07-17 23:00:00+00
1567	1	flights_climbed	0.51	count	apple_health_import	2019-07-18 23:00:00+00
1568	1	flights_climbed	3.46	count	apple_health_import	2019-07-19 23:00:00+00
1569	1	flights_climbed	2.00	count	apple_health_import	2019-07-20 23:00:00+00
1570	1	flights_climbed	1.00	count	apple_health_import	2019-07-24 23:00:00+00
1571	1	flights_climbed	1.00	count	apple_health_import	2019-07-25 23:00:00+00
1572	1	flights_climbed	6.00	count	apple_health_import	2019-08-01 23:00:00+00
1573	1	flights_climbed	2.00	count	apple_health_import	2019-08-03 23:00:00+00
1574	1	flights_climbed	1.00	count	apple_health_import	2019-08-04 23:00:00+00
1575	1	flights_climbed	3.00	count	apple_health_import	2019-08-06 23:00:00+00
1576	1	flights_climbed	1.00	count	apple_health_import	2019-08-07 23:00:00+00
1577	1	flights_climbed	3.85	count	apple_health_import	2019-08-08 23:00:00+00
1578	1	flights_climbed	0.15	count	apple_health_import	2019-08-09 23:00:00+00
1579	1	flights_climbed	1.00	count	apple_health_import	2019-08-10 23:00:00+00
1580	1	flights_climbed	3.00	count	apple_health_import	2019-08-11 23:00:00+00
1581	1	flights_climbed	22.00	count	apple_health_import	2019-08-13 23:00:00+00
1582	1	flights_climbed	0.99	count	apple_health_import	2019-08-15 23:00:00+00
1583	1	flights_climbed	0.01	count	apple_health_import	2019-08-16 23:00:00+00
1584	1	flights_climbed	1.00	count	apple_health_import	2019-08-17 23:00:00+00
1585	1	flights_climbed	2.00	count	apple_health_import	2019-08-19 23:00:00+00
1586	1	flights_climbed	2.00	count	apple_health_import	2019-08-21 23:00:00+00
1587	1	flights_climbed	2.00	count	apple_health_import	2019-08-27 23:00:00+00
1588	1	flights_climbed	1.00	count	apple_health_import	2019-08-30 23:00:00+00
1589	1	flights_climbed	1.00	count	apple_health_import	2019-08-31 23:00:00+00
1590	1	flights_climbed	11.00	count	apple_health_import	2019-09-01 23:00:00+00
1591	1	flights_climbed	1.00	count	apple_health_import	2019-09-04 23:00:00+00
1592	1	flights_climbed	8.00	count	apple_health_import	2019-09-05 23:00:00+00
1593	1	flights_climbed	0.28	count	apple_health_import	2019-09-07 23:00:00+00
1594	1	flights_climbed	5.72	count	apple_health_import	2019-09-08 23:00:00+00
1595	1	flights_climbed	1.00	count	apple_health_import	2019-09-10 23:00:00+00
1596	1	flights_climbed	1.00	count	apple_health_import	2019-09-16 23:00:00+00
1597	1	flights_climbed	2.00	count	apple_health_import	2019-09-17 23:00:00+00
1598	1	flights_climbed	20.00	count	apple_health_import	2019-09-19 23:00:00+00
1599	1	flights_climbed	1.00	count	apple_health_import	2019-09-24 23:00:00+00
1600	1	flights_climbed	1.00	count	apple_health_import	2019-09-29 23:00:00+00
1601	1	flights_climbed	9.00	count	apple_health_import	2019-10-06 23:00:00+00
1602	1	flights_climbed	1.00	count	apple_health_import	2019-10-07 23:00:00+00
1603	1	flights_climbed	1.00	count	apple_health_import	2019-10-11 23:00:00+00
1604	1	flights_climbed	4.00	count	apple_health_import	2019-10-13 23:00:00+00
1605	1	flights_climbed	1.00	count	apple_health_import	2019-10-15 23:00:00+00
1606	1	flights_climbed	3.00	count	apple_health_import	2019-10-17 23:00:00+00
1607	1	flights_climbed	1.00	count	apple_health_import	2019-10-28 00:00:00+00
1608	1	flights_climbed	2.00	count	apple_health_import	2019-10-30 00:00:00+00
1609	1	flights_climbed	4.00	count	apple_health_import	2019-10-31 00:00:00+00
1610	1	flights_climbed	1.00	count	apple_health_import	2019-11-01 00:00:00+00
1611	1	flights_climbed	1.00	count	apple_health_import	2019-11-02 00:00:00+00
1612	1	flights_climbed	4.00	count	apple_health_import	2019-11-06 00:00:00+00
1613	1	flights_climbed	3.00	count	apple_health_import	2019-11-10 00:00:00+00
1614	1	flights_climbed	13.00	count	apple_health_import	2019-11-11 00:00:00+00
1615	1	flights_climbed	15.00	count	apple_health_import	2019-11-12 00:00:00+00
1616	1	flights_climbed	36.00	count	apple_health_import	2019-11-13 00:00:00+00
1617	1	flights_climbed	41.00	count	apple_health_import	2019-11-14 00:00:00+00
1618	1	flights_climbed	42.00	count	apple_health_import	2019-11-15 00:00:00+00
1619	1	flights_climbed	52.00	count	apple_health_import	2019-11-18 00:00:00+00
1620	1	flights_climbed	8.00	count	apple_health_import	2019-11-19 00:00:00+00
1621	1	flights_climbed	59.00	count	apple_health_import	2019-11-20 00:00:00+00
1622	1	flights_climbed	29.00	count	apple_health_import	2019-11-21 00:00:00+00
1623	1	flights_climbed	6.00	count	apple_health_import	2019-11-22 00:00:00+00
1624	1	flights_climbed	5.00	count	apple_health_import	2019-11-24 00:00:00+00
1625	1	flights_climbed	13.00	count	apple_health_import	2019-11-25 00:00:00+00
1626	1	flights_climbed	12.00	count	apple_health_import	2019-11-26 00:00:00+00
1627	1	flights_climbed	7.00	count	apple_health_import	2019-11-27 00:00:00+00
1628	1	flights_climbed	19.00	count	apple_health_import	2019-11-28 00:00:00+00
1629	1	flights_climbed	8.00	count	apple_health_import	2019-11-29 00:00:00+00
1630	1	flights_climbed	4.00	count	apple_health_import	2019-11-30 00:00:00+00
1631	1	flights_climbed	9.00	count	apple_health_import	2019-12-02 00:00:00+00
1632	1	flights_climbed	9.00	count	apple_health_import	2019-12-03 00:00:00+00
1633	1	flights_climbed	11.00	count	apple_health_import	2019-12-04 00:00:00+00
1634	1	flights_climbed	4.00	count	apple_health_import	2019-12-05 00:00:00+00
1635	1	flights_climbed	4.00	count	apple_health_import	2019-12-06 00:00:00+00
1636	1	flights_climbed	1.00	count	apple_health_import	2019-12-08 00:00:00+00
1637	1	flights_climbed	3.00	count	apple_health_import	2019-12-09 00:00:00+00
1638	1	flights_climbed	9.00	count	apple_health_import	2019-12-10 00:00:00+00
1639	1	flights_climbed	3.00	count	apple_health_import	2019-12-11 00:00:00+00
1640	1	flights_climbed	8.00	count	apple_health_import	2019-12-12 00:00:00+00
1641	1	flights_climbed	6.00	count	apple_health_import	2019-12-13 00:00:00+00
1642	1	flights_climbed	1.00	count	apple_health_import	2019-12-15 00:00:00+00
1643	1	flights_climbed	6.00	count	apple_health_import	2019-12-16 00:00:00+00
1644	1	flights_climbed	4.00	count	apple_health_import	2019-12-17 00:00:00+00
1645	1	flights_climbed	9.00	count	apple_health_import	2019-12-18 00:00:00+00
1646	1	flights_climbed	6.00	count	apple_health_import	2019-12-19 00:00:00+00
1647	1	flights_climbed	8.00	count	apple_health_import	2019-12-20 00:00:00+00
1648	1	flights_climbed	2.00	count	apple_health_import	2019-12-21 00:00:00+00
1649	1	flights_climbed	19.00	count	apple_health_import	2019-12-22 00:00:00+00
1650	1	flights_climbed	6.00	count	apple_health_import	2019-12-23 00:00:00+00
1651	1	flights_climbed	1.00	count	apple_health_import	2019-12-24 00:00:00+00
1652	1	flights_climbed	1.00	count	apple_health_import	2019-12-26 00:00:00+00
1653	1	flights_climbed	1.00	count	apple_health_import	2019-12-27 00:00:00+00
1654	1	flights_climbed	1.00	count	apple_health_import	2019-12-28 00:00:00+00
1655	1	flights_climbed	1.00	count	apple_health_import	2019-12-29 00:00:00+00
1656	1	flights_climbed	5.00	count	apple_health_import	2019-12-30 00:00:00+00
1657	1	flights_climbed	6.00	count	apple_health_import	2020-01-02 00:00:00+00
1658	1	flights_climbed	9.00	count	apple_health_import	2020-01-03 00:00:00+00
1659	1	flights_climbed	3.00	count	apple_health_import	2020-01-05 00:00:00+00
1660	1	flights_climbed	19.00	count	apple_health_import	2020-01-06 00:00:00+00
1661	1	flights_climbed	7.00	count	apple_health_import	2020-01-07 00:00:00+00
1662	1	flights_climbed	21.00	count	apple_health_import	2020-01-08 00:00:00+00
1663	1	flights_climbed	1.00	count	apple_health_import	2020-01-10 00:00:00+00
1664	1	flights_climbed	1.00	count	apple_health_import	2020-01-11 00:00:00+00
1665	1	flights_climbed	2.00	count	apple_health_import	2020-01-20 00:00:00+00
1666	1	flights_climbed	2.00	count	apple_health_import	2020-01-21 00:00:00+00
1667	1	flights_climbed	1.00	count	apple_health_import	2020-01-23 00:00:00+00
1668	1	flights_climbed	1.00	count	apple_health_import	2020-01-27 00:00:00+00
1669	1	flights_climbed	2.00	count	apple_health_import	2020-02-05 00:00:00+00
1670	1	flights_climbed	1.00	count	apple_health_import	2020-02-12 00:00:00+00
1671	1	flights_climbed	1.00	count	apple_health_import	2020-02-14 00:00:00+00
1672	1	flights_climbed	1.00	count	apple_health_import	2020-02-16 00:00:00+00
1673	1	flights_climbed	1.00	count	apple_health_import	2020-02-19 00:00:00+00
1674	1	flights_climbed	1.00	count	apple_health_import	2020-02-21 00:00:00+00
1675	1	flights_climbed	1.00	count	apple_health_import	2020-02-23 00:00:00+00
1676	1	flights_climbed	3.00	count	apple_health_import	2020-02-24 00:00:00+00
1677	1	flights_climbed	9.00	count	apple_health_import	2020-02-25 00:00:00+00
1678	1	flights_climbed	1.00	count	apple_health_import	2020-02-29 00:00:00+00
1679	1	flights_climbed	3.00	count	apple_health_import	2020-03-02 00:00:00+00
1680	1	flights_climbed	7.00	count	apple_health_import	2020-03-04 00:00:00+00
1681	1	flights_climbed	3.00	count	apple_health_import	2020-03-07 00:00:00+00
1682	1	flights_climbed	6.00	count	apple_health_import	2020-03-08 00:00:00+00
1683	1	flights_climbed	2.00	count	apple_health_import	2020-03-10 00:00:00+00
1684	1	flights_climbed	1.00	count	apple_health_import	2020-03-11 00:00:00+00
1685	1	flights_climbed	1.00	count	apple_health_import	2020-03-14 00:00:00+00
1686	1	flights_climbed	1.00	count	apple_health_import	2020-03-15 00:00:00+00
1687	1	flights_climbed	1.00	count	apple_health_import	2020-03-17 00:00:00+00
1688	1	flights_climbed	3.00	count	apple_health_import	2020-03-20 00:00:00+00
1689	1	flights_climbed	1.00	count	apple_health_import	2020-03-22 00:00:00+00
1690	1	flights_climbed	2.00	count	apple_health_import	2020-03-28 00:00:00+00
1691	1	flights_climbed	1.00	count	apple_health_import	2020-04-01 23:00:00+00
1692	1	flights_climbed	1.00	count	apple_health_import	2020-04-02 23:00:00+00
1693	1	flights_climbed	1.00	count	apple_health_import	2020-04-03 23:00:00+00
1694	1	flights_climbed	1.00	count	apple_health_import	2020-04-06 23:00:00+00
1695	1	flights_climbed	1.00	count	apple_health_import	2020-04-07 23:00:00+00
1696	1	flights_climbed	2.00	count	apple_health_import	2020-04-12 23:00:00+00
1697	1	flights_climbed	1.00	count	apple_health_import	2020-04-16 23:00:00+00
1698	1	flights_climbed	1.00	count	apple_health_import	2020-04-17 23:00:00+00
1699	1	flights_climbed	1.00	count	apple_health_import	2020-04-18 23:00:00+00
1700	1	flights_climbed	3.00	count	apple_health_import	2020-04-20 23:00:00+00
1701	1	flights_climbed	3.00	count	apple_health_import	2020-05-03 23:00:00+00
1702	1	flights_climbed	2.00	count	apple_health_import	2020-05-06 23:00:00+00
1703	1	flights_climbed	1.00	count	apple_health_import	2020-05-09 23:00:00+00
1704	1	flights_climbed	1.00	count	apple_health_import	2020-05-11 23:00:00+00
1705	1	flights_climbed	3.00	count	apple_health_import	2020-05-12 23:00:00+00
1706	1	flights_climbed	1.00	count	apple_health_import	2020-05-13 23:00:00+00
1707	1	flights_climbed	1.00	count	apple_health_import	2020-05-14 23:00:00+00
1708	1	flights_climbed	1.00	count	apple_health_import	2020-05-20 23:00:00+00
1709	1	flights_climbed	1.00	count	apple_health_import	2020-05-26 23:00:00+00
1710	1	flights_climbed	1.00	count	apple_health_import	2020-05-27 23:00:00+00
1711	1	flights_climbed	9.00	count	apple_health_import	2020-05-31 23:00:00+00
1712	1	flights_climbed	3.00	count	apple_health_import	2020-06-01 23:00:00+00
1713	1	flights_climbed	1.00	count	apple_health_import	2020-06-02 23:00:00+00
1714	1	flights_climbed	1.00	count	apple_health_import	2020-06-08 23:00:00+00
1715	1	flights_climbed	1.00	count	apple_health_import	2020-06-09 23:00:00+00
1716	1	flights_climbed	1.00	count	apple_health_import	2020-06-25 23:00:00+00
1717	1	flights_climbed	1.00	count	apple_health_import	2020-06-28 23:00:00+00
1718	1	flights_climbed	3.00	count	apple_health_import	2020-07-02 23:00:00+00
1719	1	flights_climbed	1.00	count	apple_health_import	2020-07-03 23:00:00+00
1720	1	flights_climbed	1.00	count	apple_health_import	2020-07-10 23:00:00+00
1721	1	flights_climbed	1.00	count	apple_health_import	2020-07-11 23:00:00+00
1722	1	flights_climbed	1.00	count	apple_health_import	2020-07-18 23:00:00+00
1723	1	flights_climbed	9.00	count	apple_health_import	2020-07-19 23:00:00+00
1724	1	flights_climbed	3.00	count	apple_health_import	2020-07-20 23:00:00+00
1725	1	flights_climbed	1.00	count	apple_health_import	2020-07-21 23:00:00+00
1726	1	flights_climbed	1.00	count	apple_health_import	2020-07-25 23:00:00+00
1727	1	flights_climbed	10.00	count	apple_health_import	2020-07-27 23:00:00+00
1728	1	flights_climbed	12.00	count	apple_health_import	2020-07-30 23:00:00+00
1729	1	flights_climbed	5.00	count	apple_health_import	2020-07-31 23:00:00+00
1730	1	flights_climbed	11.00	count	apple_health_import	2020-08-01 23:00:00+00
1731	1	flights_climbed	3.00	count	apple_health_import	2020-08-02 23:00:00+00
1732	1	flights_climbed	1.00	count	apple_health_import	2020-08-04 23:00:00+00
1733	1	flights_climbed	1.00	count	apple_health_import	2020-08-05 23:00:00+00
1734	1	flights_climbed	4.00	count	apple_health_import	2020-08-06 23:00:00+00
1735	1	flights_climbed	2.00	count	apple_health_import	2020-08-07 23:00:00+00
1736	1	flights_climbed	11.00	count	apple_health_import	2020-08-08 23:00:00+00
1737	1	flights_climbed	2.00	count	apple_health_import	2020-08-09 23:00:00+00
1738	1	flights_climbed	1.00	count	apple_health_import	2020-08-10 23:00:00+00
1739	1	flights_climbed	3.00	count	apple_health_import	2020-08-11 23:00:00+00
1740	1	flights_climbed	3.00	count	apple_health_import	2020-08-12 23:00:00+00
1741	1	flights_climbed	1.00	count	apple_health_import	2020-08-13 23:00:00+00
1742	1	flights_climbed	3.00	count	apple_health_import	2020-08-14 23:00:00+00
1743	1	flights_climbed	1.00	count	apple_health_import	2020-08-16 23:00:00+00
1744	1	flights_climbed	3.00	count	apple_health_import	2020-08-17 23:00:00+00
1745	1	flights_climbed	9.00	count	apple_health_import	2020-08-18 23:00:00+00
1746	1	flights_climbed	5.00	count	apple_health_import	2020-08-20 23:00:00+00
1747	1	flights_climbed	1.00	count	apple_health_import	2020-08-21 23:00:00+00
1748	1	flights_climbed	1.00	count	apple_health_import	2020-08-23 23:00:00+00
1749	1	flights_climbed	4.00	count	apple_health_import	2020-08-25 23:00:00+00
1750	1	flights_climbed	2.00	count	apple_health_import	2020-08-28 23:00:00+00
1751	1	flights_climbed	1.00	count	apple_health_import	2020-08-29 23:00:00+00
1752	1	flights_climbed	4.00	count	apple_health_import	2020-08-30 23:00:00+00
1753	1	flights_climbed	3.00	count	apple_health_import	2020-08-31 23:00:00+00
1754	1	flights_climbed	2.00	count	apple_health_import	2020-09-01 23:00:00+00
1755	1	flights_climbed	3.00	count	apple_health_import	2020-09-02 23:00:00+00
1756	1	flights_climbed	2.00	count	apple_health_import	2020-09-03 23:00:00+00
1757	1	flights_climbed	4.00	count	apple_health_import	2020-09-05 23:00:00+00
1758	1	flights_climbed	1.00	count	apple_health_import	2020-09-06 23:00:00+00
1759	1	flights_climbed	1.00	count	apple_health_import	2020-09-07 23:00:00+00
1760	1	flights_climbed	5.00	count	apple_health_import	2020-09-09 23:00:00+00
1761	1	flights_climbed	2.00	count	apple_health_import	2020-09-10 23:00:00+00
1762	1	flights_climbed	1.00	count	apple_health_import	2020-09-14 23:00:00+00
1763	1	flights_climbed	2.00	count	apple_health_import	2020-09-16 23:00:00+00
1764	1	flights_climbed	1.00	count	apple_health_import	2020-09-19 23:00:00+00
1765	1	flights_climbed	2.00	count	apple_health_import	2020-09-20 23:00:00+00
1766	1	flights_climbed	4.00	count	apple_health_import	2020-09-21 23:00:00+00
1767	1	flights_climbed	3.00	count	apple_health_import	2020-09-22 23:00:00+00
1768	1	flights_climbed	4.00	count	apple_health_import	2020-09-23 23:00:00+00
1769	1	flights_climbed	2.00	count	apple_health_import	2020-09-24 23:00:00+00
1770	1	flights_climbed	1.00	count	apple_health_import	2020-09-25 23:00:00+00
1771	1	flights_climbed	3.00	count	apple_health_import	2020-09-26 23:00:00+00
1772	1	flights_climbed	3.00	count	apple_health_import	2020-09-27 23:00:00+00
1773	1	flights_climbed	6.00	count	apple_health_import	2020-09-28 23:00:00+00
1774	1	flights_climbed	2.00	count	apple_health_import	2020-09-29 23:00:00+00
1775	1	flights_climbed	2.00	count	apple_health_import	2020-09-30 23:00:00+00
1776	1	flights_climbed	2.00	count	apple_health_import	2020-10-01 23:00:00+00
1777	1	flights_climbed	1.00	count	apple_health_import	2020-10-04 23:00:00+00
1778	1	flights_climbed	14.00	count	apple_health_import	2020-10-05 23:00:00+00
1779	1	flights_climbed	13.00	count	apple_health_import	2020-10-06 23:00:00+00
1780	1	flights_climbed	6.00	count	apple_health_import	2020-10-07 23:00:00+00
1781	1	flights_climbed	3.00	count	apple_health_import	2020-10-08 23:00:00+00
1782	1	flights_climbed	9.00	count	apple_health_import	2020-10-09 23:00:00+00
1783	1	flights_climbed	3.00	count	apple_health_import	2020-10-11 23:00:00+00
1784	1	flights_climbed	5.00	count	apple_health_import	2020-10-12 23:00:00+00
1785	1	flights_climbed	12.00	count	apple_health_import	2020-10-13 23:00:00+00
1786	1	flights_climbed	19.00	count	apple_health_import	2020-10-14 23:00:00+00
1787	1	flights_climbed	10.00	count	apple_health_import	2020-10-15 23:00:00+00
1788	1	flights_climbed	1.00	count	apple_health_import	2020-10-16 23:00:00+00
1789	1	flights_climbed	1.00	count	apple_health_import	2020-10-17 23:00:00+00
1790	1	flights_climbed	2.00	count	apple_health_import	2020-10-18 23:00:00+00
1791	1	flights_climbed	4.00	count	apple_health_import	2020-10-19 23:00:00+00
1792	1	flights_climbed	8.00	count	apple_health_import	2020-10-20 23:00:00+00
1793	1	flights_climbed	30.00	count	apple_health_import	2020-10-21 23:00:00+00
1794	1	flights_climbed	20.00	count	apple_health_import	2020-10-23 23:00:00+00
1795	1	flights_climbed	4.00	count	apple_health_import	2020-10-24 23:00:00+00
1796	1	flights_climbed	2.00	count	apple_health_import	2020-10-26 00:00:00+00
1797	1	flights_climbed	15.00	count	apple_health_import	2020-10-27 00:00:00+00
1798	1	flights_climbed	7.00	count	apple_health_import	2020-10-28 00:00:00+00
1799	1	flights_climbed	12.00	count	apple_health_import	2020-10-29 00:00:00+00
1800	1	flights_climbed	8.00	count	apple_health_import	2020-10-30 00:00:00+00
1801	1	flights_climbed	2.00	count	apple_health_import	2020-10-31 00:00:00+00
1802	1	flights_climbed	15.00	count	apple_health_import	2020-11-01 00:00:00+00
1803	1	flights_climbed	9.00	count	apple_health_import	2020-11-02 00:00:00+00
1804	1	flights_climbed	1.00	count	apple_health_import	2020-11-04 00:00:00+00
1805	1	flights_climbed	5.00	count	apple_health_import	2020-11-06 00:00:00+00
1806	1	flights_climbed	4.00	count	apple_health_import	2020-11-07 00:00:00+00
1807	1	flights_climbed	2.00	count	apple_health_import	2020-11-08 00:00:00+00
1808	1	flights_climbed	4.00	count	apple_health_import	2020-11-09 00:00:00+00
1809	1	flights_climbed	6.00	count	apple_health_import	2020-11-10 00:00:00+00
1810	1	flights_climbed	4.00	count	apple_health_import	2020-11-11 00:00:00+00
1811	1	flights_climbed	7.00	count	apple_health_import	2020-11-12 00:00:00+00
1812	1	flights_climbed	1.00	count	apple_health_import	2020-11-13 00:00:00+00
1813	1	flights_climbed	6.00	count	apple_health_import	2020-11-14 00:00:00+00
1814	1	flights_climbed	12.00	count	apple_health_import	2020-11-15 00:00:00+00
1815	1	flights_climbed	11.00	count	apple_health_import	2020-11-16 00:00:00+00
1816	1	flights_climbed	8.00	count	apple_health_import	2020-11-17 00:00:00+00
1817	1	flights_climbed	3.00	count	apple_health_import	2020-11-18 00:00:00+00
1818	1	flights_climbed	3.00	count	apple_health_import	2020-11-19 00:00:00+00
1819	1	flights_climbed	2.00	count	apple_health_import	2020-11-20 00:00:00+00
1820	1	flights_climbed	1.00	count	apple_health_import	2020-11-21 00:00:00+00
1821	1	flights_climbed	16.00	count	apple_health_import	2020-11-23 00:00:00+00
1822	1	flights_climbed	3.00	count	apple_health_import	2020-11-25 00:00:00+00
1823	1	flights_climbed	9.00	count	apple_health_import	2020-11-27 00:00:00+00
1824	1	flights_climbed	9.00	count	apple_health_import	2020-11-30 00:00:00+00
1825	1	flights_climbed	11.00	count	apple_health_import	2020-12-01 00:00:00+00
1826	1	flights_climbed	5.00	count	apple_health_import	2020-12-02 00:00:00+00
1827	1	flights_climbed	6.00	count	apple_health_import	2020-12-03 00:00:00+00
1828	1	flights_climbed	19.00	count	apple_health_import	2020-12-04 00:00:00+00
1829	1	flights_climbed	3.00	count	apple_health_import	2020-12-05 00:00:00+00
1830	1	flights_climbed	2.00	count	apple_health_import	2020-12-06 00:00:00+00
1831	1	flights_climbed	2.00	count	apple_health_import	2020-12-07 00:00:00+00
1832	1	flights_climbed	4.00	count	apple_health_import	2020-12-08 00:00:00+00
1833	1	flights_climbed	8.00	count	apple_health_import	2020-12-09 00:00:00+00
1834	1	flights_climbed	9.00	count	apple_health_import	2020-12-10 00:00:00+00
1835	1	flights_climbed	6.00	count	apple_health_import	2020-12-11 00:00:00+00
1836	1	flights_climbed	2.00	count	apple_health_import	2020-12-12 00:00:00+00
1837	1	flights_climbed	1.00	count	apple_health_import	2020-12-14 00:00:00+00
1838	1	flights_climbed	7.00	count	apple_health_import	2020-12-15 00:00:00+00
1839	1	flights_climbed	3.00	count	apple_health_import	2020-12-16 00:00:00+00
1840	1	flights_climbed	3.00	count	apple_health_import	2020-12-17 00:00:00+00
1841	1	flights_climbed	5.00	count	apple_health_import	2020-12-18 00:00:00+00
1842	1	flights_climbed	4.00	count	apple_health_import	2020-12-19 00:00:00+00
1843	1	flights_climbed	1.00	count	apple_health_import	2020-12-20 00:00:00+00
1844	1	flights_climbed	2.00	count	apple_health_import	2020-12-22 00:00:00+00
1845	1	flights_climbed	2.00	count	apple_health_import	2020-12-23 00:00:00+00
1846	1	flights_climbed	1.00	count	apple_health_import	2020-12-24 00:00:00+00
1847	1	flights_climbed	1.00	count	apple_health_import	2020-12-27 00:00:00+00
1848	1	flights_climbed	1.00	count	apple_health_import	2020-12-28 00:00:00+00
1849	1	flights_climbed	8.00	count	apple_health_import	2020-12-29 00:00:00+00
1850	1	flights_climbed	1.00	count	apple_health_import	2020-12-30 00:00:00+00
1851	1	flights_climbed	1.00	count	apple_health_import	2020-12-31 00:00:00+00
1852	1	flights_climbed	5.00	count	apple_health_import	2021-01-02 00:00:00+00
1853	1	flights_climbed	1.00	count	apple_health_import	2021-01-03 00:00:00+00
1854	1	flights_climbed	3.00	count	apple_health_import	2021-01-04 00:00:00+00
1855	1	flights_climbed	2.00	count	apple_health_import	2021-01-05 00:00:00+00
1856	1	flights_climbed	5.00	count	apple_health_import	2021-01-07 00:00:00+00
1857	1	flights_climbed	1.00	count	apple_health_import	2021-01-08 00:00:00+00
1858	1	flights_climbed	3.00	count	apple_health_import	2021-01-09 00:00:00+00
1859	1	flights_climbed	7.00	count	apple_health_import	2021-01-10 00:00:00+00
1860	1	flights_climbed	3.00	count	apple_health_import	2021-01-11 00:00:00+00
1861	1	flights_climbed	8.00	count	apple_health_import	2021-01-12 00:00:00+00
1862	1	flights_climbed	3.00	count	apple_health_import	2021-01-13 00:00:00+00
1863	1	flights_climbed	2.00	count	apple_health_import	2021-01-15 00:00:00+00
1864	1	flights_climbed	1.00	count	apple_health_import	2021-01-16 00:00:00+00
1865	1	flights_climbed	2.00	count	apple_health_import	2021-01-17 00:00:00+00
1866	1	flights_climbed	7.00	count	apple_health_import	2021-01-18 00:00:00+00
1867	1	flights_climbed	1.00	count	apple_health_import	2021-01-19 00:00:00+00
1868	1	flights_climbed	3.00	count	apple_health_import	2021-01-20 00:00:00+00
1869	1	flights_climbed	4.00	count	apple_health_import	2021-01-21 00:00:00+00
1870	1	flights_climbed	3.00	count	apple_health_import	2021-01-23 00:00:00+00
1871	1	flights_climbed	1.00	count	apple_health_import	2021-01-24 00:00:00+00
1872	1	flights_climbed	4.00	count	apple_health_import	2021-01-25 00:00:00+00
1873	1	flights_climbed	6.00	count	apple_health_import	2021-01-26 00:00:00+00
1874	1	flights_climbed	5.00	count	apple_health_import	2021-01-27 00:00:00+00
1875	1	flights_climbed	8.00	count	apple_health_import	2021-01-28 00:00:00+00
1876	1	flights_climbed	7.00	count	apple_health_import	2021-01-29 00:00:00+00
1877	1	flights_climbed	2.00	count	apple_health_import	2021-01-30 00:00:00+00
1878	1	flights_climbed	2.00	count	apple_health_import	2021-01-31 00:00:00+00
1879	1	flights_climbed	4.00	count	apple_health_import	2021-02-01 00:00:00+00
1880	1	flights_climbed	2.00	count	apple_health_import	2021-02-02 00:00:00+00
1881	1	flights_climbed	4.00	count	apple_health_import	2021-02-03 00:00:00+00
1882	1	flights_climbed	3.00	count	apple_health_import	2021-02-04 00:00:00+00
1883	1	flights_climbed	6.00	count	apple_health_import	2021-02-05 00:00:00+00
1884	1	flights_climbed	1.00	count	apple_health_import	2021-02-06 00:00:00+00
1885	1	flights_climbed	1.00	count	apple_health_import	2021-02-07 00:00:00+00
1886	1	flights_climbed	1.00	count	apple_health_import	2021-02-08 00:00:00+00
1887	1	flights_climbed	4.00	count	apple_health_import	2021-02-09 00:00:00+00
1888	1	flights_climbed	2.00	count	apple_health_import	2021-02-10 00:00:00+00
1889	1	flights_climbed	1.00	count	apple_health_import	2021-02-11 00:00:00+00
1890	1	flights_climbed	5.00	count	apple_health_import	2021-02-12 00:00:00+00
1891	1	flights_climbed	3.00	count	apple_health_import	2021-02-13 00:00:00+00
1892	1	flights_climbed	2.00	count	apple_health_import	2021-02-14 00:00:00+00
1893	1	flights_climbed	3.00	count	apple_health_import	2021-02-15 00:00:00+00
1894	1	flights_climbed	1.00	count	apple_health_import	2021-02-17 00:00:00+00
1895	1	flights_climbed	16.00	count	apple_health_import	2021-02-18 00:00:00+00
1896	1	flights_climbed	3.00	count	apple_health_import	2021-02-19 00:00:00+00
1897	1	flights_climbed	1.00	count	apple_health_import	2021-02-20 00:00:00+00
1898	1	flights_climbed	2.00	count	apple_health_import	2021-02-21 00:00:00+00
1899	1	flights_climbed	2.00	count	apple_health_import	2021-02-22 00:00:00+00
1900	1	flights_climbed	1.00	count	apple_health_import	2021-02-24 00:00:00+00
1901	1	flights_climbed	4.00	count	apple_health_import	2021-02-26 00:00:00+00
1902	1	flights_climbed	3.00	count	apple_health_import	2021-02-27 00:00:00+00
1903	1	flights_climbed	1.00	count	apple_health_import	2021-02-28 00:00:00+00
1904	1	flights_climbed	3.00	count	apple_health_import	2021-03-01 00:00:00+00
1905	1	flights_climbed	2.00	count	apple_health_import	2021-03-02 00:00:00+00
1906	1	flights_climbed	3.00	count	apple_health_import	2021-03-03 00:00:00+00
1907	1	flights_climbed	2.00	count	apple_health_import	2021-03-04 00:00:00+00
1908	1	flights_climbed	2.00	count	apple_health_import	2021-03-05 00:00:00+00
1909	1	flights_climbed	5.00	count	apple_health_import	2021-03-06 00:00:00+00
1910	1	flights_climbed	4.00	count	apple_health_import	2021-03-07 00:00:00+00
1911	1	flights_climbed	1.00	count	apple_health_import	2021-03-08 00:00:00+00
1912	1	flights_climbed	4.00	count	apple_health_import	2021-03-09 00:00:00+00
1913	1	flights_climbed	3.00	count	apple_health_import	2021-03-10 00:00:00+00
1914	1	flights_climbed	1.00	count	apple_health_import	2021-03-12 00:00:00+00
1915	1	flights_climbed	1.00	count	apple_health_import	2021-03-13 00:00:00+00
1916	1	flights_climbed	8.00	count	apple_health_import	2021-03-14 00:00:00+00
1917	1	flights_climbed	7.00	count	apple_health_import	2021-03-15 00:00:00+00
1918	1	flights_climbed	2.00	count	apple_health_import	2021-03-16 00:00:00+00
1919	1	flights_climbed	3.00	count	apple_health_import	2021-03-17 00:00:00+00
1920	1	flights_climbed	3.00	count	apple_health_import	2021-03-18 00:00:00+00
1921	1	flights_climbed	7.00	count	apple_health_import	2021-03-19 00:00:00+00
1922	1	flights_climbed	1.00	count	apple_health_import	2021-03-20 00:00:00+00
1923	1	flights_climbed	1.00	count	apple_health_import	2021-03-21 00:00:00+00
1924	1	flights_climbed	3.00	count	apple_health_import	2021-03-22 00:00:00+00
1925	1	flights_climbed	4.00	count	apple_health_import	2021-03-23 00:00:00+00
1926	1	flights_climbed	1.00	count	apple_health_import	2021-03-24 00:00:00+00
1927	1	flights_climbed	3.00	count	apple_health_import	2021-03-25 00:00:00+00
1928	1	flights_climbed	9.00	count	apple_health_import	2021-03-26 00:00:00+00
1929	1	flights_climbed	2.00	count	apple_health_import	2021-03-28 00:00:00+00
1930	1	flights_climbed	9.00	count	apple_health_import	2021-03-29 23:00:00+00
1931	1	flights_climbed	1.00	count	apple_health_import	2021-03-30 23:00:00+00
1932	1	flights_climbed	2.00	count	apple_health_import	2022-07-11 23:00:00+00
1933	1	flights_climbed	4.00	count	apple_health_import	2022-07-12 23:00:00+00
1934	1	flights_climbed	1.00	count	apple_health_import	2022-07-13 23:00:00+00
1935	1	flights_climbed	4.00	count	apple_health_import	2022-07-14 23:00:00+00
1936	1	flights_climbed	8.00	count	apple_health_import	2022-07-15 23:00:00+00
1937	1	flights_climbed	2.00	count	apple_health_import	2022-07-16 23:00:00+00
1938	1	flights_climbed	4.00	count	apple_health_import	2022-07-17 23:00:00+00
1939	1	flights_climbed	5.00	count	apple_health_import	2022-07-18 23:00:00+00
1940	1	flights_climbed	4.00	count	apple_health_import	2022-07-19 23:00:00+00
1941	1	flights_climbed	3.00	count	apple_health_import	2022-07-20 23:00:00+00
1942	1	flights_climbed	2.00	count	apple_health_import	2022-07-21 23:00:00+00
1943	1	flights_climbed	4.00	count	apple_health_import	2022-07-22 23:00:00+00
1944	1	flights_climbed	3.00	count	apple_health_import	2022-07-23 23:00:00+00
1945	1	flights_climbed	5.00	count	apple_health_import	2022-07-24 23:00:00+00
1946	1	flights_climbed	2.00	count	apple_health_import	2022-07-25 23:00:00+00
1947	1	flights_climbed	5.00	count	apple_health_import	2022-07-26 23:00:00+00
1948	1	flights_climbed	5.00	count	apple_health_import	2022-07-27 23:00:00+00
1949	1	flights_climbed	4.00	count	apple_health_import	2022-07-28 23:00:00+00
1950	1	flights_climbed	3.00	count	apple_health_import	2022-07-29 23:00:00+00
1951	1	flights_climbed	8.00	count	apple_health_import	2022-07-30 23:00:00+00
1952	1	flights_climbed	9.00	count	apple_health_import	2022-07-31 23:00:00+00
1953	1	flights_climbed	8.00	count	apple_health_import	2022-08-01 23:00:00+00
1954	1	flights_climbed	10.00	count	apple_health_import	2022-08-02 23:00:00+00
1955	1	flights_climbed	4.00	count	apple_health_import	2022-08-03 23:00:00+00
1956	1	flights_climbed	5.00	count	apple_health_import	2022-08-04 23:00:00+00
1957	1	flights_climbed	3.00	count	apple_health_import	2022-08-05 23:00:00+00
1958	1	flights_climbed	11.00	count	apple_health_import	2022-08-06 23:00:00+00
1959	1	flights_climbed	1.00	count	apple_health_import	2022-08-07 23:00:00+00
1960	1	flights_climbed	7.00	count	apple_health_import	2022-08-08 23:00:00+00
1961	1	flights_climbed	8.00	count	apple_health_import	2022-08-09 23:00:00+00
1962	1	flights_climbed	2.00	count	apple_health_import	2022-08-10 23:00:00+00
1963	1	flights_climbed	9.00	count	apple_health_import	2022-08-11 23:00:00+00
1964	1	flights_climbed	2.00	count	apple_health_import	2022-08-12 23:00:00+00
1965	1	flights_climbed	3.00	count	apple_health_import	2022-08-13 23:00:00+00
1966	1	flights_climbed	3.00	count	apple_health_import	2022-08-14 23:00:00+00
1967	1	flights_climbed	8.00	count	apple_health_import	2022-08-15 23:00:00+00
1968	1	flights_climbed	1.00	count	apple_health_import	2022-08-16 23:00:00+00
1969	1	flights_climbed	6.00	count	apple_health_import	2022-08-17 23:00:00+00
1970	1	flights_climbed	1.00	count	apple_health_import	2022-08-18 23:00:00+00
1971	1	flights_climbed	9.00	count	apple_health_import	2022-08-19 23:00:00+00
1972	1	flights_climbed	3.00	count	apple_health_import	2022-08-20 23:00:00+00
1973	1	flights_climbed	3.00	count	apple_health_import	2022-08-23 23:00:00+00
1974	1	flights_climbed	2.00	count	apple_health_import	2022-08-24 23:00:00+00
1975	1	flights_climbed	4.00	count	apple_health_import	2022-08-25 23:00:00+00
1976	1	flights_climbed	2.00	count	apple_health_import	2022-08-26 23:00:00+00
1977	1	flights_climbed	2.00	count	apple_health_import	2022-08-27 23:00:00+00
1978	1	flights_climbed	4.00	count	apple_health_import	2022-08-28 23:00:00+00
1979	1	flights_climbed	8.00	count	apple_health_import	2022-08-29 23:00:00+00
1980	1	flights_climbed	1.00	count	apple_health_import	2022-08-30 23:00:00+00
1981	1	flights_climbed	1.00	count	apple_health_import	2022-08-31 23:00:00+00
1982	1	flights_climbed	2.00	count	apple_health_import	2022-09-01 23:00:00+00
1983	1	flights_climbed	11.00	count	apple_health_import	2022-09-02 23:00:00+00
1984	1	flights_climbed	2.00	count	apple_health_import	2022-09-03 23:00:00+00
1985	1	flights_climbed	2.00	count	apple_health_import	2022-09-04 23:00:00+00
1986	1	flights_climbed	1.00	count	apple_health_import	2022-09-05 23:00:00+00
1987	1	flights_climbed	1.00	count	apple_health_import	2022-09-07 23:00:00+00
1988	1	flights_climbed	15.00	count	apple_health_import	2022-09-08 23:00:00+00
1989	1	flights_climbed	3.00	count	apple_health_import	2022-09-09 23:00:00+00
1990	1	flights_climbed	10.00	count	apple_health_import	2022-09-10 23:00:00+00
1991	1	flights_climbed	3.00	count	apple_health_import	2022-09-11 23:00:00+00
1992	1	flights_climbed	6.00	count	apple_health_import	2022-09-12 23:00:00+00
1993	1	flights_climbed	1.00	count	apple_health_import	2022-09-13 23:00:00+00
1994	1	flights_climbed	4.00	count	apple_health_import	2022-09-14 23:00:00+00
1995	1	flights_climbed	22.00	count	apple_health_import	2022-09-15 23:00:00+00
1996	1	flights_climbed	7.00	count	apple_health_import	2022-09-16 23:00:00+00
1997	1	flights_climbed	3.00	count	apple_health_import	2022-09-17 23:00:00+00
1998	1	flights_climbed	3.00	count	apple_health_import	2022-09-18 23:00:00+00
1999	1	flights_climbed	2.00	count	apple_health_import	2022-09-19 23:00:00+00
2000	1	flights_climbed	4.00	count	apple_health_import	2022-09-20 23:00:00+00
2001	1	flights_climbed	2.00	count	apple_health_import	2022-09-21 23:00:00+00
2002	1	flights_climbed	6.00	count	apple_health_import	2022-09-22 23:00:00+00
2003	1	flights_climbed	4.00	count	apple_health_import	2022-09-23 23:00:00+00
2004	1	flights_climbed	2.00	count	apple_health_import	2022-09-24 23:00:00+00
2005	1	flights_climbed	5.00	count	apple_health_import	2022-09-25 23:00:00+00
2006	1	flights_climbed	2.00	count	apple_health_import	2022-09-26 23:00:00+00
2007	1	flights_climbed	4.00	count	apple_health_import	2022-09-27 23:00:00+00
2008	1	flights_climbed	5.00	count	apple_health_import	2022-09-28 23:00:00+00
2009	1	flights_climbed	4.00	count	apple_health_import	2022-09-29 23:00:00+00
2010	1	flights_climbed	3.00	count	apple_health_import	2022-09-30 23:00:00+00
2011	1	flights_climbed	5.07	count	apple_health_import	2022-10-01 23:00:00+00
2012	1	flights_climbed	11.00	count	apple_health_import	2022-10-02 23:00:00+00
2013	1	flights_climbed	3.00	count	apple_health_import	2022-10-03 23:00:00+00
2014	1	flights_climbed	5.00	count	apple_health_import	2022-10-04 23:00:00+00
2015	1	flights_climbed	3.00	count	apple_health_import	2022-10-05 23:00:00+00
2016	1	flights_climbed	4.00	count	apple_health_import	2022-10-06 23:00:00+00
2017	1	flights_climbed	3.00	count	apple_health_import	2022-10-08 23:00:00+00
2018	1	flights_climbed	5.00	count	apple_health_import	2022-10-09 23:00:00+00
2019	1	flights_climbed	4.00	count	apple_health_import	2022-10-10 23:00:00+00
2020	1	flights_climbed	1.00	count	apple_health_import	2022-10-11 23:00:00+00
2021	1	flights_climbed	2.00	count	apple_health_import	2022-10-12 23:00:00+00
2022	1	flights_climbed	1.00	count	apple_health_import	2022-10-13 23:00:00+00
2023	1	flights_climbed	3.00	count	apple_health_import	2022-10-14 23:00:00+00
2024	1	flights_climbed	4.00	count	apple_health_import	2022-10-15 23:00:00+00
2025	1	flights_climbed	7.97	count	apple_health_import	2022-10-16 23:00:00+00
2026	1	flights_climbed	5.00	count	apple_health_import	2022-10-17 23:00:00+00
2027	1	flights_climbed	2.00	count	apple_health_import	2022-10-18 23:00:00+00
2028	1	flights_climbed	2.00	count	apple_health_import	2022-10-19 23:00:00+00
2029	1	flights_climbed	4.00	count	apple_health_import	2022-10-20 23:00:00+00
2030	1	flights_climbed	4.00	count	apple_health_import	2022-10-21 23:00:00+00
2031	1	flights_climbed	2.00	count	apple_health_import	2022-10-22 23:00:00+00
2032	1	flights_climbed	2.00	count	apple_health_import	2022-10-23 23:00:00+00
2033	1	flights_climbed	6.00	count	apple_health_import	2022-10-24 23:00:00+00
2034	1	flights_climbed	2.00	count	apple_health_import	2022-10-25 23:00:00+00
2035	1	flights_climbed	1.00	count	apple_health_import	2022-10-26 23:00:00+00
2036	1	flights_climbed	6.00	count	apple_health_import	2022-10-27 23:00:00+00
2037	1	flights_climbed	2.00	count	apple_health_import	2022-10-28 23:00:00+00
2038	1	flights_climbed	1.00	count	apple_health_import	2022-10-29 23:00:00+00
2039	1	flights_climbed	7.00	count	apple_health_import	2022-10-31 00:00:00+00
2040	1	flights_climbed	1.00	count	apple_health_import	2022-11-01 00:00:00+00
2041	1	flights_climbed	2.00	count	apple_health_import	2022-11-02 00:00:00+00
2042	1	flights_climbed	3.00	count	apple_health_import	2022-11-03 00:00:00+00
2043	1	flights_climbed	7.00	count	apple_health_import	2022-11-04 00:00:00+00
2044	1	flights_climbed	3.00	count	apple_health_import	2022-11-05 00:00:00+00
2045	1	flights_climbed	1.00	count	apple_health_import	2022-11-06 00:00:00+00
2046	1	flights_climbed	5.00	count	apple_health_import	2022-11-07 00:00:00+00
2047	1	flights_climbed	6.00	count	apple_health_import	2022-11-08 00:00:00+00
2048	1	flights_climbed	6.00	count	apple_health_import	2022-11-09 00:00:00+00
2049	1	flights_climbed	5.00	count	apple_health_import	2022-11-10 00:00:00+00
2050	1	flights_climbed	4.00	count	apple_health_import	2022-11-12 00:00:00+00
2051	1	flights_climbed	4.00	count	apple_health_import	2022-11-13 00:00:00+00
2052	1	flights_climbed	10.00	count	apple_health_import	2022-11-14 00:00:00+00
2053	1	flights_climbed	8.00	count	apple_health_import	2022-11-15 00:00:00+00
2054	1	flights_climbed	6.00	count	apple_health_import	2022-11-16 00:00:00+00
2055	1	flights_climbed	5.00	count	apple_health_import	2022-11-17 00:00:00+00
2056	1	flights_climbed	5.00	count	apple_health_import	2022-11-18 00:00:00+00
2057	1	flights_climbed	4.00	count	apple_health_import	2022-11-19 00:00:00+00
2058	1	flights_climbed	4.00	count	apple_health_import	2022-11-20 00:00:00+00
2059	1	flights_climbed	7.00	count	apple_health_import	2022-11-21 00:00:00+00
2060	1	flights_climbed	4.00	count	apple_health_import	2022-11-22 00:00:00+00
2061	1	flights_climbed	6.00	count	apple_health_import	2022-11-23 00:00:00+00
2062	1	flights_climbed	6.00	count	apple_health_import	2022-11-24 00:00:00+00
2063	1	flights_climbed	3.00	count	apple_health_import	2022-11-25 00:00:00+00
2064	1	flights_climbed	5.00	count	apple_health_import	2022-11-26 00:00:00+00
2065	1	flights_climbed	3.00	count	apple_health_import	2022-11-27 00:00:00+00
2066	1	flights_climbed	6.00	count	apple_health_import	2022-11-29 00:00:00+00
2067	1	flights_climbed	5.00	count	apple_health_import	2022-11-30 00:00:00+00
2068	1	flights_climbed	3.00	count	apple_health_import	2022-12-01 00:00:00+00
2069	1	flights_climbed	1.00	count	apple_health_import	2022-12-02 00:00:00+00
2070	1	flights_climbed	3.00	count	apple_health_import	2022-12-03 00:00:00+00
2071	1	flights_climbed	1.00	count	apple_health_import	2022-12-04 00:00:00+00
2072	1	flights_climbed	14.00	count	apple_health_import	2022-12-05 00:00:00+00
2073	1	flights_climbed	7.00	count	apple_health_import	2022-12-06 00:00:00+00
2074	1	flights_climbed	4.00	count	apple_health_import	2022-12-07 00:00:00+00
2075	1	flights_climbed	6.00	count	apple_health_import	2022-12-08 00:00:00+00
2076	1	flights_climbed	3.00	count	apple_health_import	2022-12-09 00:00:00+00
2077	1	flights_climbed	4.00	count	apple_health_import	2022-12-11 00:00:00+00
2078	1	flights_climbed	12.00	count	apple_health_import	2022-12-12 00:00:00+00
2079	1	flights_climbed	6.00	count	apple_health_import	2022-12-13 00:00:00+00
2080	1	flights_climbed	8.00	count	apple_health_import	2022-12-14 00:00:00+00
2081	1	flights_climbed	4.00	count	apple_health_import	2022-12-15 00:00:00+00
2082	1	flights_climbed	4.00	count	apple_health_import	2022-12-16 00:00:00+00
2083	1	flights_climbed	3.00	count	apple_health_import	2022-12-17 00:00:00+00
2084	1	flights_climbed	2.00	count	apple_health_import	2022-12-18 00:00:00+00
2085	1	flights_climbed	6.00	count	apple_health_import	2022-12-19 00:00:00+00
2086	1	flights_climbed	4.00	count	apple_health_import	2022-12-20 00:00:00+00
2087	1	flights_climbed	23.00	count	apple_health_import	2022-12-21 00:00:00+00
2088	1	flights_climbed	3.00	count	apple_health_import	2022-12-22 00:00:00+00
2089	1	flights_climbed	3.00	count	apple_health_import	2022-12-23 00:00:00+00
2090	1	flights_climbed	2.00	count	apple_health_import	2022-12-24 00:00:00+00
2091	1	flights_climbed	8.00	count	apple_health_import	2022-12-25 00:00:00+00
2092	1	flights_climbed	1.00	count	apple_health_import	2022-12-26 00:00:00+00
2093	1	flights_climbed	9.00	count	apple_health_import	2022-12-27 00:00:00+00
2094	1	flights_climbed	3.00	count	apple_health_import	2022-12-28 00:00:00+00
2095	1	flights_climbed	2.00	count	apple_health_import	2022-12-29 00:00:00+00
2096	1	flights_climbed	5.97	count	apple_health_import	2022-12-30 00:00:00+00
2097	1	flights_climbed	2.00	count	apple_health_import	2022-12-31 00:00:00+00
2098	1	flights_climbed	1.00	count	apple_health_import	2023-01-01 00:00:00+00
2099	1	flights_climbed	4.00	count	apple_health_import	2023-01-02 00:00:00+00
2100	1	flights_climbed	6.00	count	apple_health_import	2023-01-03 00:00:00+00
2101	1	flights_climbed	2.00	count	apple_health_import	2023-01-04 00:00:00+00
2102	1	flights_climbed	5.00	count	apple_health_import	2023-01-05 00:00:00+00
2103	1	flights_climbed	6.00	count	apple_health_import	2023-01-06 00:00:00+00
2104	1	flights_climbed	4.00	count	apple_health_import	2023-01-07 00:00:00+00
2105	1	flights_climbed	3.00	count	apple_health_import	2023-01-08 00:00:00+00
2106	1	flights_climbed	3.00	count	apple_health_import	2023-01-09 00:00:00+00
2107	1	flights_climbed	6.00	count	apple_health_import	2023-01-10 00:00:00+00
2108	1	flights_climbed	5.00	count	apple_health_import	2023-01-11 00:00:00+00
2109	1	flights_climbed	2.00	count	apple_health_import	2023-01-12 00:00:00+00
2110	1	flights_climbed	7.00	count	apple_health_import	2023-01-13 00:00:00+00
2111	1	flights_climbed	3.00	count	apple_health_import	2023-01-14 00:00:00+00
2112	1	flights_climbed	1.00	count	apple_health_import	2023-01-15 00:00:00+00
2113	1	flights_climbed	3.00	count	apple_health_import	2023-01-16 00:00:00+00
2114	1	flights_climbed	6.00	count	apple_health_import	2023-01-17 00:00:00+00
2115	1	flights_climbed	1.00	count	apple_health_import	2023-01-18 00:00:00+00
2116	1	flights_climbed	6.87	count	apple_health_import	2023-01-19 00:00:00+00
2117	1	flights_climbed	1.00	count	apple_health_import	2023-01-20 00:00:00+00
2118	1	flights_climbed	1.00	count	apple_health_import	2023-01-21 00:00:00+00
2119	1	flights_climbed	10.00	count	apple_health_import	2023-01-22 00:00:00+00
2120	1	flights_climbed	3.00	count	apple_health_import	2023-01-23 00:00:00+00
2121	1	flights_climbed	8.16	count	apple_health_import	2023-01-24 00:00:00+00
2122	1	flights_climbed	4.00	count	apple_health_import	2023-01-25 00:00:00+00
2123	1	flights_climbed	2.00	count	apple_health_import	2023-01-26 00:00:00+00
2124	1	flights_climbed	3.00	count	apple_health_import	2023-01-27 00:00:00+00
2125	1	flights_climbed	1.00	count	apple_health_import	2023-01-28 00:00:00+00
2126	1	flights_climbed	3.00	count	apple_health_import	2023-01-29 00:00:00+00
2127	1	flights_climbed	1.00	count	apple_health_import	2023-01-30 00:00:00+00
2128	1	flights_climbed	6.00	count	apple_health_import	2023-01-31 00:00:00+00
2129	1	flights_climbed	4.00	count	apple_health_import	2023-02-01 00:00:00+00
2130	1	flights_climbed	7.00	count	apple_health_import	2023-02-02 00:00:00+00
2131	1	flights_climbed	1.00	count	apple_health_import	2023-02-03 00:00:00+00
2132	1	flights_climbed	2.00	count	apple_health_import	2023-02-04 00:00:00+00
2133	1	flights_climbed	2.00	count	apple_health_import	2023-02-05 00:00:00+00
2134	1	flights_climbed	4.00	count	apple_health_import	2023-02-06 00:00:00+00
2135	1	flights_climbed	2.00	count	apple_health_import	2023-02-07 00:00:00+00
2136	1	flights_climbed	7.71	count	apple_health_import	2023-02-08 00:00:00+00
2137	1	flights_climbed	9.00	count	apple_health_import	2023-02-09 00:00:00+00
2138	1	flights_climbed	9.00	count	apple_health_import	2023-02-10 00:00:00+00
2139	1	flights_climbed	6.00	count	apple_health_import	2023-02-12 00:00:00+00
2140	1	flights_climbed	4.00	count	apple_health_import	2023-02-13 00:00:00+00
2141	1	flights_climbed	2.00	count	apple_health_import	2023-02-14 00:00:00+00
2142	1	flights_climbed	3.00	count	apple_health_import	2023-02-15 00:00:00+00
2143	1	flights_climbed	3.00	count	apple_health_import	2023-02-16 00:00:00+00
2144	1	flights_climbed	1.00	count	apple_health_import	2023-02-17 00:00:00+00
2145	1	flights_climbed	3.00	count	apple_health_import	2023-02-18 00:00:00+00
2146	1	flights_climbed	7.00	count	apple_health_import	2023-02-20 00:00:00+00
2147	1	flights_climbed	4.00	count	apple_health_import	2023-02-21 00:00:00+00
2148	1	flights_climbed	4.00	count	apple_health_import	2023-02-22 00:00:00+00
2149	1	flights_climbed	2.00	count	apple_health_import	2023-02-23 00:00:00+00
2150	1	flights_climbed	2.00	count	apple_health_import	2023-02-24 00:00:00+00
2151	1	flights_climbed	1.00	count	apple_health_import	2023-02-25 00:00:00+00
2152	1	flights_climbed	6.00	count	apple_health_import	2023-02-27 00:00:00+00
2153	1	flights_climbed	3.00	count	apple_health_import	2023-02-28 00:00:00+00
2154	1	flights_climbed	17.00	count	apple_health_import	2023-03-01 00:00:00+00
2155	1	flights_climbed	2.00	count	apple_health_import	2023-03-02 00:00:00+00
2156	1	flights_climbed	10.00	count	apple_health_import	2023-03-03 00:00:00+00
2157	1	flights_climbed	5.00	count	apple_health_import	2023-03-04 00:00:00+00
2158	1	flights_climbed	4.00	count	apple_health_import	2023-03-05 00:00:00+00
2159	1	flights_climbed	7.00	count	apple_health_import	2023-03-06 00:00:00+00
2160	1	flights_climbed	2.00	count	apple_health_import	2023-03-07 00:00:00+00
2161	1	flights_climbed	5.00	count	apple_health_import	2023-03-08 00:00:00+00
2162	1	flights_climbed	5.00	count	apple_health_import	2023-03-09 00:00:00+00
2163	1	flights_climbed	4.40	count	apple_health_import	2023-03-10 00:00:00+00
2164	1	flights_climbed	6.00	count	apple_health_import	2023-03-12 00:00:00+00
2165	1	flights_climbed	2.00	count	apple_health_import	2023-03-13 00:00:00+00
2166	1	flights_climbed	1.00	count	apple_health_import	2023-03-14 00:00:00+00
2167	1	flights_climbed	3.00	count	apple_health_import	2023-03-15 00:00:00+00
2168	1	flights_climbed	1.00	count	apple_health_import	2023-03-16 00:00:00+00
2169	1	flights_climbed	13.00	count	apple_health_import	2023-03-17 00:00:00+00
2170	1	flights_climbed	2.00	count	apple_health_import	2023-03-18 00:00:00+00
2171	1	flights_climbed	1.00	count	apple_health_import	2023-03-19 00:00:00+00
2172	1	flights_climbed	1.00	count	apple_health_import	2023-03-20 00:00:00+00
2173	1	flights_climbed	3.00	count	apple_health_import	2023-03-21 00:00:00+00
2174	1	flights_climbed	5.00	count	apple_health_import	2023-03-22 00:00:00+00
2175	1	flights_climbed	1.00	count	apple_health_import	2023-03-23 00:00:00+00
2176	1	flights_climbed	1.00	count	apple_health_import	2023-03-24 00:00:00+00
2177	1	flights_climbed	6.00	count	apple_health_import	2023-03-26 00:00:00+00
2178	1	flights_climbed	3.00	count	apple_health_import	2023-03-26 23:00:00+00
2179	1	flights_climbed	3.82	count	apple_health_import	2023-03-27 23:00:00+00
2180	1	flights_climbed	3.00	count	apple_health_import	2023-03-28 23:00:00+00
2181	1	flights_climbed	2.00	count	apple_health_import	2023-03-29 23:00:00+00
2182	1	flights_climbed	1.00	count	apple_health_import	2023-03-30 23:00:00+00
2183	1	flights_climbed	1.00	count	apple_health_import	2023-03-31 23:00:00+00
2184	1	flights_climbed	2.00	count	apple_health_import	2023-04-02 23:00:00+00
2185	1	flights_climbed	3.00	count	apple_health_import	2023-04-03 23:00:00+00
2186	1	flights_climbed	4.00	count	apple_health_import	2023-04-04 23:00:00+00
2187	1	flights_climbed	4.00	count	apple_health_import	2023-04-05 23:00:00+00
2188	1	flights_climbed	3.00	count	apple_health_import	2023-04-06 23:00:00+00
2189	1	flights_climbed	3.00	count	apple_health_import	2023-04-07 23:00:00+00
2190	1	flights_climbed	1.00	count	apple_health_import	2023-04-10 23:00:00+00
2191	1	flights_climbed	6.00	count	apple_health_import	2023-04-11 23:00:00+00
2192	1	flights_climbed	6.00	count	apple_health_import	2023-04-12 23:00:00+00
2193	1	flights_climbed	4.00	count	apple_health_import	2023-04-14 23:00:00+00
2194	1	flights_climbed	1.00	count	apple_health_import	2023-04-15 23:00:00+00
2195	1	flights_climbed	3.00	count	apple_health_import	2023-04-16 23:00:00+00
2196	1	flights_climbed	6.00	count	apple_health_import	2023-04-17 23:00:00+00
2197	1	flights_climbed	2.00	count	apple_health_import	2023-04-18 23:00:00+00
2198	1	flights_climbed	1.00	count	apple_health_import	2023-04-19 23:00:00+00
2199	1	flights_climbed	6.00	count	apple_health_import	2023-04-20 23:00:00+00
2200	1	flights_climbed	2.00	count	apple_health_import	2023-04-22 23:00:00+00
2201	1	flights_climbed	17.00	count	apple_health_import	2023-04-23 23:00:00+00
2202	1	flights_climbed	2.00	count	apple_health_import	2023-04-24 23:00:00+00
2203	1	flights_climbed	9.00	count	apple_health_import	2023-04-25 23:00:00+00
2204	1	flights_climbed	3.00	count	apple_health_import	2023-04-26 23:00:00+00
2205	1	flights_climbed	7.00	count	apple_health_import	2023-04-27 23:00:00+00
2206	1	flights_climbed	1.00	count	apple_health_import	2023-04-28 23:00:00+00
2207	1	flights_climbed	1.00	count	apple_health_import	2023-04-29 23:00:00+00
2208	1	flights_climbed	4.00	count	apple_health_import	2023-04-30 23:00:00+00
2209	1	flights_climbed	6.00	count	apple_health_import	2023-05-01 23:00:00+00
2210	1	flights_climbed	4.00	count	apple_health_import	2023-05-03 23:00:00+00
2211	1	flights_climbed	3.00	count	apple_health_import	2023-05-04 23:00:00+00
2212	1	flights_climbed	16.00	count	apple_health_import	2023-05-05 23:00:00+00
2213	1	flights_climbed	12.00	count	apple_health_import	2023-05-06 23:00:00+00
2214	1	flights_climbed	2.00	count	apple_health_import	2023-05-08 23:00:00+00
2215	1	flights_climbed	1.00	count	apple_health_import	2023-05-09 23:00:00+00
2216	1	flights_climbed	1.00	count	apple_health_import	2023-05-10 23:00:00+00
2217	1	flights_climbed	4.00	count	apple_health_import	2023-05-11 23:00:00+00
2218	1	flights_climbed	4.00	count	apple_health_import	2023-05-12 23:00:00+00
2219	1	flights_climbed	8.00	count	apple_health_import	2023-05-13 23:00:00+00
2220	1	flights_climbed	1.00	count	apple_health_import	2023-05-14 23:00:00+00
2221	1	flights_climbed	1.00	count	apple_health_import	2023-05-15 23:00:00+00
2222	1	flights_climbed	5.00	count	apple_health_import	2023-05-16 23:00:00+00
2223	1	flights_climbed	2.00	count	apple_health_import	2023-05-17 23:00:00+00
2224	1	flights_climbed	2.00	count	apple_health_import	2023-05-18 23:00:00+00
2225	1	flights_climbed	6.00	count	apple_health_import	2023-05-19 23:00:00+00
2226	1	flights_climbed	5.00	count	apple_health_import	2023-05-20 23:00:00+00
2227	1	flights_climbed	3.00	count	apple_health_import	2023-05-22 23:00:00+00
2228	1	flights_climbed	4.00	count	apple_health_import	2023-05-23 23:00:00+00
2229	1	flights_climbed	5.00	count	apple_health_import	2023-05-25 23:00:00+00
2230	1	flights_climbed	1.00	count	apple_health_import	2023-05-26 23:00:00+00
2231	1	flights_climbed	7.00	count	apple_health_import	2023-05-27 23:00:00+00
2232	1	flights_climbed	6.00	count	apple_health_import	2023-05-28 23:00:00+00
2233	1	flights_climbed	9.00	count	apple_health_import	2023-05-29 23:00:00+00
2234	1	flights_climbed	6.00	count	apple_health_import	2023-05-30 23:00:00+00
2235	1	flights_climbed	3.00	count	apple_health_import	2023-05-31 23:00:00+00
2236	1	flights_climbed	1.00	count	apple_health_import	2023-06-01 23:00:00+00
2237	1	flights_climbed	7.00	count	apple_health_import	2023-06-02 23:00:00+00
2238	1	flights_climbed	3.00	count	apple_health_import	2023-06-03 23:00:00+00
2239	1	flights_climbed	2.00	count	apple_health_import	2023-06-04 23:00:00+00
2240	1	flights_climbed	9.00	count	apple_health_import	2023-06-05 23:00:00+00
2241	1	flights_climbed	5.00	count	apple_health_import	2023-06-06 23:00:00+00
2242	1	flights_climbed	4.00	count	apple_health_import	2023-06-07 23:00:00+00
2243	1	flights_climbed	4.00	count	apple_health_import	2023-06-08 23:00:00+00
2244	1	flights_climbed	3.00	count	apple_health_import	2023-06-09 23:00:00+00
2245	1	flights_climbed	2.00	count	apple_health_import	2023-06-10 23:00:00+00
2246	1	flights_climbed	7.00	count	apple_health_import	2023-06-11 23:00:00+00
2247	1	flights_climbed	5.99	count	apple_health_import	2023-06-12 23:00:00+00
2248	1	flights_climbed	2.00	count	apple_health_import	2023-06-14 23:00:00+00
2249	1	flights_climbed	3.00	count	apple_health_import	2023-06-16 23:00:00+00
2250	1	flights_climbed	2.00	count	apple_health_import	2023-06-17 23:00:00+00
2251	1	flights_climbed	4.00	count	apple_health_import	2023-06-18 23:00:00+00
2252	1	flights_climbed	9.00	count	apple_health_import	2023-06-19 23:00:00+00
2253	1	flights_climbed	4.00	count	apple_health_import	2023-06-20 23:00:00+00
2254	1	flights_climbed	4.00	count	apple_health_import	2023-06-21 23:00:00+00
2255	1	flights_climbed	7.00	count	apple_health_import	2023-06-22 23:00:00+00
2256	1	flights_climbed	1.00	count	apple_health_import	2023-06-23 23:00:00+00
2257	1	flights_climbed	4.00	count	apple_health_import	2023-06-24 23:00:00+00
2258	1	flights_climbed	2.00	count	apple_health_import	2023-06-25 23:00:00+00
2259	1	flights_climbed	3.00	count	apple_health_import	2023-06-26 23:00:00+00
2260	1	flights_climbed	4.00	count	apple_health_import	2023-06-27 23:00:00+00
2261	1	flights_climbed	6.00	count	apple_health_import	2023-06-28 23:00:00+00
2262	1	flights_climbed	6.00	count	apple_health_import	2023-06-29 23:00:00+00
2263	1	flights_climbed	3.00	count	apple_health_import	2023-06-30 23:00:00+00
2264	1	flights_climbed	8.00	count	apple_health_import	2023-07-01 23:00:00+00
2265	1	flights_climbed	5.00	count	apple_health_import	2023-07-02 23:00:00+00
2266	1	flights_climbed	7.00	count	apple_health_import	2023-07-03 23:00:00+00
2267	1	flights_climbed	5.00	count	apple_health_import	2023-07-04 23:00:00+00
2268	1	flights_climbed	1.00	count	apple_health_import	2023-07-05 23:00:00+00
2269	1	flights_climbed	3.00	count	apple_health_import	2023-07-06 23:00:00+00
2270	1	flights_climbed	1.00	count	apple_health_import	2023-07-07 23:00:00+00
2271	1	flights_climbed	14.00	count	apple_health_import	2023-07-08 23:00:00+00
2272	1	flights_climbed	32.67	count	apple_health_import	2023-07-09 23:00:00+00
2273	1	flights_climbed	7.33	count	apple_health_import	2023-07-10 23:00:00+00
2274	1	flights_climbed	2.00	count	apple_health_import	2023-07-12 23:00:00+00
2275	1	flights_climbed	7.52	count	apple_health_import	2023-07-15 23:00:00+00
2276	1	flights_climbed	2.00	count	apple_health_import	2023-07-17 23:00:00+00
2277	1	flights_climbed	28.00	count	apple_health_import	2023-07-18 23:00:00+00
2278	1	flights_climbed	9.00	count	apple_health_import	2023-07-19 23:00:00+00
2279	1	flights_climbed	8.00	count	apple_health_import	2023-07-20 23:00:00+00
2280	1	flights_climbed	11.00	count	apple_health_import	2023-07-21 23:00:00+00
2281	1	flights_climbed	4.00	count	apple_health_import	2023-07-22 23:00:00+00
2282	1	flights_climbed	8.00	count	apple_health_import	2023-07-23 23:00:00+00
2283	1	flights_climbed	1.00	count	apple_health_import	2023-07-24 23:00:00+00
2284	1	flights_climbed	4.00	count	apple_health_import	2023-07-25 23:00:00+00
2285	1	flights_climbed	4.00	count	apple_health_import	2023-07-26 23:00:00+00
2286	1	flights_climbed	6.00	count	apple_health_import	2023-07-27 23:00:00+00
2287	1	flights_climbed	13.00	count	apple_health_import	2023-07-28 23:00:00+00
2288	1	flights_climbed	3.00	count	apple_health_import	2023-07-29 23:00:00+00
2289	1	flights_climbed	3.00	count	apple_health_import	2023-07-30 23:00:00+00
2290	1	flights_climbed	9.00	count	apple_health_import	2023-07-31 23:00:00+00
2291	1	flights_climbed	8.00	count	apple_health_import	2023-08-01 23:00:00+00
2292	1	flights_climbed	3.00	count	apple_health_import	2023-08-02 23:00:00+00
2293	1	flights_climbed	1.00	count	apple_health_import	2023-08-03 23:00:00+00
2294	1	flights_climbed	3.00	count	apple_health_import	2023-08-04 23:00:00+00
2295	1	flights_climbed	9.00	count	apple_health_import	2023-08-05 23:00:00+00
2296	1	flights_climbed	14.00	count	apple_health_import	2023-08-06 23:00:00+00
2297	1	flights_climbed	7.00	count	apple_health_import	2023-08-07 23:00:00+00
2298	1	flights_climbed	15.00	count	apple_health_import	2023-08-08 23:00:00+00
2299	1	flights_climbed	2.00	count	apple_health_import	2023-08-09 23:00:00+00
2300	1	flights_climbed	3.00	count	apple_health_import	2023-08-10 23:00:00+00
2301	1	flights_climbed	2.00	count	apple_health_import	2023-08-11 23:00:00+00
2302	1	flights_climbed	5.00	count	apple_health_import	2023-08-12 23:00:00+00
2303	1	flights_climbed	4.00	count	apple_health_import	2023-08-13 23:00:00+00
2304	1	flights_climbed	5.00	count	apple_health_import	2023-08-14 23:00:00+00
2305	1	flights_climbed	5.00	count	apple_health_import	2023-08-15 23:00:00+00
2306	1	flights_climbed	3.00	count	apple_health_import	2023-08-16 23:00:00+00
2307	1	flights_climbed	1.00	count	apple_health_import	2023-08-17 23:00:00+00
2308	1	flights_climbed	9.00	count	apple_health_import	2023-08-18 23:00:00+00
2309	1	flights_climbed	1.00	count	apple_health_import	2023-08-19 23:00:00+00
2310	1	flights_climbed	4.00	count	apple_health_import	2023-08-20 23:00:00+00
2311	1	flights_climbed	5.00	count	apple_health_import	2023-08-21 23:00:00+00
2312	1	flights_climbed	10.00	count	apple_health_import	2023-08-22 23:00:00+00
2313	1	flights_climbed	4.00	count	apple_health_import	2023-08-23 23:00:00+00
2314	1	flights_climbed	2.00	count	apple_health_import	2023-08-24 23:00:00+00
2315	1	flights_climbed	3.00	count	apple_health_import	2023-08-26 23:00:00+00
2316	1	flights_climbed	3.00	count	apple_health_import	2023-08-27 23:00:00+00
2317	1	flights_climbed	4.00	count	apple_health_import	2023-08-28 23:00:00+00
2318	1	flights_climbed	5.00	count	apple_health_import	2023-08-29 23:00:00+00
2319	1	flights_climbed	2.00	count	apple_health_import	2023-08-30 23:00:00+00
2320	1	flights_climbed	1.00	count	apple_health_import	2023-08-31 23:00:00+00
2321	1	flights_climbed	9.00	count	apple_health_import	2023-09-01 23:00:00+00
2322	1	flights_climbed	7.00	count	apple_health_import	2023-09-02 23:00:00+00
2323	1	flights_climbed	4.00	count	apple_health_import	2023-09-03 23:00:00+00
2324	1	flights_climbed	1.00	count	apple_health_import	2023-09-04 23:00:00+00
2325	1	flights_climbed	1.00	count	apple_health_import	2023-09-05 23:00:00+00
2326	1	flights_climbed	7.58	count	apple_health_import	2023-09-06 23:00:00+00
2327	1	flights_climbed	3.00	count	apple_health_import	2023-09-07 23:00:00+00
2328	1	flights_climbed	6.00	count	apple_health_import	2023-09-08 23:00:00+00
2329	1	flights_climbed	9.00	count	apple_health_import	2023-09-09 23:00:00+00
2330	1	flights_climbed	11.63	count	apple_health_import	2023-09-10 23:00:00+00
2331	1	flights_climbed	3.00	count	apple_health_import	2023-09-11 23:00:00+00
2332	1	flights_climbed	2.00	count	apple_health_import	2023-09-12 23:00:00+00
2333	1	flights_climbed	2.00	count	apple_health_import	2023-09-13 23:00:00+00
2334	1	flights_climbed	1.00	count	apple_health_import	2023-09-14 23:00:00+00
2335	1	flights_climbed	2.00	count	apple_health_import	2023-09-15 23:00:00+00
2336	1	flights_climbed	6.00	count	apple_health_import	2023-09-17 23:00:00+00
2337	1	flights_climbed	12.00	count	apple_health_import	2023-09-18 23:00:00+00
2338	1	flights_climbed	4.00	count	apple_health_import	2023-09-20 23:00:00+00
2339	1	flights_climbed	5.00	count	apple_health_import	2023-09-21 23:00:00+00
2340	1	flights_climbed	3.00	count	apple_health_import	2023-09-22 23:00:00+00
2341	1	flights_climbed	7.00	count	apple_health_import	2023-09-23 23:00:00+00
2342	1	flights_climbed	3.00	count	apple_health_import	2023-09-24 23:00:00+00
2343	1	flights_climbed	3.00	count	apple_health_import	2023-09-25 23:00:00+00
2344	1	flights_climbed	2.00	count	apple_health_import	2023-09-26 23:00:00+00
2345	1	flights_climbed	1.00	count	apple_health_import	2023-09-27 23:00:00+00
2346	1	flights_climbed	2.58	count	apple_health_import	2023-09-28 23:00:00+00
2347	1	flights_climbed	2.00	count	apple_health_import	2023-09-29 23:00:00+00
2348	1	flights_climbed	7.00	count	apple_health_import	2023-10-01 23:00:00+00
2349	1	flights_climbed	6.00	count	apple_health_import	2023-10-02 23:00:00+00
2350	1	flights_climbed	4.00	count	apple_health_import	2023-10-03 23:00:00+00
2351	1	flights_climbed	8.00	count	apple_health_import	2023-10-04 23:00:00+00
2352	1	flights_climbed	4.00	count	apple_health_import	2023-10-05 23:00:00+00
2353	1	flights_climbed	6.00	count	apple_health_import	2023-10-06 23:00:00+00
2354	1	flights_climbed	1.00	count	apple_health_import	2023-10-07 23:00:00+00
2355	1	flights_climbed	1.00	count	apple_health_import	2023-10-08 23:00:00+00
2356	1	flights_climbed	1.00	count	apple_health_import	2023-10-10 23:00:00+00
2357	1	flights_climbed	3.00	count	apple_health_import	2023-10-11 23:00:00+00
2358	1	flights_climbed	2.00	count	apple_health_import	2023-10-12 23:00:00+00
2359	1	flights_climbed	4.00	count	apple_health_import	2023-10-13 23:00:00+00
2360	1	flights_climbed	1.00	count	apple_health_import	2023-10-14 23:00:00+00
2361	1	flights_climbed	1.00	count	apple_health_import	2023-10-15 23:00:00+00
2362	1	flights_climbed	9.00	count	apple_health_import	2023-10-16 23:00:00+00
2363	1	flights_climbed	5.00	count	apple_health_import	2023-10-17 23:00:00+00
2364	1	flights_climbed	2.00	count	apple_health_import	2023-10-18 23:00:00+00
2365	1	flights_climbed	1.00	count	apple_health_import	2023-10-19 23:00:00+00
2366	1	flights_climbed	13.00	count	apple_health_import	2023-10-20 23:00:00+00
2367	1	flights_climbed	3.00	count	apple_health_import	2023-10-21 23:00:00+00
2368	1	flights_climbed	3.00	count	apple_health_import	2023-10-22 23:00:00+00
2369	1	flights_climbed	11.00	count	apple_health_import	2023-10-23 23:00:00+00
2370	1	flights_climbed	21.41	count	apple_health_import	2023-10-24 23:00:00+00
2371	1	flights_climbed	3.00	count	apple_health_import	2023-10-25 23:00:00+00
2372	1	flights_climbed	3.00	count	apple_health_import	2023-10-26 23:00:00+00
2373	1	flights_climbed	18.00	count	apple_health_import	2023-10-27 23:00:00+00
2374	1	flights_climbed	7.00	count	apple_health_import	2023-10-28 23:00:00+00
2375	1	flights_climbed	7.00	count	apple_health_import	2023-10-30 00:00:00+00
2376	1	flights_climbed	6.00	count	apple_health_import	2023-10-31 00:00:00+00
2377	1	flights_climbed	3.00	count	apple_health_import	2023-11-02 00:00:00+00
2378	1	flights_climbed	5.00	count	apple_health_import	2023-11-03 00:00:00+00
2379	1	flights_climbed	3.00	count	apple_health_import	2023-11-04 00:00:00+00
2380	1	flights_climbed	5.00	count	apple_health_import	2023-11-05 00:00:00+00
2381	1	flights_climbed	2.00	count	apple_health_import	2023-11-06 00:00:00+00
2382	1	flights_climbed	6.00	count	apple_health_import	2023-11-07 00:00:00+00
2383	1	flights_climbed	9.00	count	apple_health_import	2023-11-08 00:00:00+00
2384	1	flights_climbed	3.00	count	apple_health_import	2023-11-09 00:00:00+00
2385	1	flights_climbed	7.00	count	apple_health_import	2023-11-10 00:00:00+00
2386	1	flights_climbed	4.00	count	apple_health_import	2023-11-11 00:00:00+00
2387	1	flights_climbed	1.00	count	apple_health_import	2023-11-12 00:00:00+00
2388	1	flights_climbed	9.00	count	apple_health_import	2023-11-13 00:00:00+00
2389	1	flights_climbed	8.00	count	apple_health_import	2023-11-14 00:00:00+00
2390	1	flights_climbed	9.00	count	apple_health_import	2023-11-15 00:00:00+00
2391	1	flights_climbed	3.00	count	apple_health_import	2023-11-16 00:00:00+00
2392	1	flights_climbed	6.75	count	apple_health_import	2023-11-17 00:00:00+00
2393	1	flights_climbed	3.00	count	apple_health_import	2023-11-18 00:00:00+00
2394	1	flights_climbed	3.00	count	apple_health_import	2023-11-19 00:00:00+00
2395	1	flights_climbed	15.00	count	apple_health_import	2023-11-20 00:00:00+00
2396	1	flights_climbed	17.00	count	apple_health_import	2023-11-21 00:00:00+00
2397	1	flights_climbed	1.00	count	apple_health_import	2023-11-22 00:00:00+00
2398	1	flights_climbed	3.00	count	apple_health_import	2023-11-23 00:00:00+00
2399	1	flights_climbed	4.00	count	apple_health_import	2023-11-24 00:00:00+00
2400	1	flights_climbed	1.00	count	apple_health_import	2023-11-25 00:00:00+00
2401	1	flights_climbed	1.00	count	apple_health_import	2023-11-26 00:00:00+00
2402	1	flights_climbed	14.00	count	apple_health_import	2023-11-27 00:00:00+00
2403	1	flights_climbed	3.00	count	apple_health_import	2023-11-28 00:00:00+00
2404	1	flights_climbed	7.00	count	apple_health_import	2023-11-29 00:00:00+00
2405	1	flights_climbed	3.00	count	apple_health_import	2023-11-30 00:00:00+00
2406	1	flights_climbed	3.00	count	apple_health_import	2023-12-01 00:00:00+00
2407	1	flights_climbed	3.00	count	apple_health_import	2023-12-02 00:00:00+00
2408	1	flights_climbed	4.50	count	apple_health_import	2023-12-03 00:00:00+00
2409	1	flights_climbed	11.00	count	apple_health_import	2023-12-04 00:00:00+00
2410	1	flights_climbed	6.00	count	apple_health_import	2023-12-05 00:00:00+00
2411	1	flights_climbed	10.00	count	apple_health_import	2023-12-06 00:00:00+00
2412	1	flights_climbed	7.00	count	apple_health_import	2023-12-07 00:00:00+00
2413	1	flights_climbed	6.00	count	apple_health_import	2023-12-08 00:00:00+00
2414	1	flights_climbed	4.00	count	apple_health_import	2023-12-09 00:00:00+00
2415	1	flights_climbed	3.00	count	apple_health_import	2023-12-10 00:00:00+00
2416	1	flights_climbed	7.00	count	apple_health_import	2023-12-11 00:00:00+00
2417	1	flights_climbed	8.00	count	apple_health_import	2023-12-12 00:00:00+00
2418	1	flights_climbed	16.50	count	apple_health_import	2023-12-13 00:00:00+00
2419	1	flights_climbed	10.00	count	apple_health_import	2023-12-14 00:00:00+00
2420	1	flights_climbed	12.93	count	apple_health_import	2023-12-15 00:00:00+00
2421	1	flights_climbed	7.00	count	apple_health_import	2023-12-16 00:00:00+00
2422	1	flights_climbed	6.00	count	apple_health_import	2023-12-17 00:00:00+00
2423	1	flights_climbed	5.00	count	apple_health_import	2023-12-18 00:00:00+00
2424	1	flights_climbed	11.00	count	apple_health_import	2023-12-19 00:00:00+00
2425	1	flights_climbed	9.00	count	apple_health_import	2023-12-20 00:00:00+00
2426	1	flights_climbed	8.00	count	apple_health_import	2023-12-21 00:00:00+00
2427	1	flights_climbed	15.00	count	apple_health_import	2023-12-22 00:00:00+00
2428	1	flights_climbed	10.00	count	apple_health_import	2023-12-23 00:00:00+00
2429	1	flights_climbed	3.00	count	apple_health_import	2023-12-24 00:00:00+00
2430	1	flights_climbed	4.00	count	apple_health_import	2023-12-25 00:00:00+00
2431	1	flights_climbed	5.00	count	apple_health_import	2023-12-26 00:00:00+00
2432	1	flights_climbed	9.00	count	apple_health_import	2023-12-27 00:00:00+00
2433	1	flights_climbed	6.00	count	apple_health_import	2023-12-28 00:00:00+00
2434	1	flights_climbed	9.52	count	apple_health_import	2023-12-29 00:00:00+00
2435	1	flights_climbed	15.00	count	apple_health_import	2023-12-30 00:00:00+00
2436	1	flights_climbed	10.00	count	apple_health_import	2023-12-31 00:00:00+00
2437	1	flights_climbed	9.00	count	apple_health_import	2024-01-01 00:00:00+00
2438	1	flights_climbed	8.00	count	apple_health_import	2024-01-02 00:00:00+00
2439	1	flights_climbed	8.00	count	apple_health_import	2024-01-03 00:00:00+00
2440	1	flights_climbed	8.00	count	apple_health_import	2024-01-04 00:00:00+00
2441	1	flights_climbed	4.00	count	apple_health_import	2024-01-05 00:00:00+00
2442	1	flights_climbed	13.00	count	apple_health_import	2024-01-06 00:00:00+00
2443	1	flights_climbed	4.00	count	apple_health_import	2024-01-07 00:00:00+00
2444	1	flights_climbed	17.00	count	apple_health_import	2024-01-08 00:00:00+00
2445	1	flights_climbed	13.00	count	apple_health_import	2024-01-09 00:00:00+00
2446	1	flights_climbed	4.00	count	apple_health_import	2024-01-10 00:00:00+00
2447	1	flights_climbed	3.00	count	apple_health_import	2024-01-11 00:00:00+00
2448	1	flights_climbed	11.86	count	apple_health_import	2024-01-12 00:00:00+00
2449	1	flights_climbed	1.00	count	apple_health_import	2024-01-13 00:00:00+00
2450	1	walking_distance	4.73	km	apple_health_import	2016-05-05 23:00:00+00
2451	1	walking_distance	3.10	km	apple_health_import	2016-05-06 23:00:00+00
2452	1	walking_distance	4.37	km	apple_health_import	2016-05-07 23:00:00+00
2453	1	walking_distance	1.58	km	apple_health_import	2016-05-08 23:00:00+00
2454	1	walking_distance	0.24	km	apple_health_import	2016-05-09 23:00:00+00
2455	1	walking_distance	0.53	km	apple_health_import	2016-05-10 23:00:00+00
2456	1	walking_distance	4.29	km	apple_health_import	2016-05-11 23:00:00+00
2457	1	walking_distance	2.91	km	apple_health_import	2016-05-12 23:00:00+00
2458	1	walking_distance	2.54	km	apple_health_import	2016-05-13 23:00:00+00
2459	1	walking_distance	3.24	km	apple_health_import	2016-05-14 23:00:00+00
2460	1	walking_distance	3.63	km	apple_health_import	2016-05-15 23:00:00+00
2461	1	walking_distance	4.74	km	apple_health_import	2016-05-16 23:00:00+00
2462	1	walking_distance	3.92	km	apple_health_import	2016-05-17 23:00:00+00
2463	1	walking_distance	5.15	km	apple_health_import	2016-05-18 23:00:00+00
2464	1	walking_distance	4.45	km	apple_health_import	2016-05-19 23:00:00+00
2465	1	walking_distance	1.18	km	apple_health_import	2016-05-21 23:00:00+00
2466	1	walking_distance	3.64	km	apple_health_import	2016-05-22 23:00:00+00
2467	1	walking_distance	4.04	km	apple_health_import	2016-05-23 23:00:00+00
2468	1	walking_distance	1.49	km	apple_health_import	2016-05-24 23:00:00+00
2469	1	walking_distance	4.05	km	apple_health_import	2016-05-25 23:00:00+00
2470	1	walking_distance	3.88	km	apple_health_import	2016-05-26 23:00:00+00
2471	1	walking_distance	1.08	km	apple_health_import	2016-05-27 23:00:00+00
2472	1	walking_distance	5.10	km	apple_health_import	2016-05-29 23:00:00+00
2473	1	walking_distance	1.87	km	apple_health_import	2016-05-30 23:00:00+00
2474	1	walking_distance	2.62	km	apple_health_import	2016-05-31 23:00:00+00
2475	1	walking_distance	1.36	km	apple_health_import	2016-06-01 23:00:00+00
2476	1	walking_distance	1.16	km	apple_health_import	2016-06-03 23:00:00+00
2477	1	walking_distance	1.57	km	apple_health_import	2016-06-05 23:00:00+00
2478	1	walking_distance	0.99	km	apple_health_import	2016-06-06 23:00:00+00
2479	1	walking_distance	5.53	km	apple_health_import	2016-06-07 23:00:00+00
2480	1	walking_distance	1.33	km	apple_health_import	2016-06-08 23:00:00+00
2481	1	walking_distance	1.67	km	apple_health_import	2016-06-09 23:00:00+00
2482	1	walking_distance	7.25	km	apple_health_import	2016-06-10 23:00:00+00
2483	1	walking_distance	0.66	km	apple_health_import	2016-06-11 23:00:00+00
2484	1	walking_distance	0.74	km	apple_health_import	2016-06-12 23:00:00+00
2485	1	walking_distance	4.14	km	apple_health_import	2016-06-13 23:00:00+00
2486	1	walking_distance	1.31	km	apple_health_import	2016-06-14 23:00:00+00
2487	1	walking_distance	1.24	km	apple_health_import	2016-06-15 23:00:00+00
2488	1	walking_distance	1.42	km	apple_health_import	2016-06-16 23:00:00+00
2489	1	walking_distance	2.13	km	apple_health_import	2016-06-17 23:00:00+00
2490	1	walking_distance	0.13	km	apple_health_import	2016-06-18 23:00:00+00
2491	1	walking_distance	0.56	km	apple_health_import	2016-06-19 23:00:00+00
2492	1	walking_distance	2.78	km	apple_health_import	2016-06-20 23:00:00+00
2493	1	walking_distance	2.03	km	apple_health_import	2016-06-21 23:00:00+00
2494	1	walking_distance	4.12	km	apple_health_import	2016-06-22 23:00:00+00
2495	1	walking_distance	9.50	km	apple_health_import	2016-06-23 23:00:00+00
2496	1	walking_distance	1.49	km	apple_health_import	2016-06-24 23:00:00+00
2497	1	walking_distance	1.36	km	apple_health_import	2016-06-25 23:00:00+00
2498	1	walking_distance	2.60	km	apple_health_import	2016-06-26 23:00:00+00
2499	1	walking_distance	3.35	km	apple_health_import	2016-06-27 23:00:00+00
2500	1	walking_distance	0.17	km	apple_health_import	2016-06-28 23:00:00+00
2501	1	walking_distance	1.56	km	apple_health_import	2016-06-29 23:00:00+00
2502	1	walking_distance	4.56	km	apple_health_import	2016-06-30 23:00:00+00
2503	1	walking_distance	1.91	km	apple_health_import	2016-07-01 23:00:00+00
2504	1	walking_distance	3.81	km	apple_health_import	2016-07-02 23:00:00+00
2505	1	walking_distance	1.35	km	apple_health_import	2016-07-03 23:00:00+00
2506	1	walking_distance	1.52	km	apple_health_import	2016-07-04 23:00:00+00
2507	1	walking_distance	4.52	km	apple_health_import	2016-07-05 23:00:00+00
2508	1	walking_distance	6.97	km	apple_health_import	2016-07-06 23:00:00+00
2509	1	walking_distance	5.37	km	apple_health_import	2016-07-07 23:00:00+00
2510	1	walking_distance	1.31	km	apple_health_import	2016-07-08 23:00:00+00
2511	1	walking_distance	1.12	km	apple_health_import	2016-07-09 23:00:00+00
2512	1	walking_distance	1.31	km	apple_health_import	2016-07-10 23:00:00+00
2513	1	walking_distance	2.20	km	apple_health_import	2016-07-11 23:00:00+00
2514	1	walking_distance	3.53	km	apple_health_import	2016-07-12 23:00:00+00
2515	1	walking_distance	4.42	km	apple_health_import	2016-07-13 23:00:00+00
2516	1	walking_distance	2.05	km	apple_health_import	2016-07-16 23:00:00+00
2517	1	walking_distance	3.70	km	apple_health_import	2016-07-17 23:00:00+00
2518	1	walking_distance	1.49	km	apple_health_import	2016-07-18 23:00:00+00
2519	1	walking_distance	1.54	km	apple_health_import	2016-07-19 23:00:00+00
2520	1	walking_distance	11.82	km	apple_health_import	2016-07-20 23:00:00+00
2521	1	walking_distance	1.67	km	apple_health_import	2016-07-21 23:00:00+00
2522	1	walking_distance	3.52	km	apple_health_import	2016-07-22 23:00:00+00
2523	1	walking_distance	7.12	km	apple_health_import	2016-07-23 23:00:00+00
2524	1	walking_distance	1.22	km	apple_health_import	2016-07-24 23:00:00+00
2525	1	walking_distance	1.32	km	apple_health_import	2016-07-25 23:00:00+00
2526	1	walking_distance	1.50	km	apple_health_import	2016-07-26 23:00:00+00
2527	1	walking_distance	5.29	km	apple_health_import	2016-07-27 23:00:00+00
2528	1	walking_distance	3.50	km	apple_health_import	2016-07-28 23:00:00+00
2529	1	walking_distance	3.59	km	apple_health_import	2016-07-29 23:00:00+00
2530	1	walking_distance	1.98	km	apple_health_import	2016-07-30 23:00:00+00
2531	1	walking_distance	0.92	km	apple_health_import	2016-07-31 23:00:00+00
2532	1	walking_distance	1.41	km	apple_health_import	2016-08-01 23:00:00+00
2533	1	walking_distance	5.98	km	apple_health_import	2016-08-02 23:00:00+00
2534	1	walking_distance	2.00	km	apple_health_import	2016-08-03 23:00:00+00
2535	1	walking_distance	6.46	km	apple_health_import	2016-08-04 23:00:00+00
2536	1	walking_distance	0.37	km	apple_health_import	2016-08-05 23:00:00+00
2537	1	walking_distance	1.29	km	apple_health_import	2016-08-06 23:00:00+00
2538	1	walking_distance	3.47	km	apple_health_import	2016-08-07 23:00:00+00
2539	1	walking_distance	1.43	km	apple_health_import	2016-08-08 23:00:00+00
2540	1	walking_distance	8.75	km	apple_health_import	2016-08-09 23:00:00+00
2541	1	walking_distance	7.32	km	apple_health_import	2016-08-10 23:00:00+00
2542	1	walking_distance	15.08	km	apple_health_import	2016-08-11 23:00:00+00
2543	1	walking_distance	10.21	km	apple_health_import	2016-08-12 23:00:00+00
2544	1	walking_distance	0.10	km	apple_health_import	2016-08-13 23:00:00+00
2545	1	walking_distance	0.69	km	apple_health_import	2016-08-14 23:00:00+00
2546	1	walking_distance	1.45	km	apple_health_import	2016-08-15 23:00:00+00
2547	1	walking_distance	1.91	km	apple_health_import	2016-08-16 23:00:00+00
2548	1	walking_distance	5.33	km	apple_health_import	2016-08-17 23:00:00+00
2549	1	walking_distance	11.10	km	apple_health_import	2016-08-18 23:00:00+00
2550	1	walking_distance	15.94	km	apple_health_import	2016-08-19 23:00:00+00
2551	1	walking_distance	12.77	km	apple_health_import	2016-08-20 23:00:00+00
2552	1	walking_distance	3.76	km	apple_health_import	2016-08-21 23:00:00+00
2553	1	walking_distance	1.62	km	apple_health_import	2016-08-22 23:00:00+00
2554	1	walking_distance	0.43	km	apple_health_import	2016-08-23 23:00:00+00
2555	1	walking_distance	2.30	km	apple_health_import	2016-08-24 23:00:00+00
2556	1	walking_distance	2.21	km	apple_health_import	2016-08-25 23:00:00+00
2557	1	walking_distance	0.24	km	apple_health_import	2016-08-26 23:00:00+00
2558	1	walking_distance	1.05	km	apple_health_import	2016-08-27 23:00:00+00
2559	1	walking_distance	5.73	km	apple_health_import	2016-08-28 23:00:00+00
2560	1	walking_distance	9.67	km	apple_health_import	2016-08-29 23:00:00+00
2561	1	walking_distance	6.38	km	apple_health_import	2016-08-30 23:00:00+00
2562	1	walking_distance	6.88	km	apple_health_import	2016-08-31 23:00:00+00
2563	1	walking_distance	5.02	km	apple_health_import	2016-09-01 23:00:00+00
2564	1	walking_distance	2.45	km	apple_health_import	2016-09-02 23:00:00+00
2565	1	walking_distance	6.90	km	apple_health_import	2016-09-03 23:00:00+00
2566	1	walking_distance	0.54	km	apple_health_import	2016-09-04 23:00:00+00
2567	1	walking_distance	0.01	km	apple_health_import	2017-06-08 23:00:00+00
2568	1	walking_distance	0.01	km	apple_health_import	2017-06-09 23:00:00+00
2569	1	walking_distance	0.03	km	apple_health_import	2017-06-10 23:00:00+00
2570	1	walking_distance	0.02	km	apple_health_import	2017-06-11 23:00:00+00
2571	1	walking_distance	0.00	km	apple_health_import	2017-06-15 23:00:00+00
2572	1	walking_distance	0.02	km	apple_health_import	2017-06-16 23:00:00+00
2573	1	walking_distance	0.02	km	apple_health_import	2017-06-17 23:00:00+00
2574	1	walking_distance	0.01	km	apple_health_import	2017-06-18 23:00:00+00
2575	1	walking_distance	0.02	km	apple_health_import	2017-06-19 23:00:00+00
2576	1	walking_distance	0.03	km	apple_health_import	2017-06-20 23:00:00+00
2577	1	walking_distance	0.00	km	apple_health_import	2017-06-24 23:00:00+00
2578	1	walking_distance	0.01	km	apple_health_import	2017-06-25 23:00:00+00
2579	1	walking_distance	0.02	km	apple_health_import	2017-06-26 23:00:00+00
2580	1	walking_distance	0.03	km	apple_health_import	2017-06-27 23:00:00+00
2581	1	walking_distance	0.02	km	apple_health_import	2017-07-02 23:00:00+00
2582	1	walking_distance	0.02	km	apple_health_import	2017-07-03 23:00:00+00
2583	1	walking_distance	0.03	km	apple_health_import	2017-07-04 23:00:00+00
2584	1	walking_distance	0.01	km	apple_health_import	2017-07-05 23:00:00+00
2585	1	walking_distance	0.00	km	apple_health_import	2017-07-06 23:00:00+00
2586	1	walking_distance	0.01	km	apple_health_import	2017-07-10 23:00:00+00
2587	1	walking_distance	0.01	km	apple_health_import	2017-07-11 23:00:00+00
2588	1	walking_distance	0.01	km	apple_health_import	2017-07-12 23:00:00+00
2589	1	walking_distance	0.01	km	apple_health_import	2017-07-14 23:00:00+00
2590	1	walking_distance	0.00	km	apple_health_import	2017-07-18 23:00:00+00
2591	1	walking_distance	0.05	km	apple_health_import	2017-07-19 23:00:00+00
2592	1	walking_distance	0.02	km	apple_health_import	2017-07-20 23:00:00+00
2593	1	walking_distance	0.03	km	apple_health_import	2017-07-21 23:00:00+00
2594	1	walking_distance	0.01	km	apple_health_import	2017-07-27 23:00:00+00
2595	1	walking_distance	0.02	km	apple_health_import	2017-07-28 23:00:00+00
2596	1	walking_distance	0.03	km	apple_health_import	2017-07-29 23:00:00+00
2597	1	walking_distance	0.01	km	apple_health_import	2017-07-30 23:00:00+00
2598	1	walking_distance	0.01	km	apple_health_import	2017-08-03 23:00:00+00
2599	1	walking_distance	0.06	km	apple_health_import	2017-08-04 23:00:00+00
2600	1	walking_distance	0.15	km	apple_health_import	2017-08-05 23:00:00+00
2601	1	walking_distance	0.13	km	apple_health_import	2017-08-06 23:00:00+00
2602	1	walking_distance	0.00	km	apple_health_import	2017-08-07 23:00:00+00
2603	1	walking_distance	0.14	km	apple_health_import	2017-08-08 23:00:00+00
2604	1	walking_distance	0.16	km	apple_health_import	2017-08-09 23:00:00+00
2605	1	walking_distance	0.01	km	apple_health_import	2017-08-11 23:00:00+00
2606	1	walking_distance	0.02	km	apple_health_import	2017-08-12 23:00:00+00
2607	1	walking_distance	0.02	km	apple_health_import	2017-08-13 23:00:00+00
2608	1	walking_distance	0.00	km	apple_health_import	2017-08-15 23:00:00+00
2609	1	walking_distance	0.39	km	apple_health_import	2017-08-20 23:00:00+00
2610	1	walking_distance	0.00	km	apple_health_import	2017-08-21 23:00:00+00
2611	1	walking_distance	0.53	km	apple_health_import	2017-08-22 23:00:00+00
2612	1	walking_distance	0.78	km	apple_health_import	2017-08-23 23:00:00+00
2613	1	walking_distance	0.54	km	apple_health_import	2017-08-24 23:00:00+00
2614	1	walking_distance	0.70	km	apple_health_import	2017-08-25 23:00:00+00
2615	1	walking_distance	0.05	km	apple_health_import	2017-08-27 23:00:00+00
2616	1	walking_distance	0.13	km	apple_health_import	2017-08-28 23:00:00+00
2617	1	walking_distance	0.01	km	apple_health_import	2017-08-29 23:00:00+00
2618	1	walking_distance	0.44	km	apple_health_import	2017-08-30 23:00:00+00
2619	1	walking_distance	0.02	km	apple_health_import	2017-08-31 23:00:00+00
2620	1	walking_distance	0.01	km	apple_health_import	2017-09-01 23:00:00+00
2621	1	walking_distance	3.47	km	apple_health_import	2017-09-02 23:00:00+00
2622	1	walking_distance	4.17	km	apple_health_import	2017-09-03 23:00:00+00
2623	1	walking_distance	3.75	km	apple_health_import	2017-09-04 23:00:00+00
2624	1	walking_distance	0.86	km	apple_health_import	2017-09-05 23:00:00+00
2625	1	walking_distance	4.02	km	apple_health_import	2017-09-06 23:00:00+00
2626	1	walking_distance	0.04	km	apple_health_import	2017-09-07 23:00:00+00
2627	1	walking_distance	0.04	km	apple_health_import	2017-09-09 23:00:00+00
2628	1	walking_distance	0.06	km	apple_health_import	2017-09-10 23:00:00+00
2629	1	walking_distance	4.51	km	apple_health_import	2017-09-11 23:00:00+00
2630	1	walking_distance	1.55	km	apple_health_import	2017-09-12 23:00:00+00
2631	1	walking_distance	3.10	km	apple_health_import	2017-09-13 23:00:00+00
2632	1	walking_distance	0.00	km	apple_health_import	2017-09-14 23:00:00+00
2633	1	walking_distance	0.04	km	apple_health_import	2017-09-15 23:00:00+00
2634	1	walking_distance	0.01	km	apple_health_import	2017-09-16 23:00:00+00
2635	1	walking_distance	0.01	km	apple_health_import	2017-09-17 23:00:00+00
2636	1	walking_distance	5.72	km	apple_health_import	2017-09-18 23:00:00+00
2637	1	walking_distance	2.46	km	apple_health_import	2017-09-19 23:00:00+00
2638	1	walking_distance	1.19	km	apple_health_import	2017-09-20 23:00:00+00
2639	1	walking_distance	0.01	km	apple_health_import	2017-09-21 23:00:00+00
2640	1	walking_distance	0.02	km	apple_health_import	2017-09-22 23:00:00+00
2641	1	walking_distance	0.02	km	apple_health_import	2017-09-23 23:00:00+00
2642	1	walking_distance	5.43	km	apple_health_import	2017-09-25 23:00:00+00
2643	1	walking_distance	2.05	km	apple_health_import	2017-09-26 23:00:00+00
2644	1	walking_distance	3.63	km	apple_health_import	2017-09-27 23:00:00+00
2645	1	walking_distance	0.01	km	apple_health_import	2017-09-28 23:00:00+00
2646	1	walking_distance	0.02	km	apple_health_import	2017-09-30 23:00:00+00
2647	1	walking_distance	0.03	km	apple_health_import	2017-10-01 23:00:00+00
2648	1	walking_distance	1.11	km	apple_health_import	2017-10-02 23:00:00+00
2649	1	walking_distance	1.66	km	apple_health_import	2017-10-03 23:00:00+00
2650	1	walking_distance	1.95	km	apple_health_import	2017-10-04 23:00:00+00
2651	1	walking_distance	0.18	km	apple_health_import	2017-10-05 23:00:00+00
2652	1	walking_distance	4.67	km	apple_health_import	2017-10-09 23:00:00+00
2653	1	walking_distance	2.36	km	apple_health_import	2017-10-10 23:00:00+00
2654	1	walking_distance	4.64	km	apple_health_import	2017-10-11 23:00:00+00
2655	1	walking_distance	0.03	km	apple_health_import	2017-10-12 23:00:00+00
2656	1	walking_distance	0.04	km	apple_health_import	2017-10-13 23:00:00+00
2657	1	walking_distance	0.02	km	apple_health_import	2017-10-14 23:00:00+00
2658	1	walking_distance	0.03	km	apple_health_import	2017-10-15 23:00:00+00
2659	1	walking_distance	3.78	km	apple_health_import	2017-10-16 23:00:00+00
2660	1	walking_distance	2.28	km	apple_health_import	2017-10-17 23:00:00+00
2661	1	walking_distance	2.72	km	apple_health_import	2017-10-18 23:00:00+00
2662	1	walking_distance	0.01	km	apple_health_import	2017-10-22 23:00:00+00
2663	1	walking_distance	0.00	km	apple_health_import	2017-10-25 23:00:00+00
2664	1	walking_distance	0.08	km	apple_health_import	2017-10-26 23:00:00+00
2665	1	walking_distance	1.68	km	apple_health_import	2017-10-27 23:00:00+00
2666	1	walking_distance	0.18	km	apple_health_import	2017-10-28 23:00:00+00
2667	1	walking_distance	3.13	km	apple_health_import	2017-10-30 00:00:00+00
2668	1	walking_distance	2.60	km	apple_health_import	2017-10-31 00:00:00+00
2669	1	walking_distance	2.53	km	apple_health_import	2017-11-01 00:00:00+00
2670	1	walking_distance	2.92	km	apple_health_import	2017-11-02 00:00:00+00
2671	1	walking_distance	0.05	km	apple_health_import	2017-11-03 00:00:00+00
2672	1	walking_distance	0.02	km	apple_health_import	2017-11-07 00:00:00+00
2673	1	walking_distance	2.10	km	apple_health_import	2017-11-08 00:00:00+00
2674	1	walking_distance	2.46	km	apple_health_import	2017-11-09 00:00:00+00
2675	1	walking_distance	0.01	km	apple_health_import	2017-11-10 00:00:00+00
2676	1	walking_distance	0.02	km	apple_health_import	2017-11-12 00:00:00+00
2677	1	walking_distance	0.01	km	apple_health_import	2017-11-13 00:00:00+00
2678	1	walking_distance	4.59	km	apple_health_import	2017-11-14 00:00:00+00
2679	1	walking_distance	0.95	km	apple_health_import	2017-11-15 00:00:00+00
2680	1	walking_distance	0.01	km	apple_health_import	2017-11-16 00:00:00+00
2681	1	walking_distance	0.02	km	apple_health_import	2017-11-17 00:00:00+00
2682	1	walking_distance	0.02	km	apple_health_import	2017-11-18 00:00:00+00
2683	1	walking_distance	1.47	km	apple_health_import	2017-11-20 00:00:00+00
2684	1	walking_distance	2.84	km	apple_health_import	2017-11-21 00:00:00+00
2685	1	walking_distance	0.72	km	apple_health_import	2017-11-22 00:00:00+00
2686	1	walking_distance	1.14	km	apple_health_import	2017-11-23 00:00:00+00
2687	1	walking_distance	0.03	km	apple_health_import	2017-11-24 00:00:00+00
2688	1	walking_distance	0.00	km	apple_health_import	2017-11-26 00:00:00+00
2689	1	walking_distance	0.62	km	apple_health_import	2017-11-27 00:00:00+00
2690	1	walking_distance	3.09	km	apple_health_import	2017-11-28 00:00:00+00
2691	1	walking_distance	1.77	km	apple_health_import	2017-11-29 00:00:00+00
2692	1	walking_distance	0.02	km	apple_health_import	2017-11-30 00:00:00+00
2693	1	walking_distance	0.01	km	apple_health_import	2017-12-01 00:00:00+00
2694	1	walking_distance	0.01	km	apple_health_import	2017-12-02 00:00:00+00
2695	1	walking_distance	0.01	km	apple_health_import	2017-12-03 00:00:00+00
2696	1	walking_distance	4.73	km	apple_health_import	2017-12-05 00:00:00+00
2697	1	walking_distance	2.29	km	apple_health_import	2017-12-06 00:00:00+00
2698	1	walking_distance	1.60	km	apple_health_import	2017-12-07 00:00:00+00
2699	1	walking_distance	0.02	km	apple_health_import	2017-12-08 00:00:00+00
2700	1	walking_distance	0.02	km	apple_health_import	2017-12-11 00:00:00+00
2701	1	walking_distance	5.21	km	apple_health_import	2017-12-12 00:00:00+00
2702	1	walking_distance	2.04	km	apple_health_import	2017-12-13 00:00:00+00
2703	1	walking_distance	2.66	km	apple_health_import	2017-12-14 00:00:00+00
2704	1	walking_distance	0.92	km	apple_health_import	2017-12-20 00:00:00+00
2705	1	walking_distance	0.14	km	apple_health_import	2017-12-24 00:00:00+00
2706	1	walking_distance	0.51	km	apple_health_import	2017-12-25 00:00:00+00
2707	1	walking_distance	0.02	km	apple_health_import	2017-12-26 00:00:00+00
2708	1	walking_distance	0.00	km	apple_health_import	2017-12-27 00:00:00+00
2709	1	walking_distance	0.03	km	apple_health_import	2017-12-28 00:00:00+00
2710	1	walking_distance	0.02	km	apple_health_import	2017-12-29 00:00:00+00
2711	1	walking_distance	0.05	km	apple_health_import	2017-12-30 00:00:00+00
2712	1	walking_distance	0.01	km	apple_health_import	2017-12-31 00:00:00+00
2713	1	walking_distance	0.01	km	apple_health_import	2018-01-02 00:00:00+00
2714	1	walking_distance	0.29	km	apple_health_import	2018-01-03 00:00:00+00
2715	1	walking_distance	0.01	km	apple_health_import	2018-01-04 00:00:00+00
2716	1	walking_distance	0.00	km	apple_health_import	2018-01-06 00:00:00+00
2717	1	walking_distance	0.10	km	apple_health_import	2018-01-07 00:00:00+00
2718	1	walking_distance	1.40	km	apple_health_import	2018-01-08 00:00:00+00
2719	1	walking_distance	0.00	km	apple_health_import	2018-01-09 00:00:00+00
2720	1	walking_distance	0.01	km	apple_health_import	2018-01-10 00:00:00+00
2721	1	walking_distance	0.01	km	apple_health_import	2018-01-11 00:00:00+00
2722	1	walking_distance	0.03	km	apple_health_import	2018-01-14 00:00:00+00
2723	1	walking_distance	0.00	km	apple_health_import	2018-01-15 00:00:00+00
2724	1	walking_distance	0.00	km	apple_health_import	2018-01-18 00:00:00+00
2725	1	walking_distance	0.03	km	apple_health_import	2018-01-20 00:00:00+00
2726	1	walking_distance	0.01	km	apple_health_import	2018-01-21 00:00:00+00
2727	1	walking_distance	0.02	km	apple_health_import	2018-01-22 00:00:00+00
2728	1	walking_distance	4.90	km	apple_health_import	2018-01-23 00:00:00+00
2729	1	walking_distance	1.57	km	apple_health_import	2018-01-24 00:00:00+00
2730	1	walking_distance	2.07	km	apple_health_import	2018-01-25 00:00:00+00
2731	1	walking_distance	0.68	km	apple_health_import	2018-01-26 00:00:00+00
2732	1	walking_distance	0.51	km	apple_health_import	2018-01-27 00:00:00+00
2733	1	walking_distance	0.08	km	apple_health_import	2018-01-29 00:00:00+00
2734	1	walking_distance	4.45	km	apple_health_import	2018-01-30 00:00:00+00
2735	1	walking_distance	2.32	km	apple_health_import	2018-01-31 00:00:00+00
2736	1	walking_distance	0.97	km	apple_health_import	2018-02-01 00:00:00+00
2737	1	walking_distance	0.02	km	apple_health_import	2018-02-03 00:00:00+00
2738	1	walking_distance	0.01	km	apple_health_import	2018-02-04 00:00:00+00
2739	1	walking_distance	0.02	km	apple_health_import	2018-02-05 00:00:00+00
2740	1	walking_distance	4.79	km	apple_health_import	2018-02-06 00:00:00+00
2741	1	walking_distance	0.01	km	apple_health_import	2018-02-07 00:00:00+00
2742	1	walking_distance	0.91	km	apple_health_import	2018-02-08 00:00:00+00
2743	1	walking_distance	0.01	km	apple_health_import	2018-02-10 00:00:00+00
2744	1	walking_distance	0.01	km	apple_health_import	2018-02-11 00:00:00+00
2745	1	walking_distance	0.04	km	apple_health_import	2018-02-16 00:00:00+00
2746	1	walking_distance	0.01	km	apple_health_import	2018-02-18 00:00:00+00
2747	1	walking_distance	0.00	km	apple_health_import	2018-02-19 00:00:00+00
2748	1	walking_distance	2.42	km	apple_health_import	2018-02-20 00:00:00+00
2749	1	walking_distance	1.95	km	apple_health_import	2018-02-21 00:00:00+00
2750	1	walking_distance	1.98	km	apple_health_import	2018-02-22 00:00:00+00
2751	1	walking_distance	0.01	km	apple_health_import	2018-02-23 00:00:00+00
2752	1	walking_distance	0.01	km	apple_health_import	2018-02-24 00:00:00+00
2753	1	walking_distance	0.00	km	apple_health_import	2018-02-25 00:00:00+00
2754	1	walking_distance	0.02	km	apple_health_import	2018-02-26 00:00:00+00
2755	1	walking_distance	4.83	km	apple_health_import	2018-02-27 00:00:00+00
2756	1	walking_distance	0.01	km	apple_health_import	2018-02-28 00:00:00+00
2757	1	walking_distance	1.03	km	apple_health_import	2018-03-01 00:00:00+00
2758	1	walking_distance	1.54	km	apple_health_import	2018-03-04 00:00:00+00
2759	1	walking_distance	0.04	km	apple_health_import	2018-03-05 00:00:00+00
2760	1	walking_distance	4.11	km	apple_health_import	2018-03-06 00:00:00+00
2761	1	walking_distance	1.12	km	apple_health_import	2018-03-07 00:00:00+00
2762	1	walking_distance	1.02	km	apple_health_import	2018-03-08 00:00:00+00
2763	1	walking_distance	0.01	km	apple_health_import	2018-03-09 00:00:00+00
2764	1	walking_distance	0.01	km	apple_health_import	2018-03-10 00:00:00+00
2765	1	walking_distance	2.06	km	apple_health_import	2018-03-13 00:00:00+00
2766	1	walking_distance	1.84	km	apple_health_import	2018-03-14 00:00:00+00
2767	1	walking_distance	2.31	km	apple_health_import	2018-03-15 00:00:00+00
2768	1	walking_distance	0.36	km	apple_health_import	2018-03-18 00:00:00+00
2769	1	walking_distance	0.03	km	apple_health_import	2018-03-19 00:00:00+00
2770	1	walking_distance	0.95	km	apple_health_import	2018-03-20 00:00:00+00
2771	1	walking_distance	1.54	km	apple_health_import	2018-03-21 00:00:00+00
2772	1	walking_distance	1.93	km	apple_health_import	2018-03-22 00:00:00+00
2773	1	walking_distance	0.42	km	apple_health_import	2018-03-25 23:00:00+00
2774	1	walking_distance	3.54	km	apple_health_import	2018-03-26 23:00:00+00
2775	1	walking_distance	0.70	km	apple_health_import	2018-03-27 23:00:00+00
2776	1	walking_distance	3.51	km	apple_health_import	2018-03-28 23:00:00+00
2777	1	walking_distance	0.03	km	apple_health_import	2018-04-01 23:00:00+00
2778	1	walking_distance	0.01	km	apple_health_import	2018-04-02 23:00:00+00
2779	1	walking_distance	0.53	km	apple_health_import	2018-04-03 23:00:00+00
2780	1	walking_distance	0.02	km	apple_health_import	2018-04-04 23:00:00+00
2781	1	walking_distance	0.01	km	apple_health_import	2018-04-07 23:00:00+00
2782	1	walking_distance	0.04	km	apple_health_import	2018-04-08 23:00:00+00
2783	1	walking_distance	0.02	km	apple_health_import	2018-04-10 23:00:00+00
2784	1	walking_distance	0.11	km	apple_health_import	2018-04-15 23:00:00+00
2785	1	walking_distance	9.69	km	apple_health_import	2018-04-16 23:00:00+00
2786	1	walking_distance	1.52	km	apple_health_import	2018-04-17 23:00:00+00
2787	1	walking_distance	19.21	km	apple_health_import	2018-04-18 23:00:00+00
2788	1	walking_distance	1.85	km	apple_health_import	2018-04-19 23:00:00+00
2789	1	walking_distance	0.00	km	apple_health_import	2018-04-20 23:00:00+00
2790	1	walking_distance	0.00	km	apple_health_import	2018-04-22 23:00:00+00
2791	1	walking_distance	8.42	km	apple_health_import	2018-04-23 23:00:00+00
2792	1	walking_distance	3.79	km	apple_health_import	2018-04-24 23:00:00+00
2793	1	walking_distance	2.64	km	apple_health_import	2018-04-25 23:00:00+00
2794	1	walking_distance	3.91	km	apple_health_import	2018-04-27 23:00:00+00
2795	1	walking_distance	0.01	km	apple_health_import	2018-04-28 23:00:00+00
2796	1	walking_distance	0.31	km	apple_health_import	2018-04-29 23:00:00+00
2797	1	walking_distance	1.75	km	apple_health_import	2018-04-30 23:00:00+00
2798	1	walking_distance	0.02	km	apple_health_import	2018-05-01 23:00:00+00
2799	1	walking_distance	0.08	km	apple_health_import	2018-05-02 23:00:00+00
2800	1	walking_distance	0.01	km	apple_health_import	2018-05-03 23:00:00+00
2801	1	walking_distance	0.01	km	apple_health_import	2018-05-04 23:00:00+00
2802	1	walking_distance	0.16	km	apple_health_import	2018-05-07 23:00:00+00
2803	1	walking_distance	3.06	km	apple_health_import	2018-05-08 23:00:00+00
2804	1	walking_distance	1.36	km	apple_health_import	2018-05-09 23:00:00+00
2805	1	walking_distance	0.00	km	apple_health_import	2018-05-11 23:00:00+00
2806	1	walking_distance	0.09	km	apple_health_import	2018-05-12 23:00:00+00
2807	1	walking_distance	0.03	km	apple_health_import	2018-05-13 23:00:00+00
2808	1	walking_distance	4.07	km	apple_health_import	2018-05-14 23:00:00+00
2809	1	walking_distance	3.00	km	apple_health_import	2018-05-15 23:00:00+00
2810	1	walking_distance	0.19	km	apple_health_import	2018-05-16 23:00:00+00
2811	1	walking_distance	0.02	km	apple_health_import	2018-05-18 23:00:00+00
2812	1	walking_distance	0.99	km	apple_health_import	2018-05-21 23:00:00+00
2813	1	walking_distance	0.78	km	apple_health_import	2018-05-22 23:00:00+00
2814	1	walking_distance	3.62	km	apple_health_import	2018-05-23 23:00:00+00
2815	1	walking_distance	0.01	km	apple_health_import	2018-05-24 23:00:00+00
2816	1	walking_distance	0.02	km	apple_health_import	2018-05-26 23:00:00+00
2817	1	walking_distance	0.01	km	apple_health_import	2018-05-27 23:00:00+00
2818	1	walking_distance	4.02	km	apple_health_import	2018-05-28 23:00:00+00
2819	1	walking_distance	0.01	km	apple_health_import	2018-05-29 23:00:00+00
2820	1	walking_distance	0.07	km	apple_health_import	2018-05-30 23:00:00+00
2821	1	walking_distance	0.01	km	apple_health_import	2018-05-31 23:00:00+00
2822	1	walking_distance	1.22	km	apple_health_import	2018-06-01 23:00:00+00
2823	1	walking_distance	0.31	km	apple_health_import	2018-06-02 23:00:00+00
2824	1	walking_distance	3.07	km	apple_health_import	2018-06-04 23:00:00+00
2825	1	walking_distance	1.99	km	apple_health_import	2018-06-05 23:00:00+00
2826	1	walking_distance	0.02	km	apple_health_import	2018-06-09 23:00:00+00
2827	1	walking_distance	0.02	km	apple_health_import	2018-06-10 23:00:00+00
2828	1	walking_distance	0.02	km	apple_health_import	2018-06-11 23:00:00+00
2829	1	walking_distance	0.03	km	apple_health_import	2018-06-12 23:00:00+00
2830	1	walking_distance	4.47	km	apple_health_import	2018-06-13 23:00:00+00
2831	1	walking_distance	0.01	km	apple_health_import	2018-06-14 23:00:00+00
2832	1	walking_distance	2.56	km	apple_health_import	2018-06-19 23:00:00+00
2833	1	walking_distance	0.01	km	apple_health_import	2018-06-23 23:00:00+00
2834	1	walking_distance	0.36	km	apple_health_import	2018-06-24 23:00:00+00
2835	1	walking_distance	3.05	km	apple_health_import	2018-06-25 23:00:00+00
2836	1	walking_distance	0.01	km	apple_health_import	2018-06-26 23:00:00+00
2837	1	walking_distance	0.02	km	apple_health_import	2018-06-27 23:00:00+00
2838	1	walking_distance	1.71	km	apple_health_import	2018-06-29 23:00:00+00
2839	1	walking_distance	0.00	km	apple_health_import	2018-07-03 23:00:00+00
2840	1	walking_distance	3.28	km	apple_health_import	2018-07-04 23:00:00+00
2841	1	walking_distance	0.02	km	apple_health_import	2018-07-07 23:00:00+00
2842	1	walking_distance	0.03	km	apple_health_import	2018-07-09 23:00:00+00
2843	1	walking_distance	0.02	km	apple_health_import	2018-07-10 23:00:00+00
2844	1	walking_distance	3.41	km	apple_health_import	2018-07-11 23:00:00+00
2845	1	walking_distance	0.01	km	apple_health_import	2018-07-12 23:00:00+00
2846	1	walking_distance	0.04	km	apple_health_import	2018-07-13 23:00:00+00
2847	1	walking_distance	4.09	km	apple_health_import	2018-07-14 23:00:00+00
2848	1	walking_distance	0.01	km	apple_health_import	2018-07-17 23:00:00+00
2849	1	walking_distance	0.02	km	apple_health_import	2018-07-19 23:00:00+00
2850	1	walking_distance	0.06	km	apple_health_import	2018-07-21 23:00:00+00
2851	1	walking_distance	0.01	km	apple_health_import	2018-07-22 23:00:00+00
2852	1	walking_distance	0.01	km	apple_health_import	2018-07-23 23:00:00+00
2853	1	walking_distance	0.01	km	apple_health_import	2018-07-24 23:00:00+00
2854	1	walking_distance	0.03	km	apple_health_import	2018-07-25 23:00:00+00
2855	1	walking_distance	0.00	km	apple_health_import	2018-07-26 23:00:00+00
2856	1	walking_distance	0.00	km	apple_health_import	2018-07-27 23:00:00+00
2857	1	walking_distance	0.05	km	apple_health_import	2018-07-29 23:00:00+00
2858	1	walking_distance	0.04	km	apple_health_import	2018-07-30 23:00:00+00
2859	1	walking_distance	0.01	km	apple_health_import	2018-07-31 23:00:00+00
2860	1	walking_distance	0.04	km	apple_health_import	2018-08-04 23:00:00+00
2861	1	walking_distance	0.02	km	apple_health_import	2018-08-05 23:00:00+00
2862	1	walking_distance	0.03	km	apple_health_import	2018-08-06 23:00:00+00
2863	1	walking_distance	0.02	km	apple_health_import	2018-08-07 23:00:00+00
2864	1	walking_distance	0.05	km	apple_health_import	2018-08-08 23:00:00+00
2865	1	walking_distance	1.04	km	apple_health_import	2018-08-10 23:00:00+00
2866	1	walking_distance	0.01	km	apple_health_import	2018-08-11 23:00:00+00
2867	1	walking_distance	0.02	km	apple_health_import	2018-08-18 23:00:00+00
2868	1	walking_distance	1.44	km	apple_health_import	2018-08-19 23:00:00+00
2869	1	walking_distance	0.03	km	apple_health_import	2018-08-20 23:00:00+00
2870	1	walking_distance	0.02	km	apple_health_import	2018-08-21 23:00:00+00
2871	1	walking_distance	0.00	km	apple_health_import	2018-08-22 23:00:00+00
2872	1	walking_distance	0.01	km	apple_health_import	2018-08-23 23:00:00+00
2873	1	walking_distance	0.01	km	apple_health_import	2018-08-24 23:00:00+00
2874	1	walking_distance	0.00	km	apple_health_import	2018-09-02 23:00:00+00
2875	1	walking_distance	0.01	km	apple_health_import	2018-09-03 23:00:00+00
2876	1	walking_distance	0.02	km	apple_health_import	2018-09-04 23:00:00+00
2877	1	walking_distance	0.02	km	apple_health_import	2018-09-05 23:00:00+00
2878	1	walking_distance	0.02	km	apple_health_import	2018-09-06 23:00:00+00
2879	1	walking_distance	0.19	km	apple_health_import	2018-09-08 23:00:00+00
2880	1	walking_distance	2.76	km	apple_health_import	2018-09-09 23:00:00+00
2881	1	walking_distance	2.49	km	apple_health_import	2018-09-11 23:00:00+00
2882	1	walking_distance	2.41	km	apple_health_import	2018-09-12 23:00:00+00
2883	1	walking_distance	0.01	km	apple_health_import	2018-09-13 23:00:00+00
2884	1	walking_distance	0.13	km	apple_health_import	2018-09-14 23:00:00+00
2885	1	walking_distance	0.02	km	apple_health_import	2018-09-15 23:00:00+00
2886	1	walking_distance	0.13	km	apple_health_import	2018-09-16 23:00:00+00
2887	1	walking_distance	4.90	km	apple_health_import	2018-09-18 23:00:00+00
2888	1	walking_distance	2.61	km	apple_health_import	2018-09-19 23:00:00+00
2889	1	walking_distance	3.47	km	apple_health_import	2018-09-20 23:00:00+00
2890	1	walking_distance	3.70	km	apple_health_import	2018-09-21 23:00:00+00
2891	1	walking_distance	2.92	km	apple_health_import	2018-09-22 23:00:00+00
2892	1	walking_distance	4.09	km	apple_health_import	2018-09-23 23:00:00+00
2893	1	walking_distance	3.14	km	apple_health_import	2018-09-24 23:00:00+00
2894	1	walking_distance	3.91	km	apple_health_import	2018-09-25 23:00:00+00
2895	1	walking_distance	2.52	km	apple_health_import	2018-09-26 23:00:00+00
2896	1	walking_distance	1.72	km	apple_health_import	2018-09-27 23:00:00+00
2897	1	walking_distance	3.08	km	apple_health_import	2018-09-29 23:00:00+00
2898	1	walking_distance	4.63	km	apple_health_import	2018-09-30 23:00:00+00
2899	1	walking_distance	4.71	km	apple_health_import	2018-10-01 23:00:00+00
2900	1	walking_distance	4.70	km	apple_health_import	2018-10-02 23:00:00+00
2901	1	walking_distance	1.73	km	apple_health_import	2018-10-03 23:00:00+00
2902	1	walking_distance	2.57	km	apple_health_import	2018-10-04 23:00:00+00
2903	1	walking_distance	2.79	km	apple_health_import	2018-10-05 23:00:00+00
2904	1	walking_distance	2.98	km	apple_health_import	2018-10-06 23:00:00+00
2905	1	walking_distance	3.63	km	apple_health_import	2018-10-07 23:00:00+00
2906	1	walking_distance	2.70	km	apple_health_import	2018-10-08 23:00:00+00
2907	1	walking_distance	2.73	km	apple_health_import	2018-10-09 23:00:00+00
2908	1	walking_distance	3.95	km	apple_health_import	2018-10-10 23:00:00+00
2909	1	walking_distance	3.95	km	apple_health_import	2018-10-11 23:00:00+00
2910	1	walking_distance	3.95	km	apple_health_import	2018-10-12 23:00:00+00
2911	1	walking_distance	3.89	km	apple_health_import	2018-10-13 23:00:00+00
2912	1	walking_distance	2.03	km	apple_health_import	2018-10-14 23:00:00+00
2913	1	walking_distance	1.83	km	apple_health_import	2018-10-15 23:00:00+00
2914	1	walking_distance	4.06	km	apple_health_import	2018-10-16 23:00:00+00
2915	1	walking_distance	3.76	km	apple_health_import	2018-10-17 23:00:00+00
2916	1	walking_distance	0.02	km	apple_health_import	2018-10-18 23:00:00+00
2917	1	walking_distance	2.87	km	apple_health_import	2018-10-20 23:00:00+00
2918	1	walking_distance	5.25	km	apple_health_import	2018-10-21 23:00:00+00
2919	1	walking_distance	5.31	km	apple_health_import	2018-10-22 23:00:00+00
2920	1	walking_distance	5.31	km	apple_health_import	2018-10-23 23:00:00+00
2921	1	walking_distance	5.31	km	apple_health_import	2018-10-24 23:00:00+00
2922	1	walking_distance	4.71	km	apple_health_import	2018-10-25 23:00:00+00
2923	1	walking_distance	0.01	km	apple_health_import	2018-10-26 23:00:00+00
2924	1	walking_distance	0.02	km	apple_health_import	2018-10-27 23:00:00+00
2925	1	walking_distance	3.62	km	apple_health_import	2018-10-29 00:00:00+00
2926	1	walking_distance	4.48	km	apple_health_import	2018-10-30 00:00:00+00
2927	1	walking_distance	4.58	km	apple_health_import	2018-10-31 00:00:00+00
2928	1	walking_distance	3.15	km	apple_health_import	2018-11-01 00:00:00+00
2929	1	walking_distance	4.02	km	apple_health_import	2018-11-02 00:00:00+00
2930	1	walking_distance	4.05	km	apple_health_import	2018-11-03 00:00:00+00
2931	1	walking_distance	4.05	km	apple_health_import	2018-11-04 00:00:00+00
2932	1	walking_distance	4.05	km	apple_health_import	2018-11-05 00:00:00+00
2933	1	walking_distance	4.05	km	apple_health_import	2018-11-06 00:00:00+00
2934	1	walking_distance	3.07	km	apple_health_import	2018-11-07 00:00:00+00
2935	1	walking_distance	2.83	km	apple_health_import	2018-11-08 00:00:00+00
2936	1	walking_distance	5.37	km	apple_health_import	2018-11-09 00:00:00+00
2937	1	walking_distance	5.00	km	apple_health_import	2018-11-10 00:00:00+00
2938	1	walking_distance	18.23	km	apple_health_import	2018-11-11 00:00:00+00
2939	1	walking_distance	4.99	km	apple_health_import	2018-11-12 00:00:00+00
2940	1	walking_distance	3.58	km	apple_health_import	2018-11-13 00:00:00+00
2941	1	walking_distance	4.84	km	apple_health_import	2018-11-14 00:00:00+00
2942	1	walking_distance	2.78	km	apple_health_import	2018-11-15 00:00:00+00
2943	1	walking_distance	5.14	km	apple_health_import	2018-11-16 00:00:00+00
2944	1	walking_distance	2.02	km	apple_health_import	2018-11-17 00:00:00+00
2945	1	walking_distance	5.87	km	apple_health_import	2018-11-18 00:00:00+00
2946	1	walking_distance	6.22	km	apple_health_import	2018-11-19 00:00:00+00
2947	1	walking_distance	2.87	km	apple_health_import	2018-11-20 00:00:00+00
2948	1	walking_distance	6.38	km	apple_health_import	2018-11-21 00:00:00+00
2949	1	walking_distance	7.82	km	apple_health_import	2018-11-22 00:00:00+00
2950	1	walking_distance	5.68	km	apple_health_import	2018-11-23 00:00:00+00
2951	1	walking_distance	5.53	km	apple_health_import	2018-11-24 00:00:00+00
2952	1	walking_distance	0.02	km	apple_health_import	2018-11-25 00:00:00+00
2953	1	walking_distance	2.65	km	apple_health_import	2018-11-26 00:00:00+00
2954	1	walking_distance	2.86	km	apple_health_import	2018-11-27 00:00:00+00
2955	1	walking_distance	6.10	km	apple_health_import	2018-11-28 00:00:00+00
2956	1	walking_distance	5.11	km	apple_health_import	2018-11-29 00:00:00+00
2957	1	walking_distance	6.80	km	apple_health_import	2018-11-30 00:00:00+00
2958	1	walking_distance	7.70	km	apple_health_import	2018-12-01 00:00:00+00
2959	1	walking_distance	6.25	km	apple_health_import	2018-12-02 00:00:00+00
2960	1	walking_distance	2.90	km	apple_health_import	2018-12-03 00:00:00+00
2961	1	walking_distance	0.11	km	apple_health_import	2018-12-05 00:00:00+00
2962	1	walking_distance	0.16	km	apple_health_import	2018-12-06 00:00:00+00
2963	1	walking_distance	0.14	km	apple_health_import	2018-12-07 00:00:00+00
2964	1	walking_distance	4.90	km	apple_health_import	2018-12-08 00:00:00+00
2965	1	walking_distance	4.07	km	apple_health_import	2018-12-09 00:00:00+00
2966	1	walking_distance	3.28	km	apple_health_import	2018-12-10 00:00:00+00
2967	1	walking_distance	2.56	km	apple_health_import	2018-12-11 00:00:00+00
2968	1	walking_distance	3.84	km	apple_health_import	2018-12-12 00:00:00+00
2969	1	walking_distance	3.25	km	apple_health_import	2018-12-13 00:00:00+00
2970	1	walking_distance	7.44	km	apple_health_import	2018-12-14 00:00:00+00
2971	1	walking_distance	4.99	km	apple_health_import	2018-12-15 00:00:00+00
2972	1	walking_distance	4.99	km	apple_health_import	2018-12-16 00:00:00+00
2973	1	walking_distance	5.12	km	apple_health_import	2018-12-17 00:00:00+00
2974	1	walking_distance	2.50	km	apple_health_import	2018-12-18 00:00:00+00
2975	1	walking_distance	3.20	km	apple_health_import	2018-12-19 00:00:00+00
2976	1	walking_distance	5.55	km	apple_health_import	2018-12-20 00:00:00+00
2977	1	walking_distance	6.76	km	apple_health_import	2018-12-21 00:00:00+00
2978	1	walking_distance	6.89	km	apple_health_import	2018-12-22 00:00:00+00
2979	1	walking_distance	5.55	km	apple_health_import	2018-12-23 00:00:00+00
2980	1	walking_distance	1.07	km	apple_health_import	2018-12-24 00:00:00+00
2981	1	walking_distance	0.01	km	apple_health_import	2018-12-25 00:00:00+00
2982	1	walking_distance	6.02	km	apple_health_import	2018-12-27 00:00:00+00
2983	1	walking_distance	6.56	km	apple_health_import	2018-12-28 00:00:00+00
2984	1	walking_distance	5.54	km	apple_health_import	2018-12-29 00:00:00+00
2985	1	walking_distance	5.51	km	apple_health_import	2018-12-30 00:00:00+00
2986	1	walking_distance	0.01	km	apple_health_import	2018-12-31 00:00:00+00
2987	1	walking_distance	7.57	km	apple_health_import	2019-01-01 00:00:00+00
2988	1	walking_distance	7.23	km	apple_health_import	2019-01-02 00:00:00+00
2989	1	walking_distance	4.54	km	apple_health_import	2019-01-03 00:00:00+00
2990	1	walking_distance	4.65	km	apple_health_import	2019-01-04 00:00:00+00
2991	1	walking_distance	6.79	km	apple_health_import	2019-01-05 00:00:00+00
2992	1	walking_distance	3.10	km	apple_health_import	2019-01-06 00:00:00+00
2993	1	walking_distance	0.02	km	apple_health_import	2019-01-07 00:00:00+00
2994	1	walking_distance	0.11	km	apple_health_import	2019-01-08 00:00:00+00
2995	1	walking_distance	0.02	km	apple_health_import	2019-01-09 00:00:00+00
2996	1	walking_distance	0.03	km	apple_health_import	2019-01-10 00:00:00+00
2997	1	walking_distance	5.13	km	apple_health_import	2019-01-11 00:00:00+00
2998	1	walking_distance	0.04	km	apple_health_import	2019-01-12 00:00:00+00
2999	1	walking_distance	3.61	km	apple_health_import	2019-01-13 00:00:00+00
3000	1	walking_distance	6.46	km	apple_health_import	2019-01-14 00:00:00+00
3001	1	walking_distance	4.42	km	apple_health_import	2019-01-15 00:00:00+00
3002	1	walking_distance	5.70	km	apple_health_import	2019-01-16 00:00:00+00
3003	1	walking_distance	2.93	km	apple_health_import	2019-01-17 00:00:00+00
3004	1	walking_distance	3.31	km	apple_health_import	2019-01-18 00:00:00+00
3005	1	walking_distance	0.42	km	apple_health_import	2019-01-19 00:00:00+00
3006	1	walking_distance	3.77	km	apple_health_import	2019-01-20 00:00:00+00
3007	1	walking_distance	3.17	km	apple_health_import	2019-01-21 00:00:00+00
3008	1	walking_distance	2.51	km	apple_health_import	2019-01-22 00:00:00+00
3009	1	walking_distance	0.01	km	apple_health_import	2019-01-23 00:00:00+00
3010	1	walking_distance	2.48	km	apple_health_import	2019-01-24 00:00:00+00
3011	1	walking_distance	11.37	km	apple_health_import	2019-01-25 00:00:00+00
3012	1	walking_distance	4.37	km	apple_health_import	2019-01-26 00:00:00+00
3013	1	walking_distance	8.52	km	apple_health_import	2019-01-27 00:00:00+00
3014	1	walking_distance	4.68	km	apple_health_import	2019-01-28 00:00:00+00
3015	1	walking_distance	2.32	km	apple_health_import	2019-01-29 00:00:00+00
3016	1	walking_distance	3.80	km	apple_health_import	2019-01-30 00:00:00+00
3017	1	walking_distance	3.20	km	apple_health_import	2019-01-31 00:00:00+00
3018	1	walking_distance	4.31	km	apple_health_import	2019-02-01 00:00:00+00
3019	1	walking_distance	3.30	km	apple_health_import	2019-02-02 00:00:00+00
3020	1	walking_distance	0.03	km	apple_health_import	2019-02-03 00:00:00+00
3021	1	walking_distance	3.70	km	apple_health_import	2019-02-04 00:00:00+00
3022	1	walking_distance	2.36	km	apple_health_import	2019-02-05 00:00:00+00
3023	1	walking_distance	2.62	km	apple_health_import	2019-02-06 00:00:00+00
3024	1	walking_distance	2.42	km	apple_health_import	2019-02-07 00:00:00+00
3025	1	walking_distance	6.09	km	apple_health_import	2019-02-08 00:00:00+00
3026	1	walking_distance	4.05	km	apple_health_import	2019-02-09 00:00:00+00
3027	1	walking_distance	3.18	km	apple_health_import	2019-02-10 00:00:00+00
3028	1	walking_distance	2.79	km	apple_health_import	2019-02-11 00:00:00+00
3029	1	walking_distance	3.24	km	apple_health_import	2019-02-12 00:00:00+00
3030	1	walking_distance	3.03	km	apple_health_import	2019-02-13 00:00:00+00
3031	1	walking_distance	2.52	km	apple_health_import	2019-02-14 00:00:00+00
3032	1	walking_distance	6.26	km	apple_health_import	2019-02-15 00:00:00+00
3033	1	walking_distance	5.12	km	apple_health_import	2019-02-16 00:00:00+00
3034	1	walking_distance	3.08	km	apple_health_import	2019-02-17 00:00:00+00
3035	1	walking_distance	2.89	km	apple_health_import	2019-02-18 00:00:00+00
3036	1	walking_distance	0.02	km	apple_health_import	2019-02-19 00:00:00+00
3037	1	walking_distance	5.53	km	apple_health_import	2019-02-20 00:00:00+00
3038	1	walking_distance	0.07	km	apple_health_import	2019-02-21 00:00:00+00
3039	1	walking_distance	5.63	km	apple_health_import	2019-02-22 00:00:00+00
3040	1	walking_distance	2.12	km	apple_health_import	2019-02-23 00:00:00+00
3041	1	walking_distance	3.64	km	apple_health_import	2019-02-25 00:00:00+00
3042	1	walking_distance	2.37	km	apple_health_import	2019-02-26 00:00:00+00
3043	1	walking_distance	2.76	km	apple_health_import	2019-02-27 00:00:00+00
3044	1	walking_distance	2.70	km	apple_health_import	2019-02-28 00:00:00+00
3045	1	walking_distance	0.01	km	apple_health_import	2019-03-01 00:00:00+00
3046	1	walking_distance	7.13	km	apple_health_import	2019-03-02 00:00:00+00
3047	1	walking_distance	3.98	km	apple_health_import	2019-03-03 00:00:00+00
3048	1	walking_distance	4.31	km	apple_health_import	2019-03-04 00:00:00+00
3049	1	walking_distance	2.89	km	apple_health_import	2019-03-05 00:00:00+00
3050	1	walking_distance	3.58	km	apple_health_import	2019-03-06 00:00:00+00
3051	1	walking_distance	0.09	km	apple_health_import	2019-03-07 00:00:00+00
3052	1	walking_distance	0.01	km	apple_health_import	2019-03-08 00:00:00+00
3053	1	walking_distance	2.39	km	apple_health_import	2019-03-09 00:00:00+00
3054	1	walking_distance	8.49	km	apple_health_import	2019-03-10 00:00:00+00
3055	1	walking_distance	0.21	km	apple_health_import	2019-03-11 00:00:00+00
3056	1	walking_distance	2.45	km	apple_health_import	2019-03-12 00:00:00+00
3057	1	walking_distance	2.63	km	apple_health_import	2019-03-13 00:00:00+00
3058	1	walking_distance	3.06	km	apple_health_import	2019-03-14 00:00:00+00
3059	1	walking_distance	5.86	km	apple_health_import	2019-03-15 00:00:00+00
3060	1	walking_distance	6.61	km	apple_health_import	2019-03-16 00:00:00+00
3061	1	walking_distance	4.59	km	apple_health_import	2019-03-17 00:00:00+00
3062	1	walking_distance	3.68	km	apple_health_import	2019-03-18 00:00:00+00
3063	1	walking_distance	3.20	km	apple_health_import	2019-03-19 00:00:00+00
3064	1	walking_distance	1.79	km	apple_health_import	2019-03-20 00:00:00+00
3065	1	walking_distance	2.64	km	apple_health_import	2019-03-21 00:00:00+00
3066	1	walking_distance	5.86	km	apple_health_import	2019-03-22 00:00:00+00
3067	1	walking_distance	0.05	km	apple_health_import	2019-03-23 00:00:00+00
3068	1	walking_distance	4.78	km	apple_health_import	2019-03-24 00:00:00+00
3069	1	walking_distance	2.62	km	apple_health_import	2019-03-25 00:00:00+00
3070	1	walking_distance	2.91	km	apple_health_import	2019-03-26 00:00:00+00
3071	1	walking_distance	4.00	km	apple_health_import	2019-03-27 00:00:00+00
3072	1	walking_distance	4.13	km	apple_health_import	2019-03-28 00:00:00+00
3073	1	walking_distance	5.05	km	apple_health_import	2019-03-29 00:00:00+00
3074	1	walking_distance	6.54	km	apple_health_import	2019-03-30 00:00:00+00
3075	1	walking_distance	4.67	km	apple_health_import	2019-03-31 00:00:00+00
3076	1	walking_distance	2.39	km	apple_health_import	2019-03-31 23:00:00+00
3077	1	walking_distance	0.00	km	apple_health_import	2019-04-01 23:00:00+00
3078	1	walking_distance	3.23	km	apple_health_import	2019-04-02 23:00:00+00
3079	1	walking_distance	0.04	km	apple_health_import	2019-04-03 23:00:00+00
3080	1	walking_distance	3.16	km	apple_health_import	2019-04-04 23:00:00+00
3081	1	walking_distance	5.01	km	apple_health_import	2019-04-05 23:00:00+00
3082	1	walking_distance	3.91	km	apple_health_import	2019-04-06 23:00:00+00
3083	1	walking_distance	9.21	km	apple_health_import	2019-04-07 23:00:00+00
3084	1	walking_distance	0.01	km	apple_health_import	2019-04-08 23:00:00+00
3085	1	walking_distance	3.96	km	apple_health_import	2019-04-09 23:00:00+00
3086	1	walking_distance	0.02	km	apple_health_import	2019-04-10 23:00:00+00
3087	1	walking_distance	4.78	km	apple_health_import	2019-04-11 23:00:00+00
3088	1	walking_distance	4.83	km	apple_health_import	2019-04-12 23:00:00+00
3089	1	walking_distance	4.26	km	apple_health_import	2019-04-13 23:00:00+00
3090	1	walking_distance	5.05	km	apple_health_import	2019-04-14 23:00:00+00
3091	1	walking_distance	0.02	km	apple_health_import	2019-04-15 23:00:00+00
3092	1	walking_distance	0.14	km	apple_health_import	2019-04-16 23:00:00+00
3093	1	walking_distance	0.08	km	apple_health_import	2019-04-17 23:00:00+00
3094	1	walking_distance	0.06	km	apple_health_import	2019-04-18 23:00:00+00
3095	1	walking_distance	0.08	km	apple_health_import	2019-04-19 23:00:00+00
3096	1	walking_distance	0.01	km	apple_health_import	2019-04-20 23:00:00+00
3097	1	walking_distance	0.04	km	apple_health_import	2019-04-21 23:00:00+00
3098	1	walking_distance	2.67	km	apple_health_import	2019-04-22 23:00:00+00
3099	1	walking_distance	6.55	km	apple_health_import	2019-04-23 23:00:00+00
3100	1	walking_distance	2.44	km	apple_health_import	2019-04-24 23:00:00+00
3101	1	walking_distance	6.67	km	apple_health_import	2019-04-25 23:00:00+00
3102	1	walking_distance	5.31	km	apple_health_import	2019-04-26 23:00:00+00
3103	1	walking_distance	4.53	km	apple_health_import	2019-04-27 23:00:00+00
3104	1	walking_distance	4.44	km	apple_health_import	2019-04-28 23:00:00+00
3105	1	walking_distance	5.21	km	apple_health_import	2019-04-29 23:00:00+00
3106	1	walking_distance	0.01	km	apple_health_import	2019-04-30 23:00:00+00
3107	1	walking_distance	0.02	km	apple_health_import	2019-05-01 23:00:00+00
3108	1	walking_distance	6.31	km	apple_health_import	2019-05-02 23:00:00+00
3109	1	walking_distance	0.08	km	apple_health_import	2019-05-04 23:00:00+00
3110	1	walking_distance	0.13	km	apple_health_import	2019-05-05 23:00:00+00
3111	1	walking_distance	0.07	km	apple_health_import	2019-05-06 23:00:00+00
3112	1	walking_distance	2.72	km	apple_health_import	2019-05-07 23:00:00+00
3113	1	walking_distance	2.94	km	apple_health_import	2019-05-08 23:00:00+00
3114	1	walking_distance	4.27	km	apple_health_import	2019-05-09 23:00:00+00
3115	1	walking_distance	0.03	km	apple_health_import	2019-05-11 23:00:00+00
3116	1	walking_distance	6.33	km	apple_health_import	2019-05-12 23:00:00+00
3117	1	walking_distance	1.11	km	apple_health_import	2019-05-13 23:00:00+00
3118	1	walking_distance	1.20	km	apple_health_import	2019-05-14 23:00:00+00
3119	1	walking_distance	1.00	km	apple_health_import	2019-05-15 23:00:00+00
3120	1	walking_distance	5.15	km	apple_health_import	2019-05-16 23:00:00+00
3121	1	walking_distance	0.05	km	apple_health_import	2019-05-17 23:00:00+00
3122	1	walking_distance	0.03	km	apple_health_import	2019-05-19 23:00:00+00
3123	1	walking_distance	0.00	km	apple_health_import	2019-05-20 23:00:00+00
3124	1	walking_distance	0.10	km	apple_health_import	2019-05-23 23:00:00+00
3125	1	walking_distance	0.04	km	apple_health_import	2019-05-24 23:00:00+00
3126	1	walking_distance	0.02	km	apple_health_import	2019-05-25 23:00:00+00
3127	1	walking_distance	0.01	km	apple_health_import	2019-05-26 23:00:00+00
3128	1	walking_distance	2.66	km	apple_health_import	2019-05-27 23:00:00+00
3129	1	walking_distance	2.75	km	apple_health_import	2019-05-28 23:00:00+00
3130	1	walking_distance	2.32	km	apple_health_import	2019-05-29 23:00:00+00
3131	1	walking_distance	0.16	km	apple_health_import	2019-05-30 23:00:00+00
3132	1	walking_distance	3.98	km	apple_health_import	2019-06-02 23:00:00+00
3133	1	walking_distance	5.74	km	apple_health_import	2019-06-03 23:00:00+00
3134	1	walking_distance	1.17	km	apple_health_import	2019-06-04 23:00:00+00
3135	1	walking_distance	0.02	km	apple_health_import	2019-06-05 23:00:00+00
3136	1	walking_distance	2.31	km	apple_health_import	2019-06-06 23:00:00+00
3137	1	walking_distance	0.09	km	apple_health_import	2019-06-07 23:00:00+00
3138	1	walking_distance	4.11	km	apple_health_import	2019-06-08 23:00:00+00
3139	1	walking_distance	0.12	km	apple_health_import	2019-06-09 23:00:00+00
3140	1	walking_distance	0.82	km	apple_health_import	2019-06-10 23:00:00+00
3141	1	walking_distance	0.86	km	apple_health_import	2019-06-11 23:00:00+00
3142	1	walking_distance	0.01	km	apple_health_import	2019-06-12 23:00:00+00
3143	1	walking_distance	0.01	km	apple_health_import	2019-06-13 23:00:00+00
3144	1	walking_distance	0.45	km	apple_health_import	2019-06-14 23:00:00+00
3145	1	walking_distance	2.41	km	apple_health_import	2019-06-16 23:00:00+00
3146	1	walking_distance	1.90	km	apple_health_import	2019-06-17 23:00:00+00
3147	1	walking_distance	2.85	km	apple_health_import	2019-06-18 23:00:00+00
3148	1	walking_distance	7.24	km	apple_health_import	2019-06-19 23:00:00+00
3149	1	walking_distance	0.11	km	apple_health_import	2019-06-20 23:00:00+00
3150	1	walking_distance	0.02	km	apple_health_import	2019-06-21 23:00:00+00
3151	1	walking_distance	0.02	km	apple_health_import	2019-06-22 23:00:00+00
3152	1	walking_distance	2.13	km	apple_health_import	2019-06-23 23:00:00+00
3153	1	walking_distance	0.03	km	apple_health_import	2019-06-24 23:00:00+00
3154	1	walking_distance	0.01	km	apple_health_import	2019-06-25 23:00:00+00
3155	1	walking_distance	0.11	km	apple_health_import	2019-06-26 23:00:00+00
3156	1	walking_distance	0.05	km	apple_health_import	2019-06-27 23:00:00+00
3157	1	walking_distance	0.06	km	apple_health_import	2019-06-28 23:00:00+00
3158	1	walking_distance	0.02	km	apple_health_import	2019-06-29 23:00:00+00
3159	1	walking_distance	0.09	km	apple_health_import	2019-06-30 23:00:00+00
3160	1	walking_distance	2.69	km	apple_health_import	2019-07-01 23:00:00+00
3161	1	walking_distance	3.69	km	apple_health_import	2019-07-02 23:00:00+00
3162	1	walking_distance	3.84	km	apple_health_import	2019-07-03 23:00:00+00
3163	1	walking_distance	2.22	km	apple_health_import	2019-07-04 23:00:00+00
3164	1	walking_distance	0.02	km	apple_health_import	2019-07-05 23:00:00+00
3165	1	walking_distance	0.03	km	apple_health_import	2019-07-06 23:00:00+00
3166	1	walking_distance	2.72	km	apple_health_import	2019-07-07 23:00:00+00
3167	1	walking_distance	0.01	km	apple_health_import	2019-07-08 23:00:00+00
3168	1	walking_distance	5.99	km	apple_health_import	2019-07-09 23:00:00+00
3169	1	walking_distance	0.30	km	apple_health_import	2019-07-10 23:00:00+00
3170	1	walking_distance	0.10	km	apple_health_import	2019-07-11 23:00:00+00
3171	1	walking_distance	0.03	km	apple_health_import	2019-07-13 23:00:00+00
3172	1	walking_distance	4.82	km	apple_health_import	2019-07-14 23:00:00+00
3173	1	walking_distance	0.28	km	apple_health_import	2019-07-15 23:00:00+00
3174	1	walking_distance	0.12	km	apple_health_import	2019-07-16 23:00:00+00
3175	1	walking_distance	0.24	km	apple_health_import	2019-07-17 23:00:00+00
3176	1	walking_distance	0.14	km	apple_health_import	2019-07-19 23:00:00+00
3177	1	walking_distance	0.29	km	apple_health_import	2019-07-20 23:00:00+00
3178	1	walking_distance	0.03	km	apple_health_import	2019-07-21 23:00:00+00
3179	1	walking_distance	0.04	km	apple_health_import	2019-07-22 23:00:00+00
3180	1	walking_distance	0.13	km	apple_health_import	2019-07-23 23:00:00+00
3181	1	walking_distance	0.13	km	apple_health_import	2019-07-24 23:00:00+00
3182	1	walking_distance	0.05	km	apple_health_import	2019-07-25 23:00:00+00
3183	1	walking_distance	0.02	km	apple_health_import	2019-07-26 23:00:00+00
3184	1	walking_distance	0.02	km	apple_health_import	2019-07-27 23:00:00+00
3185	1	walking_distance	0.01	km	apple_health_import	2019-07-29 23:00:00+00
3186	1	walking_distance	0.08	km	apple_health_import	2019-07-30 23:00:00+00
3187	1	walking_distance	0.01	km	apple_health_import	2019-07-31 23:00:00+00
3188	1	walking_distance	0.59	km	apple_health_import	2019-08-01 23:00:00+00
3189	1	walking_distance	0.10	km	apple_health_import	2019-08-03 23:00:00+00
3190	1	walking_distance	0.09	km	apple_health_import	2019-08-04 23:00:00+00
3191	1	walking_distance	0.02	km	apple_health_import	2019-08-05 23:00:00+00
3192	1	walking_distance	0.20	km	apple_health_import	2019-08-06 23:00:00+00
3193	1	walking_distance	0.11	km	apple_health_import	2019-08-07 23:00:00+00
3194	1	walking_distance	0.18	km	apple_health_import	2019-08-08 23:00:00+00
3195	1	walking_distance	0.14	km	apple_health_import	2019-08-10 23:00:00+00
3196	1	walking_distance	0.27	km	apple_health_import	2019-08-11 23:00:00+00
3197	1	walking_distance	0.09	km	apple_health_import	2019-08-12 23:00:00+00
3198	1	walking_distance	5.17	km	apple_health_import	2019-08-13 23:00:00+00
3199	1	walking_distance	0.01	km	apple_health_import	2019-08-14 23:00:00+00
3200	1	walking_distance	0.08	km	apple_health_import	2019-08-15 23:00:00+00
3201	1	walking_distance	0.01	km	apple_health_import	2019-08-16 23:00:00+00
3202	1	walking_distance	0.02	km	apple_health_import	2019-08-17 23:00:00+00
3203	1	walking_distance	0.13	km	apple_health_import	2019-08-19 23:00:00+00
3204	1	walking_distance	0.02	km	apple_health_import	2019-08-20 23:00:00+00
3205	1	walking_distance	0.04	km	apple_health_import	2019-08-21 23:00:00+00
3206	1	walking_distance	0.01	km	apple_health_import	2019-08-22 23:00:00+00
3207	1	walking_distance	0.03	km	apple_health_import	2019-08-23 23:00:00+00
3208	1	walking_distance	0.01	km	apple_health_import	2019-08-25 23:00:00+00
3209	1	walking_distance	0.03	km	apple_health_import	2019-08-27 23:00:00+00
3210	1	walking_distance	0.07	km	apple_health_import	2019-08-30 23:00:00+00
3211	1	walking_distance	0.02	km	apple_health_import	2019-08-31 23:00:00+00
3212	1	walking_distance	1.16	km	apple_health_import	2019-09-01 23:00:00+00
3213	1	walking_distance	0.06	km	apple_health_import	2019-09-04 23:00:00+00
3214	1	walking_distance	3.54	km	apple_health_import	2019-09-05 23:00:00+00
3215	1	walking_distance	0.01	km	apple_health_import	2019-09-06 23:00:00+00
3216	1	walking_distance	0.06	km	apple_health_import	2019-09-07 23:00:00+00
3217	1	walking_distance	0.53	km	apple_health_import	2019-09-08 23:00:00+00
3218	1	walking_distance	0.05	km	apple_health_import	2019-09-09 23:00:00+00
3219	1	walking_distance	0.25	km	apple_health_import	2019-09-10 23:00:00+00
3220	1	walking_distance	0.00	km	apple_health_import	2019-09-11 23:00:00+00
3221	1	walking_distance	0.02	km	apple_health_import	2019-09-14 23:00:00+00
3222	1	walking_distance	0.03	km	apple_health_import	2019-09-15 23:00:00+00
3223	1	walking_distance	0.03	km	apple_health_import	2019-09-16 23:00:00+00
3224	1	walking_distance	0.04	km	apple_health_import	2019-09-17 23:00:00+00
3225	1	walking_distance	0.01	km	apple_health_import	2019-09-18 23:00:00+00
3226	1	walking_distance	6.37	km	apple_health_import	2019-09-19 23:00:00+00
3227	1	walking_distance	0.03	km	apple_health_import	2019-09-20 23:00:00+00
3228	1	walking_distance	0.01	km	apple_health_import	2019-09-21 23:00:00+00
3229	1	walking_distance	0.05	km	apple_health_import	2019-09-22 23:00:00+00
3230	1	walking_distance	0.01	km	apple_health_import	2019-09-23 23:00:00+00
3231	1	walking_distance	0.05	km	apple_health_import	2019-09-24 23:00:00+00
3232	1	walking_distance	0.01	km	apple_health_import	2019-09-25 23:00:00+00
3233	1	walking_distance	0.04	km	apple_health_import	2019-09-26 23:00:00+00
3234	1	walking_distance	0.03	km	apple_health_import	2019-09-27 23:00:00+00
3235	1	walking_distance	0.01	km	apple_health_import	2019-09-28 23:00:00+00
3236	1	walking_distance	0.10	km	apple_health_import	2019-09-29 23:00:00+00
3237	1	walking_distance	0.01	km	apple_health_import	2019-09-30 23:00:00+00
3238	1	walking_distance	0.04	km	apple_health_import	2019-10-01 23:00:00+00
3239	1	walking_distance	0.01	km	apple_health_import	2019-10-02 23:00:00+00
3240	1	walking_distance	0.86	km	apple_health_import	2019-10-06 23:00:00+00
3241	1	walking_distance	0.95	km	apple_health_import	2019-10-07 23:00:00+00
3242	1	walking_distance	0.02	km	apple_health_import	2019-10-08 23:00:00+00
3243	1	walking_distance	0.00	km	apple_health_import	2019-10-09 23:00:00+00
3244	1	walking_distance	0.12	km	apple_health_import	2019-10-11 23:00:00+00
3245	1	walking_distance	0.01	km	apple_health_import	2019-10-12 23:00:00+00
3246	1	walking_distance	0.88	km	apple_health_import	2019-10-13 23:00:00+00
3247	1	walking_distance	0.06	km	apple_health_import	2019-10-14 23:00:00+00
3248	1	walking_distance	0.44	km	apple_health_import	2019-10-15 23:00:00+00
3249	1	walking_distance	0.05	km	apple_health_import	2019-10-16 23:00:00+00
3250	1	walking_distance	3.34	km	apple_health_import	2019-10-17 23:00:00+00
3251	1	walking_distance	0.01	km	apple_health_import	2019-10-19 23:00:00+00
3252	1	walking_distance	0.08	km	apple_health_import	2019-10-21 23:00:00+00
3253	1	walking_distance	0.04	km	apple_health_import	2019-10-23 23:00:00+00
3254	1	walking_distance	0.01	km	apple_health_import	2019-10-25 23:00:00+00
3255	1	walking_distance	0.16	km	apple_health_import	2019-10-26 23:00:00+00
3256	1	walking_distance	0.05	km	apple_health_import	2019-10-28 00:00:00+00
3257	1	walking_distance	0.08	km	apple_health_import	2019-10-29 00:00:00+00
3258	1	walking_distance	0.20	km	apple_health_import	2019-10-30 00:00:00+00
3259	1	walking_distance	1.83	km	apple_health_import	2019-10-31 00:00:00+00
3260	1	walking_distance	0.10	km	apple_health_import	2019-11-01 00:00:00+00
3261	1	walking_distance	0.45	km	apple_health_import	2019-11-02 00:00:00+00
3262	1	walking_distance	0.02	km	apple_health_import	2019-11-05 00:00:00+00
3263	1	walking_distance	0.87	km	apple_health_import	2019-11-06 00:00:00+00
3264	1	walking_distance	0.02	km	apple_health_import	2019-11-07 00:00:00+00
3265	1	walking_distance	0.05	km	apple_health_import	2019-11-08 00:00:00+00
3266	1	walking_distance	0.02	km	apple_health_import	2019-11-09 00:00:00+00
3267	1	walking_distance	0.07	km	apple_health_import	2019-11-10 00:00:00+00
3268	1	walking_distance	1.92	km	apple_health_import	2019-11-11 00:00:00+00
3269	1	walking_distance	1.12	km	apple_health_import	2019-11-12 00:00:00+00
3270	1	walking_distance	8.02	km	apple_health_import	2019-11-13 00:00:00+00
3271	1	walking_distance	11.63	km	apple_health_import	2019-11-14 00:00:00+00
3272	1	walking_distance	10.85	km	apple_health_import	2019-11-15 00:00:00+00
3273	1	walking_distance	0.05	km	apple_health_import	2019-11-17 00:00:00+00
3274	1	walking_distance	12.20	km	apple_health_import	2019-11-18 00:00:00+00
3275	1	walking_distance	0.65	km	apple_health_import	2019-11-19 00:00:00+00
3276	1	walking_distance	12.39	km	apple_health_import	2019-11-20 00:00:00+00
3277	1	walking_distance	13.57	km	apple_health_import	2019-11-21 00:00:00+00
3278	1	walking_distance	16.08	km	apple_health_import	2019-11-22 00:00:00+00
3279	1	walking_distance	0.88	km	apple_health_import	2019-11-24 00:00:00+00
3280	1	walking_distance	14.43	km	apple_health_import	2019-11-25 00:00:00+00
3281	1	walking_distance	13.55	km	apple_health_import	2019-11-26 00:00:00+00
3282	1	walking_distance	15.72	km	apple_health_import	2019-11-27 00:00:00+00
3283	1	walking_distance	13.91	km	apple_health_import	2019-11-28 00:00:00+00
3284	1	walking_distance	22.48	km	apple_health_import	2019-11-29 00:00:00+00
3285	1	walking_distance	2.47	km	apple_health_import	2019-11-30 00:00:00+00
3286	1	walking_distance	0.00	km	apple_health_import	2019-12-01 00:00:00+00
3287	1	walking_distance	15.39	km	apple_health_import	2019-12-02 00:00:00+00
3288	1	walking_distance	16.54	km	apple_health_import	2019-12-03 00:00:00+00
3289	1	walking_distance	17.72	km	apple_health_import	2019-12-04 00:00:00+00
3290	1	walking_distance	15.33	km	apple_health_import	2019-12-05 00:00:00+00
3291	1	walking_distance	14.35	km	apple_health_import	2019-12-06 00:00:00+00
3292	1	walking_distance	0.07	km	apple_health_import	2019-12-08 00:00:00+00
3293	1	walking_distance	12.24	km	apple_health_import	2019-12-09 00:00:00+00
3294	1	walking_distance	12.31	km	apple_health_import	2019-12-10 00:00:00+00
3295	1	walking_distance	11.42	km	apple_health_import	2019-12-11 00:00:00+00
3296	1	walking_distance	10.82	km	apple_health_import	2019-12-12 00:00:00+00
3297	1	walking_distance	13.16	km	apple_health_import	2019-12-13 00:00:00+00
3298	1	walking_distance	0.09	km	apple_health_import	2019-12-15 00:00:00+00
3299	1	walking_distance	14.77	km	apple_health_import	2019-12-16 00:00:00+00
3300	1	walking_distance	8.20	km	apple_health_import	2019-12-17 00:00:00+00
3301	1	walking_distance	8.42	km	apple_health_import	2019-12-18 00:00:00+00
3302	1	walking_distance	6.76	km	apple_health_import	2019-12-19 00:00:00+00
3303	1	walking_distance	10.66	km	apple_health_import	2019-12-20 00:00:00+00
3304	1	walking_distance	0.12	km	apple_health_import	2019-12-21 00:00:00+00
3305	1	walking_distance	3.15	km	apple_health_import	2019-12-22 00:00:00+00
3306	1	walking_distance	13.40	km	apple_health_import	2019-12-23 00:00:00+00
3307	1	walking_distance	0.43	km	apple_health_import	2019-12-24 00:00:00+00
3308	1	walking_distance	0.01	km	apple_health_import	2019-12-25 00:00:00+00
3309	1	walking_distance	0.05	km	apple_health_import	2019-12-26 00:00:00+00
3310	1	walking_distance	0.17	km	apple_health_import	2019-12-27 00:00:00+00
3311	1	walking_distance	0.04	km	apple_health_import	2019-12-28 00:00:00+00
3312	1	walking_distance	0.08	km	apple_health_import	2019-12-29 00:00:00+00
3313	1	walking_distance	13.38	km	apple_health_import	2019-12-30 00:00:00+00
3314	1	walking_distance	0.01	km	apple_health_import	2020-01-01 00:00:00+00
3315	1	walking_distance	16.63	km	apple_health_import	2020-01-02 00:00:00+00
3316	1	walking_distance	9.62	km	apple_health_import	2020-01-03 00:00:00+00
3317	1	walking_distance	0.01	km	apple_health_import	2020-01-04 00:00:00+00
3318	1	walking_distance	1.86	km	apple_health_import	2020-01-05 00:00:00+00
3319	1	walking_distance	16.28	km	apple_health_import	2020-01-06 00:00:00+00
3320	1	walking_distance	13.30	km	apple_health_import	2020-01-07 00:00:00+00
3321	1	walking_distance	7.08	km	apple_health_import	2020-01-08 00:00:00+00
3322	1	walking_distance	0.04	km	apple_health_import	2020-01-10 00:00:00+00
3323	1	walking_distance	0.04	km	apple_health_import	2020-01-11 00:00:00+00
3324	1	walking_distance	0.01	km	apple_health_import	2020-01-14 00:00:00+00
3325	1	walking_distance	0.01	km	apple_health_import	2020-01-17 00:00:00+00
3326	1	walking_distance	0.04	km	apple_health_import	2020-01-19 00:00:00+00
3327	1	walking_distance	0.22	km	apple_health_import	2020-01-20 00:00:00+00
3328	1	walking_distance	0.06	km	apple_health_import	2020-01-21 00:00:00+00
3329	1	walking_distance	0.06	km	apple_health_import	2020-01-23 00:00:00+00
3330	1	walking_distance	0.01	km	apple_health_import	2020-01-24 00:00:00+00
3331	1	walking_distance	0.00	km	apple_health_import	2020-01-25 00:00:00+00
3332	1	walking_distance	0.06	km	apple_health_import	2020-01-27 00:00:00+00
3333	1	walking_distance	0.04	km	apple_health_import	2020-01-28 00:00:00+00
3334	1	walking_distance	0.08	km	apple_health_import	2020-01-30 00:00:00+00
3335	1	walking_distance	0.02	km	apple_health_import	2020-02-02 00:00:00+00
3336	1	walking_distance	0.02	km	apple_health_import	2020-02-04 00:00:00+00
3337	1	walking_distance	0.04	km	apple_health_import	2020-02-05 00:00:00+00
3338	1	walking_distance	0.00	km	apple_health_import	2020-02-06 00:00:00+00
3339	1	walking_distance	0.01	km	apple_health_import	2020-02-08 00:00:00+00
3340	1	walking_distance	0.07	km	apple_health_import	2020-02-11 00:00:00+00
3341	1	walking_distance	0.15	km	apple_health_import	2020-02-12 00:00:00+00
3342	1	walking_distance	0.45	km	apple_health_import	2020-02-13 00:00:00+00
3343	1	walking_distance	0.04	km	apple_health_import	2020-02-14 00:00:00+00
3344	1	walking_distance	0.09	km	apple_health_import	2020-02-16 00:00:00+00
3345	1	walking_distance	0.50	km	apple_health_import	2020-02-19 00:00:00+00
3346	1	walking_distance	0.01	km	apple_health_import	2020-02-20 00:00:00+00
3347	1	walking_distance	0.08	km	apple_health_import	2020-02-21 00:00:00+00
3348	1	walking_distance	0.05	km	apple_health_import	2020-02-23 00:00:00+00
3349	1	walking_distance	0.15	km	apple_health_import	2020-02-24 00:00:00+00
3350	1	walking_distance	3.46	km	apple_health_import	2020-02-25 00:00:00+00
3351	1	walking_distance	0.11	km	apple_health_import	2020-02-26 00:00:00+00
3352	1	walking_distance	0.09	km	apple_health_import	2020-02-27 00:00:00+00
3353	1	walking_distance	0.05	km	apple_health_import	2020-02-29 00:00:00+00
3354	1	walking_distance	0.04	km	apple_health_import	2020-03-01 00:00:00+00
3355	1	walking_distance	0.87	km	apple_health_import	2020-03-02 00:00:00+00
3356	1	walking_distance	0.02	km	apple_health_import	2020-03-03 00:00:00+00
3357	1	walking_distance	0.56	km	apple_health_import	2020-03-04 00:00:00+00
3358	1	walking_distance	0.04	km	apple_health_import	2020-03-06 00:00:00+00
3359	1	walking_distance	1.44	km	apple_health_import	2020-03-07 00:00:00+00
3360	1	walking_distance	0.22	km	apple_health_import	2020-03-08 00:00:00+00
3361	1	walking_distance	0.13	km	apple_health_import	2020-03-10 00:00:00+00
3362	1	walking_distance	0.06	km	apple_health_import	2020-03-11 00:00:00+00
3363	1	walking_distance	0.00	km	apple_health_import	2020-03-12 00:00:00+00
3364	1	walking_distance	0.02	km	apple_health_import	2020-03-14 00:00:00+00
3365	1	walking_distance	0.04	km	apple_health_import	2020-03-15 00:00:00+00
3366	1	walking_distance	0.08	km	apple_health_import	2020-03-17 00:00:00+00
3367	1	walking_distance	0.00	km	apple_health_import	2020-03-19 00:00:00+00
3368	1	walking_distance	1.09	km	apple_health_import	2020-03-20 00:00:00+00
3369	1	walking_distance	0.08	km	apple_health_import	2020-03-22 00:00:00+00
3370	1	walking_distance	0.02	km	apple_health_import	2020-03-23 00:00:00+00
3371	1	walking_distance	0.01	km	apple_health_import	2020-03-24 00:00:00+00
3372	1	walking_distance	0.02	km	apple_health_import	2020-03-25 00:00:00+00
3373	1	walking_distance	0.01	km	apple_health_import	2020-03-27 00:00:00+00
3374	1	walking_distance	0.12	km	apple_health_import	2020-03-28 00:00:00+00
3375	1	walking_distance	0.05	km	apple_health_import	2020-03-29 00:00:00+00
3376	1	walking_distance	0.06	km	apple_health_import	2020-03-29 23:00:00+00
3377	1	walking_distance	0.01	km	apple_health_import	2020-03-30 23:00:00+00
3378	1	walking_distance	0.06	km	apple_health_import	2020-03-31 23:00:00+00
3379	1	walking_distance	0.42	km	apple_health_import	2020-04-01 23:00:00+00
3380	1	walking_distance	0.05	km	apple_health_import	2020-04-02 23:00:00+00
3381	1	walking_distance	0.09	km	apple_health_import	2020-04-03 23:00:00+00
3382	1	walking_distance	0.01	km	apple_health_import	2020-04-05 23:00:00+00
3383	1	walking_distance	0.06	km	apple_health_import	2020-04-06 23:00:00+00
3384	1	walking_distance	0.03	km	apple_health_import	2020-04-07 23:00:00+00
3385	1	walking_distance	0.18	km	apple_health_import	2020-04-12 23:00:00+00
3386	1	walking_distance	0.00	km	apple_health_import	2020-04-14 23:00:00+00
3387	1	walking_distance	0.23	km	apple_health_import	2020-04-16 23:00:00+00
3388	1	walking_distance	0.03	km	apple_health_import	2020-04-17 23:00:00+00
3389	1	walking_distance	0.19	km	apple_health_import	2020-04-18 23:00:00+00
3390	1	walking_distance	0.18	km	apple_health_import	2020-04-20 23:00:00+00
3391	1	walking_distance	0.00	km	apple_health_import	2020-04-24 23:00:00+00
3392	1	walking_distance	0.06	km	apple_health_import	2020-04-25 23:00:00+00
3393	1	walking_distance	0.01	km	apple_health_import	2020-04-27 23:00:00+00
3394	1	walking_distance	0.06	km	apple_health_import	2020-04-28 23:00:00+00
3395	1	walking_distance	0.01	km	apple_health_import	2020-05-02 23:00:00+00
3396	1	walking_distance	0.52	km	apple_health_import	2020-05-03 23:00:00+00
3397	1	walking_distance	0.01	km	apple_health_import	2020-05-04 23:00:00+00
3398	1	walking_distance	0.01	km	apple_health_import	2020-05-05 23:00:00+00
3399	1	walking_distance	0.49	km	apple_health_import	2020-05-06 23:00:00+00
3400	1	walking_distance	0.03	km	apple_health_import	2020-05-07 23:00:00+00
3401	1	walking_distance	0.01	km	apple_health_import	2020-05-08 23:00:00+00
3402	1	walking_distance	0.06	km	apple_health_import	2020-05-09 23:00:00+00
3403	1	walking_distance	0.04	km	apple_health_import	2020-05-10 23:00:00+00
3404	1	walking_distance	1.89	km	apple_health_import	2020-05-11 23:00:00+00
3405	1	walking_distance	0.25	km	apple_health_import	2020-05-12 23:00:00+00
3406	1	walking_distance	0.09	km	apple_health_import	2020-05-13 23:00:00+00
3407	1	walking_distance	0.08	km	apple_health_import	2020-05-14 23:00:00+00
3408	1	walking_distance	0.01	km	apple_health_import	2020-05-17 23:00:00+00
3409	1	walking_distance	0.01	km	apple_health_import	2020-05-18 23:00:00+00
3410	1	walking_distance	0.01	km	apple_health_import	2020-05-19 23:00:00+00
3411	1	walking_distance	0.05	km	apple_health_import	2020-05-20 23:00:00+00
3412	1	walking_distance	0.01	km	apple_health_import	2020-05-21 23:00:00+00
3413	1	walking_distance	0.00	km	apple_health_import	2020-05-22 23:00:00+00
3414	1	walking_distance	0.01	km	apple_health_import	2020-05-23 23:00:00+00
3415	1	walking_distance	0.05	km	apple_health_import	2020-05-25 23:00:00+00
3416	1	walking_distance	0.07	km	apple_health_import	2020-05-26 23:00:00+00
3417	1	walking_distance	0.07	km	apple_health_import	2020-05-27 23:00:00+00
3418	1	walking_distance	0.30	km	apple_health_import	2020-05-29 23:00:00+00
3419	1	walking_distance	0.01	km	apple_health_import	2020-05-30 23:00:00+00
3420	1	walking_distance	8.04	km	apple_health_import	2020-05-31 23:00:00+00
3421	1	walking_distance	2.00	km	apple_health_import	2020-06-01 23:00:00+00
3422	1	walking_distance	0.08	km	apple_health_import	2020-06-02 23:00:00+00
3423	1	walking_distance	0.02	km	apple_health_import	2020-06-05 23:00:00+00
3424	1	walking_distance	0.01	km	apple_health_import	2020-06-07 23:00:00+00
3425	1	walking_distance	0.05	km	apple_health_import	2020-06-08 23:00:00+00
3426	1	walking_distance	0.05	km	apple_health_import	2020-06-09 23:00:00+00
3427	1	walking_distance	0.00	km	apple_health_import	2020-06-17 23:00:00+00
3428	1	walking_distance	0.00	km	apple_health_import	2020-06-18 23:00:00+00
3429	1	walking_distance	0.00	km	apple_health_import	2020-06-21 23:00:00+00
3430	1	walking_distance	0.13	km	apple_health_import	2020-06-25 23:00:00+00
3431	1	walking_distance	0.25	km	apple_health_import	2020-06-28 23:00:00+00
3432	1	walking_distance	0.03	km	apple_health_import	2020-06-29 23:00:00+00
3433	1	walking_distance	0.02	km	apple_health_import	2020-07-01 23:00:00+00
3434	1	walking_distance	0.73	km	apple_health_import	2020-07-02 23:00:00+00
3435	1	walking_distance	0.06	km	apple_health_import	2020-07-03 23:00:00+00
3436	1	walking_distance	0.03	km	apple_health_import	2020-07-04 23:00:00+00
3437	1	walking_distance	0.06	km	apple_health_import	2020-07-05 23:00:00+00
3438	1	walking_distance	0.00	km	apple_health_import	2020-07-07 23:00:00+00
3439	1	walking_distance	0.01	km	apple_health_import	2020-07-09 23:00:00+00
3440	1	walking_distance	0.03	km	apple_health_import	2020-07-10 23:00:00+00
3441	1	walking_distance	0.16	km	apple_health_import	2020-07-11 23:00:00+00
3442	1	walking_distance	0.01	km	apple_health_import	2020-07-12 23:00:00+00
3443	1	walking_distance	0.01	km	apple_health_import	2020-07-14 23:00:00+00
3444	1	walking_distance	0.04	km	apple_health_import	2020-07-15 23:00:00+00
3445	1	walking_distance	0.01	km	apple_health_import	2020-07-16 23:00:00+00
3446	1	walking_distance	0.08	km	apple_health_import	2020-07-18 23:00:00+00
3447	1	walking_distance	1.81	km	apple_health_import	2020-07-19 23:00:00+00
3448	1	walking_distance	0.15	km	apple_health_import	2020-07-20 23:00:00+00
3449	1	walking_distance	0.06	km	apple_health_import	2020-07-21 23:00:00+00
3450	1	walking_distance	0.01	km	apple_health_import	2020-07-24 23:00:00+00
3451	1	walking_distance	0.03	km	apple_health_import	2020-07-25 23:00:00+00
3452	1	walking_distance	1.06	km	apple_health_import	2020-07-27 23:00:00+00
3453	1	walking_distance	0.02	km	apple_health_import	2020-07-28 23:00:00+00
3454	1	walking_distance	0.03	km	apple_health_import	2020-07-29 23:00:00+00
3455	1	walking_distance	0.88	km	apple_health_import	2020-07-30 23:00:00+00
3456	1	walking_distance	0.13	km	apple_health_import	2020-07-31 23:00:00+00
3457	1	walking_distance	0.74	km	apple_health_import	2020-08-01 23:00:00+00
3458	1	walking_distance	0.09	km	apple_health_import	2020-08-02 23:00:00+00
3459	1	walking_distance	0.02	km	apple_health_import	2020-08-03 23:00:00+00
3460	1	walking_distance	0.09	km	apple_health_import	2020-08-04 23:00:00+00
3461	1	walking_distance	0.10	km	apple_health_import	2020-08-05 23:00:00+00
3462	1	walking_distance	0.26	km	apple_health_import	2020-08-06 23:00:00+00
3463	1	walking_distance	0.27	km	apple_health_import	2020-08-07 23:00:00+00
3464	1	walking_distance	0.76	km	apple_health_import	2020-08-08 23:00:00+00
3465	1	walking_distance	0.18	km	apple_health_import	2020-08-09 23:00:00+00
3466	1	walking_distance	0.10	km	apple_health_import	2020-08-10 23:00:00+00
3467	1	walking_distance	0.07	km	apple_health_import	2020-08-11 23:00:00+00
3468	1	walking_distance	0.15	km	apple_health_import	2020-08-12 23:00:00+00
3469	1	walking_distance	0.13	km	apple_health_import	2020-08-13 23:00:00+00
3470	1	walking_distance	0.14	km	apple_health_import	2020-08-14 23:00:00+00
3471	1	walking_distance	0.07	km	apple_health_import	2020-08-16 23:00:00+00
3472	1	walking_distance	0.92	km	apple_health_import	2020-08-17 23:00:00+00
3473	1	walking_distance	0.71	km	apple_health_import	2020-08-18 23:00:00+00
3474	1	walking_distance	0.03	km	apple_health_import	2020-08-19 23:00:00+00
3475	1	walking_distance	0.41	km	apple_health_import	2020-08-20 23:00:00+00
3476	1	walking_distance	0.55	km	apple_health_import	2020-08-21 23:00:00+00
3477	1	walking_distance	0.08	km	apple_health_import	2020-08-23 23:00:00+00
3478	1	walking_distance	0.01	km	apple_health_import	2020-08-24 23:00:00+00
3479	1	walking_distance	2.00	km	apple_health_import	2020-08-25 23:00:00+00
3480	1	walking_distance	0.02	km	apple_health_import	2020-08-27 23:00:00+00
3481	1	walking_distance	0.10	km	apple_health_import	2020-08-28 23:00:00+00
3482	1	walking_distance	0.04	km	apple_health_import	2020-08-29 23:00:00+00
3483	1	walking_distance	0.16	km	apple_health_import	2020-08-30 23:00:00+00
3484	1	walking_distance	0.22	km	apple_health_import	2020-08-31 23:00:00+00
3485	1	walking_distance	0.12	km	apple_health_import	2020-09-01 23:00:00+00
3486	1	walking_distance	6.04	km	apple_health_import	2020-09-02 23:00:00+00
3487	1	walking_distance	0.10	km	apple_health_import	2020-09-03 23:00:00+00
3488	1	walking_distance	0.03	km	apple_health_import	2020-09-04 23:00:00+00
3489	1	walking_distance	1.18	km	apple_health_import	2020-09-05 23:00:00+00
3490	1	walking_distance	0.10	km	apple_health_import	2020-09-06 23:00:00+00
3491	1	walking_distance	0.10	km	apple_health_import	2020-09-07 23:00:00+00
3492	1	walking_distance	0.03	km	apple_health_import	2020-09-08 23:00:00+00
3493	1	walking_distance	3.39	km	apple_health_import	2020-09-09 23:00:00+00
3494	1	walking_distance	0.23	km	apple_health_import	2020-09-10 23:00:00+00
3495	1	walking_distance	0.06	km	apple_health_import	2020-09-12 23:00:00+00
3496	1	walking_distance	0.01	km	apple_health_import	2020-09-13 23:00:00+00
3497	1	walking_distance	0.08	km	apple_health_import	2020-09-14 23:00:00+00
3498	1	walking_distance	0.07	km	apple_health_import	2020-09-15 23:00:00+00
3499	1	walking_distance	8.40	km	apple_health_import	2020-09-16 23:00:00+00
3500	1	walking_distance	0.00	km	apple_health_import	2020-09-17 23:00:00+00
3501	1	walking_distance	0.21	km	apple_health_import	2020-09-18 23:00:00+00
3502	1	walking_distance	0.06	km	apple_health_import	2020-09-19 23:00:00+00
3503	1	walking_distance	0.14	km	apple_health_import	2020-09-20 23:00:00+00
3504	1	walking_distance	0.28	km	apple_health_import	2020-09-21 23:00:00+00
3505	1	walking_distance	0.20	km	apple_health_import	2020-09-22 23:00:00+00
3506	1	walking_distance	0.61	km	apple_health_import	2020-09-23 23:00:00+00
3507	1	walking_distance	0.25	km	apple_health_import	2020-09-24 23:00:00+00
3508	1	walking_distance	0.07	km	apple_health_import	2020-09-25 23:00:00+00
3509	1	walking_distance	0.20	km	apple_health_import	2020-09-26 23:00:00+00
3510	1	walking_distance	2.85	km	apple_health_import	2020-09-27 23:00:00+00
3511	1	walking_distance	0.43	km	apple_health_import	2020-09-28 23:00:00+00
3512	1	walking_distance	0.13	km	apple_health_import	2020-09-29 23:00:00+00
3513	1	walking_distance	6.90	km	apple_health_import	2020-09-30 23:00:00+00
3514	1	walking_distance	0.07	km	apple_health_import	2020-10-01 23:00:00+00
3515	1	walking_distance	0.03	km	apple_health_import	2020-10-02 23:00:00+00
3516	1	walking_distance	0.03	km	apple_health_import	2020-10-03 23:00:00+00
3517	1	walking_distance	5.84	km	apple_health_import	2020-10-04 23:00:00+00
3518	1	walking_distance	4.48	km	apple_health_import	2020-10-05 23:00:00+00
3519	1	walking_distance	12.41	km	apple_health_import	2020-10-06 23:00:00+00
3520	1	walking_distance	9.56	km	apple_health_import	2020-10-07 23:00:00+00
3521	1	walking_distance	10.53	km	apple_health_import	2020-10-08 23:00:00+00
3522	1	walking_distance	8.96	km	apple_health_import	2020-10-09 23:00:00+00
3523	1	walking_distance	0.07	km	apple_health_import	2020-10-10 23:00:00+00
3524	1	walking_distance	5.16	km	apple_health_import	2020-10-11 23:00:00+00
3525	1	walking_distance	5.80	km	apple_health_import	2020-10-12 23:00:00+00
3526	1	walking_distance	10.99	km	apple_health_import	2020-10-13 23:00:00+00
3527	1	walking_distance	17.07	km	apple_health_import	2020-10-14 23:00:00+00
3528	1	walking_distance	14.09	km	apple_health_import	2020-10-15 23:00:00+00
3529	1	walking_distance	0.05	km	apple_health_import	2020-10-16 23:00:00+00
3530	1	walking_distance	0.46	km	apple_health_import	2020-10-17 23:00:00+00
3531	1	walking_distance	0.14	km	apple_health_import	2020-10-18 23:00:00+00
3532	1	walking_distance	1.06	km	apple_health_import	2020-10-19 23:00:00+00
3533	1	walking_distance	16.39	km	apple_health_import	2020-10-20 23:00:00+00
3534	1	walking_distance	17.51	km	apple_health_import	2020-10-21 23:00:00+00
3535	1	walking_distance	0.05	km	apple_health_import	2020-10-22 23:00:00+00
3536	1	walking_distance	9.75	km	apple_health_import	2020-10-23 23:00:00+00
3537	1	walking_distance	8.01	km	apple_health_import	2020-10-24 23:00:00+00
3538	1	walking_distance	7.03	km	apple_health_import	2020-10-26 00:00:00+00
3539	1	walking_distance	15.71	km	apple_health_import	2020-10-27 00:00:00+00
3540	1	walking_distance	13.72	km	apple_health_import	2020-10-28 00:00:00+00
3541	1	walking_distance	13.59	km	apple_health_import	2020-10-29 00:00:00+00
3542	1	walking_distance	19.98	km	apple_health_import	2020-10-30 00:00:00+00
3543	1	walking_distance	10.20	km	apple_health_import	2020-10-31 00:00:00+00
3544	1	walking_distance	15.82	km	apple_health_import	2020-11-01 00:00:00+00
3545	1	walking_distance	6.31	km	apple_health_import	2020-11-02 00:00:00+00
3546	1	walking_distance	0.01	km	apple_health_import	2020-11-03 00:00:00+00
3547	1	walking_distance	0.58	km	apple_health_import	2020-11-04 00:00:00+00
3548	1	walking_distance	0.01	km	apple_health_import	2020-11-05 00:00:00+00
3549	1	walking_distance	12.10	km	apple_health_import	2020-11-06 00:00:00+00
3550	1	walking_distance	13.60	km	apple_health_import	2020-11-07 00:00:00+00
3551	1	walking_distance	7.00	km	apple_health_import	2020-11-08 00:00:00+00
3552	1	walking_distance	10.54	km	apple_health_import	2020-11-09 00:00:00+00
3553	1	walking_distance	8.03	km	apple_health_import	2020-11-10 00:00:00+00
3554	1	walking_distance	0.84	km	apple_health_import	2020-11-11 00:00:00+00
3555	1	walking_distance	0.38	km	apple_health_import	2020-11-12 00:00:00+00
3556	1	walking_distance	0.46	km	apple_health_import	2020-11-13 00:00:00+00
3557	1	walking_distance	12.85	km	apple_health_import	2020-11-14 00:00:00+00
3558	1	walking_distance	10.96	km	apple_health_import	2020-11-15 00:00:00+00
3559	1	walking_distance	4.40	km	apple_health_import	2020-11-16 00:00:00+00
3560	1	walking_distance	9.32	km	apple_health_import	2020-11-17 00:00:00+00
3561	1	walking_distance	7.27	km	apple_health_import	2020-11-18 00:00:00+00
3562	1	walking_distance	1.70	km	apple_health_import	2020-11-19 00:00:00+00
3563	1	walking_distance	0.08	km	apple_health_import	2020-11-20 00:00:00+00
3564	1	walking_distance	0.04	km	apple_health_import	2020-11-21 00:00:00+00
3565	1	walking_distance	0.03	km	apple_health_import	2020-11-22 00:00:00+00
3566	1	walking_distance	8.59	km	apple_health_import	2020-11-23 00:00:00+00
3567	1	walking_distance	0.13	km	apple_health_import	2020-11-25 00:00:00+00
3568	1	walking_distance	0.89	km	apple_health_import	2020-11-27 00:00:00+00
3569	1	walking_distance	0.00	km	apple_health_import	2020-11-28 00:00:00+00
3570	1	walking_distance	9.14	km	apple_health_import	2020-11-30 00:00:00+00
3571	1	walking_distance	7.92	km	apple_health_import	2020-12-01 00:00:00+00
3572	1	walking_distance	6.58	km	apple_health_import	2020-12-02 00:00:00+00
3573	1	walking_distance	7.61	km	apple_health_import	2020-12-03 00:00:00+00
3574	1	walking_distance	6.92	km	apple_health_import	2020-12-04 00:00:00+00
3575	1	walking_distance	3.89	km	apple_health_import	2020-12-05 00:00:00+00
3576	1	walking_distance	0.15	km	apple_health_import	2020-12-06 00:00:00+00
3577	1	walking_distance	0.16	km	apple_health_import	2020-12-07 00:00:00+00
3578	1	walking_distance	8.83	km	apple_health_import	2020-12-08 00:00:00+00
3579	1	walking_distance	6.20	km	apple_health_import	2020-12-09 00:00:00+00
3580	1	walking_distance	11.39	km	apple_health_import	2020-12-10 00:00:00+00
3581	1	walking_distance	9.73	km	apple_health_import	2020-12-11 00:00:00+00
3582	1	walking_distance	1.27	km	apple_health_import	2020-12-12 00:00:00+00
3583	1	walking_distance	0.04	km	apple_health_import	2020-12-13 00:00:00+00
3584	1	walking_distance	0.20	km	apple_health_import	2020-12-14 00:00:00+00
3585	1	walking_distance	2.52	km	apple_health_import	2020-12-15 00:00:00+00
3586	1	walking_distance	8.34	km	apple_health_import	2020-12-16 00:00:00+00
3587	1	walking_distance	7.83	km	apple_health_import	2020-12-17 00:00:00+00
3588	1	walking_distance	7.88	km	apple_health_import	2020-12-18 00:00:00+00
3589	1	walking_distance	14.37	km	apple_health_import	2020-12-19 00:00:00+00
3590	1	walking_distance	1.13	km	apple_health_import	2020-12-20 00:00:00+00
3591	1	walking_distance	3.05	km	apple_health_import	2020-12-22 00:00:00+00
3592	1	walking_distance	1.90	km	apple_health_import	2020-12-23 00:00:00+00
3593	1	walking_distance	0.23	km	apple_health_import	2020-12-24 00:00:00+00
3594	1	walking_distance	0.68	km	apple_health_import	2020-12-25 00:00:00+00
3595	1	walking_distance	0.06	km	apple_health_import	2020-12-26 00:00:00+00
3596	1	walking_distance	0.55	km	apple_health_import	2020-12-27 00:00:00+00
3597	1	walking_distance	0.05	km	apple_health_import	2020-12-28 00:00:00+00
3598	1	walking_distance	2.88	km	apple_health_import	2020-12-29 00:00:00+00
3599	1	walking_distance	0.05	km	apple_health_import	2020-12-30 00:00:00+00
3600	1	walking_distance	0.15	km	apple_health_import	2020-12-31 00:00:00+00
3601	1	walking_distance	16.16	km	apple_health_import	2021-01-02 00:00:00+00
3602	1	walking_distance	2.94	km	apple_health_import	2021-01-03 00:00:00+00
3603	1	walking_distance	15.86	km	apple_health_import	2021-01-04 00:00:00+00
3604	1	walking_distance	8.17	km	apple_health_import	2021-01-05 00:00:00+00
3605	1	walking_distance	0.01	km	apple_health_import	2021-01-06 00:00:00+00
3606	1	walking_distance	11.83	km	apple_health_import	2021-01-07 00:00:00+00
3607	1	walking_distance	0.26	km	apple_health_import	2021-01-08 00:00:00+00
3608	1	walking_distance	9.46	km	apple_health_import	2021-01-09 00:00:00+00
3609	1	walking_distance	15.64	km	apple_health_import	2021-01-10 00:00:00+00
3610	1	walking_distance	6.11	km	apple_health_import	2021-01-11 00:00:00+00
3611	1	walking_distance	10.94	km	apple_health_import	2021-01-12 00:00:00+00
3612	1	walking_distance	5.19	km	apple_health_import	2021-01-13 00:00:00+00
3613	1	walking_distance	0.01	km	apple_health_import	2021-01-14 00:00:00+00
3614	1	walking_distance	0.11	km	apple_health_import	2021-01-15 00:00:00+00
3615	1	walking_distance	0.12	km	apple_health_import	2021-01-16 00:00:00+00
3616	1	walking_distance	7.12	km	apple_health_import	2021-01-17 00:00:00+00
3617	1	walking_distance	7.02	km	apple_health_import	2021-01-18 00:00:00+00
3618	1	walking_distance	4.15	km	apple_health_import	2021-01-19 00:00:00+00
3619	1	walking_distance	12.24	km	apple_health_import	2021-01-20 00:00:00+00
3620	1	walking_distance	9.59	km	apple_health_import	2021-01-21 00:00:00+00
3621	1	walking_distance	5.87	km	apple_health_import	2021-01-23 00:00:00+00
3622	1	walking_distance	0.45	km	apple_health_import	2021-01-24 00:00:00+00
3623	1	walking_distance	10.67	km	apple_health_import	2021-01-25 00:00:00+00
3624	1	walking_distance	13.40	km	apple_health_import	2021-01-26 00:00:00+00
3625	1	walking_distance	6.43	km	apple_health_import	2021-01-27 00:00:00+00
3626	1	walking_distance	10.03	km	apple_health_import	2021-01-28 00:00:00+00
3627	1	walking_distance	2.17	km	apple_health_import	2021-01-29 00:00:00+00
3628	1	walking_distance	0.14	km	apple_health_import	2021-01-30 00:00:00+00
3629	1	walking_distance	12.98	km	apple_health_import	2021-01-31 00:00:00+00
3630	1	walking_distance	2.79	km	apple_health_import	2021-02-01 00:00:00+00
3631	1	walking_distance	14.62	km	apple_health_import	2021-02-02 00:00:00+00
3632	1	walking_distance	15.96	km	apple_health_import	2021-02-03 00:00:00+00
3633	1	walking_distance	4.70	km	apple_health_import	2021-02-04 00:00:00+00
3634	1	walking_distance	14.07	km	apple_health_import	2021-02-05 00:00:00+00
3635	1	walking_distance	0.10	km	apple_health_import	2021-02-06 00:00:00+00
3636	1	walking_distance	0.48	km	apple_health_import	2021-02-07 00:00:00+00
3637	1	walking_distance	0.09	km	apple_health_import	2021-02-08 00:00:00+00
3638	1	walking_distance	0.34	km	apple_health_import	2021-02-09 00:00:00+00
3639	1	walking_distance	10.56	km	apple_health_import	2021-02-10 00:00:00+00
3640	1	walking_distance	5.31	km	apple_health_import	2021-02-11 00:00:00+00
3641	1	walking_distance	15.61	km	apple_health_import	2021-02-12 00:00:00+00
3642	1	walking_distance	10.68	km	apple_health_import	2021-02-13 00:00:00+00
3643	1	walking_distance	7.37	km	apple_health_import	2021-02-14 00:00:00+00
3644	1	walking_distance	3.59	km	apple_health_import	2021-02-15 00:00:00+00
3645	1	walking_distance	0.40	km	apple_health_import	2021-02-17 00:00:00+00
3646	1	walking_distance	12.88	km	apple_health_import	2021-02-18 00:00:00+00
3647	1	walking_distance	12.19	km	apple_health_import	2021-02-19 00:00:00+00
3648	1	walking_distance	4.49	km	apple_health_import	2021-02-20 00:00:00+00
3649	1	walking_distance	17.83	km	apple_health_import	2021-02-21 00:00:00+00
3650	1	walking_distance	4.15	km	apple_health_import	2021-02-22 00:00:00+00
3651	1	walking_distance	0.02	km	apple_health_import	2021-02-23 00:00:00+00
3652	1	walking_distance	0.48	km	apple_health_import	2021-02-24 00:00:00+00
3653	1	walking_distance	0.01	km	apple_health_import	2021-02-25 00:00:00+00
3654	1	walking_distance	10.04	km	apple_health_import	2021-02-26 00:00:00+00
3655	1	walking_distance	11.56	km	apple_health_import	2021-02-27 00:00:00+00
3656	1	walking_distance	3.79	km	apple_health_import	2021-02-28 00:00:00+00
3657	1	walking_distance	10.21	km	apple_health_import	2021-03-01 00:00:00+00
3658	1	walking_distance	6.69	km	apple_health_import	2021-03-02 00:00:00+00
3659	1	walking_distance	7.91	km	apple_health_import	2021-03-03 00:00:00+00
3660	1	walking_distance	10.41	km	apple_health_import	2021-03-04 00:00:00+00
3661	1	walking_distance	4.58	km	apple_health_import	2021-03-05 00:00:00+00
3662	1	walking_distance	8.07	km	apple_health_import	2021-03-06 00:00:00+00
3663	1	walking_distance	9.93	km	apple_health_import	2021-03-07 00:00:00+00
3664	1	walking_distance	5.88	km	apple_health_import	2021-03-08 00:00:00+00
3665	1	walking_distance	9.66	km	apple_health_import	2021-03-09 00:00:00+00
3666	1	walking_distance	3.41	km	apple_health_import	2021-03-10 00:00:00+00
3667	1	walking_distance	0.07	km	apple_health_import	2021-03-11 00:00:00+00
3668	1	walking_distance	0.53	km	apple_health_import	2021-03-12 00:00:00+00
3669	1	walking_distance	0.05	km	apple_health_import	2021-03-13 00:00:00+00
3670	1	walking_distance	11.79	km	apple_health_import	2021-03-14 00:00:00+00
3671	1	walking_distance	11.86	km	apple_health_import	2021-03-15 00:00:00+00
3672	1	walking_distance	7.41	km	apple_health_import	2021-03-16 00:00:00+00
3673	1	walking_distance	13.77	km	apple_health_import	2021-03-17 00:00:00+00
3674	1	walking_distance	4.21	km	apple_health_import	2021-03-18 00:00:00+00
3675	1	walking_distance	0.90	km	apple_health_import	2021-03-19 00:00:00+00
3676	1	walking_distance	0.48	km	apple_health_import	2021-03-20 00:00:00+00
3677	1	walking_distance	0.04	km	apple_health_import	2021-03-21 00:00:00+00
3678	1	walking_distance	4.66	km	apple_health_import	2021-03-22 00:00:00+00
3679	1	walking_distance	8.19	km	apple_health_import	2021-03-23 00:00:00+00
3680	1	walking_distance	4.67	km	apple_health_import	2021-03-24 00:00:00+00
3681	1	walking_distance	10.70	km	apple_health_import	2021-03-25 00:00:00+00
3682	1	walking_distance	6.54	km	apple_health_import	2021-03-26 00:00:00+00
3683	1	walking_distance	0.06	km	apple_health_import	2021-03-28 00:00:00+00
3684	1	walking_distance	11.59	km	apple_health_import	2021-03-29 23:00:00+00
3685	1	walking_distance	1.87	km	apple_health_import	2021-03-30 23:00:00+00
3686	1	walking_distance	0.16	km	apple_health_import	2022-07-11 23:00:00+00
3687	1	walking_distance	2.38	km	apple_health_import	2022-07-12 23:00:00+00
3688	1	walking_distance	1.48	km	apple_health_import	2022-07-13 23:00:00+00
3689	1	walking_distance	2.01	km	apple_health_import	2022-07-14 23:00:00+00
3690	1	walking_distance	1.29	km	apple_health_import	2022-07-15 23:00:00+00
3691	1	walking_distance	3.00	km	apple_health_import	2022-07-16 23:00:00+00
3692	1	walking_distance	1.54	km	apple_health_import	2022-07-17 23:00:00+00
3693	1	walking_distance	2.62	km	apple_health_import	2022-07-18 23:00:00+00
3694	1	walking_distance	1.85	km	apple_health_import	2022-07-19 23:00:00+00
3695	1	walking_distance	2.54	km	apple_health_import	2022-07-20 23:00:00+00
3696	1	walking_distance	1.68	km	apple_health_import	2022-07-21 23:00:00+00
3697	1	walking_distance	2.50	km	apple_health_import	2022-07-22 23:00:00+00
3698	1	walking_distance	2.34	km	apple_health_import	2022-07-23 23:00:00+00
3699	1	walking_distance	1.69	km	apple_health_import	2022-07-24 23:00:00+00
3700	1	walking_distance	1.08	km	apple_health_import	2022-07-25 23:00:00+00
3701	1	walking_distance	3.88	km	apple_health_import	2022-07-26 23:00:00+00
3702	1	walking_distance	1.78	km	apple_health_import	2022-07-27 23:00:00+00
3703	1	walking_distance	8.60	km	apple_health_import	2022-07-28 23:00:00+00
3704	1	walking_distance	0.90	km	apple_health_import	2022-07-29 23:00:00+00
3705	1	walking_distance	1.17	km	apple_health_import	2022-07-30 23:00:00+00
3706	1	walking_distance	8.82	km	apple_health_import	2022-07-31 23:00:00+00
3707	1	walking_distance	16.22	km	apple_health_import	2022-08-01 23:00:00+00
3708	1	walking_distance	4.07	km	apple_health_import	2022-08-02 23:00:00+00
3709	1	walking_distance	1.64	km	apple_health_import	2022-08-03 23:00:00+00
3710	1	walking_distance	7.25	km	apple_health_import	2022-08-04 23:00:00+00
3711	1	walking_distance	0.96	km	apple_health_import	2022-08-05 23:00:00+00
3712	1	walking_distance	2.92	km	apple_health_import	2022-08-06 23:00:00+00
3713	1	walking_distance	1.18	km	apple_health_import	2022-08-07 23:00:00+00
3714	1	walking_distance	1.35	km	apple_health_import	2022-08-08 23:00:00+00
3715	1	walking_distance	1.65	km	apple_health_import	2022-08-09 23:00:00+00
3716	1	walking_distance	3.52	km	apple_health_import	2022-08-10 23:00:00+00
3717	1	walking_distance	4.77	km	apple_health_import	2022-08-11 23:00:00+00
3718	1	walking_distance	1.58	km	apple_health_import	2022-08-12 23:00:00+00
3719	1	walking_distance	2.52	km	apple_health_import	2022-08-13 23:00:00+00
3720	1	walking_distance	4.78	km	apple_health_import	2022-08-14 23:00:00+00
3721	1	walking_distance	6.07	km	apple_health_import	2022-08-15 23:00:00+00
3722	1	walking_distance	3.28	km	apple_health_import	2022-08-16 23:00:00+00
3723	1	walking_distance	9.43	km	apple_health_import	2022-08-17 23:00:00+00
3724	1	walking_distance	3.72	km	apple_health_import	2022-08-18 23:00:00+00
3725	1	walking_distance	5.04	km	apple_health_import	2022-08-19 23:00:00+00
3726	1	walking_distance	0.24	km	apple_health_import	2022-08-20 23:00:00+00
3727	1	walking_distance	0.94	km	apple_health_import	2022-08-21 23:00:00+00
3728	1	walking_distance	1.56	km	apple_health_import	2022-08-22 23:00:00+00
3729	1	walking_distance	1.50	km	apple_health_import	2022-08-23 23:00:00+00
3730	1	walking_distance	3.42	km	apple_health_import	2022-08-24 23:00:00+00
3731	1	walking_distance	3.67	km	apple_health_import	2022-08-25 23:00:00+00
3732	1	walking_distance	0.82	km	apple_health_import	2022-08-26 23:00:00+00
3733	1	walking_distance	0.10	km	apple_health_import	2022-08-27 23:00:00+00
3734	1	walking_distance	0.78	km	apple_health_import	2022-08-28 23:00:00+00
3735	1	walking_distance	4.97	km	apple_health_import	2022-08-29 23:00:00+00
3736	1	walking_distance	3.77	km	apple_health_import	2022-08-30 23:00:00+00
3737	1	walking_distance	1.40	km	apple_health_import	2022-08-31 23:00:00+00
3738	1	walking_distance	2.21	km	apple_health_import	2022-09-01 23:00:00+00
3739	1	walking_distance	5.39	km	apple_health_import	2022-09-02 23:00:00+00
3740	1	walking_distance	6.02	km	apple_health_import	2022-09-03 23:00:00+00
3741	1	walking_distance	1.40	km	apple_health_import	2022-09-04 23:00:00+00
3742	1	walking_distance	5.05	km	apple_health_import	2022-09-05 23:00:00+00
3743	1	walking_distance	5.45	km	apple_health_import	2022-09-06 23:00:00+00
3744	1	walking_distance	3.77	km	apple_health_import	2022-09-07 23:00:00+00
3745	1	walking_distance	5.84	km	apple_health_import	2022-09-08 23:00:00+00
3746	1	walking_distance	1.63	km	apple_health_import	2022-09-09 23:00:00+00
3747	1	walking_distance	3.15	km	apple_health_import	2022-09-10 23:00:00+00
3748	1	walking_distance	12.97	km	apple_health_import	2022-09-11 23:00:00+00
3749	1	walking_distance	15.13	km	apple_health_import	2022-09-12 23:00:00+00
3750	1	walking_distance	5.53	km	apple_health_import	2022-09-13 23:00:00+00
3751	1	walking_distance	5.38	km	apple_health_import	2022-09-14 23:00:00+00
3752	1	walking_distance	7.43	km	apple_health_import	2022-09-15 23:00:00+00
3753	1	walking_distance	8.11	km	apple_health_import	2022-09-16 23:00:00+00
3754	1	walking_distance	5.83	km	apple_health_import	2022-09-17 23:00:00+00
3755	1	walking_distance	1.22	km	apple_health_import	2022-09-18 23:00:00+00
3756	1	walking_distance	11.54	km	apple_health_import	2022-09-19 23:00:00+00
3757	1	walking_distance	5.22	km	apple_health_import	2022-09-20 23:00:00+00
3758	1	walking_distance	12.74	km	apple_health_import	2022-09-21 23:00:00+00
3759	1	walking_distance	14.12	km	apple_health_import	2022-09-22 23:00:00+00
3760	1	walking_distance	1.38	km	apple_health_import	2022-09-23 23:00:00+00
3761	1	walking_distance	4.40	km	apple_health_import	2022-09-24 23:00:00+00
3762	1	walking_distance	7.90	km	apple_health_import	2022-09-25 23:00:00+00
3763	1	walking_distance	3.26	km	apple_health_import	2022-09-26 23:00:00+00
3764	1	walking_distance	6.46	km	apple_health_import	2022-09-27 23:00:00+00
3765	1	walking_distance	6.37	km	apple_health_import	2022-09-28 23:00:00+00
3766	1	walking_distance	10.31	km	apple_health_import	2022-09-29 23:00:00+00
3767	1	walking_distance	0.94	km	apple_health_import	2022-09-30 23:00:00+00
3768	1	walking_distance	1.24	km	apple_health_import	2022-10-01 23:00:00+00
3769	1	walking_distance	10.87	km	apple_health_import	2022-10-02 23:00:00+00
3770	1	walking_distance	12.10	km	apple_health_import	2022-10-03 23:00:00+00
3771	1	walking_distance	11.16	km	apple_health_import	2022-10-04 23:00:00+00
3772	1	walking_distance	10.18	km	apple_health_import	2022-10-05 23:00:00+00
3773	1	walking_distance	6.85	km	apple_health_import	2022-10-06 23:00:00+00
3774	1	walking_distance	0.11	km	apple_health_import	2022-10-07 23:00:00+00
3775	1	walking_distance	2.01	km	apple_health_import	2022-10-08 23:00:00+00
3776	1	walking_distance	6.14	km	apple_health_import	2022-10-09 23:00:00+00
3777	1	walking_distance	11.80	km	apple_health_import	2022-10-10 23:00:00+00
3778	1	walking_distance	5.71	km	apple_health_import	2022-10-11 23:00:00+00
3779	1	walking_distance	14.47	km	apple_health_import	2022-10-12 23:00:00+00
3780	1	walking_distance	7.47	km	apple_health_import	2022-10-13 23:00:00+00
3781	1	walking_distance	3.58	km	apple_health_import	2022-10-14 23:00:00+00
3782	1	walking_distance	1.52	km	apple_health_import	2022-10-15 23:00:00+00
3783	1	walking_distance	7.44	km	apple_health_import	2022-10-16 23:00:00+00
3784	1	walking_distance	6.04	km	apple_health_import	2022-10-17 23:00:00+00
3785	1	walking_distance	7.65	km	apple_health_import	2022-10-18 23:00:00+00
3786	1	walking_distance	5.75	km	apple_health_import	2022-10-19 23:00:00+00
3787	1	walking_distance	11.52	km	apple_health_import	2022-10-20 23:00:00+00
3788	1	walking_distance	11.62	km	apple_health_import	2022-10-21 23:00:00+00
3789	1	walking_distance	1.40	km	apple_health_import	2022-10-22 23:00:00+00
3790	1	walking_distance	7.32	km	apple_health_import	2022-10-23 23:00:00+00
3791	1	walking_distance	4.68	km	apple_health_import	2022-10-24 23:00:00+00
3792	1	walking_distance	4.27	km	apple_health_import	2022-10-25 23:00:00+00
3793	1	walking_distance	4.01	km	apple_health_import	2022-10-26 23:00:00+00
3794	1	walking_distance	8.70	km	apple_health_import	2022-10-27 23:00:00+00
3795	1	walking_distance	9.92	km	apple_health_import	2022-10-28 23:00:00+00
3796	1	walking_distance	0.40	km	apple_health_import	2022-10-29 23:00:00+00
3797	1	walking_distance	5.21	km	apple_health_import	2022-10-31 00:00:00+00
3798	1	walking_distance	5.60	km	apple_health_import	2022-11-01 00:00:00+00
3799	1	walking_distance	10.72	km	apple_health_import	2022-11-02 00:00:00+00
3800	1	walking_distance	12.52	km	apple_health_import	2022-11-03 00:00:00+00
3801	1	walking_distance	12.31	km	apple_health_import	2022-11-04 00:00:00+00
3802	1	walking_distance	1.30	km	apple_health_import	2022-11-05 00:00:00+00
3803	1	walking_distance	1.09	km	apple_health_import	2022-11-06 00:00:00+00
3804	1	walking_distance	13.63	km	apple_health_import	2022-11-07 00:00:00+00
3805	1	walking_distance	12.61	km	apple_health_import	2022-11-08 00:00:00+00
3806	1	walking_distance	12.09	km	apple_health_import	2022-11-09 00:00:00+00
3807	1	walking_distance	14.68	km	apple_health_import	2022-11-10 00:00:00+00
3808	1	walking_distance	14.44	km	apple_health_import	2022-11-11 00:00:00+00
3809	1	walking_distance	4.89	km	apple_health_import	2022-11-12 00:00:00+00
3810	1	walking_distance	3.04	km	apple_health_import	2022-11-13 00:00:00+00
3811	1	walking_distance	9.22	km	apple_health_import	2022-11-14 00:00:00+00
3812	1	walking_distance	13.26	km	apple_health_import	2022-11-15 00:00:00+00
3813	1	walking_distance	9.79	km	apple_health_import	2022-11-16 00:00:00+00
3814	1	walking_distance	10.06	km	apple_health_import	2022-11-17 00:00:00+00
3815	1	walking_distance	12.61	km	apple_health_import	2022-11-18 00:00:00+00
3816	1	walking_distance	0.80	km	apple_health_import	2022-11-19 00:00:00+00
3817	1	walking_distance	1.75	km	apple_health_import	2022-11-20 00:00:00+00
3818	1	walking_distance	11.16	km	apple_health_import	2022-11-21 00:00:00+00
3819	1	walking_distance	13.15	km	apple_health_import	2022-11-22 00:00:00+00
3820	1	walking_distance	16.92	km	apple_health_import	2022-11-23 00:00:00+00
3821	1	walking_distance	13.74	km	apple_health_import	2022-11-24 00:00:00+00
3822	1	walking_distance	10.80	km	apple_health_import	2022-11-25 00:00:00+00
3823	1	walking_distance	6.50	km	apple_health_import	2022-11-26 00:00:00+00
3824	1	walking_distance	0.80	km	apple_health_import	2022-11-27 00:00:00+00
3825	1	walking_distance	12.85	km	apple_health_import	2022-11-28 00:00:00+00
3826	1	walking_distance	14.90	km	apple_health_import	2022-11-29 00:00:00+00
3827	1	walking_distance	13.60	km	apple_health_import	2022-11-30 00:00:00+00
3828	1	walking_distance	18.45	km	apple_health_import	2022-12-01 00:00:00+00
3829	1	walking_distance	13.66	km	apple_health_import	2022-12-02 00:00:00+00
3830	1	walking_distance	0.99	km	apple_health_import	2022-12-03 00:00:00+00
3831	1	walking_distance	2.32	km	apple_health_import	2022-12-04 00:00:00+00
3832	1	walking_distance	10.38	km	apple_health_import	2022-12-05 00:00:00+00
3833	1	walking_distance	1.30	km	apple_health_import	2022-12-06 00:00:00+00
3834	1	walking_distance	12.00	km	apple_health_import	2022-12-07 00:00:00+00
3835	1	walking_distance	11.41	km	apple_health_import	2022-12-08 00:00:00+00
3836	1	walking_distance	13.21	km	apple_health_import	2022-12-09 00:00:00+00
3837	1	walking_distance	0.53	km	apple_health_import	2022-12-10 00:00:00+00
3838	1	walking_distance	4.78	km	apple_health_import	2022-12-11 00:00:00+00
3839	1	walking_distance	5.54	km	apple_health_import	2022-12-12 00:00:00+00
3840	1	walking_distance	11.88	km	apple_health_import	2022-12-13 00:00:00+00
3841	1	walking_distance	15.34	km	apple_health_import	2022-12-14 00:00:00+00
3842	1	walking_distance	12.08	km	apple_health_import	2022-12-15 00:00:00+00
3843	1	walking_distance	0.39	km	apple_health_import	2022-12-16 00:00:00+00
3844	1	walking_distance	0.91	km	apple_health_import	2022-12-17 00:00:00+00
3845	1	walking_distance	0.98	km	apple_health_import	2022-12-18 00:00:00+00
3846	1	walking_distance	0.41	km	apple_health_import	2022-12-19 00:00:00+00
3847	1	walking_distance	1.08	km	apple_health_import	2022-12-20 00:00:00+00
3848	1	walking_distance	12.78	km	apple_health_import	2022-12-21 00:00:00+00
3849	1	walking_distance	0.96	km	apple_health_import	2022-12-22 00:00:00+00
3850	1	walking_distance	5.71	km	apple_health_import	2022-12-23 00:00:00+00
3851	1	walking_distance	0.56	km	apple_health_import	2022-12-24 00:00:00+00
3852	1	walking_distance	2.55	km	apple_health_import	2022-12-25 00:00:00+00
3853	1	walking_distance	1.11	km	apple_health_import	2022-12-26 00:00:00+00
3854	1	walking_distance	5.42	km	apple_health_import	2022-12-27 00:00:00+00
3855	1	walking_distance	1.12	km	apple_health_import	2022-12-28 00:00:00+00
3856	1	walking_distance	1.32	km	apple_health_import	2022-12-29 00:00:00+00
3857	1	walking_distance	2.69	km	apple_health_import	2022-12-30 00:00:00+00
3858	1	walking_distance	2.05	km	apple_health_import	2022-12-31 00:00:00+00
3859	1	walking_distance	1.53	km	apple_health_import	2023-01-01 00:00:00+00
3860	1	walking_distance	0.74	km	apple_health_import	2023-01-02 00:00:00+00
3861	1	walking_distance	10.20	km	apple_health_import	2023-01-03 00:00:00+00
3862	1	walking_distance	10.72	km	apple_health_import	2023-01-04 00:00:00+00
3863	1	walking_distance	1.47	km	apple_health_import	2023-01-05 00:00:00+00
3864	1	walking_distance	4.91	km	apple_health_import	2023-01-06 00:00:00+00
3865	1	walking_distance	1.15	km	apple_health_import	2023-01-07 00:00:00+00
3866	1	walking_distance	0.30	km	apple_health_import	2023-01-08 00:00:00+00
3867	1	walking_distance	9.51	km	apple_health_import	2023-01-09 00:00:00+00
3868	1	walking_distance	12.82	km	apple_health_import	2023-01-10 00:00:00+00
3869	1	walking_distance	9.21	km	apple_health_import	2023-01-11 00:00:00+00
3870	1	walking_distance	11.38	km	apple_health_import	2023-01-12 00:00:00+00
3871	1	walking_distance	10.50	km	apple_health_import	2023-01-13 00:00:00+00
3872	1	walking_distance	9.20	km	apple_health_import	2023-01-14 00:00:00+00
3873	1	walking_distance	0.77	km	apple_health_import	2023-01-15 00:00:00+00
3874	1	walking_distance	16.69	km	apple_health_import	2023-01-16 00:00:00+00
3875	1	walking_distance	14.12	km	apple_health_import	2023-01-17 00:00:00+00
3876	1	walking_distance	10.18	km	apple_health_import	2023-01-18 00:00:00+00
3877	1	walking_distance	12.51	km	apple_health_import	2023-01-19 00:00:00+00
3878	1	walking_distance	11.54	km	apple_health_import	2023-01-20 00:00:00+00
3879	1	walking_distance	12.00	km	apple_health_import	2023-01-21 00:00:00+00
3880	1	walking_distance	2.64	km	apple_health_import	2023-01-22 00:00:00+00
3881	1	walking_distance	7.82	km	apple_health_import	2023-01-23 00:00:00+00
3882	1	walking_distance	8.48	km	apple_health_import	2023-01-24 00:00:00+00
3883	1	walking_distance	7.24	km	apple_health_import	2023-01-25 00:00:00+00
3884	1	walking_distance	12.18	km	apple_health_import	2023-01-26 00:00:00+00
3885	1	walking_distance	10.82	km	apple_health_import	2023-01-27 00:00:00+00
3886	1	walking_distance	1.38	km	apple_health_import	2023-01-28 00:00:00+00
3887	1	walking_distance	0.80	km	apple_health_import	2023-01-29 00:00:00+00
3888	1	walking_distance	8.40	km	apple_health_import	2023-01-30 00:00:00+00
3889	1	walking_distance	12.16	km	apple_health_import	2023-01-31 00:00:00+00
3890	1	walking_distance	8.49	km	apple_health_import	2023-02-01 00:00:00+00
3891	1	walking_distance	11.59	km	apple_health_import	2023-02-02 00:00:00+00
3892	1	walking_distance	10.92	km	apple_health_import	2023-02-03 00:00:00+00
3893	1	walking_distance	7.03	km	apple_health_import	2023-02-04 00:00:00+00
3894	1	walking_distance	0.74	km	apple_health_import	2023-02-05 00:00:00+00
3895	1	walking_distance	9.92	km	apple_health_import	2023-02-06 00:00:00+00
3896	1	walking_distance	9.89	km	apple_health_import	2023-02-07 00:00:00+00
3897	1	walking_distance	10.72	km	apple_health_import	2023-02-08 00:00:00+00
3898	1	walking_distance	10.84	km	apple_health_import	2023-02-09 00:00:00+00
3899	1	walking_distance	10.16	km	apple_health_import	2023-02-10 00:00:00+00
3900	1	walking_distance	6.53	km	apple_health_import	2023-02-11 00:00:00+00
3901	1	walking_distance	1.45	km	apple_health_import	2023-02-12 00:00:00+00
3902	1	walking_distance	3.82	km	apple_health_import	2023-02-13 00:00:00+00
3903	1	walking_distance	13.77	km	apple_health_import	2023-02-14 00:00:00+00
3904	1	walking_distance	9.92	km	apple_health_import	2023-02-15 00:00:00+00
3905	1	walking_distance	9.18	km	apple_health_import	2023-02-16 00:00:00+00
3906	1	walking_distance	6.42	km	apple_health_import	2023-02-17 00:00:00+00
3907	1	walking_distance	5.38	km	apple_health_import	2023-02-18 00:00:00+00
3908	1	walking_distance	0.33	km	apple_health_import	2023-02-19 00:00:00+00
3909	1	walking_distance	4.84	km	apple_health_import	2023-02-20 00:00:00+00
3910	1	walking_distance	11.02	km	apple_health_import	2023-02-21 00:00:00+00
3911	1	walking_distance	12.61	km	apple_health_import	2023-02-22 00:00:00+00
3912	1	walking_distance	6.87	km	apple_health_import	2023-02-23 00:00:00+00
3913	1	walking_distance	10.64	km	apple_health_import	2023-02-24 00:00:00+00
3914	1	walking_distance	2.76	km	apple_health_import	2023-02-25 00:00:00+00
3915	1	walking_distance	0.25	km	apple_health_import	2023-02-26 00:00:00+00
3916	1	walking_distance	7.99	km	apple_health_import	2023-02-27 00:00:00+00
3917	1	walking_distance	10.95	km	apple_health_import	2023-02-28 00:00:00+00
3918	1	walking_distance	9.35	km	apple_health_import	2023-03-01 00:00:00+00
3919	1	walking_distance	3.27	km	apple_health_import	2023-03-02 00:00:00+00
3920	1	walking_distance	9.59	km	apple_health_import	2023-03-03 00:00:00+00
3921	1	walking_distance	6.35	km	apple_health_import	2023-03-04 00:00:00+00
3922	1	walking_distance	0.95	km	apple_health_import	2023-03-05 00:00:00+00
3923	1	walking_distance	6.80	km	apple_health_import	2023-03-06 00:00:00+00
3924	1	walking_distance	10.26	km	apple_health_import	2023-03-07 00:00:00+00
3925	1	walking_distance	8.67	km	apple_health_import	2023-03-08 00:00:00+00
3926	1	walking_distance	10.94	km	apple_health_import	2023-03-09 00:00:00+00
3927	1	walking_distance	13.16	km	apple_health_import	2023-03-10 00:00:00+00
3928	1	walking_distance	5.17	km	apple_health_import	2023-03-11 00:00:00+00
3929	1	walking_distance	13.04	km	apple_health_import	2023-03-12 00:00:00+00
3930	1	walking_distance	0.48	km	apple_health_import	2023-03-13 00:00:00+00
3931	1	walking_distance	3.20	km	apple_health_import	2023-03-14 00:00:00+00
3932	1	walking_distance	9.88	km	apple_health_import	2023-03-15 00:00:00+00
3933	1	walking_distance	5.25	km	apple_health_import	2023-03-16 00:00:00+00
3934	1	walking_distance	6.56	km	apple_health_import	2023-03-17 00:00:00+00
3935	1	walking_distance	4.44	km	apple_health_import	2023-03-18 00:00:00+00
3936	1	walking_distance	0.75	km	apple_health_import	2023-03-19 00:00:00+00
3937	1	walking_distance	7.34	km	apple_health_import	2023-03-20 00:00:00+00
3938	1	walking_distance	7.01	km	apple_health_import	2023-03-21 00:00:00+00
3939	1	walking_distance	8.99	km	apple_health_import	2023-03-22 00:00:00+00
3940	1	walking_distance	7.51	km	apple_health_import	2023-03-23 00:00:00+00
3941	1	walking_distance	4.70	km	apple_health_import	2023-03-24 00:00:00+00
3942	1	walking_distance	0.29	km	apple_health_import	2023-03-25 00:00:00+00
3943	1	walking_distance	1.48	km	apple_health_import	2023-03-26 00:00:00+00
3944	1	walking_distance	5.86	km	apple_health_import	2023-03-26 23:00:00+00
3945	1	walking_distance	7.58	km	apple_health_import	2023-03-27 23:00:00+00
3946	1	walking_distance	5.88	km	apple_health_import	2023-03-28 23:00:00+00
3947	1	walking_distance	9.16	km	apple_health_import	2023-03-29 23:00:00+00
3948	1	walking_distance	10.32	km	apple_health_import	2023-03-30 23:00:00+00
3949	1	walking_distance	6.42	km	apple_health_import	2023-03-31 23:00:00+00
3950	1	walking_distance	0.00	km	apple_health_import	2023-04-01 23:00:00+00
3951	1	walking_distance	2.64	km	apple_health_import	2023-04-02 23:00:00+00
3952	1	walking_distance	8.81	km	apple_health_import	2023-04-03 23:00:00+00
3953	1	walking_distance	8.59	km	apple_health_import	2023-04-04 23:00:00+00
3954	1	walking_distance	7.50	km	apple_health_import	2023-04-05 23:00:00+00
3955	1	walking_distance	6.38	km	apple_health_import	2023-04-06 23:00:00+00
3956	1	walking_distance	1.81	km	apple_health_import	2023-04-07 23:00:00+00
3957	1	walking_distance	2.27	km	apple_health_import	2023-04-08 23:00:00+00
3958	1	walking_distance	2.22	km	apple_health_import	2023-04-09 23:00:00+00
3959	1	walking_distance	10.17	km	apple_health_import	2023-04-10 23:00:00+00
3960	1	walking_distance	15.83	km	apple_health_import	2023-04-11 23:00:00+00
3961	1	walking_distance	15.38	km	apple_health_import	2023-04-12 23:00:00+00
3962	1	walking_distance	11.27	km	apple_health_import	2023-04-13 23:00:00+00
3963	1	walking_distance	1.57	km	apple_health_import	2023-04-14 23:00:00+00
3964	1	walking_distance	0.12	km	apple_health_import	2023-04-15 23:00:00+00
3965	1	walking_distance	6.00	km	apple_health_import	2023-04-16 23:00:00+00
3966	1	walking_distance	13.38	km	apple_health_import	2023-04-17 23:00:00+00
3967	1	walking_distance	8.74	km	apple_health_import	2023-04-18 23:00:00+00
3968	1	walking_distance	9.77	km	apple_health_import	2023-04-19 23:00:00+00
3969	1	walking_distance	15.41	km	apple_health_import	2023-04-20 23:00:00+00
3970	1	walking_distance	4.17	km	apple_health_import	2023-04-21 23:00:00+00
3971	1	walking_distance	2.50	km	apple_health_import	2023-04-22 23:00:00+00
3972	1	walking_distance	5.48	km	apple_health_import	2023-04-23 23:00:00+00
3973	1	walking_distance	8.06	km	apple_health_import	2023-04-24 23:00:00+00
3974	1	walking_distance	15.99	km	apple_health_import	2023-04-25 23:00:00+00
3975	1	walking_distance	8.30	km	apple_health_import	2023-04-26 23:00:00+00
3976	1	walking_distance	8.88	km	apple_health_import	2023-04-27 23:00:00+00
3977	1	walking_distance	10.93	km	apple_health_import	2023-04-28 23:00:00+00
3978	1	walking_distance	4.38	km	apple_health_import	2023-04-29 23:00:00+00
3979	1	walking_distance	8.83	km	apple_health_import	2023-04-30 23:00:00+00
3980	1	walking_distance	7.70	km	apple_health_import	2023-05-01 23:00:00+00
3981	1	walking_distance	10.54	km	apple_health_import	2023-05-03 23:00:00+00
3982	1	walking_distance	12.88	km	apple_health_import	2023-05-04 23:00:00+00
3983	1	walking_distance	7.12	km	apple_health_import	2023-05-05 23:00:00+00
3984	1	walking_distance	14.87	km	apple_health_import	2023-05-06 23:00:00+00
3985	1	walking_distance	1.04	km	apple_health_import	2023-05-07 23:00:00+00
3986	1	walking_distance	11.05	km	apple_health_import	2023-05-08 23:00:00+00
3987	1	walking_distance	8.48	km	apple_health_import	2023-05-09 23:00:00+00
3988	1	walking_distance	7.68	km	apple_health_import	2023-05-10 23:00:00+00
3989	1	walking_distance	10.60	km	apple_health_import	2023-05-11 23:00:00+00
3990	1	walking_distance	3.93	km	apple_health_import	2023-05-12 23:00:00+00
3991	1	walking_distance	9.19	km	apple_health_import	2023-05-13 23:00:00+00
3992	1	walking_distance	2.72	km	apple_health_import	2023-05-14 23:00:00+00
3993	1	walking_distance	13.05	km	apple_health_import	2023-05-15 23:00:00+00
3994	1	walking_distance	14.28	km	apple_health_import	2023-05-16 23:00:00+00
3995	1	walking_distance	10.77	km	apple_health_import	2023-05-17 23:00:00+00
3996	1	walking_distance	10.59	km	apple_health_import	2023-05-18 23:00:00+00
3997	1	walking_distance	11.58	km	apple_health_import	2023-05-19 23:00:00+00
3998	1	walking_distance	6.77	km	apple_health_import	2023-05-20 23:00:00+00
3999	1	walking_distance	10.46	km	apple_health_import	2023-05-21 23:00:00+00
4000	1	walking_distance	12.64	km	apple_health_import	2023-05-22 23:00:00+00
4001	1	walking_distance	8.66	km	apple_health_import	2023-05-23 23:00:00+00
4002	1	walking_distance	6.36	km	apple_health_import	2023-05-24 23:00:00+00
4003	1	walking_distance	12.67	km	apple_health_import	2023-05-25 23:00:00+00
4004	1	walking_distance	1.66	km	apple_health_import	2023-05-26 23:00:00+00
4005	1	walking_distance	5.52	km	apple_health_import	2023-05-27 23:00:00+00
4006	1	walking_distance	4.81	km	apple_health_import	2023-05-28 23:00:00+00
4007	1	walking_distance	9.09	km	apple_health_import	2023-05-29 23:00:00+00
4008	1	walking_distance	8.68	km	apple_health_import	2023-05-30 23:00:00+00
4009	1	walking_distance	6.91	km	apple_health_import	2023-05-31 23:00:00+00
4010	1	walking_distance	6.27	km	apple_health_import	2023-06-01 23:00:00+00
4011	1	walking_distance	8.64	km	apple_health_import	2023-06-02 23:00:00+00
4012	1	walking_distance	3.42	km	apple_health_import	2023-06-03 23:00:00+00
4013	1	walking_distance	2.21	km	apple_health_import	2023-06-04 23:00:00+00
4014	1	walking_distance	9.41	km	apple_health_import	2023-06-05 23:00:00+00
4015	1	walking_distance	8.53	km	apple_health_import	2023-06-06 23:00:00+00
4016	1	walking_distance	7.83	km	apple_health_import	2023-06-07 23:00:00+00
4017	1	walking_distance	7.48	km	apple_health_import	2023-06-08 23:00:00+00
4018	1	walking_distance	7.06	km	apple_health_import	2023-06-09 23:00:00+00
4019	1	walking_distance	0.50	km	apple_health_import	2023-06-10 23:00:00+00
4020	1	walking_distance	7.48	km	apple_health_import	2023-06-11 23:00:00+00
4021	1	walking_distance	6.57	km	apple_health_import	2023-06-12 23:00:00+00
4022	1	walking_distance	7.70	km	apple_health_import	2023-06-13 23:00:00+00
4023	1	walking_distance	8.59	km	apple_health_import	2023-06-14 23:00:00+00
4024	1	walking_distance	6.90	km	apple_health_import	2023-06-15 23:00:00+00
4025	1	walking_distance	1.21	km	apple_health_import	2023-06-16 23:00:00+00
4026	1	walking_distance	1.26	km	apple_health_import	2023-06-17 23:00:00+00
4027	1	walking_distance	0.60	km	apple_health_import	2023-06-18 23:00:00+00
4028	1	walking_distance	9.41	km	apple_health_import	2023-06-19 23:00:00+00
4029	1	walking_distance	6.65	km	apple_health_import	2023-06-20 23:00:00+00
4030	1	walking_distance	1.99	km	apple_health_import	2023-06-21 23:00:00+00
4031	1	walking_distance	1.33	km	apple_health_import	2023-06-22 23:00:00+00
4032	1	walking_distance	7.62	km	apple_health_import	2023-06-23 23:00:00+00
4033	1	walking_distance	6.48	km	apple_health_import	2023-06-24 23:00:00+00
4034	1	walking_distance	3.81	km	apple_health_import	2023-06-25 23:00:00+00
4035	1	walking_distance	10.59	km	apple_health_import	2023-06-26 23:00:00+00
4036	1	walking_distance	11.43	km	apple_health_import	2023-06-27 23:00:00+00
4037	1	walking_distance	6.98	km	apple_health_import	2023-06-28 23:00:00+00
4038	1	walking_distance	9.65	km	apple_health_import	2023-06-29 23:00:00+00
4039	1	walking_distance	4.23	km	apple_health_import	2023-06-30 23:00:00+00
4040	1	walking_distance	4.32	km	apple_health_import	2023-07-01 23:00:00+00
4041	1	walking_distance	7.74	km	apple_health_import	2023-07-02 23:00:00+00
4042	1	walking_distance	7.26	km	apple_health_import	2023-07-03 23:00:00+00
4043	1	walking_distance	9.04	km	apple_health_import	2023-07-04 23:00:00+00
4044	1	walking_distance	0.06	km	apple_health_import	2023-07-05 23:00:00+00
4045	1	walking_distance	3.80	km	apple_health_import	2023-07-06 23:00:00+00
4046	1	walking_distance	8.90	km	apple_health_import	2023-07-07 23:00:00+00
4047	1	walking_distance	3.55	km	apple_health_import	2023-07-08 23:00:00+00
4048	1	walking_distance	9.51	km	apple_health_import	2023-07-09 23:00:00+00
4049	1	walking_distance	8.41	km	apple_health_import	2023-07-10 23:00:00+00
4050	1	walking_distance	3.18	km	apple_health_import	2023-07-11 23:00:00+00
4051	1	walking_distance	6.80	km	apple_health_import	2023-07-12 23:00:00+00
4052	1	walking_distance	12.41	km	apple_health_import	2023-07-13 23:00:00+00
4053	1	walking_distance	2.11	km	apple_health_import	2023-07-14 23:00:00+00
4054	1	walking_distance	8.41	km	apple_health_import	2023-07-15 23:00:00+00
4055	1	walking_distance	2.39	km	apple_health_import	2023-07-16 23:00:00+00
4056	1	walking_distance	5.99	km	apple_health_import	2023-07-17 23:00:00+00
4057	1	walking_distance	7.02	km	apple_health_import	2023-07-18 23:00:00+00
4058	1	walking_distance	8.47	km	apple_health_import	2023-07-19 23:00:00+00
4059	1	walking_distance	4.49	km	apple_health_import	2023-07-20 23:00:00+00
4060	1	walking_distance	3.48	km	apple_health_import	2023-07-21 23:00:00+00
4061	1	walking_distance	2.43	km	apple_health_import	2023-07-22 23:00:00+00
4062	1	walking_distance	8.70	km	apple_health_import	2023-07-23 23:00:00+00
4063	1	walking_distance	8.26	km	apple_health_import	2023-07-24 23:00:00+00
4064	1	walking_distance	7.07	km	apple_health_import	2023-07-25 23:00:00+00
4065	1	walking_distance	8.56	km	apple_health_import	2023-07-26 23:00:00+00
4066	1	walking_distance	10.05	km	apple_health_import	2023-07-27 23:00:00+00
4067	1	walking_distance	4.68	km	apple_health_import	2023-07-28 23:00:00+00
4068	1	walking_distance	3.46	km	apple_health_import	2023-07-29 23:00:00+00
4069	1	walking_distance	8.70	km	apple_health_import	2023-07-30 23:00:00+00
4070	1	walking_distance	7.19	km	apple_health_import	2023-07-31 23:00:00+00
4071	1	walking_distance	8.81	km	apple_health_import	2023-08-01 23:00:00+00
4072	1	walking_distance	9.34	km	apple_health_import	2023-08-02 23:00:00+00
4073	1	walking_distance	8.23	km	apple_health_import	2023-08-03 23:00:00+00
4074	1	walking_distance	0.96	km	apple_health_import	2023-08-04 23:00:00+00
4075	1	walking_distance	2.85	km	apple_health_import	2023-08-05 23:00:00+00
4076	1	walking_distance	4.00	km	apple_health_import	2023-08-06 23:00:00+00
4077	1	walking_distance	8.47	km	apple_health_import	2023-08-07 23:00:00+00
4078	1	walking_distance	6.34	km	apple_health_import	2023-08-08 23:00:00+00
4079	1	walking_distance	5.66	km	apple_health_import	2023-08-09 23:00:00+00
4080	1	walking_distance	5.90	km	apple_health_import	2023-08-10 23:00:00+00
4081	1	walking_distance	11.78	km	apple_health_import	2023-08-11 23:00:00+00
4082	1	walking_distance	3.04	km	apple_health_import	2023-08-12 23:00:00+00
4083	1	walking_distance	3.99	km	apple_health_import	2023-08-13 23:00:00+00
4084	1	walking_distance	8.43	km	apple_health_import	2023-08-14 23:00:00+00
4085	1	walking_distance	10.40	km	apple_health_import	2023-08-15 23:00:00+00
4086	1	walking_distance	10.28	km	apple_health_import	2023-08-16 23:00:00+00
4087	1	walking_distance	9.81	km	apple_health_import	2023-08-17 23:00:00+00
4088	1	walking_distance	3.39	km	apple_health_import	2023-08-18 23:00:00+00
4089	1	walking_distance	2.93	km	apple_health_import	2023-08-19 23:00:00+00
4090	1	walking_distance	9.90	km	apple_health_import	2023-08-20 23:00:00+00
4091	1	walking_distance	9.20	km	apple_health_import	2023-08-21 23:00:00+00
4092	1	walking_distance	13.10	km	apple_health_import	2023-08-22 23:00:00+00
4093	1	walking_distance	8.89	km	apple_health_import	2023-08-23 23:00:00+00
4094	1	walking_distance	5.17	km	apple_health_import	2023-08-24 23:00:00+00
4095	1	walking_distance	2.66	km	apple_health_import	2023-08-25 23:00:00+00
4096	1	walking_distance	1.21	km	apple_health_import	2023-08-26 23:00:00+00
4097	1	walking_distance	0.90	km	apple_health_import	2023-08-27 23:00:00+00
4098	1	walking_distance	1.18	km	apple_health_import	2023-08-28 23:00:00+00
4099	1	walking_distance	1.61	km	apple_health_import	2023-08-29 23:00:00+00
4100	1	walking_distance	1.38	km	apple_health_import	2023-08-30 23:00:00+00
4101	1	walking_distance	0.96	km	apple_health_import	2023-08-31 23:00:00+00
4102	1	walking_distance	4.14	km	apple_health_import	2023-09-01 23:00:00+00
4103	1	walking_distance	6.60	km	apple_health_import	2023-09-02 23:00:00+00
4104	1	walking_distance	1.55	km	apple_health_import	2023-09-03 23:00:00+00
4105	1	walking_distance	0.77	km	apple_health_import	2023-09-04 23:00:00+00
4106	1	walking_distance	3.28	km	apple_health_import	2023-09-05 23:00:00+00
4107	1	walking_distance	4.78	km	apple_health_import	2023-09-06 23:00:00+00
4108	1	walking_distance	4.48	km	apple_health_import	2023-09-07 23:00:00+00
4109	1	walking_distance	3.12	km	apple_health_import	2023-09-08 23:00:00+00
4110	1	walking_distance	5.27	km	apple_health_import	2023-09-09 23:00:00+00
4111	1	walking_distance	8.05	km	apple_health_import	2023-09-10 23:00:00+00
4112	1	walking_distance	1.06	km	apple_health_import	2023-09-11 23:00:00+00
4113	1	walking_distance	0.82	km	apple_health_import	2023-09-12 23:00:00+00
4114	1	walking_distance	1.13	km	apple_health_import	2023-09-13 23:00:00+00
4115	1	walking_distance	1.41	km	apple_health_import	2023-09-14 23:00:00+00
4116	1	walking_distance	1.06	km	apple_health_import	2023-09-15 23:00:00+00
4117	1	walking_distance	0.07	km	apple_health_import	2023-09-16 23:00:00+00
4118	1	walking_distance	2.69	km	apple_health_import	2023-09-17 23:00:00+00
4119	1	walking_distance	3.64	km	apple_health_import	2023-09-18 23:00:00+00
4120	1	walking_distance	1.58	km	apple_health_import	2023-09-19 23:00:00+00
4121	1	walking_distance	0.58	km	apple_health_import	2023-09-20 23:00:00+00
4122	1	walking_distance	1.40	km	apple_health_import	2023-09-21 23:00:00+00
4123	1	walking_distance	3.63	km	apple_health_import	2023-09-22 23:00:00+00
4124	1	walking_distance	1.56	km	apple_health_import	2023-09-23 23:00:00+00
4125	1	walking_distance	0.95	km	apple_health_import	2023-09-24 23:00:00+00
4126	1	walking_distance	1.26	km	apple_health_import	2023-09-25 23:00:00+00
4127	1	walking_distance	0.71	km	apple_health_import	2023-09-26 23:00:00+00
4128	1	walking_distance	1.85	km	apple_health_import	2023-09-27 23:00:00+00
4129	1	walking_distance	3.45	km	apple_health_import	2023-09-28 23:00:00+00
4130	1	walking_distance	0.85	km	apple_health_import	2023-09-29 23:00:00+00
4131	1	walking_distance	1.43	km	apple_health_import	2023-09-30 23:00:00+00
4132	1	walking_distance	2.42	km	apple_health_import	2023-10-01 23:00:00+00
4133	1	walking_distance	12.14	km	apple_health_import	2023-10-02 23:00:00+00
4134	1	walking_distance	2.26	km	apple_health_import	2023-10-03 23:00:00+00
4135	1	walking_distance	2.89	km	apple_health_import	2023-10-04 23:00:00+00
4136	1	walking_distance	1.17	km	apple_health_import	2023-10-05 23:00:00+00
4137	1	walking_distance	6.55	km	apple_health_import	2023-10-06 23:00:00+00
4138	1	walking_distance	2.09	km	apple_health_import	2023-10-07 23:00:00+00
4139	1	walking_distance	8.19	km	apple_health_import	2023-10-08 23:00:00+00
4140	1	walking_distance	0.44	km	apple_health_import	2023-10-09 23:00:00+00
4141	1	walking_distance	1.88	km	apple_health_import	2023-10-10 23:00:00+00
4142	1	walking_distance	3.50	km	apple_health_import	2023-10-11 23:00:00+00
4143	1	walking_distance	6.14	km	apple_health_import	2023-10-12 23:00:00+00
4144	1	walking_distance	2.76	km	apple_health_import	2023-10-13 23:00:00+00
4145	1	walking_distance	0.69	km	apple_health_import	2023-10-14 23:00:00+00
4146	1	walking_distance	0.61	km	apple_health_import	2023-10-15 23:00:00+00
4147	1	walking_distance	1.99	km	apple_health_import	2023-10-16 23:00:00+00
4148	1	walking_distance	1.06	km	apple_health_import	2023-10-17 23:00:00+00
4149	1	walking_distance	5.23	km	apple_health_import	2023-10-18 23:00:00+00
4150	1	walking_distance	4.95	km	apple_health_import	2023-10-19 23:00:00+00
4151	1	walking_distance	5.53	km	apple_health_import	2023-10-20 23:00:00+00
4152	1	walking_distance	7.69	km	apple_health_import	2023-10-21 23:00:00+00
4153	1	walking_distance	8.10	km	apple_health_import	2023-10-22 23:00:00+00
4154	1	walking_distance	2.47	km	apple_health_import	2023-10-23 23:00:00+00
4155	1	walking_distance	4.89	km	apple_health_import	2023-10-24 23:00:00+00
4156	1	walking_distance	7.30	km	apple_health_import	2023-10-25 23:00:00+00
4157	1	walking_distance	5.06	km	apple_health_import	2023-10-26 23:00:00+00
4158	1	walking_distance	10.78	km	apple_health_import	2023-10-27 23:00:00+00
4159	1	walking_distance	6.80	km	apple_health_import	2023-10-28 23:00:00+00
4160	1	walking_distance	8.79	km	apple_health_import	2023-10-30 00:00:00+00
4161	1	walking_distance	1.20	km	apple_health_import	2023-10-31 00:00:00+00
4162	1	walking_distance	2.36	km	apple_health_import	2023-11-01 00:00:00+00
4163	1	walking_distance	0.53	km	apple_health_import	2023-11-02 00:00:00+00
4164	1	walking_distance	3.06	km	apple_health_import	2023-11-03 00:00:00+00
4165	1	walking_distance	1.50	km	apple_health_import	2023-11-04 00:00:00+00
4166	1	walking_distance	0.95	km	apple_health_import	2023-11-05 00:00:00+00
4167	1	walking_distance	2.75	km	apple_health_import	2023-11-06 00:00:00+00
4168	1	walking_distance	1.04	km	apple_health_import	2023-11-07 00:00:00+00
4169	1	walking_distance	0.85	km	apple_health_import	2023-11-08 00:00:00+00
4170	1	walking_distance	0.66	km	apple_health_import	2023-11-09 00:00:00+00
4171	1	walking_distance	2.71	km	apple_health_import	2023-11-10 00:00:00+00
4172	1	walking_distance	1.63	km	apple_health_import	2023-11-11 00:00:00+00
4173	1	walking_distance	1.48	km	apple_health_import	2023-11-12 00:00:00+00
4174	1	walking_distance	2.45	km	apple_health_import	2023-11-13 00:00:00+00
4175	1	walking_distance	3.44	km	apple_health_import	2023-11-14 00:00:00+00
4176	1	walking_distance	2.47	km	apple_health_import	2023-11-15 00:00:00+00
4177	1	walking_distance	3.06	km	apple_health_import	2023-11-16 00:00:00+00
4178	1	walking_distance	1.45	km	apple_health_import	2023-11-17 00:00:00+00
4179	1	walking_distance	3.95	km	apple_health_import	2023-11-18 00:00:00+00
4180	1	walking_distance	1.54	km	apple_health_import	2023-11-19 00:00:00+00
4181	1	walking_distance	2.13	km	apple_health_import	2023-11-20 00:00:00+00
4182	1	walking_distance	4.04	km	apple_health_import	2023-11-21 00:00:00+00
4183	1	walking_distance	2.70	km	apple_health_import	2023-11-22 00:00:00+00
4184	1	walking_distance	2.68	km	apple_health_import	2023-11-23 00:00:00+00
4185	1	walking_distance	0.55	km	apple_health_import	2023-11-24 00:00:00+00
4186	1	walking_distance	3.49	km	apple_health_import	2023-11-25 00:00:00+00
4187	1	walking_distance	4.00	km	apple_health_import	2023-11-26 00:00:00+00
4188	1	walking_distance	1.92	km	apple_health_import	2023-11-27 00:00:00+00
4189	1	walking_distance	5.15	km	apple_health_import	2023-11-28 00:00:00+00
4190	1	walking_distance	2.32	km	apple_health_import	2023-11-29 00:00:00+00
4191	1	walking_distance	4.73	km	apple_health_import	2023-11-30 00:00:00+00
4192	1	walking_distance	0.73	km	apple_health_import	2023-12-01 00:00:00+00
4193	1	walking_distance	2.86	km	apple_health_import	2023-12-02 00:00:00+00
4194	1	walking_distance	1.72	km	apple_health_import	2023-12-03 00:00:00+00
4195	1	walking_distance	9.69	km	apple_health_import	2023-12-04 00:00:00+00
4196	1	walking_distance	12.40	km	apple_health_import	2023-12-05 00:00:00+00
4197	1	walking_distance	10.51	km	apple_health_import	2023-12-06 00:00:00+00
4198	1	walking_distance	16.21	km	apple_health_import	2023-12-07 00:00:00+00
4199	1	walking_distance	1.72	km	apple_health_import	2023-12-08 00:00:00+00
4200	1	walking_distance	1.10	km	apple_health_import	2023-12-09 00:00:00+00
4201	1	walking_distance	0.62	km	apple_health_import	2023-12-10 00:00:00+00
4202	1	walking_distance	13.90	km	apple_health_import	2023-12-11 00:00:00+00
4203	1	walking_distance	11.75	km	apple_health_import	2023-12-12 00:00:00+00
4204	1	walking_distance	3.10	km	apple_health_import	2023-12-13 00:00:00+00
4205	1	walking_distance	20.02	km	apple_health_import	2023-12-14 00:00:00+00
4206	1	walking_distance	5.81	km	apple_health_import	2023-12-15 00:00:00+00
4207	1	walking_distance	15.36	km	apple_health_import	2023-12-16 00:00:00+00
4208	1	walking_distance	8.01	km	apple_health_import	2023-12-17 00:00:00+00
4209	1	walking_distance	17.24	km	apple_health_import	2023-12-18 00:00:00+00
4210	1	walking_distance	23.83	km	apple_health_import	2023-12-19 00:00:00+00
4211	1	walking_distance	5.49	km	apple_health_import	2023-12-20 00:00:00+00
4212	1	walking_distance	13.70	km	apple_health_import	2023-12-21 00:00:00+00
4213	1	walking_distance	10.76	km	apple_health_import	2023-12-22 00:00:00+00
4214	1	walking_distance	12.80	km	apple_health_import	2023-12-23 00:00:00+00
4215	1	walking_distance	0.50	km	apple_health_import	2023-12-24 00:00:00+00
4216	1	walking_distance	1.42	km	apple_health_import	2023-12-25 00:00:00+00
4217	1	walking_distance	10.74	km	apple_health_import	2023-12-26 00:00:00+00
4218	1	walking_distance	5.30	km	apple_health_import	2023-12-27 00:00:00+00
4219	1	walking_distance	13.70	km	apple_health_import	2023-12-28 00:00:00+00
4220	1	walking_distance	11.26	km	apple_health_import	2023-12-29 00:00:00+00
4221	1	walking_distance	14.16	km	apple_health_import	2023-12-30 00:00:00+00
4222	1	walking_distance	8.27	km	apple_health_import	2023-12-31 00:00:00+00
4223	1	walking_distance	2.09	km	apple_health_import	2024-01-01 00:00:00+00
4224	1	walking_distance	11.53	km	apple_health_import	2024-01-02 00:00:00+00
4225	1	walking_distance	12.13	km	apple_health_import	2024-01-03 00:00:00+00
4226	1	walking_distance	9.71	km	apple_health_import	2024-01-04 00:00:00+00
4227	1	walking_distance	12.98	km	apple_health_import	2024-01-05 00:00:00+00
4228	1	walking_distance	15.85	km	apple_health_import	2024-01-06 00:00:00+00
4229	1	walking_distance	3.07	km	apple_health_import	2024-01-07 00:00:00+00
4230	1	walking_distance	12.86	km	apple_health_import	2024-01-08 00:00:00+00
4231	1	walking_distance	2.06	km	apple_health_import	2024-01-09 00:00:00+00
4232	1	walking_distance	0.48	km	apple_health_import	2024-01-10 00:00:00+00
4233	1	walking_distance	2.47	km	apple_health_import	2024-01-11 00:00:00+00
4234	1	walking_distance	3.18	km	apple_health_import	2024-01-12 00:00:00+00
4235	1	walking_distance	1.02	km	apple_health_import	2024-01-13 00:00:00+00
4236	1	weight	56.00	kg	apple_health_import	2017-08-20 23:00:00+00
4237	1	weight	65.00	kg	apple_health_import	2022-07-13 23:00:00+00
4238	1	weight	65.00	kg	apple_health_import	2022-07-26 23:00:00+00
4239	1	weight	59.00	kg	apple_health_import	2023-09-18 23:00:00+00
4240	1	weight	214.00	kg	apple_health_import	2023-12-06 00:00:00+00
4241	1	resting_hr	52.00	bpm	apple_health_import	2022-07-19 23:00:00+00
4242	1	resting_hr	50.00	bpm	apple_health_import	2022-07-20 23:00:00+00
4243	1	resting_hr	50.00	bpm	apple_health_import	2022-07-22 23:00:00+00
4244	1	resting_hr	50.00	bpm	apple_health_import	2022-07-23 23:00:00+00
4245	1	resting_hr	53.00	bpm	apple_health_import	2022-07-24 23:00:00+00
4246	1	resting_hr	46.00	bpm	apple_health_import	2022-07-27 23:00:00+00
4247	1	resting_hr	58.00	bpm	apple_health_import	2022-07-28 23:00:00+00
4248	1	resting_hr	49.00	bpm	apple_health_import	2022-07-29 23:00:00+00
4249	1	resting_hr	39.00	bpm	apple_health_import	2022-07-30 23:00:00+00
4250	1	resting_hr	57.00	bpm	apple_health_import	2022-07-31 23:00:00+00
4251	1	resting_hr	67.00	bpm	apple_health_import	2022-08-01 23:00:00+00
4252	1	resting_hr	79.00	bpm	apple_health_import	2022-08-02 23:00:00+00
4253	1	resting_hr	49.00	bpm	apple_health_import	2022-08-03 23:00:00+00
4254	1	resting_hr	64.00	bpm	apple_health_import	2022-08-04 23:00:00+00
4255	1	resting_hr	58.00	bpm	apple_health_import	2022-08-05 23:00:00+00
4256	1	resting_hr	58.00	bpm	apple_health_import	2022-08-06 23:00:00+00
4257	1	resting_hr	43.00	bpm	apple_health_import	2022-08-07 23:00:00+00
4258	1	resting_hr	57.00	bpm	apple_health_import	2022-08-11 23:00:00+00
4259	1	resting_hr	42.00	bpm	apple_health_import	2022-08-12 23:00:00+00
4260	1	resting_hr	42.00	bpm	apple_health_import	2022-08-13 23:00:00+00
4261	1	resting_hr	55.00	bpm	apple_health_import	2022-08-14 23:00:00+00
4262	1	resting_hr	56.00	bpm	apple_health_import	2022-08-18 23:00:00+00
4263	1	resting_hr	42.00	bpm	apple_health_import	2022-08-25 23:00:00+00
4264	1	resting_hr	39.00	bpm	apple_health_import	2022-08-26 23:00:00+00
4265	1	resting_hr	55.00	bpm	apple_health_import	2022-08-29 23:00:00+00
4266	1	resting_hr	42.00	bpm	apple_health_import	2022-08-30 23:00:00+00
4267	1	resting_hr	56.00	bpm	apple_health_import	2022-09-05 23:00:00+00
4268	1	resting_hr	65.00	bpm	apple_health_import	2022-09-08 23:00:00+00
4269	1	resting_hr	72.00	bpm	apple_health_import	2022-09-09 23:00:00+00
4270	1	resting_hr	45.00	bpm	apple_health_import	2022-09-10 23:00:00+00
4271	1	resting_hr	58.00	bpm	apple_health_import	2022-09-11 23:00:00+00
4272	1	resting_hr	57.00	bpm	apple_health_import	2022-09-12 23:00:00+00
4273	1	resting_hr	49.00	bpm	apple_health_import	2022-09-13 23:00:00+00
4274	1	resting_hr	48.00	bpm	apple_health_import	2022-09-17 23:00:00+00
4275	1	resting_hr	56.00	bpm	apple_health_import	2022-09-18 23:00:00+00
4276	1	resting_hr	54.00	bpm	apple_health_import	2022-09-19 23:00:00+00
4277	1	resting_hr	81.00	bpm	apple_health_import	2022-09-21 23:00:00+00
4278	1	resting_hr	64.00	bpm	apple_health_import	2022-09-22 23:00:00+00
4279	1	resting_hr	50.00	bpm	apple_health_import	2022-09-23 23:00:00+00
4280	1	resting_hr	70.00	bpm	apple_health_import	2022-09-25 23:00:00+00
4281	1	resting_hr	49.00	bpm	apple_health_import	2022-09-26 23:00:00+00
4282	1	resting_hr	70.00	bpm	apple_health_import	2022-09-27 23:00:00+00
4283	1	resting_hr	75.00	bpm	apple_health_import	2022-09-28 23:00:00+00
4284	1	resting_hr	66.00	bpm	apple_health_import	2022-09-29 23:00:00+00
4285	1	resting_hr	58.00	bpm	apple_health_import	2022-10-01 23:00:00+00
4286	1	resting_hr	54.00	bpm	apple_health_import	2022-10-02 23:00:00+00
4287	1	resting_hr	70.00	bpm	apple_health_import	2022-10-03 23:00:00+00
4288	1	resting_hr	69.00	bpm	apple_health_import	2022-10-04 23:00:00+00
4289	1	resting_hr	64.00	bpm	apple_health_import	2022-10-05 23:00:00+00
4290	1	resting_hr	66.00	bpm	apple_health_import	2022-10-06 23:00:00+00
4291	1	resting_hr	43.00	bpm	apple_health_import	2022-10-08 23:00:00+00
4292	1	resting_hr	59.00	bpm	apple_health_import	2022-10-09 23:00:00+00
4293	1	resting_hr	64.00	bpm	apple_health_import	2022-10-10 23:00:00+00
4294	1	resting_hr	69.00	bpm	apple_health_import	2022-10-12 23:00:00+00
4295	1	resting_hr	43.00	bpm	apple_health_import	2022-10-13 23:00:00+00
4296	1	resting_hr	58.00	bpm	apple_health_import	2022-10-14 23:00:00+00
4297	1	resting_hr	52.00	bpm	apple_health_import	2022-10-15 23:00:00+00
4298	1	resting_hr	70.00	bpm	apple_health_import	2022-10-16 23:00:00+00
4299	1	resting_hr	51.00	bpm	apple_health_import	2022-10-17 23:00:00+00
4300	1	resting_hr	68.00	bpm	apple_health_import	2022-10-18 23:00:00+00
4301	1	resting_hr	51.00	bpm	apple_health_import	2022-10-19 23:00:00+00
4302	1	resting_hr	53.00	bpm	apple_health_import	2022-10-20 23:00:00+00
4303	1	resting_hr	52.00	bpm	apple_health_import	2022-10-28 23:00:00+00
4304	1	resting_hr	55.00	bpm	apple_health_import	2022-10-29 23:00:00+00
4305	1	resting_hr	63.00	bpm	apple_health_import	2022-11-02 00:00:00+00
4306	1	resting_hr	71.00	bpm	apple_health_import	2022-11-03 00:00:00+00
4307	1	resting_hr	61.00	bpm	apple_health_import	2022-11-04 00:00:00+00
4308	1	resting_hr	45.00	bpm	apple_health_import	2022-11-05 00:00:00+00
4309	1	resting_hr	58.00	bpm	apple_health_import	2022-11-06 00:00:00+00
4310	1	resting_hr	60.00	bpm	apple_health_import	2022-11-07 00:00:00+00
4311	1	resting_hr	53.00	bpm	apple_health_import	2022-11-08 00:00:00+00
4312	1	resting_hr	69.00	bpm	apple_health_import	2022-11-09 00:00:00+00
4313	1	resting_hr	68.00	bpm	apple_health_import	2022-11-10 00:00:00+00
4314	1	resting_hr	84.00	bpm	apple_health_import	2022-11-14 00:00:00+00
4315	1	resting_hr	62.00	bpm	apple_health_import	2022-11-15 00:00:00+00
4316	1	resting_hr	71.00	bpm	apple_health_import	2022-11-16 00:00:00+00
4317	1	resting_hr	55.00	bpm	apple_health_import	2022-11-17 00:00:00+00
4318	1	resting_hr	65.00	bpm	apple_health_import	2022-11-18 00:00:00+00
4319	1	resting_hr	47.00	bpm	apple_health_import	2022-11-19 00:00:00+00
4320	1	resting_hr	60.00	bpm	apple_health_import	2022-11-20 00:00:00+00
4321	1	resting_hr	70.00	bpm	apple_health_import	2022-11-21 00:00:00+00
4322	1	resting_hr	65.00	bpm	apple_health_import	2022-11-22 00:00:00+00
4323	1	resting_hr	72.00	bpm	apple_health_import	2022-11-23 00:00:00+00
4324	1	resting_hr	75.00	bpm	apple_health_import	2022-11-24 00:00:00+00
4325	1	resting_hr	63.00	bpm	apple_health_import	2022-11-25 00:00:00+00
4326	1	resting_hr	79.00	bpm	apple_health_import	2022-11-26 00:00:00+00
4327	1	resting_hr	59.00	bpm	apple_health_import	2022-11-27 00:00:00+00
4328	1	resting_hr	79.00	bpm	apple_health_import	2022-11-28 00:00:00+00
4329	1	resting_hr	65.00	bpm	apple_health_import	2022-11-30 00:00:00+00
4330	1	resting_hr	64.00	bpm	apple_health_import	2022-12-01 00:00:00+00
4331	1	resting_hr	81.00	bpm	apple_health_import	2022-12-02 00:00:00+00
4332	1	resting_hr	52.00	bpm	apple_health_import	2022-12-03 00:00:00+00
4333	1	resting_hr	84.00	bpm	apple_health_import	2022-12-06 00:00:00+00
4334	1	resting_hr	54.00	bpm	apple_health_import	2022-12-07 00:00:00+00
4335	1	resting_hr	64.00	bpm	apple_health_import	2022-12-08 00:00:00+00
4336	1	resting_hr	56.00	bpm	apple_health_import	2022-12-09 00:00:00+00
4337	1	resting_hr	61.00	bpm	apple_health_import	2022-12-11 00:00:00+00
4338	1	resting_hr	55.00	bpm	apple_health_import	2022-12-12 00:00:00+00
4339	1	resting_hr	60.00	bpm	apple_health_import	2022-12-13 00:00:00+00
4340	1	resting_hr	72.00	bpm	apple_health_import	2022-12-14 00:00:00+00
4341	1	resting_hr	62.00	bpm	apple_health_import	2022-12-15 00:00:00+00
4342	1	resting_hr	54.00	bpm	apple_health_import	2022-12-16 00:00:00+00
4343	1	resting_hr	59.00	bpm	apple_health_import	2022-12-20 00:00:00+00
4344	1	resting_hr	65.00	bpm	apple_health_import	2022-12-21 00:00:00+00
4345	1	resting_hr	60.00	bpm	apple_health_import	2022-12-22 00:00:00+00
4346	1	resting_hr	70.00	bpm	apple_health_import	2022-12-23 00:00:00+00
4347	1	resting_hr	53.00	bpm	apple_health_import	2022-12-24 00:00:00+00
4348	1	resting_hr	52.00	bpm	apple_health_import	2022-12-25 00:00:00+00
4349	1	resting_hr	55.00	bpm	apple_health_import	2022-12-26 00:00:00+00
4350	1	resting_hr	77.00	bpm	apple_health_import	2022-12-27 00:00:00+00
4351	1	resting_hr	71.00	bpm	apple_health_import	2022-12-28 00:00:00+00
4352	1	resting_hr	71.00	bpm	apple_health_import	2022-12-29 00:00:00+00
4353	1	resting_hr	70.00	bpm	apple_health_import	2022-12-30 00:00:00+00
4354	1	resting_hr	80.00	bpm	apple_health_import	2023-01-01 00:00:00+00
4355	1	resting_hr	63.00	bpm	apple_health_import	2023-01-02 00:00:00+00
4356	1	resting_hr	73.00	bpm	apple_health_import	2023-01-03 00:00:00+00
4357	1	resting_hr	60.00	bpm	apple_health_import	2023-01-04 00:00:00+00
4358	1	resting_hr	51.00	bpm	apple_health_import	2023-01-05 00:00:00+00
4359	1	resting_hr	52.00	bpm	apple_health_import	2023-01-06 00:00:00+00
4360	1	resting_hr	53.00	bpm	apple_health_import	2023-01-07 00:00:00+00
4361	1	resting_hr	47.00	bpm	apple_health_import	2023-01-09 00:00:00+00
4362	1	resting_hr	84.00	bpm	apple_health_import	2023-01-10 00:00:00+00
4363	1	resting_hr	43.00	bpm	apple_health_import	2023-01-11 00:00:00+00
4364	1	resting_hr	63.00	bpm	apple_health_import	2023-01-12 00:00:00+00
4365	1	resting_hr	61.00	bpm	apple_health_import	2023-01-13 00:00:00+00
4366	1	resting_hr	50.00	bpm	apple_health_import	2023-01-14 00:00:00+00
4367	1	resting_hr	65.00	bpm	apple_health_import	2023-01-17 00:00:00+00
4368	1	resting_hr	62.00	bpm	apple_health_import	2023-01-18 00:00:00+00
4369	1	resting_hr	53.00	bpm	apple_health_import	2023-01-19 00:00:00+00
4370	1	resting_hr	50.00	bpm	apple_health_import	2023-01-20 00:00:00+00
4371	1	resting_hr	54.00	bpm	apple_health_import	2023-01-21 00:00:00+00
4372	1	resting_hr	51.00	bpm	apple_health_import	2023-01-22 00:00:00+00
4373	1	resting_hr	63.00	bpm	apple_health_import	2023-01-23 00:00:00+00
4374	1	resting_hr	55.00	bpm	apple_health_import	2023-01-24 00:00:00+00
4375	1	resting_hr	64.00	bpm	apple_health_import	2023-01-25 00:00:00+00
4376	1	resting_hr	62.00	bpm	apple_health_import	2023-01-26 00:00:00+00
4377	1	resting_hr	49.00	bpm	apple_health_import	2023-01-27 00:00:00+00
4378	1	resting_hr	79.00	bpm	apple_health_import	2023-01-29 00:00:00+00
4379	1	resting_hr	61.00	bpm	apple_health_import	2023-01-30 00:00:00+00
4380	1	resting_hr	56.00	bpm	apple_health_import	2023-01-31 00:00:00+00
4381	1	resting_hr	55.00	bpm	apple_health_import	2023-02-01 00:00:00+00
4382	1	resting_hr	64.00	bpm	apple_health_import	2023-02-02 00:00:00+00
4383	1	resting_hr	70.00	bpm	apple_health_import	2023-02-03 00:00:00+00
4384	1	resting_hr	52.00	bpm	apple_health_import	2023-02-04 00:00:00+00
4385	1	resting_hr	58.00	bpm	apple_health_import	2023-02-05 00:00:00+00
4386	1	resting_hr	47.00	bpm	apple_health_import	2023-02-06 00:00:00+00
4387	1	resting_hr	83.00	bpm	apple_health_import	2023-02-07 00:00:00+00
4388	1	resting_hr	57.00	bpm	apple_health_import	2023-02-08 00:00:00+00
4389	1	resting_hr	72.00	bpm	apple_health_import	2023-02-09 00:00:00+00
4390	1	resting_hr	64.00	bpm	apple_health_import	2023-02-10 00:00:00+00
4391	1	resting_hr	50.00	bpm	apple_health_import	2023-02-11 00:00:00+00
4392	1	resting_hr	51.00	bpm	apple_health_import	2023-02-12 00:00:00+00
4393	1	resting_hr	64.00	bpm	apple_health_import	2023-02-13 00:00:00+00
4394	1	resting_hr	49.00	bpm	apple_health_import	2023-02-14 00:00:00+00
4395	1	resting_hr	50.00	bpm	apple_health_import	2023-02-15 00:00:00+00
4396	1	resting_hr	80.00	bpm	apple_health_import	2023-02-16 00:00:00+00
4397	1	resting_hr	74.00	bpm	apple_health_import	2023-02-17 00:00:00+00
4398	1	resting_hr	53.00	bpm	apple_health_import	2023-02-18 00:00:00+00
4399	1	resting_hr	46.00	bpm	apple_health_import	2023-02-19 00:00:00+00
4400	1	resting_hr	52.00	bpm	apple_health_import	2023-02-20 00:00:00+00
4401	1	resting_hr	46.00	bpm	apple_health_import	2023-02-21 00:00:00+00
4402	1	resting_hr	75.00	bpm	apple_health_import	2023-02-22 00:00:00+00
4403	1	resting_hr	48.00	bpm	apple_health_import	2023-02-23 00:00:00+00
4404	1	resting_hr	48.00	bpm	apple_health_import	2023-02-24 00:00:00+00
4405	1	resting_hr	54.00	bpm	apple_health_import	2023-02-25 00:00:00+00
4406	1	resting_hr	49.00	bpm	apple_health_import	2023-02-26 00:00:00+00
4407	1	resting_hr	47.00	bpm	apple_health_import	2023-02-27 00:00:00+00
4408	1	resting_hr	42.00	bpm	apple_health_import	2023-02-28 00:00:00+00
4409	1	resting_hr	50.00	bpm	apple_health_import	2023-03-01 00:00:00+00
4410	1	resting_hr	48.00	bpm	apple_health_import	2023-03-02 00:00:00+00
4411	1	resting_hr	61.00	bpm	apple_health_import	2023-03-03 00:00:00+00
4412	1	resting_hr	44.00	bpm	apple_health_import	2023-03-04 00:00:00+00
4413	1	resting_hr	48.00	bpm	apple_health_import	2023-03-05 00:00:00+00
4414	1	resting_hr	49.00	bpm	apple_health_import	2023-03-06 00:00:00+00
4415	1	resting_hr	53.00	bpm	apple_health_import	2023-03-07 00:00:00+00
4416	1	resting_hr	80.00	bpm	apple_health_import	2023-03-08 00:00:00+00
4417	1	resting_hr	49.00	bpm	apple_health_import	2023-03-09 00:00:00+00
4418	1	resting_hr	66.00	bpm	apple_health_import	2023-03-10 00:00:00+00
4419	1	resting_hr	46.00	bpm	apple_health_import	2023-03-11 00:00:00+00
4420	1	resting_hr	49.00	bpm	apple_health_import	2023-03-12 00:00:00+00
4421	1	resting_hr	49.00	bpm	apple_health_import	2023-03-13 00:00:00+00
4422	1	resting_hr	47.00	bpm	apple_health_import	2023-03-16 00:00:00+00
4423	1	resting_hr	46.00	bpm	apple_health_import	2023-03-17 00:00:00+00
4424	1	resting_hr	44.00	bpm	apple_health_import	2023-03-18 00:00:00+00
4425	1	resting_hr	53.00	bpm	apple_health_import	2023-03-19 00:00:00+00
4426	1	resting_hr	53.00	bpm	apple_health_import	2023-03-20 00:00:00+00
4427	1	resting_hr	58.00	bpm	apple_health_import	2023-03-21 00:00:00+00
4428	1	resting_hr	48.00	bpm	apple_health_import	2023-03-22 00:00:00+00
4429	1	resting_hr	64.00	bpm	apple_health_import	2023-03-23 00:00:00+00
4430	1	resting_hr	47.00	bpm	apple_health_import	2023-03-25 00:00:00+00
4431	1	resting_hr	44.00	bpm	apple_health_import	2023-03-26 00:00:00+00
4432	1	resting_hr	54.00	bpm	apple_health_import	2023-03-26 23:00:00+00
4433	1	resting_hr	52.00	bpm	apple_health_import	2023-03-27 23:00:00+00
4434	1	resting_hr	58.00	bpm	apple_health_import	2023-03-28 23:00:00+00
4435	1	resting_hr	65.00	bpm	apple_health_import	2023-03-29 23:00:00+00
4436	1	resting_hr	84.00	bpm	apple_health_import	2023-04-02 23:00:00+00
4437	1	resting_hr	52.00	bpm	apple_health_import	2023-04-03 23:00:00+00
4438	1	resting_hr	96.00	bpm	apple_health_import	2023-04-04 23:00:00+00
4439	1	resting_hr	58.00	bpm	apple_health_import	2023-04-05 23:00:00+00
4440	1	resting_hr	63.00	bpm	apple_health_import	2023-04-06 23:00:00+00
4441	1	resting_hr	53.00	bpm	apple_health_import	2023-04-07 23:00:00+00
4442	1	resting_hr	59.00	bpm	apple_health_import	2023-06-04 23:00:00+00
4443	1	resting_hr	47.00	bpm	apple_health_import	2023-06-05 23:00:00+00
4444	1	resting_hr	59.00	bpm	apple_health_import	2023-06-06 23:00:00+00
4445	1	resting_hr	52.00	bpm	apple_health_import	2023-06-07 23:00:00+00
4446	1	resting_hr	49.00	bpm	apple_health_import	2023-06-08 23:00:00+00
4447	1	resting_hr	49.00	bpm	apple_health_import	2023-06-09 23:00:00+00
4448	1	resting_hr	59.00	bpm	apple_health_import	2023-06-10 23:00:00+00
4449	1	resting_hr	50.00	bpm	apple_health_import	2023-06-11 23:00:00+00
4450	1	resting_hr	41.00	bpm	apple_health_import	2023-06-12 23:00:00+00
4451	1	resting_hr	46.00	bpm	apple_health_import	2023-06-15 23:00:00+00
4452	1	resting_hr	47.00	bpm	apple_health_import	2023-06-16 23:00:00+00
4453	1	resting_hr	52.00	bpm	apple_health_import	2023-06-17 23:00:00+00
4454	1	resting_hr	46.00	bpm	apple_health_import	2023-06-18 23:00:00+00
4455	1	resting_hr	45.00	bpm	apple_health_import	2023-06-19 23:00:00+00
4456	1	resting_hr	52.00	bpm	apple_health_import	2023-06-20 23:00:00+00
4457	1	resting_hr	40.00	bpm	apple_health_import	2023-06-21 23:00:00+00
4458	1	resting_hr	47.00	bpm	apple_health_import	2023-06-22 23:00:00+00
4459	1	resting_hr	73.00	bpm	apple_health_import	2023-06-23 23:00:00+00
4460	1	resting_hr	63.00	bpm	apple_health_import	2023-06-24 23:00:00+00
4461	1	resting_hr	47.00	bpm	apple_health_import	2023-06-25 23:00:00+00
4462	1	resting_hr	75.00	bpm	apple_health_import	2023-06-26 23:00:00+00
4463	1	resting_hr	51.00	bpm	apple_health_import	2023-06-27 23:00:00+00
4464	1	resting_hr	47.00	bpm	apple_health_import	2023-06-28 23:00:00+00
4465	1	resting_hr	52.00	bpm	apple_health_import	2023-06-29 23:00:00+00
4466	1	resting_hr	44.00	bpm	apple_health_import	2023-07-01 23:00:00+00
4467	1	resting_hr	52.00	bpm	apple_health_import	2023-07-03 23:00:00+00
4468	1	resting_hr	43.00	bpm	apple_health_import	2023-07-04 23:00:00+00
4469	1	resting_hr	58.00	bpm	apple_health_import	2023-07-08 23:00:00+00
4470	1	resting_hr	49.00	bpm	apple_health_import	2023-07-09 23:00:00+00
4471	1	resting_hr	65.00	bpm	apple_health_import	2023-07-10 23:00:00+00
4472	1	resting_hr	79.00	bpm	apple_health_import	2023-07-15 23:00:00+00
4473	1	resting_hr	72.00	bpm	apple_health_import	2023-07-17 23:00:00+00
4474	1	resting_hr	48.00	bpm	apple_health_import	2023-07-18 23:00:00+00
4475	1	resting_hr	63.00	bpm	apple_health_import	2023-07-19 23:00:00+00
4476	1	resting_hr	50.00	bpm	apple_health_import	2023-07-20 23:00:00+00
4477	1	resting_hr	60.00	bpm	apple_health_import	2023-07-24 23:00:00+00
4478	1	resting_hr	49.00	bpm	apple_health_import	2023-07-26 23:00:00+00
4479	1	resting_hr	45.00	bpm	apple_health_import	2023-07-27 23:00:00+00
4480	1	resting_hr	51.00	bpm	apple_health_import	2023-07-30 23:00:00+00
4481	1	resting_hr	47.00	bpm	apple_health_import	2023-07-31 23:00:00+00
4482	1	resting_hr	46.00	bpm	apple_health_import	2023-08-01 23:00:00+00
4483	1	resting_hr	46.00	bpm	apple_health_import	2023-08-02 23:00:00+00
4484	1	resting_hr	49.00	bpm	apple_health_import	2023-08-04 23:00:00+00
4485	1	resting_hr	52.00	bpm	apple_health_import	2023-08-05 23:00:00+00
4486	1	resting_hr	42.00	bpm	apple_health_import	2023-08-06 23:00:00+00
4487	1	resting_hr	45.00	bpm	apple_health_import	2023-08-07 23:00:00+00
4488	1	resting_hr	48.00	bpm	apple_health_import	2023-08-08 23:00:00+00
4489	1	resting_hr	67.00	bpm	apple_health_import	2023-08-09 23:00:00+00
4490	1	resting_hr	58.00	bpm	apple_health_import	2023-08-10 23:00:00+00
4491	1	resting_hr	64.00	bpm	apple_health_import	2023-08-11 23:00:00+00
4492	1	resting_hr	61.00	bpm	apple_health_import	2023-08-14 23:00:00+00
4493	1	resting_hr	40.00	bpm	apple_health_import	2023-08-15 23:00:00+00
4494	1	resting_hr	41.00	bpm	apple_health_import	2023-08-16 23:00:00+00
4495	1	resting_hr	40.00	bpm	apple_health_import	2023-08-17 23:00:00+00
4496	1	resting_hr	44.00	bpm	apple_health_import	2023-08-18 23:00:00+00
4497	1	resting_hr	42.00	bpm	apple_health_import	2023-08-19 23:00:00+00
4498	1	resting_hr	51.00	bpm	apple_health_import	2023-08-20 23:00:00+00
4499	1	resting_hr	45.00	bpm	apple_health_import	2023-08-21 23:00:00+00
4500	1	resting_hr	48.00	bpm	apple_health_import	2023-08-22 23:00:00+00
4501	1	resting_hr	42.00	bpm	apple_health_import	2023-08-23 23:00:00+00
4502	1	resting_hr	44.00	bpm	apple_health_import	2023-08-24 23:00:00+00
4503	1	resting_hr	42.00	bpm	apple_health_import	2023-08-25 23:00:00+00
4504	1	resting_hr	65.00	bpm	apple_health_import	2023-08-26 23:00:00+00
4505	1	resting_hr	49.00	bpm	apple_health_import	2023-08-27 23:00:00+00
4506	1	resting_hr	46.00	bpm	apple_health_import	2023-08-28 23:00:00+00
4507	1	resting_hr	44.00	bpm	apple_health_import	2023-08-29 23:00:00+00
4508	1	resting_hr	46.00	bpm	apple_health_import	2023-08-30 23:00:00+00
4509	1	resting_hr	43.00	bpm	apple_health_import	2023-08-31 23:00:00+00
4510	1	resting_hr	53.00	bpm	apple_health_import	2023-09-01 23:00:00+00
4511	1	resting_hr	47.00	bpm	apple_health_import	2023-09-02 23:00:00+00
4512	1	resting_hr	72.00	bpm	apple_health_import	2023-09-03 23:00:00+00
4513	1	resting_hr	41.00	bpm	apple_health_import	2023-09-04 23:00:00+00
4514	1	resting_hr	54.00	bpm	apple_health_import	2023-09-05 23:00:00+00
4515	1	resting_hr	67.00	bpm	apple_health_import	2023-09-06 23:00:00+00
4516	1	resting_hr	54.00	bpm	apple_health_import	2023-09-07 23:00:00+00
4517	1	resting_hr	46.00	bpm	apple_health_import	2023-09-08 23:00:00+00
4518	1	resting_hr	52.00	bpm	apple_health_import	2023-09-10 23:00:00+00
4519	1	resting_hr	42.00	bpm	apple_health_import	2023-09-11 23:00:00+00
4520	1	resting_hr	42.00	bpm	apple_health_import	2023-09-12 23:00:00+00
4521	1	resting_hr	44.00	bpm	apple_health_import	2023-09-13 23:00:00+00
4522	1	resting_hr	55.00	bpm	apple_health_import	2023-09-17 23:00:00+00
4523	1	resting_hr	42.00	bpm	apple_health_import	2023-09-18 23:00:00+00
4524	1	resting_hr	49.00	bpm	apple_health_import	2023-09-19 23:00:00+00
4525	1	resting_hr	39.00	bpm	apple_health_import	2023-09-20 23:00:00+00
4526	1	resting_hr	41.00	bpm	apple_health_import	2023-09-21 23:00:00+00
4527	1	resting_hr	63.00	bpm	apple_health_import	2023-09-22 23:00:00+00
4528	1	resting_hr	42.00	bpm	apple_health_import	2023-09-23 23:00:00+00
4529	1	resting_hr	39.00	bpm	apple_health_import	2023-09-24 23:00:00+00
4530	1	resting_hr	44.00	bpm	apple_health_import	2023-09-25 23:00:00+00
4531	1	resting_hr	42.00	bpm	apple_health_import	2023-09-26 23:00:00+00
4532	1	resting_hr	41.00	bpm	apple_health_import	2023-09-28 23:00:00+00
4533	1	resting_hr	57.00	bpm	apple_health_import	2023-09-29 23:00:00+00
4534	1	resting_hr	61.00	bpm	apple_health_import	2023-09-30 23:00:00+00
4535	1	resting_hr	39.00	bpm	apple_health_import	2023-10-01 23:00:00+00
4536	1	resting_hr	55.00	bpm	apple_health_import	2023-10-02 23:00:00+00
4537	1	resting_hr	62.00	bpm	apple_health_import	2023-10-08 23:00:00+00
4538	1	resting_hr	42.00	bpm	apple_health_import	2023-10-09 23:00:00+00
4539	1	resting_hr	47.00	bpm	apple_health_import	2023-10-11 23:00:00+00
4540	1	resting_hr	51.00	bpm	apple_health_import	2023-10-13 23:00:00+00
4541	1	resting_hr	39.00	bpm	apple_health_import	2023-10-15 23:00:00+00
4542	1	resting_hr	42.00	bpm	apple_health_import	2023-10-16 23:00:00+00
4543	1	resting_hr	58.00	bpm	apple_health_import	2023-10-17 23:00:00+00
4544	1	resting_hr	53.00	bpm	apple_health_import	2023-10-21 23:00:00+00
4545	1	resting_hr	54.00	bpm	apple_health_import	2023-10-22 23:00:00+00
4546	1	resting_hr	38.00	bpm	apple_health_import	2023-10-23 23:00:00+00
4547	1	resting_hr	43.00	bpm	apple_health_import	2023-10-24 23:00:00+00
4548	1	resting_hr	62.00	bpm	apple_health_import	2023-10-25 23:00:00+00
4549	1	resting_hr	56.00	bpm	apple_health_import	2023-10-31 00:00:00+00
4550	1	resting_hr	50.00	bpm	apple_health_import	2023-11-01 00:00:00+00
4551	1	resting_hr	84.00	bpm	apple_health_import	2023-11-02 00:00:00+00
4552	1	resting_hr	63.00	bpm	apple_health_import	2023-11-03 00:00:00+00
4553	1	resting_hr	71.00	bpm	apple_health_import	2023-11-04 00:00:00+00
4554	1	resting_hr	53.00	bpm	apple_health_import	2023-11-05 00:00:00+00
4555	1	resting_hr	59.00	bpm	apple_health_import	2023-11-06 00:00:00+00
4556	1	resting_hr	55.00	bpm	apple_health_import	2023-11-07 00:00:00+00
4557	1	resting_hr	50.00	bpm	apple_health_import	2023-11-08 00:00:00+00
4558	1	resting_hr	45.00	bpm	apple_health_import	2023-11-09 00:00:00+00
4559	1	resting_hr	42.00	bpm	apple_health_import	2023-11-11 00:00:00+00
4560	1	resting_hr	72.00	bpm	apple_health_import	2023-11-12 00:00:00+00
4561	1	resting_hr	57.00	bpm	apple_health_import	2023-11-13 00:00:00+00
4562	1	resting_hr	47.00	bpm	apple_health_import	2023-11-16 00:00:00+00
4563	1	resting_hr	44.00	bpm	apple_health_import	2023-11-17 00:00:00+00
4564	1	resting_hr	58.00	bpm	apple_health_import	2023-11-18 00:00:00+00
4565	1	resting_hr	80.00	bpm	apple_health_import	2023-11-19 00:00:00+00
4566	1	resting_hr	52.00	bpm	apple_health_import	2023-11-20 00:00:00+00
4567	1	resting_hr	58.00	bpm	apple_health_import	2023-11-21 00:00:00+00
4568	1	resting_hr	48.00	bpm	apple_health_import	2023-11-22 00:00:00+00
4569	1	resting_hr	51.00	bpm	apple_health_import	2023-11-23 00:00:00+00
4570	1	resting_hr	51.00	bpm	apple_health_import	2023-11-24 00:00:00+00
4571	1	resting_hr	46.00	bpm	apple_health_import	2023-11-25 00:00:00+00
4572	1	resting_hr	52.00	bpm	apple_health_import	2023-11-26 00:00:00+00
4573	1	resting_hr	55.00	bpm	apple_health_import	2023-11-27 00:00:00+00
4574	1	resting_hr	54.00	bpm	apple_health_import	2023-11-29 00:00:00+00
4575	1	resting_hr	48.00	bpm	apple_health_import	2023-11-30 00:00:00+00
4576	1	resting_hr	66.00	bpm	apple_health_import	2023-12-01 00:00:00+00
4577	1	resting_hr	45.00	bpm	apple_health_import	2023-12-02 00:00:00+00
4578	1	resting_hr	63.00	bpm	apple_health_import	2023-12-03 00:00:00+00
4579	1	resting_hr	101.00	bpm	apple_health_import	2023-12-04 00:00:00+00
4580	1	resting_hr	60.00	bpm	apple_health_import	2023-12-05 00:00:00+00
4581	1	resting_hr	54.00	bpm	apple_health_import	2023-12-06 00:00:00+00
4582	1	resting_hr	69.00	bpm	apple_health_import	2023-12-07 00:00:00+00
4583	1	resting_hr	52.00	bpm	apple_health_import	2023-12-08 00:00:00+00
4584	1	resting_hr	58.00	bpm	apple_health_import	2023-12-09 00:00:00+00
4585	1	resting_hr	48.00	bpm	apple_health_import	2023-12-10 00:00:00+00
4586	1	resting_hr	70.00	bpm	apple_health_import	2023-12-11 00:00:00+00
4587	1	resting_hr	58.00	bpm	apple_health_import	2023-12-12 00:00:00+00
4588	1	resting_hr	45.00	bpm	apple_health_import	2023-12-13 00:00:00+00
4589	1	resting_hr	68.00	bpm	apple_health_import	2023-12-14 00:00:00+00
4590	1	resting_hr	68.00	bpm	apple_health_import	2023-12-15 00:00:00+00
4591	1	resting_hr	64.00	bpm	apple_health_import	2023-12-16 00:00:00+00
4592	1	resting_hr	45.00	bpm	apple_health_import	2023-12-17 00:00:00+00
4593	1	resting_hr	73.00	bpm	apple_health_import	2023-12-18 00:00:00+00
4594	1	resting_hr	45.00	bpm	apple_health_import	2023-12-19 00:00:00+00
4595	1	resting_hr	44.00	bpm	apple_health_import	2023-12-20 00:00:00+00
4596	1	resting_hr	72.00	bpm	apple_health_import	2023-12-21 00:00:00+00
4597	1	resting_hr	63.00	bpm	apple_health_import	2023-12-22 00:00:00+00
4598	1	resting_hr	56.00	bpm	apple_health_import	2023-12-23 00:00:00+00
4599	1	resting_hr	46.00	bpm	apple_health_import	2023-12-24 00:00:00+00
4600	1	resting_hr	53.00	bpm	apple_health_import	2023-12-25 00:00:00+00
4601	1	resting_hr	47.00	bpm	apple_health_import	2023-12-26 00:00:00+00
4602	1	resting_hr	55.00	bpm	apple_health_import	2023-12-27 00:00:00+00
4603	1	resting_hr	61.00	bpm	apple_health_import	2023-12-28 00:00:00+00
4604	1	resting_hr	65.00	bpm	apple_health_import	2023-12-29 00:00:00+00
4605	1	resting_hr	56.00	bpm	apple_health_import	2023-12-30 00:00:00+00
4606	1	resting_hr	49.00	bpm	apple_health_import	2023-12-31 00:00:00+00
4607	1	resting_hr	47.00	bpm	apple_health_import	2024-01-01 00:00:00+00
4608	1	resting_hr	41.00	bpm	apple_health_import	2024-01-02 00:00:00+00
4609	1	resting_hr	59.00	bpm	apple_health_import	2024-01-03 00:00:00+00
4610	1	resting_hr	43.00	bpm	apple_health_import	2024-01-04 00:00:00+00
4611	1	resting_hr	47.00	bpm	apple_health_import	2024-01-05 00:00:00+00
4612	1	resting_hr	53.00	bpm	apple_health_import	2024-01-06 00:00:00+00
4613	1	resting_hr	49.00	bpm	apple_health_import	2024-01-07 00:00:00+00
4614	1	resting_hr	67.00	bpm	apple_health_import	2024-01-08 00:00:00+00
4615	1	resting_hr	55.00	bpm	apple_health_import	2024-01-09 00:00:00+00
4616	1	resting_hr	50.00	bpm	apple_health_import	2024-01-10 00:00:00+00
4617	1	resting_hr	53.00	bpm	apple_health_import	2024-01-11 00:00:00+00
4618	1	resting_hr	64.00	bpm	apple_health_import	2024-01-12 00:00:00+00
4619	1	resting_hr	43.00	bpm	apple_health_import	2024-01-13 00:00:00+00
4620	1	hrv	43.19	ms	apple_health_import	2022-07-19 23:00:00+00
4621	1	hrv	64.89	ms	apple_health_import	2022-07-20 23:00:00+00
4622	1	hrv	64.52	ms	apple_health_import	2022-07-22 23:00:00+00
4623	1	hrv	83.59	ms	apple_health_import	2022-07-23 23:00:00+00
4624	1	hrv	18.21	ms	apple_health_import	2022-07-24 23:00:00+00
4625	1	hrv	145.88	ms	apple_health_import	2022-07-25 23:00:00+00
4626	1	hrv	39.02	ms	apple_health_import	2022-07-26 23:00:00+00
4627	1	hrv	62.42	ms	apple_health_import	2022-07-27 23:00:00+00
4628	1	hrv	63.77	ms	apple_health_import	2022-07-28 23:00:00+00
4629	1	hrv	150.70	ms	apple_health_import	2022-07-29 23:00:00+00
4630	1	hrv	97.41	ms	apple_health_import	2022-07-30 23:00:00+00
4631	1	hrv	82.92	ms	apple_health_import	2022-07-31 23:00:00+00
4632	1	hrv	92.10	ms	apple_health_import	2022-08-01 23:00:00+00
4633	1	hrv	31.59	ms	apple_health_import	2022-08-02 23:00:00+00
4634	1	hrv	98.23	ms	apple_health_import	2022-08-03 23:00:00+00
4635	1	hrv	77.57	ms	apple_health_import	2022-08-04 23:00:00+00
4636	1	hrv	37.39	ms	apple_health_import	2022-08-05 23:00:00+00
4637	1	hrv	68.66	ms	apple_health_import	2022-08-06 23:00:00+00
4638	1	hrv	76.15	ms	apple_health_import	2022-08-07 23:00:00+00
4639	1	hrv	55.78	ms	apple_health_import	2022-08-11 23:00:00+00
4640	1	hrv	74.67	ms	apple_health_import	2022-08-12 23:00:00+00
4641	1	hrv	56.11	ms	apple_health_import	2022-08-13 23:00:00+00
4642	1	hrv	75.30	ms	apple_health_import	2022-08-14 23:00:00+00
4643	1	hrv	74.90	ms	apple_health_import	2022-08-18 23:00:00+00
4644	1	hrv	124.74	ms	apple_health_import	2022-08-19 23:00:00+00
4645	1	hrv	71.02	ms	apple_health_import	2022-08-24 23:00:00+00
4646	1	hrv	123.49	ms	apple_health_import	2022-08-25 23:00:00+00
4647	1	hrv	71.12	ms	apple_health_import	2022-08-26 23:00:00+00
4648	1	hrv	94.65	ms	apple_health_import	2022-08-28 23:00:00+00
4649	1	hrv	84.15	ms	apple_health_import	2022-08-29 23:00:00+00
4650	1	hrv	74.83	ms	apple_health_import	2022-08-30 23:00:00+00
4651	1	hrv	53.63	ms	apple_health_import	2022-09-05 23:00:00+00
4652	1	hrv	63.19	ms	apple_health_import	2022-09-06 23:00:00+00
4653	1	hrv	45.59	ms	apple_health_import	2022-09-08 23:00:00+00
4654	1	hrv	31.39	ms	apple_health_import	2022-09-09 23:00:00+00
4655	1	hrv	66.62	ms	apple_health_import	2022-09-10 23:00:00+00
4656	1	hrv	67.49	ms	apple_health_import	2022-09-11 23:00:00+00
4657	1	hrv	70.99	ms	apple_health_import	2022-09-12 23:00:00+00
4658	1	hrv	82.33	ms	apple_health_import	2022-09-13 23:00:00+00
4659	1	hrv	53.80	ms	apple_health_import	2022-09-17 23:00:00+00
4660	1	hrv	87.77	ms	apple_health_import	2022-09-18 23:00:00+00
4661	1	hrv	94.04	ms	apple_health_import	2022-09-19 23:00:00+00
4662	1	hrv	93.25	ms	apple_health_import	2022-09-20 23:00:00+00
4663	1	hrv	33.78	ms	apple_health_import	2022-09-21 23:00:00+00
4664	1	hrv	45.89	ms	apple_health_import	2022-09-22 23:00:00+00
4665	1	hrv	59.87	ms	apple_health_import	2022-09-23 23:00:00+00
4666	1	hrv	24.00	ms	apple_health_import	2022-09-25 23:00:00+00
4667	1	hrv	114.50	ms	apple_health_import	2022-09-26 23:00:00+00
4668	1	hrv	81.61	ms	apple_health_import	2022-09-27 23:00:00+00
4669	1	hrv	43.01	ms	apple_health_import	2022-09-28 23:00:00+00
4670	1	hrv	43.81	ms	apple_health_import	2022-09-29 23:00:00+00
4671	1	hrv	69.59	ms	apple_health_import	2022-10-01 23:00:00+00
4672	1	hrv	56.97	ms	apple_health_import	2022-10-02 23:00:00+00
4673	1	hrv	42.63	ms	apple_health_import	2022-10-03 23:00:00+00
4674	1	hrv	53.85	ms	apple_health_import	2022-10-04 23:00:00+00
4675	1	hrv	62.97	ms	apple_health_import	2022-10-05 23:00:00+00
4676	1	hrv	43.47	ms	apple_health_import	2022-10-06 23:00:00+00
4677	1	hrv	84.97	ms	apple_health_import	2022-10-08 23:00:00+00
4678	1	hrv	53.62	ms	apple_health_import	2022-10-09 23:00:00+00
4679	1	hrv	96.74	ms	apple_health_import	2022-10-10 23:00:00+00
4680	1	hrv	34.81	ms	apple_health_import	2022-10-11 23:00:00+00
4681	1	hrv	55.75	ms	apple_health_import	2022-10-12 23:00:00+00
4682	1	hrv	64.79	ms	apple_health_import	2022-10-13 23:00:00+00
4683	1	hrv	26.75	ms	apple_health_import	2022-10-14 23:00:00+00
4684	1	hrv	65.35	ms	apple_health_import	2022-10-15 23:00:00+00
4685	1	hrv	27.09	ms	apple_health_import	2022-10-16 23:00:00+00
4686	1	hrv	45.68	ms	apple_health_import	2022-10-17 23:00:00+00
4687	1	hrv	52.99	ms	apple_health_import	2022-10-18 23:00:00+00
4688	1	hrv	79.26	ms	apple_health_import	2022-10-19 23:00:00+00
4689	1	hrv	87.21	ms	apple_health_import	2022-10-20 23:00:00+00
4690	1	hrv	46.21	ms	apple_health_import	2022-10-28 23:00:00+00
4691	1	hrv	56.23	ms	apple_health_import	2022-10-29 23:00:00+00
4692	1	hrv	86.49	ms	apple_health_import	2022-11-02 00:00:00+00
4693	1	hrv	77.65	ms	apple_health_import	2022-11-03 00:00:00+00
4694	1	hrv	51.58	ms	apple_health_import	2022-11-04 00:00:00+00
4695	1	hrv	38.80	ms	apple_health_import	2022-11-05 00:00:00+00
4696	1	hrv	19.17	ms	apple_health_import	2022-11-06 00:00:00+00
4697	1	hrv	32.40	ms	apple_health_import	2022-11-07 00:00:00+00
4698	1	hrv	30.23	ms	apple_health_import	2022-11-08 00:00:00+00
4699	1	hrv	36.68	ms	apple_health_import	2022-11-09 00:00:00+00
4700	1	hrv	58.95	ms	apple_health_import	2022-11-10 00:00:00+00
4701	1	hrv	20.49	ms	apple_health_import	2022-11-14 00:00:00+00
4702	1	hrv	45.19	ms	apple_health_import	2022-11-15 00:00:00+00
4703	1	hrv	60.04	ms	apple_health_import	2022-11-16 00:00:00+00
4704	1	hrv	55.58	ms	apple_health_import	2022-11-17 00:00:00+00
4705	1	hrv	65.11	ms	apple_health_import	2022-11-18 00:00:00+00
4706	1	hrv	81.54	ms	apple_health_import	2022-11-19 00:00:00+00
4707	1	hrv	29.71	ms	apple_health_import	2022-11-20 00:00:00+00
4708	1	hrv	42.93	ms	apple_health_import	2022-11-21 00:00:00+00
4709	1	hrv	78.80	ms	apple_health_import	2022-11-22 00:00:00+00
4710	1	hrv	51.92	ms	apple_health_import	2022-11-23 00:00:00+00
4711	1	hrv	35.53	ms	apple_health_import	2022-11-24 00:00:00+00
4712	1	hrv	47.46	ms	apple_health_import	2022-11-25 00:00:00+00
4713	1	hrv	50.38	ms	apple_health_import	2022-11-26 00:00:00+00
4714	1	hrv	44.18	ms	apple_health_import	2022-11-27 00:00:00+00
4715	1	hrv	70.24	ms	apple_health_import	2022-11-28 00:00:00+00
4716	1	hrv	71.16	ms	apple_health_import	2022-11-29 00:00:00+00
4717	1	hrv	84.38	ms	apple_health_import	2022-11-30 00:00:00+00
4718	1	hrv	64.02	ms	apple_health_import	2022-12-01 00:00:00+00
4719	1	hrv	67.52	ms	apple_health_import	2022-12-02 00:00:00+00
4720	1	hrv	55.91	ms	apple_health_import	2022-12-03 00:00:00+00
4721	1	hrv	41.66	ms	apple_health_import	2022-12-05 00:00:00+00
4722	1	hrv	25.37	ms	apple_health_import	2022-12-06 00:00:00+00
4723	1	hrv	64.30	ms	apple_health_import	2022-12-07 00:00:00+00
4724	1	hrv	46.79	ms	apple_health_import	2022-12-08 00:00:00+00
4725	1	hrv	89.50	ms	apple_health_import	2022-12-09 00:00:00+00
4726	1	hrv	28.82	ms	apple_health_import	2022-12-11 00:00:00+00
4727	1	hrv	54.28	ms	apple_health_import	2022-12-12 00:00:00+00
4728	1	hrv	56.96	ms	apple_health_import	2022-12-13 00:00:00+00
4729	1	hrv	50.04	ms	apple_health_import	2022-12-14 00:00:00+00
4730	1	hrv	23.08	ms	apple_health_import	2022-12-15 00:00:00+00
4731	1	hrv	54.74	ms	apple_health_import	2022-12-16 00:00:00+00
4732	1	hrv	82.70	ms	apple_health_import	2022-12-19 00:00:00+00
4733	1	hrv	48.57	ms	apple_health_import	2022-12-20 00:00:00+00
4734	1	hrv	74.48	ms	apple_health_import	2022-12-21 00:00:00+00
4735	1	hrv	59.79	ms	apple_health_import	2022-12-22 00:00:00+00
4736	1	hrv	66.06	ms	apple_health_import	2022-12-23 00:00:00+00
4737	1	hrv	57.98	ms	apple_health_import	2022-12-24 00:00:00+00
4738	1	hrv	23.63	ms	apple_health_import	2022-12-25 00:00:00+00
4739	1	hrv	67.67	ms	apple_health_import	2022-12-26 00:00:00+00
4740	1	hrv	24.12	ms	apple_health_import	2022-12-27 00:00:00+00
4741	1	hrv	38.47	ms	apple_health_import	2022-12-28 00:00:00+00
4742	1	hrv	58.99	ms	apple_health_import	2022-12-29 00:00:00+00
4743	1	hrv	78.52	ms	apple_health_import	2022-12-30 00:00:00+00
4744	1	hrv	14.96	ms	apple_health_import	2022-12-31 00:00:00+00
4745	1	hrv	32.49	ms	apple_health_import	2023-01-01 00:00:00+00
4746	1	hrv	79.76	ms	apple_health_import	2023-01-02 00:00:00+00
4747	1	hrv	62.99	ms	apple_health_import	2023-01-03 00:00:00+00
4748	1	hrv	67.51	ms	apple_health_import	2023-01-04 00:00:00+00
4749	1	hrv	72.01	ms	apple_health_import	2023-01-05 00:00:00+00
4750	1	hrv	60.09	ms	apple_health_import	2023-01-06 00:00:00+00
4751	1	hrv	97.85	ms	apple_health_import	2023-01-07 00:00:00+00
4752	1	hrv	79.18	ms	apple_health_import	2023-01-08 00:00:00+00
4753	1	hrv	83.94	ms	apple_health_import	2023-01-09 00:00:00+00
4754	1	hrv	56.35	ms	apple_health_import	2023-01-10 00:00:00+00
4755	1	hrv	44.60	ms	apple_health_import	2023-01-11 00:00:00+00
4756	1	hrv	55.16	ms	apple_health_import	2023-01-12 00:00:00+00
4757	1	hrv	53.06	ms	apple_health_import	2023-01-13 00:00:00+00
4758	1	hrv	91.85	ms	apple_health_import	2023-01-14 00:00:00+00
4759	1	hrv	66.73	ms	apple_health_import	2023-01-17 00:00:00+00
4760	1	hrv	87.94	ms	apple_health_import	2023-01-18 00:00:00+00
4761	1	hrv	91.22	ms	apple_health_import	2023-01-19 00:00:00+00
4762	1	hrv	128.07	ms	apple_health_import	2023-01-20 00:00:00+00
4763	1	hrv	70.72	ms	apple_health_import	2023-01-21 00:00:00+00
4764	1	hrv	99.89	ms	apple_health_import	2023-01-22 00:00:00+00
4765	1	hrv	62.13	ms	apple_health_import	2023-01-23 00:00:00+00
4766	1	hrv	68.28	ms	apple_health_import	2023-01-24 00:00:00+00
4767	1	hrv	49.67	ms	apple_health_import	2023-01-25 00:00:00+00
4768	1	hrv	64.30	ms	apple_health_import	2023-01-26 00:00:00+00
4769	1	hrv	55.58	ms	apple_health_import	2023-01-27 00:00:00+00
4770	1	hrv	33.96	ms	apple_health_import	2023-01-28 00:00:00+00
4771	1	hrv	39.50	ms	apple_health_import	2023-01-29 00:00:00+00
4772	1	hrv	50.83	ms	apple_health_import	2023-01-30 00:00:00+00
4773	1	hrv	57.25	ms	apple_health_import	2023-01-31 00:00:00+00
4774	1	hrv	52.43	ms	apple_health_import	2023-02-01 00:00:00+00
4775	1	hrv	49.99	ms	apple_health_import	2023-02-02 00:00:00+00
4776	1	hrv	39.40	ms	apple_health_import	2023-02-03 00:00:00+00
4777	1	hrv	70.53	ms	apple_health_import	2023-02-04 00:00:00+00
4778	1	hrv	93.51	ms	apple_health_import	2023-02-05 00:00:00+00
4779	1	hrv	55.69	ms	apple_health_import	2023-02-06 00:00:00+00
4780	1	hrv	52.95	ms	apple_health_import	2023-02-07 00:00:00+00
4781	1	hrv	64.25	ms	apple_health_import	2023-02-08 00:00:00+00
4782	1	hrv	71.85	ms	apple_health_import	2023-02-09 00:00:00+00
4783	1	hrv	60.93	ms	apple_health_import	2023-02-10 00:00:00+00
4784	1	hrv	83.68	ms	apple_health_import	2023-02-11 00:00:00+00
4785	1	hrv	60.11	ms	apple_health_import	2023-02-12 00:00:00+00
4786	1	hrv	65.45	ms	apple_health_import	2023-02-13 00:00:00+00
4787	1	hrv	46.94	ms	apple_health_import	2023-02-14 00:00:00+00
4788	1	hrv	52.36	ms	apple_health_import	2023-02-15 00:00:00+00
4789	1	hrv	44.96	ms	apple_health_import	2023-02-16 00:00:00+00
4790	1	hrv	48.87	ms	apple_health_import	2023-02-17 00:00:00+00
4791	1	hrv	76.52	ms	apple_health_import	2023-02-18 00:00:00+00
4792	1	hrv	73.14	ms	apple_health_import	2023-02-19 00:00:00+00
4793	1	hrv	43.91	ms	apple_health_import	2023-02-20 00:00:00+00
4794	1	hrv	67.03	ms	apple_health_import	2023-02-21 00:00:00+00
4795	1	hrv	61.29	ms	apple_health_import	2023-02-22 00:00:00+00
4796	1	hrv	57.91	ms	apple_health_import	2023-02-23 00:00:00+00
4797	1	hrv	67.16	ms	apple_health_import	2023-02-24 00:00:00+00
4798	1	hrv	58.68	ms	apple_health_import	2023-02-25 00:00:00+00
4799	1	hrv	68.56	ms	apple_health_import	2023-02-26 00:00:00+00
4800	1	hrv	69.20	ms	apple_health_import	2023-02-27 00:00:00+00
4801	1	hrv	70.99	ms	apple_health_import	2023-02-28 00:00:00+00
4802	1	hrv	63.68	ms	apple_health_import	2023-03-01 00:00:00+00
4803	1	hrv	48.96	ms	apple_health_import	2023-03-02 00:00:00+00
4804	1	hrv	76.80	ms	apple_health_import	2023-03-03 00:00:00+00
4805	1	hrv	33.20	ms	apple_health_import	2023-03-04 00:00:00+00
4806	1	hrv	84.99	ms	apple_health_import	2023-03-05 00:00:00+00
4807	1	hrv	61.29	ms	apple_health_import	2023-03-06 00:00:00+00
4808	1	hrv	63.56	ms	apple_health_import	2023-03-07 00:00:00+00
4809	1	hrv	127.81	ms	apple_health_import	2023-03-08 00:00:00+00
4810	1	hrv	85.43	ms	apple_health_import	2023-03-09 00:00:00+00
4811	1	hrv	39.83	ms	apple_health_import	2023-03-10 00:00:00+00
4812	1	hrv	66.22	ms	apple_health_import	2023-03-11 00:00:00+00
4813	1	hrv	47.81	ms	apple_health_import	2023-03-12 00:00:00+00
4814	1	hrv	74.65	ms	apple_health_import	2023-03-13 00:00:00+00
4815	1	hrv	75.46	ms	apple_health_import	2023-03-16 00:00:00+00
4816	1	hrv	34.08	ms	apple_health_import	2023-03-17 00:00:00+00
4817	1	hrv	66.43	ms	apple_health_import	2023-03-18 00:00:00+00
4818	1	hrv	53.34	ms	apple_health_import	2023-03-19 00:00:00+00
4819	1	hrv	69.51	ms	apple_health_import	2023-03-20 00:00:00+00
4820	1	hrv	79.78	ms	apple_health_import	2023-03-21 00:00:00+00
4821	1	hrv	58.06	ms	apple_health_import	2023-03-22 00:00:00+00
4822	1	hrv	51.84	ms	apple_health_import	2023-03-23 00:00:00+00
4823	1	hrv	53.09	ms	apple_health_import	2023-03-25 00:00:00+00
4824	1	hrv	64.51	ms	apple_health_import	2023-03-26 00:00:00+00
4825	1	hrv	65.33	ms	apple_health_import	2023-03-26 23:00:00+00
4826	1	hrv	140.03	ms	apple_health_import	2023-03-27 23:00:00+00
4827	1	hrv	37.31	ms	apple_health_import	2023-03-28 23:00:00+00
4828	1	hrv	26.72	ms	apple_health_import	2023-03-29 23:00:00+00
4829	1	hrv	8.13	ms	apple_health_import	2023-04-02 23:00:00+00
4830	1	hrv	77.72	ms	apple_health_import	2023-04-03 23:00:00+00
4831	1	hrv	15.30	ms	apple_health_import	2023-04-04 23:00:00+00
4832	1	hrv	63.70	ms	apple_health_import	2023-04-05 23:00:00+00
4833	1	hrv	73.71	ms	apple_health_import	2023-04-06 23:00:00+00
4834	1	hrv	56.63	ms	apple_health_import	2023-04-07 23:00:00+00
4835	1	hrv	79.01	ms	apple_health_import	2023-06-04 23:00:00+00
4836	1	hrv	104.43	ms	apple_health_import	2023-06-05 23:00:00+00
4837	1	hrv	64.38	ms	apple_health_import	2023-06-06 23:00:00+00
4838	1	hrv	62.35	ms	apple_health_import	2023-06-07 23:00:00+00
4839	1	hrv	69.98	ms	apple_health_import	2023-06-08 23:00:00+00
4840	1	hrv	66.38	ms	apple_health_import	2023-06-09 23:00:00+00
4841	1	hrv	77.73	ms	apple_health_import	2023-06-10 23:00:00+00
4842	1	hrv	71.88	ms	apple_health_import	2023-06-11 23:00:00+00
4843	1	hrv	69.34	ms	apple_health_import	2023-06-12 23:00:00+00
4844	1	hrv	63.34	ms	apple_health_import	2023-06-15 23:00:00+00
4845	1	hrv	49.27	ms	apple_health_import	2023-06-16 23:00:00+00
4846	1	hrv	73.16	ms	apple_health_import	2023-06-17 23:00:00+00
4847	1	hrv	24.04	ms	apple_health_import	2023-06-18 23:00:00+00
4848	1	hrv	42.19	ms	apple_health_import	2023-06-19 23:00:00+00
4849	1	hrv	84.01	ms	apple_health_import	2023-06-20 23:00:00+00
4850	1	hrv	57.79	ms	apple_health_import	2023-06-21 23:00:00+00
4851	1	hrv	57.42	ms	apple_health_import	2023-06-22 23:00:00+00
4852	1	hrv	34.86	ms	apple_health_import	2023-06-23 23:00:00+00
4853	1	hrv	54.17	ms	apple_health_import	2023-06-24 23:00:00+00
4854	1	hrv	46.62	ms	apple_health_import	2023-06-25 23:00:00+00
4855	1	hrv	42.37	ms	apple_health_import	2023-06-26 23:00:00+00
4856	1	hrv	63.49	ms	apple_health_import	2023-06-27 23:00:00+00
4857	1	hrv	85.12	ms	apple_health_import	2023-06-28 23:00:00+00
4858	1	hrv	48.23	ms	apple_health_import	2023-06-29 23:00:00+00
4859	1	hrv	29.13	ms	apple_health_import	2023-06-30 23:00:00+00
4860	1	hrv	77.97	ms	apple_health_import	2023-07-01 23:00:00+00
4861	1	hrv	53.59	ms	apple_health_import	2023-07-03 23:00:00+00
4862	1	hrv	53.15	ms	apple_health_import	2023-07-04 23:00:00+00
4863	1	hrv	31.93	ms	apple_health_import	2023-07-08 23:00:00+00
4864	1	hrv	93.36	ms	apple_health_import	2023-07-09 23:00:00+00
4865	1	hrv	48.98	ms	apple_health_import	2023-07-10 23:00:00+00
4866	1	hrv	23.37	ms	apple_health_import	2023-07-11 23:00:00+00
4867	1	hrv	39.82	ms	apple_health_import	2023-07-15 23:00:00+00
4868	1	hrv	30.39	ms	apple_health_import	2023-07-17 23:00:00+00
4869	1	hrv	73.02	ms	apple_health_import	2023-07-18 23:00:00+00
4870	1	hrv	65.01	ms	apple_health_import	2023-07-19 23:00:00+00
4871	1	hrv	37.52	ms	apple_health_import	2023-07-20 23:00:00+00
4872	1	hrv	50.49	ms	apple_health_import	2023-07-21 23:00:00+00
4873	1	hrv	93.64	ms	apple_health_import	2023-07-24 23:00:00+00
4874	1	hrv	109.86	ms	apple_health_import	2023-07-25 23:00:00+00
4875	1	hrv	63.38	ms	apple_health_import	2023-07-26 23:00:00+00
4876	1	hrv	71.97	ms	apple_health_import	2023-07-27 23:00:00+00
4877	1	hrv	64.83	ms	apple_health_import	2023-07-28 23:00:00+00
4878	1	hrv	53.98	ms	apple_health_import	2023-07-30 23:00:00+00
4879	1	hrv	158.22	ms	apple_health_import	2023-07-31 23:00:00+00
4880	1	hrv	81.17	ms	apple_health_import	2023-08-01 23:00:00+00
4881	1	hrv	76.50	ms	apple_health_import	2023-08-02 23:00:00+00
4882	1	hrv	41.22	ms	apple_health_import	2023-08-04 23:00:00+00
4883	1	hrv	81.99	ms	apple_health_import	2023-08-05 23:00:00+00
4884	1	hrv	56.63	ms	apple_health_import	2023-08-06 23:00:00+00
4885	1	hrv	91.32	ms	apple_health_import	2023-08-07 23:00:00+00
4886	1	hrv	92.45	ms	apple_health_import	2023-08-08 23:00:00+00
4887	1	hrv	45.69	ms	apple_health_import	2023-08-09 23:00:00+00
4888	1	hrv	41.50	ms	apple_health_import	2023-08-10 23:00:00+00
4889	1	hrv	63.28	ms	apple_health_import	2023-08-11 23:00:00+00
4890	1	hrv	84.71	ms	apple_health_import	2023-08-14 23:00:00+00
4891	1	hrv	42.37	ms	apple_health_import	2023-08-15 23:00:00+00
4892	1	hrv	103.22	ms	apple_health_import	2023-08-16 23:00:00+00
4893	1	hrv	62.75	ms	apple_health_import	2023-08-17 23:00:00+00
4894	1	hrv	69.82	ms	apple_health_import	2023-08-18 23:00:00+00
4895	1	hrv	63.71	ms	apple_health_import	2023-08-19 23:00:00+00
4896	1	hrv	47.02	ms	apple_health_import	2023-08-20 23:00:00+00
4897	1	hrv	92.97	ms	apple_health_import	2023-08-21 23:00:00+00
4898	1	hrv	70.91	ms	apple_health_import	2023-08-22 23:00:00+00
4899	1	hrv	76.50	ms	apple_health_import	2023-08-23 23:00:00+00
4900	1	hrv	61.82	ms	apple_health_import	2023-08-24 23:00:00+00
4901	1	hrv	95.12	ms	apple_health_import	2023-08-25 23:00:00+00
4902	1	hrv	30.76	ms	apple_health_import	2023-08-26 23:00:00+00
4903	1	hrv	55.53	ms	apple_health_import	2023-08-27 23:00:00+00
4904	1	hrv	39.83	ms	apple_health_import	2023-08-28 23:00:00+00
4905	1	hrv	54.39	ms	apple_health_import	2023-08-29 23:00:00+00
4906	1	hrv	48.59	ms	apple_health_import	2023-08-30 23:00:00+00
4907	1	hrv	83.48	ms	apple_health_import	2023-08-31 23:00:00+00
4908	1	hrv	36.59	ms	apple_health_import	2023-09-01 23:00:00+00
4909	1	hrv	56.60	ms	apple_health_import	2023-09-02 23:00:00+00
4910	1	hrv	51.41	ms	apple_health_import	2023-09-03 23:00:00+00
4911	1	hrv	66.92	ms	apple_health_import	2023-09-04 23:00:00+00
4912	1	hrv	96.85	ms	apple_health_import	2023-09-05 23:00:00+00
4913	1	hrv	75.24	ms	apple_health_import	2023-09-06 23:00:00+00
4914	1	hrv	64.21	ms	apple_health_import	2023-09-07 23:00:00+00
4915	1	hrv	61.43	ms	apple_health_import	2023-09-08 23:00:00+00
4916	1	hrv	53.16	ms	apple_health_import	2023-09-10 23:00:00+00
4917	1	hrv	70.14	ms	apple_health_import	2023-09-11 23:00:00+00
4918	1	hrv	79.42	ms	apple_health_import	2023-09-12 23:00:00+00
4919	1	hrv	92.39	ms	apple_health_import	2023-09-13 23:00:00+00
4920	1	hrv	85.61	ms	apple_health_import	2023-09-17 23:00:00+00
4921	1	hrv	75.38	ms	apple_health_import	2023-09-18 23:00:00+00
4922	1	hrv	58.27	ms	apple_health_import	2023-09-19 23:00:00+00
4923	1	hrv	107.39	ms	apple_health_import	2023-09-20 23:00:00+00
4924	1	hrv	138.28	ms	apple_health_import	2023-09-21 23:00:00+00
4925	1	hrv	67.19	ms	apple_health_import	2023-09-22 23:00:00+00
4926	1	hrv	91.48	ms	apple_health_import	2023-09-23 23:00:00+00
4927	1	hrv	62.39	ms	apple_health_import	2023-09-24 23:00:00+00
4928	1	hrv	95.33	ms	apple_health_import	2023-09-25 23:00:00+00
4929	1	hrv	81.39	ms	apple_health_import	2023-09-26 23:00:00+00
4930	1	hrv	75.97	ms	apple_health_import	2023-09-28 23:00:00+00
4931	1	hrv	71.57	ms	apple_health_import	2023-09-29 23:00:00+00
4932	1	hrv	42.49	ms	apple_health_import	2023-09-30 23:00:00+00
4933	1	hrv	68.52	ms	apple_health_import	2023-10-01 23:00:00+00
4934	1	hrv	99.53	ms	apple_health_import	2023-10-02 23:00:00+00
4935	1	hrv	67.78	ms	apple_health_import	2023-10-08 23:00:00+00
4936	1	hrv	99.75	ms	apple_health_import	2023-10-09 23:00:00+00
4937	1	hrv	95.44	ms	apple_health_import	2023-10-10 23:00:00+00
4938	1	hrv	97.80	ms	apple_health_import	2023-10-11 23:00:00+00
4939	1	hrv	117.16	ms	apple_health_import	2023-10-13 23:00:00+00
4940	1	hrv	54.94	ms	apple_health_import	2023-10-15 23:00:00+00
4941	1	hrv	56.98	ms	apple_health_import	2023-10-16 23:00:00+00
4942	1	hrv	97.07	ms	apple_health_import	2023-10-17 23:00:00+00
4943	1	hrv	72.59	ms	apple_health_import	2023-10-21 23:00:00+00
4944	1	hrv	87.61	ms	apple_health_import	2023-10-22 23:00:00+00
4945	1	hrv	89.36	ms	apple_health_import	2023-10-23 23:00:00+00
4946	1	hrv	103.67	ms	apple_health_import	2023-10-24 23:00:00+00
4947	1	hrv	66.01	ms	apple_health_import	2023-10-25 23:00:00+00
4948	1	hrv	71.76	ms	apple_health_import	2023-10-31 00:00:00+00
4949	1	hrv	50.53	ms	apple_health_import	2023-11-01 00:00:00+00
4950	1	hrv	46.60	ms	apple_health_import	2023-11-02 00:00:00+00
4951	1	hrv	69.04	ms	apple_health_import	2023-11-03 00:00:00+00
4952	1	hrv	35.35	ms	apple_health_import	2023-11-04 00:00:00+00
4953	1	hrv	62.39	ms	apple_health_import	2023-11-05 00:00:00+00
4954	1	hrv	57.91	ms	apple_health_import	2023-11-06 00:00:00+00
4955	1	hrv	75.66	ms	apple_health_import	2023-11-07 00:00:00+00
4956	1	hrv	62.71	ms	apple_health_import	2023-11-08 00:00:00+00
4957	1	hrv	65.72	ms	apple_health_import	2023-11-09 00:00:00+00
4958	1	hrv	104.54	ms	apple_health_import	2023-11-11 00:00:00+00
4959	1	hrv	76.91	ms	apple_health_import	2023-11-12 00:00:00+00
4960	1	hrv	38.14	ms	apple_health_import	2023-11-13 00:00:00+00
4961	1	hrv	82.32	ms	apple_health_import	2023-11-16 00:00:00+00
4962	1	hrv	61.04	ms	apple_health_import	2023-11-17 00:00:00+00
4963	1	hrv	73.54	ms	apple_health_import	2023-11-18 00:00:00+00
4964	1	hrv	60.66	ms	apple_health_import	2023-11-19 00:00:00+00
4965	1	hrv	63.89	ms	apple_health_import	2023-11-20 00:00:00+00
4966	1	hrv	46.10	ms	apple_health_import	2023-11-21 00:00:00+00
4967	1	hrv	105.85	ms	apple_health_import	2023-11-22 00:00:00+00
4968	1	hrv	75.07	ms	apple_health_import	2023-11-23 00:00:00+00
4969	1	hrv	62.05	ms	apple_health_import	2023-11-24 00:00:00+00
4970	1	hrv	69.86	ms	apple_health_import	2023-11-25 00:00:00+00
4971	1	hrv	60.40	ms	apple_health_import	2023-11-26 00:00:00+00
4972	1	hrv	82.27	ms	apple_health_import	2023-11-27 00:00:00+00
4973	1	hrv	75.50	ms	apple_health_import	2023-11-28 00:00:00+00
4974	1	hrv	80.04	ms	apple_health_import	2023-11-29 00:00:00+00
4975	1	hrv	78.18	ms	apple_health_import	2023-11-30 00:00:00+00
4976	1	hrv	76.44	ms	apple_health_import	2023-12-01 00:00:00+00
4977	1	hrv	80.77	ms	apple_health_import	2023-12-02 00:00:00+00
4978	1	hrv	59.55	ms	apple_health_import	2023-12-03 00:00:00+00
4979	1	hrv	49.01	ms	apple_health_import	2023-12-04 00:00:00+00
4980	1	hrv	94.93	ms	apple_health_import	2023-12-05 00:00:00+00
4981	1	hrv	125.61	ms	apple_health_import	2023-12-06 00:00:00+00
4982	1	hrv	72.17	ms	apple_health_import	2023-12-07 00:00:00+00
4983	1	hrv	86.91	ms	apple_health_import	2023-12-08 00:00:00+00
4984	1	hrv	85.25	ms	apple_health_import	2023-12-09 00:00:00+00
4985	1	hrv	77.16	ms	apple_health_import	2023-12-10 00:00:00+00
4986	1	hrv	49.39	ms	apple_health_import	2023-12-11 00:00:00+00
4987	1	hrv	84.05	ms	apple_health_import	2023-12-12 00:00:00+00
4988	1	hrv	82.99	ms	apple_health_import	2023-12-13 00:00:00+00
4989	1	hrv	54.03	ms	apple_health_import	2023-12-14 00:00:00+00
4990	1	hrv	101.05	ms	apple_health_import	2023-12-15 00:00:00+00
4991	1	hrv	45.30	ms	apple_health_import	2023-12-16 00:00:00+00
4992	1	hrv	102.40	ms	apple_health_import	2023-12-17 00:00:00+00
4993	1	hrv	49.86	ms	apple_health_import	2023-12-18 00:00:00+00
4994	1	hrv	69.39	ms	apple_health_import	2023-12-19 00:00:00+00
4995	1	hrv	101.96	ms	apple_health_import	2023-12-20 00:00:00+00
4996	1	hrv	56.51	ms	apple_health_import	2023-12-21 00:00:00+00
4997	1	hrv	106.02	ms	apple_health_import	2023-12-22 00:00:00+00
4998	1	hrv	87.08	ms	apple_health_import	2023-12-23 00:00:00+00
4999	1	hrv	45.12	ms	apple_health_import	2023-12-24 00:00:00+00
5000	1	hrv	107.28	ms	apple_health_import	2023-12-25 00:00:00+00
5001	1	hrv	34.94	ms	apple_health_import	2023-12-26 00:00:00+00
5002	1	hrv	67.25	ms	apple_health_import	2023-12-27 00:00:00+00
5003	1	hrv	68.20	ms	apple_health_import	2023-12-28 00:00:00+00
5004	1	hrv	60.02	ms	apple_health_import	2023-12-29 00:00:00+00
5005	1	hrv	97.65	ms	apple_health_import	2023-12-30 00:00:00+00
5006	1	hrv	44.92	ms	apple_health_import	2023-12-31 00:00:00+00
5007	1	hrv	56.48	ms	apple_health_import	2024-01-01 00:00:00+00
5008	1	hrv	48.14	ms	apple_health_import	2024-01-02 00:00:00+00
5009	1	hrv	94.32	ms	apple_health_import	2024-01-03 00:00:00+00
5010	1	hrv	80.16	ms	apple_health_import	2024-01-04 00:00:00+00
5011	1	hrv	55.56	ms	apple_health_import	2024-01-05 00:00:00+00
5012	1	hrv	84.17	ms	apple_health_import	2024-01-06 00:00:00+00
5013	1	hrv	128.00	ms	apple_health_import	2024-01-07 00:00:00+00
5014	1	hrv	56.62	ms	apple_health_import	2024-01-08 00:00:00+00
5015	1	hrv	68.12	ms	apple_health_import	2024-01-09 00:00:00+00
5016	1	hrv	72.82	ms	apple_health_import	2024-01-10 00:00:00+00
5017	1	hrv	76.88	ms	apple_health_import	2024-01-11 00:00:00+00
5018	1	hrv	53.46	ms	apple_health_import	2024-01-12 00:00:00+00
5019	1	hrv	92.81	ms	apple_health_import	2024-01-13 00:00:00+00
5020	1	steps	6546.00	count	apple_health_import	2016-05-05 23:00:00+00
5021	1	steps	4642.00	count	apple_health_import	2016-05-06 23:00:00+00
5022	1	steps	5227.00	count	apple_health_import	2016-05-07 23:00:00+00
5023	1	steps	2066.00	count	apple_health_import	2016-05-08 23:00:00+00
5024	1	steps	380.00	count	apple_health_import	2016-05-09 23:00:00+00
5025	1	steps	652.00	count	apple_health_import	2016-05-10 23:00:00+00
5026	1	steps	5697.00	count	apple_health_import	2016-05-11 23:00:00+00
5027	1	steps	3884.00	count	apple_health_import	2016-05-12 23:00:00+00
5028	1	steps	3165.00	count	apple_health_import	2016-05-13 23:00:00+00
5029	1	steps	4063.00	count	apple_health_import	2016-05-14 23:00:00+00
5030	1	steps	4837.00	count	apple_health_import	2016-05-15 23:00:00+00
5031	1	steps	6628.00	count	apple_health_import	2016-05-16 23:00:00+00
5032	1	steps	4898.00	count	apple_health_import	2016-05-17 23:00:00+00
5033	1	steps	6260.00	count	apple_health_import	2016-05-18 23:00:00+00
5034	1	steps	5625.00	count	apple_health_import	2016-05-19 23:00:00+00
5035	1	steps	1620.00	count	apple_health_import	2016-05-21 23:00:00+00
5036	1	steps	4714.00	count	apple_health_import	2016-05-22 23:00:00+00
5037	1	steps	5608.00	count	apple_health_import	2016-05-23 23:00:00+00
5038	1	steps	1811.00	count	apple_health_import	2016-05-24 23:00:00+00
5039	1	steps	5596.00	count	apple_health_import	2016-05-25 23:00:00+00
5040	1	steps	5159.00	count	apple_health_import	2016-05-26 23:00:00+00
5041	1	steps	1370.00	count	apple_health_import	2016-05-27 23:00:00+00
5042	1	steps	6288.00	count	apple_health_import	2016-05-29 23:00:00+00
5043	1	steps	2447.00	count	apple_health_import	2016-05-30 23:00:00+00
5044	1	steps	3308.00	count	apple_health_import	2016-05-31 23:00:00+00
5045	1	steps	1663.00	count	apple_health_import	2016-06-01 23:00:00+00
5046	1	steps	1472.00	count	apple_health_import	2016-06-03 23:00:00+00
5047	1	steps	2148.00	count	apple_health_import	2016-06-05 23:00:00+00
5048	1	steps	1165.00	count	apple_health_import	2016-06-06 23:00:00+00
5049	1	steps	7186.00	count	apple_health_import	2016-06-07 23:00:00+00
5050	1	steps	1605.00	count	apple_health_import	2016-06-08 23:00:00+00
5051	1	steps	2140.00	count	apple_health_import	2016-06-09 23:00:00+00
5052	1	steps	9917.00	count	apple_health_import	2016-06-10 23:00:00+00
5053	1	steps	1024.00	count	apple_health_import	2016-06-11 23:00:00+00
5054	1	steps	964.00	count	apple_health_import	2016-06-12 23:00:00+00
5055	1	steps	5598.00	count	apple_health_import	2016-06-13 23:00:00+00
5056	1	steps	1555.00	count	apple_health_import	2016-06-14 23:00:00+00
5057	1	steps	1543.00	count	apple_health_import	2016-06-15 23:00:00+00
5058	1	steps	1741.00	count	apple_health_import	2016-06-16 23:00:00+00
5059	1	steps	2678.00	count	apple_health_import	2016-06-17 23:00:00+00
5060	1	steps	171.00	count	apple_health_import	2016-06-18 23:00:00+00
5061	1	steps	906.00	count	apple_health_import	2016-06-19 23:00:00+00
5062	1	steps	3830.00	count	apple_health_import	2016-06-20 23:00:00+00
5063	1	steps	2499.00	count	apple_health_import	2016-06-21 23:00:00+00
5064	1	steps	5424.00	count	apple_health_import	2016-06-22 23:00:00+00
5065	1	steps	12470.00	count	apple_health_import	2016-06-23 23:00:00+00
5066	1	steps	1787.00	count	apple_health_import	2016-06-24 23:00:00+00
5067	1	steps	1680.00	count	apple_health_import	2016-06-25 23:00:00+00
5068	1	steps	3204.00	count	apple_health_import	2016-06-26 23:00:00+00
5069	1	steps	4533.00	count	apple_health_import	2016-06-27 23:00:00+00
5070	1	steps	221.00	count	apple_health_import	2016-06-28 23:00:00+00
5071	1	steps	2140.00	count	apple_health_import	2016-06-29 23:00:00+00
5072	1	steps	5793.00	count	apple_health_import	2016-06-30 23:00:00+00
5073	1	steps	2324.00	count	apple_health_import	2016-07-01 23:00:00+00
5074	1	steps	4785.00	count	apple_health_import	2016-07-02 23:00:00+00
5075	1	steps	1598.00	count	apple_health_import	2016-07-03 23:00:00+00
5076	1	steps	1985.00	count	apple_health_import	2016-07-04 23:00:00+00
5077	1	steps	5862.00	count	apple_health_import	2016-07-05 23:00:00+00
5078	1	steps	8917.00	count	apple_health_import	2016-07-06 23:00:00+00
5079	1	steps	7040.00	count	apple_health_import	2016-07-07 23:00:00+00
5080	1	steps	1641.00	count	apple_health_import	2016-07-08 23:00:00+00
5081	1	steps	1444.00	count	apple_health_import	2016-07-09 23:00:00+00
5082	1	steps	1576.00	count	apple_health_import	2016-07-10 23:00:00+00
5083	1	steps	2677.00	count	apple_health_import	2016-07-11 23:00:00+00
5084	1	steps	4595.00	count	apple_health_import	2016-07-12 23:00:00+00
5085	1	steps	5717.00	count	apple_health_import	2016-07-13 23:00:00+00
5086	1	steps	2625.00	count	apple_health_import	2016-07-16 23:00:00+00
5087	1	steps	4702.00	count	apple_health_import	2016-07-17 23:00:00+00
5088	1	steps	1782.00	count	apple_health_import	2016-07-18 23:00:00+00
5089	1	steps	1922.00	count	apple_health_import	2016-07-19 23:00:00+00
5090	1	steps	13941.00	count	apple_health_import	2016-07-20 23:00:00+00
5091	1	steps	2059.00	count	apple_health_import	2016-07-21 23:00:00+00
5092	1	steps	4250.00	count	apple_health_import	2016-07-22 23:00:00+00
5093	1	steps	10106.00	count	apple_health_import	2016-07-23 23:00:00+00
5094	1	steps	1516.00	count	apple_health_import	2016-07-24 23:00:00+00
5095	1	steps	1595.00	count	apple_health_import	2016-07-25 23:00:00+00
5096	1	steps	1776.00	count	apple_health_import	2016-07-26 23:00:00+00
5097	1	steps	6123.00	count	apple_health_import	2016-07-27 23:00:00+00
5098	1	steps	4110.00	count	apple_health_import	2016-07-28 23:00:00+00
5099	1	steps	4512.00	count	apple_health_import	2016-07-29 23:00:00+00
5100	1	steps	2398.00	count	apple_health_import	2016-07-30 23:00:00+00
5101	1	steps	1098.00	count	apple_health_import	2016-07-31 23:00:00+00
5102	1	steps	1690.00	count	apple_health_import	2016-08-01 23:00:00+00
5103	1	steps	7557.00	count	apple_health_import	2016-08-02 23:00:00+00
5104	1	steps	2594.00	count	apple_health_import	2016-08-03 23:00:00+00
5105	1	steps	8135.00	count	apple_health_import	2016-08-04 23:00:00+00
5106	1	steps	474.00	count	apple_health_import	2016-08-05 23:00:00+00
5107	1	steps	1787.00	count	apple_health_import	2016-08-06 23:00:00+00
5108	1	steps	4679.00	count	apple_health_import	2016-08-07 23:00:00+00
5109	1	steps	2074.00	count	apple_health_import	2016-08-08 23:00:00+00
5110	1	steps	11069.00	count	apple_health_import	2016-08-09 23:00:00+00
5111	1	steps	9154.00	count	apple_health_import	2016-08-10 23:00:00+00
5112	1	steps	19617.00	count	apple_health_import	2016-08-11 23:00:00+00
5113	1	steps	12967.00	count	apple_health_import	2016-08-12 23:00:00+00
5114	1	steps	123.00	count	apple_health_import	2016-08-13 23:00:00+00
5115	1	steps	861.00	count	apple_health_import	2016-08-14 23:00:00+00
5116	1	steps	2187.00	count	apple_health_import	2016-08-15 23:00:00+00
5117	1	steps	2871.00	count	apple_health_import	2016-08-16 23:00:00+00
5118	1	steps	6674.00	count	apple_health_import	2016-08-17 23:00:00+00
5119	1	steps	13856.00	count	apple_health_import	2016-08-18 23:00:00+00
5120	1	steps	20177.00	count	apple_health_import	2016-08-19 23:00:00+00
5121	1	steps	16184.00	count	apple_health_import	2016-08-20 23:00:00+00
5122	1	steps	5004.00	count	apple_health_import	2016-08-21 23:00:00+00
5123	1	steps	2214.00	count	apple_health_import	2016-08-22 23:00:00+00
5124	1	steps	664.00	count	apple_health_import	2016-08-23 23:00:00+00
5125	1	steps	3003.00	count	apple_health_import	2016-08-24 23:00:00+00
5126	1	steps	3286.00	count	apple_health_import	2016-08-25 23:00:00+00
5127	1	steps	311.00	count	apple_health_import	2016-08-26 23:00:00+00
5128	1	steps	1552.00	count	apple_health_import	2016-08-27 23:00:00+00
5129	1	steps	8387.00	count	apple_health_import	2016-08-28 23:00:00+00
5130	1	steps	12893.00	count	apple_health_import	2016-08-29 23:00:00+00
5131	1	steps	7819.00	count	apple_health_import	2016-08-30 23:00:00+00
5132	1	steps	9381.00	count	apple_health_import	2016-08-31 23:00:00+00
5133	1	steps	6543.00	count	apple_health_import	2016-09-01 23:00:00+00
5134	1	steps	2888.00	count	apple_health_import	2016-09-02 23:00:00+00
5135	1	steps	8678.00	count	apple_health_import	2016-09-03 23:00:00+00
5136	1	steps	627.00	count	apple_health_import	2016-09-04 23:00:00+00
5137	1	steps	13.00	count	apple_health_import	2017-06-08 23:00:00+00
5138	1	steps	42.00	count	apple_health_import	2017-06-09 23:00:00+00
5139	1	steps	40.00	count	apple_health_import	2017-06-10 23:00:00+00
5140	1	steps	29.00	count	apple_health_import	2017-06-11 23:00:00+00
5141	1	steps	20.38	count	apple_health_import	2017-06-15 23:00:00+00
5142	1	steps	48.62	count	apple_health_import	2017-06-16 23:00:00+00
5143	1	steps	21.00	count	apple_health_import	2017-06-17 23:00:00+00
5144	1	steps	32.00	count	apple_health_import	2017-06-18 23:00:00+00
5145	1	steps	22.00	count	apple_health_import	2017-06-19 23:00:00+00
5146	1	steps	44.00	count	apple_health_import	2017-06-20 23:00:00+00
5147	1	steps	19.00	count	apple_health_import	2017-06-24 23:00:00+00
5148	1	steps	28.00	count	apple_health_import	2017-06-25 23:00:00+00
5149	1	steps	26.00	count	apple_health_import	2017-06-26 23:00:00+00
5150	1	steps	58.00	count	apple_health_import	2017-06-27 23:00:00+00
5151	1	steps	21.00	count	apple_health_import	2017-07-02 23:00:00+00
5152	1	steps	26.00	count	apple_health_import	2017-07-03 23:00:00+00
5153	1	steps	41.00	count	apple_health_import	2017-07-04 23:00:00+00
5154	1	steps	18.00	count	apple_health_import	2017-07-05 23:00:00+00
5155	1	steps	13.00	count	apple_health_import	2017-07-06 23:00:00+00
5156	1	steps	35.00	count	apple_health_import	2017-07-10 23:00:00+00
5157	1	steps	15.00	count	apple_health_import	2017-07-11 23:00:00+00
5158	1	steps	18.00	count	apple_health_import	2017-07-12 23:00:00+00
5159	1	steps	15.00	count	apple_health_import	2017-07-14 23:00:00+00
5160	1	steps	26.00	count	apple_health_import	2017-07-18 23:00:00+00
5161	1	steps	60.00	count	apple_health_import	2017-07-19 23:00:00+00
5162	1	steps	34.00	count	apple_health_import	2017-07-20 23:00:00+00
5163	1	steps	54.00	count	apple_health_import	2017-07-21 23:00:00+00
5164	1	steps	10.00	count	apple_health_import	2017-07-26 23:00:00+00
5165	1	steps	30.00	count	apple_health_import	2017-07-27 23:00:00+00
5166	1	steps	28.00	count	apple_health_import	2017-07-28 23:00:00+00
5167	1	steps	62.00	count	apple_health_import	2017-07-29 23:00:00+00
5168	1	steps	15.00	count	apple_health_import	2017-07-30 23:00:00+00
5169	1	steps	22.00	count	apple_health_import	2017-08-03 23:00:00+00
5170	1	steps	71.00	count	apple_health_import	2017-08-04 23:00:00+00
5171	1	steps	216.35	count	apple_health_import	2017-08-05 23:00:00+00
5172	1	steps	179.00	count	apple_health_import	2017-08-06 23:00:00+00
5173	1	steps	12.00	count	apple_health_import	2017-08-07 23:00:00+00
5174	1	steps	191.00	count	apple_health_import	2017-08-08 23:00:00+00
5175	1	steps	226.00	count	apple_health_import	2017-08-09 23:00:00+00
5176	1	steps	29.00	count	apple_health_import	2017-08-11 23:00:00+00
5177	1	steps	32.00	count	apple_health_import	2017-08-12 23:00:00+00
5178	1	steps	52.00	count	apple_health_import	2017-08-13 23:00:00+00
5179	1	steps	8.00	count	apple_health_import	2017-08-15 23:00:00+00
5180	1	steps	784.27	count	apple_health_import	2017-08-20 23:00:00+00
5181	1	steps	16.73	count	apple_health_import	2017-08-21 23:00:00+00
5182	1	steps	1029.00	count	apple_health_import	2017-08-22 23:00:00+00
5183	1	steps	1468.84	count	apple_health_import	2017-08-23 23:00:00+00
5184	1	steps	1078.00	count	apple_health_import	2017-08-24 23:00:00+00
5185	1	steps	1685.00	count	apple_health_import	2017-08-25 23:00:00+00
5186	1	steps	1.00	count	apple_health_import	2017-08-26 23:00:00+00
5187	1	steps	84.00	count	apple_health_import	2017-08-27 23:00:00+00
5188	1	steps	204.00	count	apple_health_import	2017-08-28 23:00:00+00
5189	1	steps	29.00	count	apple_health_import	2017-08-29 23:00:00+00
5190	1	steps	845.00	count	apple_health_import	2017-08-30 23:00:00+00
5191	1	steps	65.00	count	apple_health_import	2017-08-31 23:00:00+00
5192	1	steps	22.00	count	apple_health_import	2017-09-01 23:00:00+00
5193	1	steps	6177.00	count	apple_health_import	2017-09-02 23:00:00+00
5194	1	steps	7616.10	count	apple_health_import	2017-09-03 23:00:00+00
5195	1	steps	6388.00	count	apple_health_import	2017-09-04 23:00:00+00
5196	1	steps	1740.00	count	apple_health_import	2017-09-05 23:00:00+00
5197	1	steps	7294.00	count	apple_health_import	2017-09-06 23:00:00+00
5198	1	steps	95.00	count	apple_health_import	2017-09-07 23:00:00+00
5199	1	steps	69.00	count	apple_health_import	2017-09-09 23:00:00+00
5200	1	steps	130.00	count	apple_health_import	2017-09-10 23:00:00+00
5201	1	steps	7750.00	count	apple_health_import	2017-09-11 23:00:00+00
5202	1	steps	2900.00	count	apple_health_import	2017-09-12 23:00:00+00
5203	1	steps	5403.00	count	apple_health_import	2017-09-13 23:00:00+00
5204	1	steps	11.00	count	apple_health_import	2017-09-14 23:00:00+00
5205	1	steps	101.00	count	apple_health_import	2017-09-15 23:00:00+00
5206	1	steps	24.00	count	apple_health_import	2017-09-16 23:00:00+00
5207	1	steps	35.00	count	apple_health_import	2017-09-17 23:00:00+00
5208	1	steps	10078.00	count	apple_health_import	2017-09-18 23:00:00+00
5209	1	steps	4365.00	count	apple_health_import	2017-09-19 23:00:00+00
5210	1	steps	2117.00	count	apple_health_import	2017-09-20 23:00:00+00
5211	1	steps	20.00	count	apple_health_import	2017-09-21 23:00:00+00
5212	1	steps	36.00	count	apple_health_import	2017-09-22 23:00:00+00
5213	1	steps	18.00	count	apple_health_import	2017-09-23 23:00:00+00
5214	1	steps	9561.00	count	apple_health_import	2017-09-25 23:00:00+00
5215	1	steps	3632.00	count	apple_health_import	2017-09-26 23:00:00+00
5216	1	steps	6333.00	count	apple_health_import	2017-09-27 23:00:00+00
5217	1	steps	18.00	count	apple_health_import	2017-09-28 23:00:00+00
5218	1	steps	24.00	count	apple_health_import	2017-09-30 23:00:00+00
5219	1	steps	39.00	count	apple_health_import	2017-10-01 23:00:00+00
5220	1	steps	1992.00	count	apple_health_import	2017-10-02 23:00:00+00
5221	1	steps	2529.00	count	apple_health_import	2017-10-03 23:00:00+00
5222	1	steps	3657.00	count	apple_health_import	2017-10-04 23:00:00+00
5223	1	steps	343.00	count	apple_health_import	2017-10-05 23:00:00+00
5224	1	steps	8379.00	count	apple_health_import	2017-10-09 23:00:00+00
5225	1	steps	4293.00	count	apple_health_import	2017-10-10 23:00:00+00
5226	1	steps	8405.00	count	apple_health_import	2017-10-11 23:00:00+00
5227	1	steps	97.00	count	apple_health_import	2017-10-12 23:00:00+00
5228	1	steps	55.00	count	apple_health_import	2017-10-13 23:00:00+00
5229	1	steps	21.00	count	apple_health_import	2017-10-14 23:00:00+00
5230	1	steps	41.00	count	apple_health_import	2017-10-15 23:00:00+00
5231	1	steps	6684.00	count	apple_health_import	2017-10-16 23:00:00+00
5232	1	steps	4106.00	count	apple_health_import	2017-10-17 23:00:00+00
5233	1	steps	4903.00	count	apple_health_import	2017-10-18 23:00:00+00
5234	1	steps	27.00	count	apple_health_import	2017-10-22 23:00:00+00
5235	1	steps	15.00	count	apple_health_import	2017-10-25 23:00:00+00
5236	1	steps	138.00	count	apple_health_import	2017-10-26 23:00:00+00
5237	1	steps	3002.00	count	apple_health_import	2017-10-27 23:00:00+00
5238	1	steps	425.00	count	apple_health_import	2017-10-28 23:00:00+00
5239	1	steps	5238.00	count	apple_health_import	2017-10-30 00:00:00+00
5240	1	steps	4641.00	count	apple_health_import	2017-10-31 00:00:00+00
5241	1	steps	4747.24	count	apple_health_import	2017-11-01 00:00:00+00
5242	1	steps	5271.00	count	apple_health_import	2017-11-02 00:00:00+00
5243	1	steps	74.86	count	apple_health_import	2017-11-03 00:00:00+00
5244	1	steps	17.00	count	apple_health_import	2017-11-07 00:00:00+00
5245	1	steps	3519.00	count	apple_health_import	2017-11-08 00:00:00+00
5246	1	steps	4405.00	count	apple_health_import	2017-11-09 00:00:00+00
5247	1	steps	14.00	count	apple_health_import	2017-11-10 00:00:00+00
5248	1	steps	24.00	count	apple_health_import	2017-11-12 00:00:00+00
5249	1	steps	13.00	count	apple_health_import	2017-11-13 00:00:00+00
5250	1	steps	7772.00	count	apple_health_import	2017-11-14 00:00:00+00
5251	1	steps	1640.00	count	apple_health_import	2017-11-15 00:00:00+00
5252	1	steps	27.00	count	apple_health_import	2017-11-16 00:00:00+00
5253	1	steps	20.00	count	apple_health_import	2017-11-17 00:00:00+00
5254	1	steps	27.00	count	apple_health_import	2017-11-18 00:00:00+00
5255	1	steps	2774.00	count	apple_health_import	2017-11-20 00:00:00+00
5256	1	steps	5164.00	count	apple_health_import	2017-11-21 00:00:00+00
5257	1	steps	1279.00	count	apple_health_import	2017-11-22 00:00:00+00
5258	1	steps	2167.00	count	apple_health_import	2017-11-23 00:00:00+00
5259	1	steps	53.00	count	apple_health_import	2017-11-24 00:00:00+00
5260	1	steps	13.00	count	apple_health_import	2017-11-26 00:00:00+00
5261	1	steps	1321.00	count	apple_health_import	2017-11-27 00:00:00+00
5262	1	steps	5337.00	count	apple_health_import	2017-11-28 00:00:00+00
5263	1	steps	2962.00	count	apple_health_import	2017-11-29 00:00:00+00
5264	1	steps	45.00	count	apple_health_import	2017-11-30 00:00:00+00
5265	1	steps	9.00	count	apple_health_import	2017-12-01 00:00:00+00
5266	1	steps	18.00	count	apple_health_import	2017-12-02 00:00:00+00
5267	1	steps	23.00	count	apple_health_import	2017-12-03 00:00:00+00
5268	1	steps	7399.00	count	apple_health_import	2017-12-05 00:00:00+00
5269	1	steps	3905.33	count	apple_health_import	2017-12-06 00:00:00+00
5270	1	steps	2713.00	count	apple_health_import	2017-12-07 00:00:00+00
5271	1	steps	26.00	count	apple_health_import	2017-12-08 00:00:00+00
5272	1	steps	29.00	count	apple_health_import	2017-12-11 00:00:00+00
5273	1	steps	8377.00	count	apple_health_import	2017-12-12 00:00:00+00
5274	1	steps	3215.94	count	apple_health_import	2017-12-13 00:00:00+00
5275	1	steps	4050.00	count	apple_health_import	2017-12-14 00:00:00+00
5276	1	steps	1637.00	count	apple_health_import	2017-12-20 00:00:00+00
5277	1	steps	317.00	count	apple_health_import	2017-12-24 00:00:00+00
5278	1	steps	1034.00	count	apple_health_import	2017-12-25 00:00:00+00
5279	1	steps	25.00	count	apple_health_import	2017-12-26 00:00:00+00
5280	1	steps	14.00	count	apple_health_import	2017-12-27 00:00:00+00
5281	1	steps	36.00	count	apple_health_import	2017-12-28 00:00:00+00
5282	1	steps	36.00	count	apple_health_import	2017-12-29 00:00:00+00
5283	1	steps	67.00	count	apple_health_import	2017-12-30 00:00:00+00
5284	1	steps	23.00	count	apple_health_import	2017-12-31 00:00:00+00
5285	1	steps	8.00	count	apple_health_import	2018-01-02 00:00:00+00
5286	1	steps	584.00	count	apple_health_import	2018-01-03 00:00:00+00
5287	1	steps	10.00	count	apple_health_import	2018-01-04 00:00:00+00
5288	1	steps	13.00	count	apple_health_import	2018-01-06 00:00:00+00
5289	1	steps	159.00	count	apple_health_import	2018-01-07 00:00:00+00
5290	1	steps	2305.00	count	apple_health_import	2018-01-08 00:00:00+00
5291	1	steps	8.00	count	apple_health_import	2018-01-09 00:00:00+00
5292	1	steps	38.00	count	apple_health_import	2018-01-10 00:00:00+00
5293	1	steps	18.00	count	apple_health_import	2018-01-11 00:00:00+00
5294	1	steps	40.00	count	apple_health_import	2018-01-14 00:00:00+00
5295	1	steps	10.00	count	apple_health_import	2018-01-15 00:00:00+00
5296	1	steps	10.00	count	apple_health_import	2018-01-18 00:00:00+00
5297	1	steps	72.00	count	apple_health_import	2018-01-20 00:00:00+00
5298	1	steps	22.00	count	apple_health_import	2018-01-21 00:00:00+00
5299	1	steps	27.00	count	apple_health_import	2018-01-22 00:00:00+00
5300	1	steps	8545.00	count	apple_health_import	2018-01-23 00:00:00+00
5301	1	steps	2780.00	count	apple_health_import	2018-01-24 00:00:00+00
5302	1	steps	3758.00	count	apple_health_import	2018-01-25 00:00:00+00
5303	1	steps	1022.00	count	apple_health_import	2018-01-26 00:00:00+00
5304	1	steps	978.00	count	apple_health_import	2018-01-27 00:00:00+00
5305	1	steps	137.00	count	apple_health_import	2018-01-29 00:00:00+00
5306	1	steps	7697.28	count	apple_health_import	2018-01-30 00:00:00+00
5307	1	steps	3675.00	count	apple_health_import	2018-01-31 00:00:00+00
5308	1	steps	1725.00	count	apple_health_import	2018-02-01 00:00:00+00
5309	1	steps	40.00	count	apple_health_import	2018-02-03 00:00:00+00
5310	1	steps	16.00	count	apple_health_import	2018-02-04 00:00:00+00
5311	1	steps	23.00	count	apple_health_import	2018-02-05 00:00:00+00
5312	1	steps	7895.00	count	apple_health_import	2018-02-06 00:00:00+00
5313	1	steps	28.00	count	apple_health_import	2018-02-07 00:00:00+00
5314	1	steps	1660.00	count	apple_health_import	2018-02-08 00:00:00+00
5315	1	steps	10.00	count	apple_health_import	2018-02-10 00:00:00+00
5316	1	steps	26.00	count	apple_health_import	2018-02-11 00:00:00+00
5317	1	steps	92.00	count	apple_health_import	2018-02-16 00:00:00+00
5318	1	steps	22.00	count	apple_health_import	2018-02-18 00:00:00+00
5319	1	steps	22.00	count	apple_health_import	2018-02-19 00:00:00+00
5320	1	steps	4380.00	count	apple_health_import	2018-02-20 00:00:00+00
5321	1	steps	3493.00	count	apple_health_import	2018-02-21 00:00:00+00
5322	1	steps	3047.00	count	apple_health_import	2018-02-22 00:00:00+00
5323	1	steps	20.00	count	apple_health_import	2018-02-23 00:00:00+00
5324	1	steps	20.00	count	apple_health_import	2018-02-24 00:00:00+00
5325	1	steps	7.00	count	apple_health_import	2018-02-25 00:00:00+00
5326	1	steps	21.00	count	apple_health_import	2018-02-26 00:00:00+00
5327	1	steps	8212.00	count	apple_health_import	2018-02-27 00:00:00+00
5328	1	steps	34.00	count	apple_health_import	2018-02-28 00:00:00+00
5329	1	steps	1748.00	count	apple_health_import	2018-03-01 00:00:00+00
5330	1	steps	2148.00	count	apple_health_import	2018-03-04 00:00:00+00
5331	1	steps	52.00	count	apple_health_import	2018-03-05 00:00:00+00
5332	1	steps	7515.00	count	apple_health_import	2018-03-06 00:00:00+00
5333	1	steps	1887.00	count	apple_health_import	2018-03-07 00:00:00+00
5334	1	steps	1693.00	count	apple_health_import	2018-03-08 00:00:00+00
5335	1	steps	16.00	count	apple_health_import	2018-03-09 00:00:00+00
5336	1	steps	14.00	count	apple_health_import	2018-03-10 00:00:00+00
5337	1	steps	3773.00	count	apple_health_import	2018-03-13 00:00:00+00
5338	1	steps	3222.00	count	apple_health_import	2018-03-14 00:00:00+00
5339	1	steps	3856.00	count	apple_health_import	2018-03-15 00:00:00+00
5340	1	steps	642.00	count	apple_health_import	2018-03-18 00:00:00+00
5341	1	steps	40.00	count	apple_health_import	2018-03-19 00:00:00+00
5342	1	steps	1658.00	count	apple_health_import	2018-03-20 00:00:00+00
5343	1	steps	2797.00	count	apple_health_import	2018-03-21 00:00:00+00
5344	1	steps	3373.00	count	apple_health_import	2018-03-22 00:00:00+00
5345	1	steps	809.00	count	apple_health_import	2018-03-25 23:00:00+00
5346	1	steps	6143.00	count	apple_health_import	2018-03-26 23:00:00+00
5347	1	steps	1465.00	count	apple_health_import	2018-03-27 23:00:00+00
5348	1	steps	4907.00	count	apple_health_import	2018-03-28 23:00:00+00
5349	1	steps	11.00	count	apple_health_import	2018-03-31 23:00:00+00
5350	1	steps	63.00	count	apple_health_import	2018-04-01 23:00:00+00
5351	1	steps	28.00	count	apple_health_import	2018-04-02 23:00:00+00
5352	1	steps	881.00	count	apple_health_import	2018-04-03 23:00:00+00
5353	1	steps	39.00	count	apple_health_import	2018-04-04 23:00:00+00
5354	1	steps	10.00	count	apple_health_import	2018-04-05 23:00:00+00
5355	1	steps	9.00	count	apple_health_import	2018-04-07 23:00:00+00
5356	1	steps	90.00	count	apple_health_import	2018-04-08 23:00:00+00
5357	1	steps	21.00	count	apple_health_import	2018-04-10 23:00:00+00
5358	1	steps	10.00	count	apple_health_import	2018-04-14 23:00:00+00
5359	1	steps	202.00	count	apple_health_import	2018-04-15 23:00:00+00
5360	1	steps	11051.04	count	apple_health_import	2018-04-16 23:00:00+00
5361	1	steps	2363.00	count	apple_health_import	2018-04-17 23:00:00+00
5362	1	steps	20696.00	count	apple_health_import	2018-04-18 23:00:00+00
5363	1	steps	2168.45	count	apple_health_import	2018-04-19 23:00:00+00
5364	1	steps	36.00	count	apple_health_import	2018-04-20 23:00:00+00
5365	1	steps	16.00	count	apple_health_import	2018-04-22 23:00:00+00
5366	1	steps	12621.34	count	apple_health_import	2018-04-23 23:00:00+00
5367	1	steps	5527.00	count	apple_health_import	2018-04-24 23:00:00+00
5368	1	steps	3691.00	count	apple_health_import	2018-04-25 23:00:00+00
5369	1	steps	6270.00	count	apple_health_import	2018-04-27 23:00:00+00
5370	1	steps	22.00	count	apple_health_import	2018-04-28 23:00:00+00
5371	1	steps	536.00	count	apple_health_import	2018-04-29 23:00:00+00
5372	1	steps	2434.00	count	apple_health_import	2018-04-30 23:00:00+00
5373	1	steps	26.00	count	apple_health_import	2018-05-01 23:00:00+00
5374	1	steps	123.00	count	apple_health_import	2018-05-02 23:00:00+00
5375	1	steps	9.00	count	apple_health_import	2018-05-03 23:00:00+00
5376	1	steps	14.00	count	apple_health_import	2018-05-04 23:00:00+00
5377	1	steps	359.00	count	apple_health_import	2018-05-07 23:00:00+00
5378	1	steps	4964.00	count	apple_health_import	2018-05-08 23:00:00+00
5379	1	steps	1836.00	count	apple_health_import	2018-05-09 23:00:00+00
5380	1	steps	11.00	count	apple_health_import	2018-05-11 23:00:00+00
5381	1	steps	162.00	count	apple_health_import	2018-05-12 23:00:00+00
5382	1	steps	41.00	count	apple_health_import	2018-05-13 23:00:00+00
5383	1	steps	5766.00	count	apple_health_import	2018-05-14 23:00:00+00
5384	1	steps	4478.00	count	apple_health_import	2018-05-15 23:00:00+00
5385	1	steps	328.00	count	apple_health_import	2018-05-16 23:00:00+00
5386	1	steps	19.00	count	apple_health_import	2018-05-18 23:00:00+00
5387	1	steps	1595.00	count	apple_health_import	2018-05-21 23:00:00+00
5388	1	steps	1164.00	count	apple_health_import	2018-05-22 23:00:00+00
5389	1	steps	5663.00	count	apple_health_import	2018-05-23 23:00:00+00
5390	1	steps	15.00	count	apple_health_import	2018-05-24 23:00:00+00
5391	1	steps	24.00	count	apple_health_import	2018-05-26 23:00:00+00
5392	1	steps	23.00	count	apple_health_import	2018-05-27 23:00:00+00
5393	1	steps	5651.00	count	apple_health_import	2018-05-28 23:00:00+00
5394	1	steps	14.00	count	apple_health_import	2018-05-29 23:00:00+00
5395	1	steps	149.00	count	apple_health_import	2018-05-30 23:00:00+00
5396	1	steps	10.00	count	apple_health_import	2018-05-31 23:00:00+00
5397	1	steps	2346.00	count	apple_health_import	2018-06-01 23:00:00+00
5398	1	steps	770.00	count	apple_health_import	2018-06-02 23:00:00+00
5399	1	steps	4057.00	count	apple_health_import	2018-06-04 23:00:00+00
5400	1	steps	2756.00	count	apple_health_import	2018-06-05 23:00:00+00
5401	1	steps	20.00	count	apple_health_import	2018-06-09 23:00:00+00
5402	1	steps	25.00	count	apple_health_import	2018-06-10 23:00:00+00
5403	1	steps	36.00	count	apple_health_import	2018-06-11 23:00:00+00
5404	1	steps	51.00	count	apple_health_import	2018-06-12 23:00:00+00
5405	1	steps	7320.00	count	apple_health_import	2018-06-13 23:00:00+00
5406	1	steps	21.00	count	apple_health_import	2018-06-14 23:00:00+00
5407	1	steps	3823.00	count	apple_health_import	2018-06-19 23:00:00+00
5408	1	steps	15.00	count	apple_health_import	2018-06-23 23:00:00+00
5409	1	steps	484.00	count	apple_health_import	2018-06-24 23:00:00+00
5410	1	steps	5426.00	count	apple_health_import	2018-06-25 23:00:00+00
5411	1	steps	28.00	count	apple_health_import	2018-06-26 23:00:00+00
5412	1	steps	22.00	count	apple_health_import	2018-06-27 23:00:00+00
5413	1	steps	9.00	count	apple_health_import	2018-06-28 23:00:00+00
5414	1	steps	3121.56	count	apple_health_import	2018-06-29 23:00:00+00
5415	1	steps	9.63	count	apple_health_import	2018-07-03 23:00:00+00
5416	1	steps	5315.37	count	apple_health_import	2018-07-04 23:00:00+00
5417	1	steps	33.00	count	apple_health_import	2018-07-07 23:00:00+00
5418	1	steps	77.00	count	apple_health_import	2018-07-09 23:00:00+00
5419	1	steps	32.00	count	apple_health_import	2018-07-10 23:00:00+00
5420	1	steps	5150.00	count	apple_health_import	2018-07-11 23:00:00+00
5421	1	steps	21.00	count	apple_health_import	2018-07-12 23:00:00+00
5422	1	steps	76.00	count	apple_health_import	2018-07-13 23:00:00+00
5423	1	steps	7486.00	count	apple_health_import	2018-07-14 23:00:00+00
5424	1	steps	18.00	count	apple_health_import	2018-07-17 23:00:00+00
5425	1	steps	33.00	count	apple_health_import	2018-07-19 23:00:00+00
5426	1	steps	81.00	count	apple_health_import	2018-07-21 23:00:00+00
5427	1	steps	21.00	count	apple_health_import	2018-07-22 23:00:00+00
5428	1	steps	14.00	count	apple_health_import	2018-07-23 23:00:00+00
5429	1	steps	23.00	count	apple_health_import	2018-07-24 23:00:00+00
5430	1	steps	40.00	count	apple_health_import	2018-07-25 23:00:00+00
5431	1	steps	21.00	count	apple_health_import	2018-07-26 23:00:00+00
5432	1	steps	3.00	count	apple_health_import	2018-07-27 23:00:00+00
5433	1	steps	80.00	count	apple_health_import	2018-07-29 23:00:00+00
5434	1	steps	65.00	count	apple_health_import	2018-07-30 23:00:00+00
5435	1	steps	14.00	count	apple_health_import	2018-07-31 23:00:00+00
5436	1	steps	48.00	count	apple_health_import	2018-08-04 23:00:00+00
5437	1	steps	37.00	count	apple_health_import	2018-08-05 23:00:00+00
5438	1	steps	40.00	count	apple_health_import	2018-08-06 23:00:00+00
5439	1	steps	46.00	count	apple_health_import	2018-08-07 23:00:00+00
5440	1	steps	70.39	count	apple_health_import	2018-08-08 23:00:00+00
5441	1	steps	1902.00	count	apple_health_import	2018-08-10 23:00:00+00
5442	1	steps	39.00	count	apple_health_import	2018-08-11 23:00:00+00
5443	1	steps	45.00	count	apple_health_import	2018-08-18 23:00:00+00
5444	1	steps	2769.00	count	apple_health_import	2018-08-19 23:00:00+00
5445	1	steps	41.00	count	apple_health_import	2018-08-20 23:00:00+00
5446	1	steps	31.00	count	apple_health_import	2018-08-21 23:00:00+00
5447	1	steps	13.00	count	apple_health_import	2018-08-22 23:00:00+00
5448	1	steps	37.00	count	apple_health_import	2018-08-23 23:00:00+00
5449	1	steps	12.00	count	apple_health_import	2018-08-24 23:00:00+00
5450	1	steps	8.00	count	apple_health_import	2018-09-02 23:00:00+00
5451	1	steps	21.00	count	apple_health_import	2018-09-03 23:00:00+00
5452	1	steps	29.00	count	apple_health_import	2018-09-04 23:00:00+00
5453	1	steps	29.00	count	apple_health_import	2018-09-05 23:00:00+00
5454	1	steps	22.00	count	apple_health_import	2018-09-06 23:00:00+00
5455	1	steps	394.00	count	apple_health_import	2018-09-08 23:00:00+00
5456	1	steps	4914.58	count	apple_health_import	2018-09-09 23:00:00+00
5457	1	steps	4552.00	count	apple_health_import	2018-09-11 23:00:00+00
5458	1	steps	4340.00	count	apple_health_import	2018-09-12 23:00:00+00
5459	1	steps	37.00	count	apple_health_import	2018-09-13 23:00:00+00
5460	1	steps	223.00	count	apple_health_import	2018-09-14 23:00:00+00
5461	1	steps	33.00	count	apple_health_import	2018-09-15 23:00:00+00
5462	1	steps	314.00	count	apple_health_import	2018-09-16 23:00:00+00
5463	1	steps	8870.00	count	apple_health_import	2018-09-18 23:00:00+00
5464	1	steps	4855.00	count	apple_health_import	2018-09-19 23:00:00+00
5465	1	steps	6334.00	count	apple_health_import	2018-09-20 23:00:00+00
5466	1	steps	6759.00	count	apple_health_import	2018-09-21 23:00:00+00
5467	1	steps	5318.00	count	apple_health_import	2018-09-22 23:00:00+00
5468	1	steps	7221.00	count	apple_health_import	2018-09-23 23:00:00+00
5469	1	steps	5669.00	count	apple_health_import	2018-09-24 23:00:00+00
5470	1	steps	6867.00	count	apple_health_import	2018-09-25 23:00:00+00
5471	1	steps	4186.00	count	apple_health_import	2018-09-26 23:00:00+00
5472	1	steps	3533.00	count	apple_health_import	2018-09-27 23:00:00+00
5473	1	steps	5470.55	count	apple_health_import	2018-09-29 23:00:00+00
5474	1	steps	8195.18	count	apple_health_import	2018-09-30 23:00:00+00
5475	1	steps	8344.13	count	apple_health_import	2018-10-01 23:00:00+00
5476	1	steps	8049.27	count	apple_health_import	2018-10-02 23:00:00+00
5477	1	steps	2992.00	count	apple_health_import	2018-10-03 23:00:00+00
5478	1	steps	4872.00	count	apple_health_import	2018-10-04 23:00:00+00
5479	1	steps	4954.00	count	apple_health_import	2018-10-05 23:00:00+00
5480	1	steps	5402.99	count	apple_health_import	2018-10-06 23:00:00+00
5481	1	steps	6525.94	count	apple_health_import	2018-10-07 23:00:00+00
5482	1	steps	4426.07	count	apple_health_import	2018-10-08 23:00:00+00
5483	1	steps	4567.90	count	apple_health_import	2018-10-09 23:00:00+00
5484	1	steps	6658.10	count	apple_health_import	2018-10-10 23:00:00+00
5485	1	steps	6658.10	count	apple_health_import	2018-10-11 23:00:00+00
5486	1	steps	6658.10	count	apple_health_import	2018-10-12 23:00:00+00
5487	1	steps	6543.43	count	apple_health_import	2018-10-13 23:00:00+00
5488	1	steps	2698.17	count	apple_health_import	2018-10-14 23:00:00+00
5489	1	steps	2854.69	count	apple_health_import	2018-10-15 23:00:00+00
5490	1	steps	6303.64	count	apple_health_import	2018-10-16 23:00:00+00
5491	1	steps	6061.39	count	apple_health_import	2018-10-17 23:00:00+00
5492	1	steps	28.00	count	apple_health_import	2018-10-18 23:00:00+00
5493	1	steps	16.00	count	apple_health_import	2018-10-19 23:00:00+00
5494	1	steps	5147.61	count	apple_health_import	2018-10-20 23:00:00+00
5495	1	steps	9520.20	count	apple_health_import	2018-10-21 23:00:00+00
5496	1	steps	9492.22	count	apple_health_import	2018-10-22 23:00:00+00
5497	1	steps	9492.22	count	apple_health_import	2018-10-23 23:00:00+00
5498	1	steps	9492.22	count	apple_health_import	2018-10-24 23:00:00+00
5499	1	steps	8112.54	count	apple_health_import	2018-10-25 23:00:00+00
5500	1	steps	10.00	count	apple_health_import	2018-10-26 23:00:00+00
5501	1	steps	27.00	count	apple_health_import	2018-10-27 23:00:00+00
5502	1	steps	6007.31	count	apple_health_import	2018-10-29 00:00:00+00
5503	1	steps	7316.49	count	apple_health_import	2018-10-30 00:00:00+00
5504	1	steps	7233.00	count	apple_health_import	2018-10-31 00:00:00+00
5505	1	steps	4971.87	count	apple_health_import	2018-11-01 00:00:00+00
5506	1	steps	6644.21	count	apple_health_import	2018-11-02 00:00:00+00
5507	1	steps	6691.91	count	apple_health_import	2018-11-03 00:00:00+00
5508	1	steps	6691.91	count	apple_health_import	2018-11-04 00:00:00+00
5509	1	steps	6691.91	count	apple_health_import	2018-11-05 00:00:00+00
5510	1	steps	6691.91	count	apple_health_import	2018-11-06 00:00:00+00
5511	1	steps	5226.16	count	apple_health_import	2018-11-07 00:00:00+00
5512	1	steps	4535.00	count	apple_health_import	2018-11-08 00:00:00+00
5513	1	steps	9297.00	count	apple_health_import	2018-11-09 00:00:00+00
5514	1	steps	8209.00	count	apple_health_import	2018-11-10 00:00:00+00
5515	1	steps	27992.00	count	apple_health_import	2018-11-11 00:00:00+00
5516	1	steps	7649.00	count	apple_health_import	2018-11-12 00:00:00+00
5517	1	steps	5779.00	count	apple_health_import	2018-11-13 00:00:00+00
5518	1	steps	7074.00	count	apple_health_import	2018-11-14 00:00:00+00
5519	1	steps	3045.00	count	apple_health_import	2018-11-15 00:00:00+00
5520	1	steps	8413.00	count	apple_health_import	2018-11-16 00:00:00+00
5521	1	steps	3639.00	count	apple_health_import	2018-11-17 00:00:00+00
5522	1	steps	9459.00	count	apple_health_import	2018-11-18 00:00:00+00
5523	1	steps	9684.34	count	apple_health_import	2018-11-19 00:00:00+00
5524	1	steps	4284.13	count	apple_health_import	2018-11-20 00:00:00+00
5525	1	steps	10595.00	count	apple_health_import	2018-11-21 00:00:00+00
5526	1	steps	12318.59	count	apple_health_import	2018-11-22 00:00:00+00
5527	1	steps	9453.00	count	apple_health_import	2018-11-23 00:00:00+00
5528	1	steps	9017.59	count	apple_health_import	2018-11-24 00:00:00+00
5529	1	steps	41.00	count	apple_health_import	2018-11-25 00:00:00+00
5530	1	steps	4543.00	count	apple_health_import	2018-11-26 00:00:00+00
5531	1	steps	4309.00	count	apple_health_import	2018-11-27 00:00:00+00
5532	1	steps	9877.00	count	apple_health_import	2018-11-28 00:00:00+00
5533	1	steps	8246.00	count	apple_health_import	2018-11-29 00:00:00+00
5534	1	steps	11132.00	count	apple_health_import	2018-11-30 00:00:00+00
5535	1	steps	12799.00	count	apple_health_import	2018-12-01 00:00:00+00
5536	1	steps	9973.00	count	apple_health_import	2018-12-02 00:00:00+00
5537	1	steps	4795.00	count	apple_health_import	2018-12-03 00:00:00+00
5538	1	steps	147.00	count	apple_health_import	2018-12-05 00:00:00+00
5539	1	steps	242.00	count	apple_health_import	2018-12-06 00:00:00+00
5540	1	steps	211.00	count	apple_health_import	2018-12-07 00:00:00+00
5541	1	steps	8055.00	count	apple_health_import	2018-12-08 00:00:00+00
5542	1	steps	6940.00	count	apple_health_import	2018-12-09 00:00:00+00
5543	1	steps	5117.00	count	apple_health_import	2018-12-10 00:00:00+00
5544	1	steps	4037.00	count	apple_health_import	2018-12-11 00:00:00+00
5545	1	steps	6389.00	count	apple_health_import	2018-12-12 00:00:00+00
5546	1	steps	5371.00	count	apple_health_import	2018-12-13 00:00:00+00
5547	1	steps	12164.00	count	apple_health_import	2018-12-14 00:00:00+00
5548	1	steps	7962.00	count	apple_health_import	2018-12-15 00:00:00+00
5549	1	steps	8210.00	count	apple_health_import	2018-12-16 00:00:00+00
5550	1	steps	8650.00	count	apple_health_import	2018-12-17 00:00:00+00
5551	1	steps	4179.00	count	apple_health_import	2018-12-18 00:00:00+00
5552	1	steps	5264.00	count	apple_health_import	2018-12-19 00:00:00+00
5553	1	steps	8563.00	count	apple_health_import	2018-12-20 00:00:00+00
5554	1	steps	10590.00	count	apple_health_import	2018-12-21 00:00:00+00
5555	1	steps	10967.00	count	apple_health_import	2018-12-22 00:00:00+00
5556	1	steps	8709.00	count	apple_health_import	2018-12-23 00:00:00+00
5557	1	steps	1664.00	count	apple_health_import	2018-12-24 00:00:00+00
5558	1	steps	14.00	count	apple_health_import	2018-12-25 00:00:00+00
5559	1	steps	9772.00	count	apple_health_import	2018-12-27 00:00:00+00
5560	1	steps	10404.00	count	apple_health_import	2018-12-28 00:00:00+00
5561	1	steps	8891.00	count	apple_health_import	2018-12-29 00:00:00+00
5562	1	steps	8949.00	count	apple_health_import	2018-12-30 00:00:00+00
5563	1	steps	17.00	count	apple_health_import	2018-12-31 00:00:00+00
5564	1	steps	11792.00	count	apple_health_import	2019-01-01 00:00:00+00
5565	1	steps	10592.00	count	apple_health_import	2019-01-02 00:00:00+00
5566	1	steps	7068.00	count	apple_health_import	2019-01-03 00:00:00+00
5567	1	steps	7693.00	count	apple_health_import	2019-01-04 00:00:00+00
5568	1	steps	10106.00	count	apple_health_import	2019-01-05 00:00:00+00
5569	1	steps	4830.00	count	apple_health_import	2019-01-06 00:00:00+00
5570	1	steps	21.00	count	apple_health_import	2019-01-07 00:00:00+00
5571	1	steps	150.00	count	apple_health_import	2019-01-08 00:00:00+00
5572	1	steps	28.00	count	apple_health_import	2019-01-09 00:00:00+00
5573	1	steps	43.00	count	apple_health_import	2019-01-10 00:00:00+00
5574	1	steps	8238.00	count	apple_health_import	2019-01-11 00:00:00+00
5575	1	steps	64.00	count	apple_health_import	2019-01-12 00:00:00+00
5576	1	steps	5226.00	count	apple_health_import	2019-01-13 00:00:00+00
5577	1	steps	10921.00	count	apple_health_import	2019-01-14 00:00:00+00
5578	1	steps	7409.00	count	apple_health_import	2019-01-15 00:00:00+00
5579	1	steps	9322.00	count	apple_health_import	2019-01-16 00:00:00+00
5580	1	steps	4808.00	count	apple_health_import	2019-01-17 00:00:00+00
5581	1	steps	5403.00	count	apple_health_import	2019-01-18 00:00:00+00
5582	1	steps	599.00	count	apple_health_import	2019-01-19 00:00:00+00
5583	1	steps	6100.00	count	apple_health_import	2019-01-20 00:00:00+00
5584	1	steps	5218.00	count	apple_health_import	2019-01-21 00:00:00+00
5585	1	steps	4203.00	count	apple_health_import	2019-01-22 00:00:00+00
5586	1	steps	14.00	count	apple_health_import	2019-01-23 00:00:00+00
5587	1	steps	4027.00	count	apple_health_import	2019-01-24 00:00:00+00
5588	1	steps	18123.00	count	apple_health_import	2019-01-25 00:00:00+00
5589	1	steps	6949.00	count	apple_health_import	2019-01-26 00:00:00+00
5590	1	steps	13892.00	count	apple_health_import	2019-01-27 00:00:00+00
5591	1	steps	7832.00	count	apple_health_import	2019-01-28 00:00:00+00
5592	1	steps	3844.00	count	apple_health_import	2019-01-29 00:00:00+00
5593	1	steps	6316.07	count	apple_health_import	2019-01-30 00:00:00+00
5594	1	steps	5416.00	count	apple_health_import	2019-01-31 00:00:00+00
5595	1	steps	6745.00	count	apple_health_import	2019-02-01 00:00:00+00
5596	1	steps	5410.50	count	apple_health_import	2019-02-02 00:00:00+00
5597	1	steps	45.00	count	apple_health_import	2019-02-03 00:00:00+00
5598	1	steps	5516.00	count	apple_health_import	2019-02-04 00:00:00+00
5599	1	steps	3878.00	count	apple_health_import	2019-02-05 00:00:00+00
5600	1	steps	4236.00	count	apple_health_import	2019-02-06 00:00:00+00
5601	1	steps	3869.00	count	apple_health_import	2019-02-07 00:00:00+00
5602	1	steps	9333.00	count	apple_health_import	2019-02-08 00:00:00+00
5603	1	steps	6113.00	count	apple_health_import	2019-02-09 00:00:00+00
5604	1	steps	5027.00	count	apple_health_import	2019-02-10 00:00:00+00
5605	1	steps	4607.00	count	apple_health_import	2019-02-11 00:00:00+00
5606	1	steps	5240.00	count	apple_health_import	2019-02-12 00:00:00+00
5607	1	steps	4990.00	count	apple_health_import	2019-02-13 00:00:00+00
5608	1	steps	4120.00	count	apple_health_import	2019-02-14 00:00:00+00
5609	1	steps	9152.00	count	apple_health_import	2019-02-15 00:00:00+00
5610	1	steps	7859.00	count	apple_health_import	2019-02-16 00:00:00+00
5611	1	steps	5094.00	count	apple_health_import	2019-02-17 00:00:00+00
5612	1	steps	4158.00	count	apple_health_import	2019-02-18 00:00:00+00
5613	1	steps	48.00	count	apple_health_import	2019-02-19 00:00:00+00
5614	1	steps	8366.00	count	apple_health_import	2019-02-20 00:00:00+00
5615	1	steps	101.00	count	apple_health_import	2019-02-21 00:00:00+00
5616	1	steps	8560.00	count	apple_health_import	2019-02-22 00:00:00+00
5617	1	steps	3508.00	count	apple_health_import	2019-02-23 00:00:00+00
5618	1	steps	6025.00	count	apple_health_import	2019-02-25 00:00:00+00
5619	1	steps	3825.00	count	apple_health_import	2019-02-26 00:00:00+00
5620	1	steps	4483.00	count	apple_health_import	2019-02-27 00:00:00+00
5621	1	steps	4029.00	count	apple_health_import	2019-02-28 00:00:00+00
5622	1	steps	17.00	count	apple_health_import	2019-03-01 00:00:00+00
5623	1	steps	11697.00	count	apple_health_import	2019-03-02 00:00:00+00
5624	1	steps	6456.00	count	apple_health_import	2019-03-03 00:00:00+00
5625	1	steps	7211.00	count	apple_health_import	2019-03-04 00:00:00+00
5626	1	steps	4700.00	count	apple_health_import	2019-03-05 00:00:00+00
5627	1	steps	5741.00	count	apple_health_import	2019-03-06 00:00:00+00
5628	1	steps	146.59	count	apple_health_import	2019-03-07 00:00:00+00
5629	1	steps	18.11	count	apple_health_import	2019-03-08 00:00:00+00
5630	1	steps	3095.30	count	apple_health_import	2019-03-09 00:00:00+00
5631	1	steps	12824.00	count	apple_health_import	2019-03-10 00:00:00+00
5632	1	steps	348.00	count	apple_health_import	2019-03-11 00:00:00+00
5633	1	steps	3783.00	count	apple_health_import	2019-03-12 00:00:00+00
5634	1	steps	4121.00	count	apple_health_import	2019-03-13 00:00:00+00
5635	1	steps	4700.00	count	apple_health_import	2019-03-14 00:00:00+00
5636	1	steps	8836.00	count	apple_health_import	2019-03-15 00:00:00+00
5637	1	steps	9851.11	count	apple_health_import	2019-03-16 00:00:00+00
5638	1	steps	7296.00	count	apple_health_import	2019-03-17 00:00:00+00
5639	1	steps	5731.00	count	apple_health_import	2019-03-18 00:00:00+00
5640	1	steps	4866.00	count	apple_health_import	2019-03-19 00:00:00+00
5641	1	steps	2616.00	count	apple_health_import	2019-03-20 00:00:00+00
5642	1	steps	3910.00	count	apple_health_import	2019-03-21 00:00:00+00
5643	1	steps	8393.00	count	apple_health_import	2019-03-22 00:00:00+00
5644	1	steps	56.00	count	apple_health_import	2019-03-23 00:00:00+00
5645	1	steps	6895.89	count	apple_health_import	2019-03-24 00:00:00+00
5646	1	steps	4086.11	count	apple_health_import	2019-03-25 00:00:00+00
5647	1	steps	4286.00	count	apple_health_import	2019-03-26 00:00:00+00
5648	1	steps	6370.00	count	apple_health_import	2019-03-27 00:00:00+00
5649	1	steps	5842.00	count	apple_health_import	2019-03-28 00:00:00+00
5650	1	steps	7706.00	count	apple_health_import	2019-03-29 00:00:00+00
5651	1	steps	9609.00	count	apple_health_import	2019-03-30 00:00:00+00
5652	1	steps	7061.00	count	apple_health_import	2019-03-31 00:00:00+00
5653	1	steps	3695.00	count	apple_health_import	2019-03-31 23:00:00+00
5654	1	steps	8.00	count	apple_health_import	2019-04-01 23:00:00+00
5655	1	steps	4626.00	count	apple_health_import	2019-04-02 23:00:00+00
5656	1	steps	48.00	count	apple_health_import	2019-04-03 23:00:00+00
5657	1	steps	4546.00	count	apple_health_import	2019-04-04 23:00:00+00
5658	1	steps	8279.00	count	apple_health_import	2019-04-05 23:00:00+00
5659	1	steps	6333.00	count	apple_health_import	2019-04-06 23:00:00+00
5660	1	steps	14979.00	count	apple_health_import	2019-04-07 23:00:00+00
5661	1	steps	10.00	count	apple_health_import	2019-04-08 23:00:00+00
5662	1	steps	6339.00	count	apple_health_import	2019-04-09 23:00:00+00
5663	1	steps	31.00	count	apple_health_import	2019-04-10 23:00:00+00
5664	1	steps	7912.00	count	apple_health_import	2019-04-11 23:00:00+00
5665	1	steps	7773.00	count	apple_health_import	2019-04-12 23:00:00+00
5666	1	steps	6571.00	count	apple_health_import	2019-04-13 23:00:00+00
5667	1	steps	7882.00	count	apple_health_import	2019-04-14 23:00:00+00
5668	1	steps	25.00	count	apple_health_import	2019-04-15 23:00:00+00
5669	1	steps	211.00	count	apple_health_import	2019-04-16 23:00:00+00
5670	1	steps	128.00	count	apple_health_import	2019-04-17 23:00:00+00
5671	1	steps	77.23	count	apple_health_import	2019-04-18 23:00:00+00
5672	1	steps	112.77	count	apple_health_import	2019-04-19 23:00:00+00
5673	1	steps	13.00	count	apple_health_import	2019-04-20 23:00:00+00
5674	1	steps	53.00	count	apple_health_import	2019-04-21 23:00:00+00
5675	1	steps	4054.00	count	apple_health_import	2019-04-22 23:00:00+00
5676	1	steps	10833.00	count	apple_health_import	2019-04-23 23:00:00+00
5677	1	steps	3384.00	count	apple_health_import	2019-04-24 23:00:00+00
5678	1	steps	10882.00	count	apple_health_import	2019-04-25 23:00:00+00
5679	1	steps	7820.00	count	apple_health_import	2019-04-26 23:00:00+00
5680	1	steps	6988.00	count	apple_health_import	2019-04-27 23:00:00+00
5681	1	steps	6641.00	count	apple_health_import	2019-04-28 23:00:00+00
5682	1	steps	8459.00	count	apple_health_import	2019-04-29 23:00:00+00
5683	1	steps	21.00	count	apple_health_import	2019-04-30 23:00:00+00
5684	1	steps	28.00	count	apple_health_import	2019-05-01 23:00:00+00
5685	1	steps	9620.00	count	apple_health_import	2019-05-02 23:00:00+00
5686	1	steps	107.00	count	apple_health_import	2019-05-04 23:00:00+00
5687	1	steps	187.00	count	apple_health_import	2019-05-05 23:00:00+00
5688	1	steps	92.00	count	apple_health_import	2019-05-06 23:00:00+00
5689	1	steps	4210.00	count	apple_health_import	2019-05-07 23:00:00+00
5690	1	steps	4554.00	count	apple_health_import	2019-05-08 23:00:00+00
5691	1	steps	6399.00	count	apple_health_import	2019-05-09 23:00:00+00
5692	1	steps	47.00	count	apple_health_import	2019-05-11 23:00:00+00
5693	1	steps	9513.00	count	apple_health_import	2019-05-12 23:00:00+00
5694	1	steps	1755.00	count	apple_health_import	2019-05-13 23:00:00+00
5695	1	steps	1706.00	count	apple_health_import	2019-05-14 23:00:00+00
5696	1	steps	1426.00	count	apple_health_import	2019-05-15 23:00:00+00
5697	1	steps	7617.00	count	apple_health_import	2019-05-16 23:00:00+00
5698	1	steps	83.00	count	apple_health_import	2019-05-17 23:00:00+00
5699	1	steps	53.00	count	apple_health_import	2019-05-19 23:00:00+00
5700	1	steps	9.00	count	apple_health_import	2019-05-20 23:00:00+00
5701	1	steps	131.00	count	apple_health_import	2019-05-23 23:00:00+00
5702	1	steps	63.00	count	apple_health_import	2019-05-24 23:00:00+00
5703	1	steps	29.00	count	apple_health_import	2019-05-25 23:00:00+00
5704	1	steps	16.00	count	apple_health_import	2019-05-26 23:00:00+00
5705	1	steps	3882.00	count	apple_health_import	2019-05-27 23:00:00+00
5706	1	steps	4053.00	count	apple_health_import	2019-05-28 23:00:00+00
5707	1	steps	3735.00	count	apple_health_import	2019-05-29 23:00:00+00
5708	1	steps	241.00	count	apple_health_import	2019-05-30 23:00:00+00
5709	1	steps	8.00	count	apple_health_import	2019-05-31 23:00:00+00
5710	1	steps	6590.00	count	apple_health_import	2019-06-02 23:00:00+00
5711	1	steps	8106.00	count	apple_health_import	2019-06-03 23:00:00+00
5712	1	steps	1615.00	count	apple_health_import	2019-06-04 23:00:00+00
5713	1	steps	34.00	count	apple_health_import	2019-06-05 23:00:00+00
5714	1	steps	3346.00	count	apple_health_import	2019-06-06 23:00:00+00
5715	1	steps	129.00	count	apple_health_import	2019-06-07 23:00:00+00
5716	1	steps	6036.00	count	apple_health_import	2019-06-08 23:00:00+00
5717	1	steps	201.00	count	apple_health_import	2019-06-09 23:00:00+00
5718	1	steps	1252.00	count	apple_health_import	2019-06-10 23:00:00+00
5719	1	steps	1244.00	count	apple_health_import	2019-06-11 23:00:00+00
5720	1	steps	16.00	count	apple_health_import	2019-06-12 23:00:00+00
5721	1	steps	8.00	count	apple_health_import	2019-06-13 23:00:00+00
5722	1	steps	689.00	count	apple_health_import	2019-06-14 23:00:00+00
5723	1	steps	3912.00	count	apple_health_import	2019-06-16 23:00:00+00
5724	1	steps	2931.00	count	apple_health_import	2019-06-17 23:00:00+00
5725	1	steps	4350.00	count	apple_health_import	2019-06-18 23:00:00+00
5726	1	steps	10746.00	count	apple_health_import	2019-06-19 23:00:00+00
5727	1	steps	164.00	count	apple_health_import	2019-06-20 23:00:00+00
5728	1	steps	33.00	count	apple_health_import	2019-06-21 23:00:00+00
5729	1	steps	23.00	count	apple_health_import	2019-06-22 23:00:00+00
5730	1	steps	3335.00	count	apple_health_import	2019-06-23 23:00:00+00
5731	1	steps	43.00	count	apple_health_import	2019-06-24 23:00:00+00
5732	1	steps	8.00	count	apple_health_import	2019-06-25 23:00:00+00
5733	1	steps	177.00	count	apple_health_import	2019-06-26 23:00:00+00
5734	1	steps	63.00	count	apple_health_import	2019-06-27 23:00:00+00
5735	1	steps	85.00	count	apple_health_import	2019-06-28 23:00:00+00
5736	1	steps	38.00	count	apple_health_import	2019-06-29 23:00:00+00
5737	1	steps	130.00	count	apple_health_import	2019-06-30 23:00:00+00
5738	1	steps	3809.00	count	apple_health_import	2019-07-01 23:00:00+00
5739	1	steps	5765.00	count	apple_health_import	2019-07-02 23:00:00+00
5740	1	steps	6301.00	count	apple_health_import	2019-07-03 23:00:00+00
5741	1	steps	3590.00	count	apple_health_import	2019-07-04 23:00:00+00
5742	1	steps	20.00	count	apple_health_import	2019-07-05 23:00:00+00
5743	1	steps	41.00	count	apple_health_import	2019-07-06 23:00:00+00
5744	1	steps	4539.00	count	apple_health_import	2019-07-07 23:00:00+00
5745	1	steps	10.00	count	apple_health_import	2019-07-08 23:00:00+00
5746	1	steps	9955.00	count	apple_health_import	2019-07-09 23:00:00+00
5747	1	steps	487.00	count	apple_health_import	2019-07-10 23:00:00+00
5748	1	steps	126.00	count	apple_health_import	2019-07-11 23:00:00+00
5749	1	steps	56.00	count	apple_health_import	2019-07-13 23:00:00+00
5750	1	steps	7467.00	count	apple_health_import	2019-07-14 23:00:00+00
5751	1	steps	419.00	count	apple_health_import	2019-07-15 23:00:00+00
5752	1	steps	163.00	count	apple_health_import	2019-07-16 23:00:00+00
5753	1	steps	313.00	count	apple_health_import	2019-07-17 23:00:00+00
5754	1	steps	192.00	count	apple_health_import	2019-07-19 23:00:00+00
5755	1	steps	404.00	count	apple_health_import	2019-07-20 23:00:00+00
5756	1	steps	44.00	count	apple_health_import	2019-07-21 23:00:00+00
5757	1	steps	53.00	count	apple_health_import	2019-07-22 23:00:00+00
5758	1	steps	202.00	count	apple_health_import	2019-07-23 23:00:00+00
5759	1	steps	176.00	count	apple_health_import	2019-07-24 23:00:00+00
5760	1	steps	62.00	count	apple_health_import	2019-07-25 23:00:00+00
5761	1	steps	41.00	count	apple_health_import	2019-07-26 23:00:00+00
5762	1	steps	45.00	count	apple_health_import	2019-07-27 23:00:00+00
5763	1	steps	16.00	count	apple_health_import	2019-07-29 23:00:00+00
5764	1	steps	76.00	count	apple_health_import	2019-07-30 23:00:00+00
5765	1	steps	24.00	count	apple_health_import	2019-07-31 23:00:00+00
5766	1	steps	906.00	count	apple_health_import	2019-08-01 23:00:00+00
5767	1	steps	158.00	count	apple_health_import	2019-08-03 23:00:00+00
5768	1	steps	146.00	count	apple_health_import	2019-08-04 23:00:00+00
5769	1	steps	22.00	count	apple_health_import	2019-08-05 23:00:00+00
5770	1	steps	291.00	count	apple_health_import	2019-08-06 23:00:00+00
5771	1	steps	194.00	count	apple_health_import	2019-08-07 23:00:00+00
5772	1	steps	272.00	count	apple_health_import	2019-08-08 23:00:00+00
5773	1	steps	211.00	count	apple_health_import	2019-08-10 23:00:00+00
5774	1	steps	389.00	count	apple_health_import	2019-08-11 23:00:00+00
5775	1	steps	102.00	count	apple_health_import	2019-08-12 23:00:00+00
5776	1	steps	7671.00	count	apple_health_import	2019-08-13 23:00:00+00
5777	1	steps	19.00	count	apple_health_import	2019-08-14 23:00:00+00
5778	1	steps	121.00	count	apple_health_import	2019-08-15 23:00:00+00
5779	1	steps	19.00	count	apple_health_import	2019-08-16 23:00:00+00
5780	1	steps	37.00	count	apple_health_import	2019-08-17 23:00:00+00
5781	1	steps	206.00	count	apple_health_import	2019-08-19 23:00:00+00
5782	1	steps	28.00	count	apple_health_import	2019-08-20 23:00:00+00
5783	1	steps	66.00	count	apple_health_import	2019-08-21 23:00:00+00
5784	1	steps	25.00	count	apple_health_import	2019-08-22 23:00:00+00
5785	1	steps	38.00	count	apple_health_import	2019-08-23 23:00:00+00
5786	1	steps	8.00	count	apple_health_import	2019-08-25 23:00:00+00
5787	1	steps	43.00	count	apple_health_import	2019-08-27 23:00:00+00
5788	1	steps	103.00	count	apple_health_import	2019-08-30 23:00:00+00
5789	1	steps	36.00	count	apple_health_import	2019-08-31 23:00:00+00
5790	1	steps	1864.00	count	apple_health_import	2019-09-01 23:00:00+00
5791	1	steps	95.00	count	apple_health_import	2019-09-04 23:00:00+00
5792	1	steps	4727.00	count	apple_health_import	2019-09-05 23:00:00+00
5793	1	steps	8.00	count	apple_health_import	2019-09-06 23:00:00+00
5794	1	steps	76.00	count	apple_health_import	2019-09-07 23:00:00+00
5795	1	steps	786.00	count	apple_health_import	2019-09-08 23:00:00+00
5796	1	steps	58.00	count	apple_health_import	2019-09-09 23:00:00+00
5797	1	steps	373.00	count	apple_health_import	2019-09-10 23:00:00+00
5798	1	steps	4.00	count	apple_health_import	2019-09-11 23:00:00+00
5799	1	steps	30.00	count	apple_health_import	2019-09-14 23:00:00+00
5800	1	steps	38.00	count	apple_health_import	2019-09-15 23:00:00+00
5801	1	steps	47.00	count	apple_health_import	2019-09-16 23:00:00+00
5802	1	steps	53.00	count	apple_health_import	2019-09-17 23:00:00+00
5803	1	steps	22.00	count	apple_health_import	2019-09-18 23:00:00+00
5804	1	steps	10145.00	count	apple_health_import	2019-09-19 23:00:00+00
5805	1	steps	56.00	count	apple_health_import	2019-09-20 23:00:00+00
5806	1	steps	15.00	count	apple_health_import	2019-09-21 23:00:00+00
5807	1	steps	59.00	count	apple_health_import	2019-09-22 23:00:00+00
5808	1	steps	11.00	count	apple_health_import	2019-09-23 23:00:00+00
5809	1	steps	85.00	count	apple_health_import	2019-09-24 23:00:00+00
5810	1	steps	16.00	count	apple_health_import	2019-09-25 23:00:00+00
5811	1	steps	47.00	count	apple_health_import	2019-09-26 23:00:00+00
5812	1	steps	41.00	count	apple_health_import	2019-09-27 23:00:00+00
5813	1	steps	9.00	count	apple_health_import	2019-09-28 23:00:00+00
5814	1	steps	174.00	count	apple_health_import	2019-09-29 23:00:00+00
5815	1	steps	8.00	count	apple_health_import	2019-09-30 23:00:00+00
5816	1	steps	52.00	count	apple_health_import	2019-10-01 23:00:00+00
5817	1	steps	16.00	count	apple_health_import	2019-10-02 23:00:00+00
5818	1	steps	1295.00	count	apple_health_import	2019-10-06 23:00:00+00
5819	1	steps	1473.00	count	apple_health_import	2019-10-07 23:00:00+00
5820	1	steps	27.00	count	apple_health_import	2019-10-08 23:00:00+00
5821	1	steps	5.00	count	apple_health_import	2019-10-09 23:00:00+00
5822	1	steps	185.00	count	apple_health_import	2019-10-11 23:00:00+00
5823	1	steps	12.00	count	apple_health_import	2019-10-12 23:00:00+00
5824	1	steps	1166.00	count	apple_health_import	2019-10-13 23:00:00+00
5825	1	steps	85.00	count	apple_health_import	2019-10-14 23:00:00+00
5826	1	steps	715.00	count	apple_health_import	2019-10-15 23:00:00+00
5827	1	steps	81.00	count	apple_health_import	2019-10-16 23:00:00+00
5828	1	steps	5086.00	count	apple_health_import	2019-10-17 23:00:00+00
5829	1	steps	8.00	count	apple_health_import	2019-10-19 23:00:00+00
5830	1	steps	111.00	count	apple_health_import	2019-10-21 23:00:00+00
5831	1	steps	59.00	count	apple_health_import	2019-10-23 23:00:00+00
5832	1	steps	16.00	count	apple_health_import	2019-10-25 23:00:00+00
5833	1	steps	219.00	count	apple_health_import	2019-10-26 23:00:00+00
5834	1	steps	66.00	count	apple_health_import	2019-10-28 00:00:00+00
5835	1	steps	110.00	count	apple_health_import	2019-10-29 00:00:00+00
5836	1	steps	290.00	count	apple_health_import	2019-10-30 00:00:00+00
5837	1	steps	2770.00	count	apple_health_import	2019-10-31 00:00:00+00
5838	1	steps	147.00	count	apple_health_import	2019-11-01 00:00:00+00
5839	1	steps	709.00	count	apple_health_import	2019-11-02 00:00:00+00
5840	1	steps	20.00	count	apple_health_import	2019-11-05 00:00:00+00
5841	1	steps	1280.00	count	apple_health_import	2019-11-06 00:00:00+00
5842	1	steps	25.00	count	apple_health_import	2019-11-07 00:00:00+00
5843	1	steps	79.00	count	apple_health_import	2019-11-08 00:00:00+00
5844	1	steps	26.00	count	apple_health_import	2019-11-09 00:00:00+00
5845	1	steps	90.00	count	apple_health_import	2019-11-10 00:00:00+00
5846	1	steps	2908.00	count	apple_health_import	2019-11-11 00:00:00+00
5847	1	steps	1635.00	count	apple_health_import	2019-11-12 00:00:00+00
5848	1	steps	13321.00	count	apple_health_import	2019-11-13 00:00:00+00
5849	1	steps	18709.00	count	apple_health_import	2019-11-14 00:00:00+00
5850	1	steps	17441.00	count	apple_health_import	2019-11-15 00:00:00+00
5851	1	steps	90.00	count	apple_health_import	2019-11-17 00:00:00+00
5852	1	steps	20053.00	count	apple_health_import	2019-11-18 00:00:00+00
5853	1	steps	885.00	count	apple_health_import	2019-11-19 00:00:00+00
5854	1	steps	20240.00	count	apple_health_import	2019-11-20 00:00:00+00
5855	1	steps	22615.00	count	apple_health_import	2019-11-21 00:00:00+00
5856	1	steps	22035.00	count	apple_health_import	2019-11-22 00:00:00+00
5857	1	steps	1298.00	count	apple_health_import	2019-11-24 00:00:00+00
5858	1	steps	22354.00	count	apple_health_import	2019-11-25 00:00:00+00
5859	1	steps	18776.00	count	apple_health_import	2019-11-26 00:00:00+00
5860	1	steps	21493.00	count	apple_health_import	2019-11-27 00:00:00+00
5861	1	steps	17945.00	count	apple_health_import	2019-11-28 00:00:00+00
5862	1	steps	31844.00	count	apple_health_import	2019-11-29 00:00:00+00
5863	1	steps	3670.00	count	apple_health_import	2019-11-30 00:00:00+00
5864	1	steps	6.00	count	apple_health_import	2019-12-01 00:00:00+00
5865	1	steps	20918.00	count	apple_health_import	2019-12-02 00:00:00+00
5866	1	steps	22260.00	count	apple_health_import	2019-12-03 00:00:00+00
5867	1	steps	25548.00	count	apple_health_import	2019-12-04 00:00:00+00
5868	1	steps	21871.00	count	apple_health_import	2019-12-05 00:00:00+00
5869	1	steps	21847.00	count	apple_health_import	2019-12-06 00:00:00+00
5870	1	steps	119.00	count	apple_health_import	2019-12-08 00:00:00+00
5871	1	steps	18043.00	count	apple_health_import	2019-12-09 00:00:00+00
5872	1	steps	18616.00	count	apple_health_import	2019-12-10 00:00:00+00
5873	1	steps	15814.00	count	apple_health_import	2019-12-11 00:00:00+00
5874	1	steps	16431.00	count	apple_health_import	2019-12-12 00:00:00+00
5875	1	steps	18777.00	count	apple_health_import	2019-12-13 00:00:00+00
5876	1	steps	118.69	count	apple_health_import	2019-12-15 00:00:00+00
5877	1	steps	22863.31	count	apple_health_import	2019-12-16 00:00:00+00
5878	1	steps	12634.00	count	apple_health_import	2019-12-17 00:00:00+00
5879	1	steps	12495.00	count	apple_health_import	2019-12-18 00:00:00+00
5880	1	steps	9718.00	count	apple_health_import	2019-12-19 00:00:00+00
5881	1	steps	15453.00	count	apple_health_import	2019-12-20 00:00:00+00
5882	1	steps	179.00	count	apple_health_import	2019-12-21 00:00:00+00
5883	1	steps	5044.00	count	apple_health_import	2019-12-22 00:00:00+00
5884	1	steps	20399.00	count	apple_health_import	2019-12-23 00:00:00+00
5885	1	steps	588.00	count	apple_health_import	2019-12-24 00:00:00+00
5886	1	steps	10.00	count	apple_health_import	2019-12-25 00:00:00+00
5887	1	steps	76.00	count	apple_health_import	2019-12-26 00:00:00+00
5888	1	steps	212.00	count	apple_health_import	2019-12-27 00:00:00+00
5889	1	steps	57.00	count	apple_health_import	2019-12-28 00:00:00+00
5890	1	steps	125.00	count	apple_health_import	2019-12-29 00:00:00+00
5891	1	steps	19812.00	count	apple_health_import	2019-12-30 00:00:00+00
5892	1	steps	11.00	count	apple_health_import	2020-01-01 00:00:00+00
5893	1	steps	23649.00	count	apple_health_import	2020-01-02 00:00:00+00
5894	1	steps	14854.00	count	apple_health_import	2020-01-03 00:00:00+00
5895	1	steps	11.00	count	apple_health_import	2020-01-04 00:00:00+00
5896	1	steps	2868.00	count	apple_health_import	2020-01-05 00:00:00+00
5897	1	steps	24168.00	count	apple_health_import	2020-01-06 00:00:00+00
5898	1	steps	19673.00	count	apple_health_import	2020-01-07 00:00:00+00
5899	1	steps	9684.00	count	apple_health_import	2020-01-08 00:00:00+00
5900	1	steps	53.00	count	apple_health_import	2020-01-10 00:00:00+00
5901	1	steps	78.00	count	apple_health_import	2020-01-11 00:00:00+00
5902	1	steps	22.00	count	apple_health_import	2020-01-14 00:00:00+00
5903	1	steps	21.00	count	apple_health_import	2020-01-17 00:00:00+00
5904	1	steps	51.00	count	apple_health_import	2020-01-19 00:00:00+00
5905	1	steps	339.00	count	apple_health_import	2020-01-20 00:00:00+00
5906	1	steps	83.00	count	apple_health_import	2020-01-21 00:00:00+00
5907	1	steps	91.00	count	apple_health_import	2020-01-23 00:00:00+00
5908	1	steps	19.00	count	apple_health_import	2020-01-24 00:00:00+00
5909	1	steps	9.00	count	apple_health_import	2020-01-25 00:00:00+00
5910	1	steps	88.00	count	apple_health_import	2020-01-27 00:00:00+00
5911	1	steps	48.00	count	apple_health_import	2020-01-28 00:00:00+00
5912	1	steps	105.00	count	apple_health_import	2020-01-30 00:00:00+00
5913	1	steps	27.00	count	apple_health_import	2020-02-02 00:00:00+00
5914	1	steps	28.00	count	apple_health_import	2020-02-04 00:00:00+00
5915	1	steps	50.00	count	apple_health_import	2020-02-05 00:00:00+00
5916	1	steps	1.00	count	apple_health_import	2020-02-06 00:00:00+00
5917	1	steps	18.00	count	apple_health_import	2020-02-08 00:00:00+00
5918	1	steps	101.00	count	apple_health_import	2020-02-11 00:00:00+00
5919	1	steps	239.00	count	apple_health_import	2020-02-12 00:00:00+00
5920	1	steps	551.00	count	apple_health_import	2020-02-13 00:00:00+00
5921	1	steps	69.00	count	apple_health_import	2020-02-14 00:00:00+00
5922	1	steps	121.00	count	apple_health_import	2020-02-16 00:00:00+00
5923	1	steps	10.00	count	apple_health_import	2020-02-17 00:00:00+00
5924	1	steps	711.00	count	apple_health_import	2020-02-19 00:00:00+00
5925	1	steps	13.00	count	apple_health_import	2020-02-20 00:00:00+00
5926	1	steps	116.00	count	apple_health_import	2020-02-21 00:00:00+00
5927	1	steps	71.00	count	apple_health_import	2020-02-23 00:00:00+00
5928	1	steps	213.00	count	apple_health_import	2020-02-24 00:00:00+00
5929	1	steps	4411.00	count	apple_health_import	2020-02-25 00:00:00+00
5930	1	steps	184.00	count	apple_health_import	2020-02-26 00:00:00+00
5931	1	steps	134.00	count	apple_health_import	2020-02-27 00:00:00+00
5932	1	steps	78.00	count	apple_health_import	2020-02-29 00:00:00+00
5933	1	steps	57.00	count	apple_health_import	2020-03-01 00:00:00+00
5934	1	steps	1161.00	count	apple_health_import	2020-03-02 00:00:00+00
5935	1	steps	28.00	count	apple_health_import	2020-03-03 00:00:00+00
5936	1	steps	806.36	count	apple_health_import	2020-03-04 00:00:00+00
5937	1	steps	45.00	count	apple_health_import	2020-03-06 00:00:00+00
5938	1	steps	2020.00	count	apple_health_import	2020-03-07 00:00:00+00
5939	1	steps	371.00	count	apple_health_import	2020-03-08 00:00:00+00
5940	1	steps	205.00	count	apple_health_import	2020-03-10 00:00:00+00
5941	1	steps	86.00	count	apple_health_import	2020-03-11 00:00:00+00
5942	1	steps	8.00	count	apple_health_import	2020-03-12 00:00:00+00
5943	1	steps	26.00	count	apple_health_import	2020-03-14 00:00:00+00
5944	1	steps	68.00	count	apple_health_import	2020-03-15 00:00:00+00
5945	1	steps	105.00	count	apple_health_import	2020-03-17 00:00:00+00
5946	1	steps	6.00	count	apple_health_import	2020-03-19 00:00:00+00
5947	1	steps	1439.00	count	apple_health_import	2020-03-20 00:00:00+00
5948	1	steps	115.00	count	apple_health_import	2020-03-22 00:00:00+00
5949	1	steps	25.00	count	apple_health_import	2020-03-23 00:00:00+00
5950	1	steps	17.00	count	apple_health_import	2020-03-24 00:00:00+00
5951	1	steps	37.00	count	apple_health_import	2020-03-25 00:00:00+00
5952	1	steps	8.00	count	apple_health_import	2020-03-27 00:00:00+00
5953	1	steps	165.00	count	apple_health_import	2020-03-28 00:00:00+00
5954	1	steps	61.00	count	apple_health_import	2020-03-29 00:00:00+00
5955	1	steps	91.00	count	apple_health_import	2020-03-29 23:00:00+00
5956	1	steps	12.00	count	apple_health_import	2020-03-30 23:00:00+00
5957	1	steps	77.00	count	apple_health_import	2020-03-31 23:00:00+00
5958	1	steps	626.00	count	apple_health_import	2020-04-01 23:00:00+00
5959	1	steps	77.00	count	apple_health_import	2020-04-02 23:00:00+00
5960	1	steps	140.00	count	apple_health_import	2020-04-03 23:00:00+00
5961	1	steps	16.00	count	apple_health_import	2020-04-05 23:00:00+00
5962	1	steps	96.00	count	apple_health_import	2020-04-06 23:00:00+00
5963	1	steps	30.00	count	apple_health_import	2020-04-07 23:00:00+00
5964	1	steps	287.00	count	apple_health_import	2020-04-12 23:00:00+00
5965	1	steps	8.00	count	apple_health_import	2020-04-14 23:00:00+00
5966	1	steps	302.00	count	apple_health_import	2020-04-16 23:00:00+00
5967	1	steps	40.00	count	apple_health_import	2020-04-17 23:00:00+00
5968	1	steps	267.00	count	apple_health_import	2020-04-18 23:00:00+00
5969	1	steps	257.00	count	apple_health_import	2020-04-20 23:00:00+00
5970	1	steps	4.00	count	apple_health_import	2020-04-24 23:00:00+00
5971	1	steps	97.00	count	apple_health_import	2020-04-25 23:00:00+00
5972	1	steps	17.00	count	apple_health_import	2020-04-27 23:00:00+00
5973	1	steps	81.00	count	apple_health_import	2020-04-28 23:00:00+00
5974	1	steps	18.00	count	apple_health_import	2020-05-02 23:00:00+00
5975	1	steps	698.00	count	apple_health_import	2020-05-03 23:00:00+00
5976	1	steps	8.00	count	apple_health_import	2020-05-04 23:00:00+00
5977	1	steps	20.00	count	apple_health_import	2020-05-05 23:00:00+00
5978	1	steps	738.00	count	apple_health_import	2020-05-06 23:00:00+00
5979	1	steps	46.00	count	apple_health_import	2020-05-07 23:00:00+00
5980	1	steps	20.00	count	apple_health_import	2020-05-08 23:00:00+00
5981	1	steps	79.00	count	apple_health_import	2020-05-09 23:00:00+00
5982	1	steps	56.00	count	apple_health_import	2020-05-10 23:00:00+00
5983	1	steps	2826.00	count	apple_health_import	2020-05-11 23:00:00+00
5984	1	steps	360.00	count	apple_health_import	2020-05-12 23:00:00+00
5985	1	steps	139.00	count	apple_health_import	2020-05-13 23:00:00+00
5986	1	steps	121.00	count	apple_health_import	2020-05-14 23:00:00+00
5987	1	steps	10.00	count	apple_health_import	2020-05-17 23:00:00+00
5988	1	steps	8.00	count	apple_health_import	2020-05-18 23:00:00+00
5989	1	steps	8.00	count	apple_health_import	2020-05-19 23:00:00+00
5990	1	steps	74.00	count	apple_health_import	2020-05-20 23:00:00+00
5991	1	steps	10.00	count	apple_health_import	2020-05-21 23:00:00+00
5992	1	steps	4.00	count	apple_health_import	2020-05-22 23:00:00+00
5993	1	steps	10.00	count	apple_health_import	2020-05-23 23:00:00+00
5994	1	steps	73.00	count	apple_health_import	2020-05-25 23:00:00+00
5995	1	steps	102.00	count	apple_health_import	2020-05-26 23:00:00+00
5996	1	steps	99.00	count	apple_health_import	2020-05-27 23:00:00+00
5997	1	steps	446.00	count	apple_health_import	2020-05-29 23:00:00+00
5998	1	steps	22.00	count	apple_health_import	2020-05-30 23:00:00+00
5999	1	steps	8340.00	count	apple_health_import	2020-05-31 23:00:00+00
6000	1	steps	2839.00	count	apple_health_import	2020-06-01 23:00:00+00
6001	1	steps	112.00	count	apple_health_import	2020-06-02 23:00:00+00
6002	1	steps	23.00	count	apple_health_import	2020-06-05 23:00:00+00
6003	1	steps	10.00	count	apple_health_import	2020-06-07 23:00:00+00
6004	1	steps	65.00	count	apple_health_import	2020-06-08 23:00:00+00
6005	1	steps	78.00	count	apple_health_import	2020-06-09 23:00:00+00
6006	1	steps	8.00	count	apple_health_import	2020-06-17 23:00:00+00
6007	1	steps	4.00	count	apple_health_import	2020-06-18 23:00:00+00
6008	1	steps	2.00	count	apple_health_import	2020-06-21 23:00:00+00
6009	1	steps	187.00	count	apple_health_import	2020-06-25 23:00:00+00
6010	1	steps	363.00	count	apple_health_import	2020-06-28 23:00:00+00
6011	1	steps	40.00	count	apple_health_import	2020-06-29 23:00:00+00
6012	1	steps	28.00	count	apple_health_import	2020-07-01 23:00:00+00
6013	1	steps	1100.00	count	apple_health_import	2020-07-02 23:00:00+00
6014	1	steps	82.47	count	apple_health_import	2020-07-03 23:00:00+00
6015	1	steps	37.53	count	apple_health_import	2020-07-04 23:00:00+00
6016	1	steps	76.00	count	apple_health_import	2020-07-05 23:00:00+00
6017	1	steps	8.00	count	apple_health_import	2020-07-07 23:00:00+00
6018	1	steps	20.00	count	apple_health_import	2020-07-09 23:00:00+00
6019	1	steps	38.00	count	apple_health_import	2020-07-10 23:00:00+00
6020	1	steps	204.00	count	apple_health_import	2020-07-11 23:00:00+00
6021	1	steps	18.00	count	apple_health_import	2020-07-12 23:00:00+00
6022	1	steps	20.00	count	apple_health_import	2020-07-14 23:00:00+00
6023	1	steps	61.00	count	apple_health_import	2020-07-15 23:00:00+00
6024	1	steps	22.00	count	apple_health_import	2020-07-16 23:00:00+00
6025	1	steps	97.00	count	apple_health_import	2020-07-18 23:00:00+00
6026	1	steps	2537.00	count	apple_health_import	2020-07-19 23:00:00+00
6027	1	steps	217.00	count	apple_health_import	2020-07-20 23:00:00+00
6028	1	steps	104.00	count	apple_health_import	2020-07-21 23:00:00+00
6029	1	steps	18.00	count	apple_health_import	2020-07-24 23:00:00+00
6030	1	steps	49.00	count	apple_health_import	2020-07-25 23:00:00+00
6031	1	steps	1690.00	count	apple_health_import	2020-07-27 23:00:00+00
6032	1	steps	35.00	count	apple_health_import	2020-07-28 23:00:00+00
6033	1	steps	51.00	count	apple_health_import	2020-07-29 23:00:00+00
6034	1	steps	1352.00	count	apple_health_import	2020-07-30 23:00:00+00
6035	1	steps	185.00	count	apple_health_import	2020-07-31 23:00:00+00
6036	1	steps	1176.00	count	apple_health_import	2020-08-01 23:00:00+00
6037	1	steps	127.00	count	apple_health_import	2020-08-02 23:00:00+00
6038	1	steps	31.00	count	apple_health_import	2020-08-03 23:00:00+00
6039	1	steps	119.00	count	apple_health_import	2020-08-04 23:00:00+00
6040	1	steps	144.00	count	apple_health_import	2020-08-05 23:00:00+00
6041	1	steps	374.00	count	apple_health_import	2020-08-06 23:00:00+00
6042	1	steps	385.00	count	apple_health_import	2020-08-07 23:00:00+00
6043	1	steps	1074.00	count	apple_health_import	2020-08-08 23:00:00+00
6044	1	steps	249.00	count	apple_health_import	2020-08-09 23:00:00+00
6045	1	steps	142.00	count	apple_health_import	2020-08-10 23:00:00+00
6046	1	steps	107.00	count	apple_health_import	2020-08-11 23:00:00+00
6047	1	steps	225.00	count	apple_health_import	2020-08-12 23:00:00+00
6048	1	steps	162.00	count	apple_health_import	2020-08-13 23:00:00+00
6049	1	steps	170.00	count	apple_health_import	2020-08-14 23:00:00+00
6050	1	steps	116.00	count	apple_health_import	2020-08-16 23:00:00+00
6051	1	steps	1391.00	count	apple_health_import	2020-08-17 23:00:00+00
6052	1	steps	1058.00	count	apple_health_import	2020-08-18 23:00:00+00
6053	1	steps	41.00	count	apple_health_import	2020-08-19 23:00:00+00
6054	1	steps	597.00	count	apple_health_import	2020-08-20 23:00:00+00
6055	1	steps	770.00	count	apple_health_import	2020-08-21 23:00:00+00
6056	1	steps	114.00	count	apple_health_import	2020-08-23 23:00:00+00
6057	1	steps	21.00	count	apple_health_import	2020-08-24 23:00:00+00
6058	1	steps	2933.00	count	apple_health_import	2020-08-25 23:00:00+00
6059	1	steps	32.00	count	apple_health_import	2020-08-27 23:00:00+00
6060	1	steps	146.00	count	apple_health_import	2020-08-28 23:00:00+00
6061	1	steps	69.00	count	apple_health_import	2020-08-29 23:00:00+00
6062	1	steps	246.00	count	apple_health_import	2020-08-30 23:00:00+00
6063	1	steps	334.00	count	apple_health_import	2020-08-31 23:00:00+00
6064	1	steps	163.00	count	apple_health_import	2020-09-01 23:00:00+00
6065	1	steps	9476.00	count	apple_health_import	2020-09-02 23:00:00+00
6066	1	steps	132.00	count	apple_health_import	2020-09-03 23:00:00+00
6067	1	steps	52.00	count	apple_health_import	2020-09-04 23:00:00+00
6068	1	steps	1643.00	count	apple_health_import	2020-09-05 23:00:00+00
6069	1	steps	148.00	count	apple_health_import	2020-09-06 23:00:00+00
6070	1	steps	139.00	count	apple_health_import	2020-09-07 23:00:00+00
6071	1	steps	41.00	count	apple_health_import	2020-09-08 23:00:00+00
6072	1	steps	4994.00	count	apple_health_import	2020-09-09 23:00:00+00
6073	1	steps	322.00	count	apple_health_import	2020-09-10 23:00:00+00
6074	1	steps	85.00	count	apple_health_import	2020-09-12 23:00:00+00
6075	1	steps	8.00	count	apple_health_import	2020-09-13 23:00:00+00
6076	1	steps	124.00	count	apple_health_import	2020-09-14 23:00:00+00
6077	1	steps	109.00	count	apple_health_import	2020-09-15 23:00:00+00
6078	1	steps	12518.00	count	apple_health_import	2020-09-16 23:00:00+00
6079	1	steps	3.00	count	apple_health_import	2020-09-17 23:00:00+00
6080	1	steps	286.00	count	apple_health_import	2020-09-18 23:00:00+00
6081	1	steps	82.00	count	apple_health_import	2020-09-19 23:00:00+00
6082	1	steps	202.00	count	apple_health_import	2020-09-20 23:00:00+00
6083	1	steps	398.00	count	apple_health_import	2020-09-21 23:00:00+00
6084	1	steps	285.00	count	apple_health_import	2020-09-22 23:00:00+00
6085	1	steps	845.69	count	apple_health_import	2020-09-23 23:00:00+00
6086	1	steps	372.31	count	apple_health_import	2020-09-24 23:00:00+00
6087	1	steps	112.00	count	apple_health_import	2020-09-25 23:00:00+00
6088	1	steps	297.00	count	apple_health_import	2020-09-26 23:00:00+00
6089	1	steps	4493.00	count	apple_health_import	2020-09-27 23:00:00+00
6090	1	steps	676.00	count	apple_health_import	2020-09-28 23:00:00+00
6091	1	steps	193.00	count	apple_health_import	2020-09-29 23:00:00+00
6092	1	steps	9947.00	count	apple_health_import	2020-09-30 23:00:00+00
6093	1	steps	96.00	count	apple_health_import	2020-10-01 23:00:00+00
6094	1	steps	41.00	count	apple_health_import	2020-10-02 23:00:00+00
6095	1	steps	48.00	count	apple_health_import	2020-10-03 23:00:00+00
6096	1	steps	10084.00	count	apple_health_import	2020-10-04 23:00:00+00
6097	1	steps	6385.00	count	apple_health_import	2020-10-05 23:00:00+00
6098	1	steps	17225.00	count	apple_health_import	2020-10-06 23:00:00+00
6099	1	steps	13134.00	count	apple_health_import	2020-10-07 23:00:00+00
6100	1	steps	15102.00	count	apple_health_import	2020-10-08 23:00:00+00
6101	1	steps	13032.00	count	apple_health_import	2020-10-09 23:00:00+00
6102	1	steps	95.00	count	apple_health_import	2020-10-10 23:00:00+00
6103	1	steps	7395.00	count	apple_health_import	2020-10-11 23:00:00+00
6104	1	steps	8790.00	count	apple_health_import	2020-10-12 23:00:00+00
6105	1	steps	16685.00	count	apple_health_import	2020-10-13 23:00:00+00
6106	1	steps	25914.00	count	apple_health_import	2020-10-14 23:00:00+00
6107	1	steps	21253.00	count	apple_health_import	2020-10-15 23:00:00+00
6108	1	steps	59.00	count	apple_health_import	2020-10-16 23:00:00+00
6109	1	steps	657.00	count	apple_health_import	2020-10-17 23:00:00+00
6110	1	steps	199.00	count	apple_health_import	2020-10-18 23:00:00+00
6111	1	steps	1566.00	count	apple_health_import	2020-10-19 23:00:00+00
6112	1	steps	24427.00	count	apple_health_import	2020-10-20 23:00:00+00
6113	1	steps	26165.00	count	apple_health_import	2020-10-21 23:00:00+00
6114	1	steps	76.00	count	apple_health_import	2020-10-22 23:00:00+00
6115	1	steps	14360.00	count	apple_health_import	2020-10-23 23:00:00+00
6116	1	steps	12041.00	count	apple_health_import	2020-10-24 23:00:00+00
6117	1	steps	9454.00	count	apple_health_import	2020-10-26 00:00:00+00
6118	1	steps	23837.00	count	apple_health_import	2020-10-27 00:00:00+00
6119	1	steps	20511.00	count	apple_health_import	2020-10-28 00:00:00+00
6120	1	steps	19831.00	count	apple_health_import	2020-10-29 00:00:00+00
6121	1	steps	29215.00	count	apple_health_import	2020-10-30 00:00:00+00
6122	1	steps	15548.35	count	apple_health_import	2020-10-31 00:00:00+00
6123	1	steps	23123.90	count	apple_health_import	2020-11-01 00:00:00+00
6124	1	steps	9523.75	count	apple_health_import	2020-11-02 00:00:00+00
6125	1	steps	21.00	count	apple_health_import	2020-11-03 00:00:00+00
6126	1	steps	848.00	count	apple_health_import	2020-11-04 00:00:00+00
6127	1	steps	13.00	count	apple_health_import	2020-11-05 00:00:00+00
6128	1	steps	17039.00	count	apple_health_import	2020-11-06 00:00:00+00
6129	1	steps	18865.00	count	apple_health_import	2020-11-07 00:00:00+00
6130	1	steps	10053.68	count	apple_health_import	2020-11-08 00:00:00+00
6131	1	steps	15598.61	count	apple_health_import	2020-11-09 00:00:00+00
6132	1	steps	11976.71	count	apple_health_import	2020-11-10 00:00:00+00
6133	1	steps	1169.00	count	apple_health_import	2020-11-11 00:00:00+00
6134	1	steps	563.00	count	apple_health_import	2020-11-12 00:00:00+00
6135	1	steps	679.00	count	apple_health_import	2020-11-13 00:00:00+00
6136	1	steps	19861.00	count	apple_health_import	2020-11-14 00:00:00+00
6137	1	steps	16151.00	count	apple_health_import	2020-11-15 00:00:00+00
6138	1	steps	6727.00	count	apple_health_import	2020-11-16 00:00:00+00
6139	1	steps	13771.00	count	apple_health_import	2020-11-17 00:00:00+00
6140	1	steps	10492.00	count	apple_health_import	2020-11-18 00:00:00+00
6141	1	steps	2680.00	count	apple_health_import	2020-11-19 00:00:00+00
6142	1	steps	113.00	count	apple_health_import	2020-11-20 00:00:00+00
6143	1	steps	64.00	count	apple_health_import	2020-11-21 00:00:00+00
6144	1	steps	34.00	count	apple_health_import	2020-11-22 00:00:00+00
6145	1	steps	13291.00	count	apple_health_import	2020-11-23 00:00:00+00
6146	1	steps	201.00	count	apple_health_import	2020-11-25 00:00:00+00
6147	1	steps	1435.00	count	apple_health_import	2020-11-27 00:00:00+00
6148	1	steps	1.00	count	apple_health_import	2020-11-28 00:00:00+00
6149	1	steps	13566.00	count	apple_health_import	2020-11-30 00:00:00+00
6150	1	steps	11754.00	count	apple_health_import	2020-12-01 00:00:00+00
6151	1	steps	9830.96	count	apple_health_import	2020-12-02 00:00:00+00
6152	1	steps	11436.04	count	apple_health_import	2020-12-03 00:00:00+00
6153	1	steps	10382.00	count	apple_health_import	2020-12-04 00:00:00+00
6154	1	steps	5417.00	count	apple_health_import	2020-12-05 00:00:00+00
6155	1	steps	201.00	count	apple_health_import	2020-12-06 00:00:00+00
6156	1	steps	262.00	count	apple_health_import	2020-12-07 00:00:00+00
6157	1	steps	13248.00	count	apple_health_import	2020-12-08 00:00:00+00
6158	1	steps	9268.00	count	apple_health_import	2020-12-09 00:00:00+00
6159	1	steps	17131.00	count	apple_health_import	2020-12-10 00:00:00+00
6160	1	steps	14551.00	count	apple_health_import	2020-12-11 00:00:00+00
6161	1	steps	1876.00	count	apple_health_import	2020-12-12 00:00:00+00
6162	1	steps	57.00	count	apple_health_import	2020-12-13 00:00:00+00
6163	1	steps	289.00	count	apple_health_import	2020-12-14 00:00:00+00
6164	1	steps	4101.00	count	apple_health_import	2020-12-15 00:00:00+00
6165	1	steps	12878.00	count	apple_health_import	2020-12-16 00:00:00+00
6166	1	steps	11396.00	count	apple_health_import	2020-12-17 00:00:00+00
6167	1	steps	11918.00	count	apple_health_import	2020-12-18 00:00:00+00
6168	1	steps	21847.00	count	apple_health_import	2020-12-19 00:00:00+00
6169	1	steps	1817.00	count	apple_health_import	2020-12-20 00:00:00+00
6170	1	steps	4975.00	count	apple_health_import	2020-12-22 00:00:00+00
6171	1	steps	2836.00	count	apple_health_import	2020-12-23 00:00:00+00
6172	1	steps	367.00	count	apple_health_import	2020-12-24 00:00:00+00
6173	1	steps	997.00	count	apple_health_import	2020-12-25 00:00:00+00
6174	1	steps	84.00	count	apple_health_import	2020-12-26 00:00:00+00
6175	1	steps	741.00	count	apple_health_import	2020-12-27 00:00:00+00
6176	1	steps	78.00	count	apple_health_import	2020-12-28 00:00:00+00
6177	1	steps	4351.00	count	apple_health_import	2020-12-29 00:00:00+00
6178	1	steps	76.89	count	apple_health_import	2020-12-30 00:00:00+00
6179	1	steps	225.11	count	apple_health_import	2020-12-31 00:00:00+00
6180	1	steps	22851.00	count	apple_health_import	2021-01-02 00:00:00+00
6181	1	steps	4329.00	count	apple_health_import	2021-01-03 00:00:00+00
6182	1	steps	22605.09	count	apple_health_import	2021-01-04 00:00:00+00
6183	1	steps	12058.91	count	apple_health_import	2021-01-05 00:00:00+00
6184	1	steps	15.00	count	apple_health_import	2021-01-06 00:00:00+00
6185	1	steps	18089.00	count	apple_health_import	2021-01-07 00:00:00+00
6186	1	steps	375.00	count	apple_health_import	2021-01-08 00:00:00+00
6187	1	steps	14271.00	count	apple_health_import	2021-01-09 00:00:00+00
6188	1	steps	23429.00	count	apple_health_import	2021-01-10 00:00:00+00
6189	1	steps	9577.00	count	apple_health_import	2021-01-11 00:00:00+00
6190	1	steps	16583.00	count	apple_health_import	2021-01-12 00:00:00+00
6191	1	steps	7311.00	count	apple_health_import	2021-01-13 00:00:00+00
6192	1	steps	8.00	count	apple_health_import	2021-01-14 00:00:00+00
6193	1	steps	170.00	count	apple_health_import	2021-01-15 00:00:00+00
6194	1	steps	177.00	count	apple_health_import	2021-01-16 00:00:00+00
6195	1	steps	11296.00	count	apple_health_import	2021-01-17 00:00:00+00
6196	1	steps	11352.00	count	apple_health_import	2021-01-18 00:00:00+00
6197	1	steps	6467.00	count	apple_health_import	2021-01-19 00:00:00+00
6198	1	steps	18228.00	count	apple_health_import	2021-01-20 00:00:00+00
6199	1	steps	14484.00	count	apple_health_import	2021-01-21 00:00:00+00
6200	1	steps	8851.00	count	apple_health_import	2021-01-23 00:00:00+00
6201	1	steps	709.00	count	apple_health_import	2021-01-24 00:00:00+00
6202	1	steps	16053.00	count	apple_health_import	2021-01-25 00:00:00+00
6203	1	steps	20816.00	count	apple_health_import	2021-01-26 00:00:00+00
6204	1	steps	10098.00	count	apple_health_import	2021-01-27 00:00:00+00
6205	1	steps	15566.00	count	apple_health_import	2021-01-28 00:00:00+00
6206	1	steps	3251.00	count	apple_health_import	2021-01-29 00:00:00+00
6207	1	steps	226.00	count	apple_health_import	2021-01-30 00:00:00+00
6208	1	steps	21346.00	count	apple_health_import	2021-01-31 00:00:00+00
6209	1	steps	4582.00	count	apple_health_import	2021-02-01 00:00:00+00
6210	1	steps	21823.00	count	apple_health_import	2021-02-02 00:00:00+00
6211	1	steps	26368.00	count	apple_health_import	2021-02-03 00:00:00+00
6212	1	steps	7673.00	count	apple_health_import	2021-02-04 00:00:00+00
6213	1	steps	22105.00	count	apple_health_import	2021-02-05 00:00:00+00
6214	1	steps	163.00	count	apple_health_import	2021-02-06 00:00:00+00
6215	1	steps	702.00	count	apple_health_import	2021-02-07 00:00:00+00
6216	1	steps	125.00	count	apple_health_import	2021-02-08 00:00:00+00
6217	1	steps	474.00	count	apple_health_import	2021-02-09 00:00:00+00
6218	1	steps	16865.00	count	apple_health_import	2021-02-10 00:00:00+00
6219	1	steps	8389.55	count	apple_health_import	2021-02-11 00:00:00+00
6220	1	steps	24914.75	count	apple_health_import	2021-02-12 00:00:00+00
6221	1	steps	16519.71	count	apple_health_import	2021-02-13 00:00:00+00
6222	1	steps	11190.91	count	apple_health_import	2021-02-14 00:00:00+00
6223	1	steps	5951.09	count	apple_health_import	2021-02-15 00:00:00+00
6224	1	steps	619.00	count	apple_health_import	2021-02-17 00:00:00+00
6225	1	steps	20155.00	count	apple_health_import	2021-02-18 00:00:00+00
6226	1	steps	19860.00	count	apple_health_import	2021-02-19 00:00:00+00
6227	1	steps	6808.00	count	apple_health_import	2021-02-20 00:00:00+00
6228	1	steps	28230.10	count	apple_health_import	2021-02-21 00:00:00+00
6229	1	steps	6690.90	count	apple_health_import	2021-02-22 00:00:00+00
6230	1	steps	24.00	count	apple_health_import	2021-02-23 00:00:00+00
6231	1	steps	674.00	count	apple_health_import	2021-02-24 00:00:00+00
6232	1	steps	14.00	count	apple_health_import	2021-02-25 00:00:00+00
6233	1	steps	15632.00	count	apple_health_import	2021-02-26 00:00:00+00
6234	1	steps	18360.00	count	apple_health_import	2021-02-27 00:00:00+00
6235	1	steps	6098.96	count	apple_health_import	2021-02-28 00:00:00+00
6236	1	steps	16296.04	count	apple_health_import	2021-03-01 00:00:00+00
6237	1	steps	10456.00	count	apple_health_import	2021-03-02 00:00:00+00
6238	1	steps	12586.00	count	apple_health_import	2021-03-03 00:00:00+00
6239	1	steps	14132.00	count	apple_health_import	2021-03-04 00:00:00+00
6240	1	steps	5839.00	count	apple_health_import	2021-03-05 00:00:00+00
6241	1	steps	12352.00	count	apple_health_import	2021-03-06 00:00:00+00
6242	1	steps	15303.00	count	apple_health_import	2021-03-07 00:00:00+00
6243	1	steps	9308.00	count	apple_health_import	2021-03-08 00:00:00+00
6244	1	steps	14644.00	count	apple_health_import	2021-03-09 00:00:00+00
6245	1	steps	5276.00	count	apple_health_import	2021-03-10 00:00:00+00
6246	1	steps	98.00	count	apple_health_import	2021-03-11 00:00:00+00
6247	1	steps	746.00	count	apple_health_import	2021-03-12 00:00:00+00
6248	1	steps	76.00	count	apple_health_import	2021-03-13 00:00:00+00
6249	1	steps	18391.00	count	apple_health_import	2021-03-14 00:00:00+00
6250	1	steps	19241.91	count	apple_health_import	2021-03-15 00:00:00+00
6251	1	steps	11305.09	count	apple_health_import	2021-03-16 00:00:00+00
6252	1	steps	21878.00	count	apple_health_import	2021-03-17 00:00:00+00
6253	1	steps	6607.00	count	apple_health_import	2021-03-18 00:00:00+00
6254	1	steps	1357.00	count	apple_health_import	2021-03-19 00:00:00+00
6255	1	steps	671.00	count	apple_health_import	2021-03-20 00:00:00+00
6256	1	steps	56.00	count	apple_health_import	2021-03-21 00:00:00+00
6257	1	steps	7514.00	count	apple_health_import	2021-03-22 00:00:00+00
6258	1	steps	13244.06	count	apple_health_import	2021-03-23 00:00:00+00
6259	1	steps	7026.94	count	apple_health_import	2021-03-24 00:00:00+00
6260	1	steps	16061.14	count	apple_health_import	2021-03-25 00:00:00+00
6261	1	steps	10391.86	count	apple_health_import	2021-03-26 00:00:00+00
6262	1	steps	91.00	count	apple_health_import	2021-03-28 00:00:00+00
6263	1	steps	17887.00	count	apple_health_import	2021-03-29 23:00:00+00
6264	1	steps	2985.00	count	apple_health_import	2021-03-30 23:00:00+00
6265	1	steps	262.00	count	apple_health_import	2022-07-11 23:00:00+00
6266	1	steps	3609.00	count	apple_health_import	2022-07-12 23:00:00+00
6267	1	steps	2209.00	count	apple_health_import	2022-07-13 23:00:00+00
6268	1	steps	2738.00	count	apple_health_import	2022-07-14 23:00:00+00
6269	1	steps	1752.00	count	apple_health_import	2022-07-15 23:00:00+00
6270	1	steps	4157.00	count	apple_health_import	2022-07-16 23:00:00+00
6271	1	steps	2106.00	count	apple_health_import	2022-07-17 23:00:00+00
6272	1	steps	3723.00	count	apple_health_import	2022-07-18 23:00:00+00
6273	1	steps	2538.00	count	apple_health_import	2022-07-19 23:00:00+00
6274	1	steps	3299.96	count	apple_health_import	2022-07-20 23:00:00+00
6275	1	steps	2294.00	count	apple_health_import	2022-07-21 23:00:00+00
6276	1	steps	3718.00	count	apple_health_import	2022-07-22 23:00:00+00
6277	1	steps	2865.76	count	apple_health_import	2022-07-23 23:00:00+00
6278	1	steps	2426.69	count	apple_health_import	2022-07-24 23:00:00+00
6279	1	steps	1861.00	count	apple_health_import	2022-07-25 23:00:00+00
6280	1	steps	5499.00	count	apple_health_import	2022-07-26 23:00:00+00
6281	1	steps	2665.81	count	apple_health_import	2022-07-27 23:00:00+00
6282	1	steps	11094.23	count	apple_health_import	2022-07-28 23:00:00+00
6283	1	steps	1338.90	count	apple_health_import	2022-07-29 23:00:00+00
6284	1	steps	2684.17	count	apple_health_import	2022-07-30 23:00:00+00
6285	1	steps	9464.23	count	apple_health_import	2022-07-31 23:00:00+00
6286	1	steps	20656.58	count	apple_health_import	2022-08-01 23:00:00+00
6287	1	steps	5963.63	count	apple_health_import	2022-08-02 23:00:00+00
6288	1	steps	3057.43	count	apple_health_import	2022-08-03 23:00:00+00
6289	1	steps	8356.78	count	apple_health_import	2022-08-04 23:00:00+00
6290	1	steps	3223.90	count	apple_health_import	2022-08-05 23:00:00+00
6291	1	steps	2554.60	count	apple_health_import	2022-08-06 23:00:00+00
6292	1	steps	2236.00	count	apple_health_import	2022-08-07 23:00:00+00
6293	1	steps	1878.00	count	apple_health_import	2022-08-08 23:00:00+00
6294	1	steps	2406.80	count	apple_health_import	2022-08-09 23:00:00+00
6295	1	steps	5484.20	count	apple_health_import	2022-08-10 23:00:00+00
6296	1	steps	6136.53	count	apple_health_import	2022-08-11 23:00:00+00
6297	1	steps	2483.24	count	apple_health_import	2022-08-12 23:00:00+00
6298	1	steps	3389.48	count	apple_health_import	2022-08-13 23:00:00+00
6299	1	steps	5683.01	count	apple_health_import	2022-08-14 23:00:00+00
6300	1	steps	8863.30	count	apple_health_import	2022-08-15 23:00:00+00
6301	1	steps	3955.00	count	apple_health_import	2022-08-16 23:00:00+00
6302	1	steps	12580.00	count	apple_health_import	2022-08-17 23:00:00+00
6303	1	steps	5637.26	count	apple_health_import	2022-08-18 23:00:00+00
6304	1	steps	6906.13	count	apple_health_import	2022-08-19 23:00:00+00
6305	1	steps	369.00	count	apple_health_import	2022-08-20 23:00:00+00
6306	1	steps	1303.00	count	apple_health_import	2022-08-21 23:00:00+00
6307	1	steps	2235.65	count	apple_health_import	2022-08-22 23:00:00+00
6308	1	steps	1892.35	count	apple_health_import	2022-08-23 23:00:00+00
6309	1	steps	4959.00	count	apple_health_import	2022-08-24 23:00:00+00
6310	1	steps	4626.17	count	apple_health_import	2022-08-25 23:00:00+00
6311	1	steps	1166.00	count	apple_health_import	2022-08-26 23:00:00+00
6312	1	steps	130.00	count	apple_health_import	2022-08-27 23:00:00+00
6313	1	steps	973.00	count	apple_health_import	2022-08-28 23:00:00+00
6314	1	steps	6411.76	count	apple_health_import	2022-08-29 23:00:00+00
6315	1	steps	4481.64	count	apple_health_import	2022-08-30 23:00:00+00
6316	1	steps	1899.00	count	apple_health_import	2022-08-31 23:00:00+00
6317	1	steps	3069.00	count	apple_health_import	2022-09-01 23:00:00+00
6318	1	steps	7716.00	count	apple_health_import	2022-09-02 23:00:00+00
6319	1	steps	7958.00	count	apple_health_import	2022-09-03 23:00:00+00
6320	1	steps	1830.00	count	apple_health_import	2022-09-04 23:00:00+00
6321	1	steps	6218.46	count	apple_health_import	2022-09-05 23:00:00+00
6322	1	steps	7290.54	count	apple_health_import	2022-09-06 23:00:00+00
6323	1	steps	5238.00	count	apple_health_import	2022-09-07 23:00:00+00
6324	1	steps	7500.00	count	apple_health_import	2022-09-08 23:00:00+00
6325	1	steps	2349.00	count	apple_health_import	2022-09-09 23:00:00+00
6326	1	steps	3109.00	count	apple_health_import	2022-09-10 23:00:00+00
6327	1	steps	15802.43	count	apple_health_import	2022-09-11 23:00:00+00
6328	1	steps	18078.05	count	apple_health_import	2022-09-12 23:00:00+00
6329	1	steps	5141.30	count	apple_health_import	2022-09-13 23:00:00+00
6330	1	steps	6491.00	count	apple_health_import	2022-09-14 23:00:00+00
6331	1	steps	9216.00	count	apple_health_import	2022-09-15 23:00:00+00
6332	1	steps	9303.00	count	apple_health_import	2022-09-16 23:00:00+00
6333	1	steps	6667.69	count	apple_health_import	2022-09-17 23:00:00+00
6334	1	steps	1372.00	count	apple_health_import	2022-09-18 23:00:00+00
6335	1	steps	13606.28	count	apple_health_import	2022-09-19 23:00:00+00
6336	1	steps	6226.00	count	apple_health_import	2022-09-20 23:00:00+00
6337	1	steps	13354.83	count	apple_health_import	2022-09-21 23:00:00+00
6338	1	steps	17004.91	count	apple_health_import	2022-09-22 23:00:00+00
6339	1	steps	1773.32	count	apple_health_import	2022-09-23 23:00:00+00
6340	1	steps	5190.00	count	apple_health_import	2022-09-24 23:00:00+00
6341	1	steps	9227.00	count	apple_health_import	2022-09-25 23:00:00+00
6342	1	steps	3784.73	count	apple_health_import	2022-09-26 23:00:00+00
6343	1	steps	8019.33	count	apple_health_import	2022-09-27 23:00:00+00
6344	1	steps	7527.75	count	apple_health_import	2022-09-28 23:00:00+00
6345	1	steps	11873.20	count	apple_health_import	2022-09-29 23:00:00+00
6346	1	steps	1135.00	count	apple_health_import	2022-09-30 23:00:00+00
6347	1	steps	1519.01	count	apple_health_import	2022-10-01 23:00:00+00
6348	1	steps	12488.68	count	apple_health_import	2022-10-02 23:00:00+00
6349	1	steps	13891.97	count	apple_health_import	2022-10-03 23:00:00+00
6350	1	steps	12938.53	count	apple_health_import	2022-10-04 23:00:00+00
6351	1	steps	11390.35	count	apple_health_import	2022-10-05 23:00:00+00
6352	1	steps	8521.14	count	apple_health_import	2022-10-06 23:00:00+00
6353	1	steps	126.00	count	apple_health_import	2022-10-07 23:00:00+00
6354	1	steps	2368.00	count	apple_health_import	2022-10-08 23:00:00+00
6355	1	steps	7393.31	count	apple_health_import	2022-10-09 23:00:00+00
6356	1	steps	13730.76	count	apple_health_import	2022-10-10 23:00:00+00
6357	1	steps	6471.00	count	apple_health_import	2022-10-11 23:00:00+00
6358	1	steps	16717.38	count	apple_health_import	2022-10-12 23:00:00+00
6359	1	steps	8566.68	count	apple_health_import	2022-10-13 23:00:00+00
6360	1	steps	4280.00	count	apple_health_import	2022-10-14 23:00:00+00
6361	1	steps	1951.49	count	apple_health_import	2022-10-15 23:00:00+00
6362	1	steps	8551.33	count	apple_health_import	2022-10-16 23:00:00+00
6363	1	steps	6968.96	count	apple_health_import	2022-10-17 23:00:00+00
6364	1	steps	8952.33	count	apple_health_import	2022-10-18 23:00:00+00
6365	1	steps	6719.92	count	apple_health_import	2022-10-19 23:00:00+00
6366	1	steps	13663.14	count	apple_health_import	2022-10-20 23:00:00+00
6367	1	steps	11849.00	count	apple_health_import	2022-10-21 23:00:00+00
6368	1	steps	1580.00	count	apple_health_import	2022-10-22 23:00:00+00
6369	1	steps	8793.00	count	apple_health_import	2022-10-23 23:00:00+00
6370	1	steps	5805.00	count	apple_health_import	2022-10-24 23:00:00+00
6371	1	steps	4986.00	count	apple_health_import	2022-10-25 23:00:00+00
6372	1	steps	4575.00	count	apple_health_import	2022-10-26 23:00:00+00
6373	1	steps	10046.00	count	apple_health_import	2022-10-27 23:00:00+00
6374	1	steps	11918.00	count	apple_health_import	2022-10-28 23:00:00+00
6375	1	steps	324.89	count	apple_health_import	2022-10-29 23:00:00+00
6376	1	steps	5708.00	count	apple_health_import	2022-10-31 00:00:00+00
6377	1	steps	6160.00	count	apple_health_import	2022-11-01 00:00:00+00
6378	1	steps	10224.61	count	apple_health_import	2022-11-02 00:00:00+00
6379	1	steps	14031.40	count	apple_health_import	2022-11-03 00:00:00+00
6380	1	steps	16744.21	count	apple_health_import	2022-11-04 00:00:00+00
6381	1	steps	1483.14	count	apple_health_import	2022-11-05 00:00:00+00
6382	1	steps	1238.00	count	apple_health_import	2022-11-06 00:00:00+00
6383	1	steps	15342.48	count	apple_health_import	2022-11-07 00:00:00+00
6384	1	steps	14969.00	count	apple_health_import	2022-11-08 00:00:00+00
6385	1	steps	13240.25	count	apple_health_import	2022-11-09 00:00:00+00
6386	1	steps	17145.00	count	apple_health_import	2022-11-10 00:00:00+00
6387	1	steps	17149.00	count	apple_health_import	2022-11-11 00:00:00+00
6388	1	steps	5677.00	count	apple_health_import	2022-11-12 00:00:00+00
6389	1	steps	3385.00	count	apple_health_import	2022-11-13 00:00:00+00
6390	1	steps	11551.72	count	apple_health_import	2022-11-14 00:00:00+00
6391	1	steps	15483.74	count	apple_health_import	2022-11-15 00:00:00+00
6392	1	steps	10623.32	count	apple_health_import	2022-11-16 00:00:00+00
6393	1	steps	11012.63	count	apple_health_import	2022-11-17 00:00:00+00
6394	1	steps	13258.19	count	apple_health_import	2022-11-18 00:00:00+00
6395	1	steps	556.97	count	apple_health_import	2022-11-19 00:00:00+00
6396	1	steps	2112.81	count	apple_health_import	2022-11-20 00:00:00+00
6397	1	steps	14161.70	count	apple_health_import	2022-11-21 00:00:00+00
6398	1	steps	14082.00	count	apple_health_import	2022-11-22 00:00:00+00
6399	1	steps	19439.36	count	apple_health_import	2022-11-23 00:00:00+00
6400	1	steps	16748.04	count	apple_health_import	2022-11-24 00:00:00+00
6401	1	steps	13390.28	count	apple_health_import	2022-11-25 00:00:00+00
6402	1	steps	7575.00	count	apple_health_import	2022-11-26 00:00:00+00
6403	1	steps	875.56	count	apple_health_import	2022-11-27 00:00:00+00
6404	1	steps	14784.51	count	apple_health_import	2022-11-28 00:00:00+00
6405	1	steps	17413.80	count	apple_health_import	2022-11-29 00:00:00+00
6406	1	steps	14471.25	count	apple_health_import	2022-11-30 00:00:00+00
6407	1	steps	22971.68	count	apple_health_import	2022-12-01 00:00:00+00
6408	1	steps	17803.38	count	apple_health_import	2022-12-02 00:00:00+00
6409	1	steps	1134.00	count	apple_health_import	2022-12-03 00:00:00+00
6410	1	steps	2504.00	count	apple_health_import	2022-12-04 00:00:00+00
6411	1	steps	10269.54	count	apple_health_import	2022-12-05 00:00:00+00
6412	1	steps	705.71	count	apple_health_import	2022-12-06 00:00:00+00
6413	1	steps	14465.17	count	apple_health_import	2022-12-07 00:00:00+00
6414	1	steps	15458.35	count	apple_health_import	2022-12-08 00:00:00+00
6415	1	steps	14847.00	count	apple_health_import	2022-12-09 00:00:00+00
6416	1	steps	590.00	count	apple_health_import	2022-12-10 00:00:00+00
6417	1	steps	5040.71	count	apple_health_import	2022-12-11 00:00:00+00
6418	1	steps	6215.46	count	apple_health_import	2022-12-12 00:00:00+00
6419	1	steps	12486.67	count	apple_health_import	2022-12-13 00:00:00+00
6420	1	steps	18659.85	count	apple_health_import	2022-12-14 00:00:00+00
6421	1	steps	15997.76	count	apple_health_import	2022-12-15 00:00:00+00
6422	1	steps	437.00	count	apple_health_import	2022-12-16 00:00:00+00
6423	1	steps	1017.00	count	apple_health_import	2022-12-17 00:00:00+00
6424	1	steps	1074.00	count	apple_health_import	2022-12-18 00:00:00+00
6425	1	steps	530.00	count	apple_health_import	2022-12-19 00:00:00+00
6426	1	steps	1275.00	count	apple_health_import	2022-12-20 00:00:00+00
6427	1	steps	15445.54	count	apple_health_import	2022-12-21 00:00:00+00
6428	1	steps	1174.48	count	apple_health_import	2022-12-22 00:00:00+00
6429	1	steps	6482.00	count	apple_health_import	2022-12-23 00:00:00+00
6430	1	steps	698.72	count	apple_health_import	2022-12-24 00:00:00+00
6431	1	steps	2677.00	count	apple_health_import	2022-12-25 00:00:00+00
6432	1	steps	1466.00	count	apple_health_import	2022-12-26 00:00:00+00
6433	1	steps	5743.21	count	apple_health_import	2022-12-27 00:00:00+00
6434	1	steps	1153.29	count	apple_health_import	2022-12-28 00:00:00+00
6435	1	steps	1399.41	count	apple_health_import	2022-12-29 00:00:00+00
6436	1	steps	3015.41	count	apple_health_import	2022-12-30 00:00:00+00
6437	1	steps	2391.00	count	apple_health_import	2022-12-31 00:00:00+00
6438	1	steps	1710.38	count	apple_health_import	2023-01-01 00:00:00+00
6439	1	steps	1151.76	count	apple_health_import	2023-01-02 00:00:00+00
6440	1	steps	12652.06	count	apple_health_import	2023-01-03 00:00:00+00
6441	1	steps	11974.08	count	apple_health_import	2023-01-04 00:00:00+00
6442	1	steps	1850.94	count	apple_health_import	2023-01-05 00:00:00+00
6443	1	steps	5826.00	count	apple_health_import	2023-01-06 00:00:00+00
6444	1	steps	1337.50	count	apple_health_import	2023-01-07 00:00:00+00
6445	1	steps	358.66	count	apple_health_import	2023-01-08 00:00:00+00
6446	1	steps	14634.17	count	apple_health_import	2023-01-09 00:00:00+00
6447	1	steps	17074.44	count	apple_health_import	2023-01-10 00:00:00+00
6448	1	steps	12781.43	count	apple_health_import	2023-01-11 00:00:00+00
6449	1	steps	14807.48	count	apple_health_import	2023-01-12 00:00:00+00
6450	1	steps	14110.72	count	apple_health_import	2023-01-13 00:00:00+00
6451	1	steps	12429.73	count	apple_health_import	2023-01-14 00:00:00+00
6452	1	steps	754.00	count	apple_health_import	2023-01-15 00:00:00+00
6453	1	steps	19706.00	count	apple_health_import	2023-01-16 00:00:00+00
6454	1	steps	18259.88	count	apple_health_import	2023-01-17 00:00:00+00
6455	1	steps	12742.69	count	apple_health_import	2023-01-18 00:00:00+00
6456	1	steps	15329.88	count	apple_health_import	2023-01-19 00:00:00+00
6457	1	steps	13143.65	count	apple_health_import	2023-01-20 00:00:00+00
6458	1	steps	14273.76	count	apple_health_import	2023-01-21 00:00:00+00
6459	1	steps	2968.00	count	apple_health_import	2023-01-22 00:00:00+00
6460	1	steps	10829.09	count	apple_health_import	2023-01-23 00:00:00+00
6461	1	steps	9817.52	count	apple_health_import	2023-01-24 00:00:00+00
6462	1	steps	9250.44	count	apple_health_import	2023-01-25 00:00:00+00
6463	1	steps	13300.11	count	apple_health_import	2023-01-26 00:00:00+00
6464	1	steps	14170.66	count	apple_health_import	2023-01-27 00:00:00+00
6465	1	steps	1529.00	count	apple_health_import	2023-01-28 00:00:00+00
6466	1	steps	919.00	count	apple_health_import	2023-01-29 00:00:00+00
6467	1	steps	9948.70	count	apple_health_import	2023-01-30 00:00:00+00
6468	1	steps	12352.42	count	apple_health_import	2023-01-31 00:00:00+00
6469	1	steps	10128.50	count	apple_health_import	2023-02-01 00:00:00+00
6470	1	steps	12695.47	count	apple_health_import	2023-02-02 00:00:00+00
6471	1	steps	13546.00	count	apple_health_import	2023-02-03 00:00:00+00
6472	1	steps	9801.85	count	apple_health_import	2023-02-04 00:00:00+00
6473	1	steps	770.16	count	apple_health_import	2023-02-05 00:00:00+00
6474	1	steps	10082.39	count	apple_health_import	2023-02-06 00:00:00+00
6475	1	steps	13944.83	count	apple_health_import	2023-02-07 00:00:00+00
6476	1	steps	11250.34	count	apple_health_import	2023-02-08 00:00:00+00
6477	1	steps	13278.15	count	apple_health_import	2023-02-09 00:00:00+00
6478	1	steps	11151.26	count	apple_health_import	2023-02-10 00:00:00+00
6479	1	steps	9235.04	count	apple_health_import	2023-02-11 00:00:00+00
6480	1	steps	1390.47	count	apple_health_import	2023-02-12 00:00:00+00
6481	1	steps	5574.53	count	apple_health_import	2023-02-13 00:00:00+00
6482	1	steps	14447.18	count	apple_health_import	2023-02-14 00:00:00+00
6483	1	steps	12202.29	count	apple_health_import	2023-02-15 00:00:00+00
6484	1	steps	10082.02	count	apple_health_import	2023-02-16 00:00:00+00
6485	1	steps	9540.43	count	apple_health_import	2023-02-17 00:00:00+00
6486	1	steps	7408.67	count	apple_health_import	2023-02-18 00:00:00+00
6487	1	steps	396.00	count	apple_health_import	2023-02-19 00:00:00+00
6488	1	steps	4869.11	count	apple_health_import	2023-02-20 00:00:00+00
6489	1	steps	14043.86	count	apple_health_import	2023-02-21 00:00:00+00
6490	1	steps	14002.97	count	apple_health_import	2023-02-22 00:00:00+00
6491	1	steps	11296.20	count	apple_health_import	2023-02-23 00:00:00+00
6492	1	steps	11013.29	count	apple_health_import	2023-02-24 00:00:00+00
6493	1	steps	3152.75	count	apple_health_import	2023-02-25 00:00:00+00
6494	1	steps	186.00	count	apple_health_import	2023-02-26 00:00:00+00
6495	1	steps	9710.42	count	apple_health_import	2023-02-27 00:00:00+00
6496	1	steps	10510.85	count	apple_health_import	2023-02-28 00:00:00+00
6497	1	steps	11131.32	count	apple_health_import	2023-03-01 00:00:00+00
6498	1	steps	3567.58	count	apple_health_import	2023-03-02 00:00:00+00
6499	1	steps	12324.01	count	apple_health_import	2023-03-03 00:00:00+00
6500	1	steps	5267.35	count	apple_health_import	2023-03-04 00:00:00+00
6501	1	steps	1132.14	count	apple_health_import	2023-03-05 00:00:00+00
6502	1	steps	8623.62	count	apple_health_import	2023-03-06 00:00:00+00
6503	1	steps	10888.74	count	apple_health_import	2023-03-07 00:00:00+00
6504	1	steps	12213.54	count	apple_health_import	2023-03-08 00:00:00+00
6505	1	steps	9412.67	count	apple_health_import	2023-03-09 00:00:00+00
6506	1	steps	15208.69	count	apple_health_import	2023-03-10 00:00:00+00
6507	1	steps	5719.81	count	apple_health_import	2023-03-11 00:00:00+00
6508	1	steps	16375.06	count	apple_health_import	2023-03-12 00:00:00+00
6509	1	steps	595.00	count	apple_health_import	2023-03-13 00:00:00+00
6510	1	steps	3347.65	count	apple_health_import	2023-03-14 00:00:00+00
6511	1	steps	11369.30	count	apple_health_import	2023-03-15 00:00:00+00
6512	1	steps	5728.27	count	apple_health_import	2023-03-16 00:00:00+00
6513	1	steps	6706.84	count	apple_health_import	2023-03-17 00:00:00+00
6514	1	steps	5774.84	count	apple_health_import	2023-03-18 00:00:00+00
6515	1	steps	843.00	count	apple_health_import	2023-03-19 00:00:00+00
6516	1	steps	9417.82	count	apple_health_import	2023-03-20 00:00:00+00
6517	1	steps	7242.79	count	apple_health_import	2023-03-21 00:00:00+00
6518	1	steps	10623.94	count	apple_health_import	2023-03-22 00:00:00+00
6519	1	steps	6835.55	count	apple_health_import	2023-03-23 00:00:00+00
6520	1	steps	5189.81	count	apple_health_import	2023-03-24 00:00:00+00
6521	1	steps	349.00	count	apple_health_import	2023-03-25 00:00:00+00
6522	1	steps	1693.35	count	apple_health_import	2023-03-26 00:00:00+00
6523	1	steps	6697.59	count	apple_health_import	2023-03-26 23:00:00+00
6524	1	steps	9495.10	count	apple_health_import	2023-03-27 23:00:00+00
6525	1	steps	7664.57	count	apple_health_import	2023-03-28 23:00:00+00
6526	1	steps	11391.37	count	apple_health_import	2023-03-29 23:00:00+00
6527	1	steps	11498.94	count	apple_health_import	2023-03-30 23:00:00+00
6528	1	steps	7198.06	count	apple_health_import	2023-03-31 23:00:00+00
6529	1	steps	2.00	count	apple_health_import	2023-04-01 23:00:00+00
6530	1	steps	3940.69	count	apple_health_import	2023-04-02 23:00:00+00
6531	1	steps	12266.47	count	apple_health_import	2023-04-03 23:00:00+00
6532	1	steps	9301.00	count	apple_health_import	2023-04-04 23:00:00+00
6533	1	steps	8419.00	count	apple_health_import	2023-04-05 23:00:00+00
6534	1	steps	6809.86	count	apple_health_import	2023-04-06 23:00:00+00
6535	1	steps	2072.00	count	apple_health_import	2023-04-07 23:00:00+00
6536	1	steps	2586.00	count	apple_health_import	2023-04-08 23:00:00+00
6537	1	steps	2720.00	count	apple_health_import	2023-04-09 23:00:00+00
6538	1	steps	10890.00	count	apple_health_import	2023-04-10 23:00:00+00
6539	1	steps	16732.00	count	apple_health_import	2023-04-11 23:00:00+00
6540	1	steps	16994.35	count	apple_health_import	2023-04-12 23:00:00+00
6541	1	steps	12210.65	count	apple_health_import	2023-04-13 23:00:00+00
6542	1	steps	1757.00	count	apple_health_import	2023-04-14 23:00:00+00
6543	1	steps	125.00	count	apple_health_import	2023-04-15 23:00:00+00
6544	1	steps	6736.00	count	apple_health_import	2023-04-16 23:00:00+00
6545	1	steps	15609.00	count	apple_health_import	2023-04-17 23:00:00+00
6546	1	steps	10520.00	count	apple_health_import	2023-04-18 23:00:00+00
6547	1	steps	11526.00	count	apple_health_import	2023-04-19 23:00:00+00
6548	1	steps	17679.00	count	apple_health_import	2023-04-20 23:00:00+00
6549	1	steps	5014.57	count	apple_health_import	2023-04-21 23:00:00+00
6550	1	steps	3088.43	count	apple_health_import	2023-04-22 23:00:00+00
6551	1	steps	6443.00	count	apple_health_import	2023-04-23 23:00:00+00
6552	1	steps	9544.86	count	apple_health_import	2023-04-24 23:00:00+00
6553	1	steps	18199.01	count	apple_health_import	2023-04-25 23:00:00+00
6554	1	steps	9598.13	count	apple_health_import	2023-04-26 23:00:00+00
6555	1	steps	10381.90	count	apple_health_import	2023-04-27 23:00:00+00
6556	1	steps	12962.10	count	apple_health_import	2023-04-28 23:00:00+00
6557	1	steps	5217.00	count	apple_health_import	2023-04-29 23:00:00+00
6558	1	steps	9781.00	count	apple_health_import	2023-04-30 23:00:00+00
6559	1	steps	8816.00	count	apple_health_import	2023-05-01 23:00:00+00
6560	1	steps	13220.00	count	apple_health_import	2023-05-03 23:00:00+00
6561	1	steps	15507.00	count	apple_health_import	2023-05-04 23:00:00+00
6562	1	steps	8630.00	count	apple_health_import	2023-05-05 23:00:00+00
6563	1	steps	18392.00	count	apple_health_import	2023-05-06 23:00:00+00
6564	1	steps	1071.00	count	apple_health_import	2023-05-07 23:00:00+00
6565	1	steps	13816.43	count	apple_health_import	2023-05-08 23:00:00+00
6566	1	steps	10036.57	count	apple_health_import	2023-05-09 23:00:00+00
6567	1	steps	9119.00	count	apple_health_import	2023-05-10 23:00:00+00
6568	1	steps	12656.00	count	apple_health_import	2023-05-11 23:00:00+00
6569	1	steps	4564.00	count	apple_health_import	2023-05-12 23:00:00+00
6570	1	steps	10741.00	count	apple_health_import	2023-05-13 23:00:00+00
6571	1	steps	3017.58	count	apple_health_import	2023-05-14 23:00:00+00
6572	1	steps	15689.44	count	apple_health_import	2023-05-15 23:00:00+00
6573	1	steps	16694.18	count	apple_health_import	2023-05-16 23:00:00+00
6574	1	steps	13049.99	count	apple_health_import	2023-05-17 23:00:00+00
6575	1	steps	13279.93	count	apple_health_import	2023-05-18 23:00:00+00
6576	1	steps	13935.88	count	apple_health_import	2023-05-19 23:00:00+00
6577	1	steps	7740.00	count	apple_health_import	2023-05-20 23:00:00+00
6578	1	steps	12018.00	count	apple_health_import	2023-05-21 23:00:00+00
6579	1	steps	14777.00	count	apple_health_import	2023-05-22 23:00:00+00
6580	1	steps	9701.00	count	apple_health_import	2023-05-23 23:00:00+00
6581	1	steps	7277.35	count	apple_health_import	2023-05-24 23:00:00+00
6582	1	steps	15123.65	count	apple_health_import	2023-05-25 23:00:00+00
6583	1	steps	1899.00	count	apple_health_import	2023-05-26 23:00:00+00
6584	1	steps	6504.00	count	apple_health_import	2023-05-27 23:00:00+00
6585	1	steps	5848.00	count	apple_health_import	2023-05-28 23:00:00+00
6586	1	steps	11103.00	count	apple_health_import	2023-05-29 23:00:00+00
6587	1	steps	10338.00	count	apple_health_import	2023-05-30 23:00:00+00
6588	1	steps	8639.00	count	apple_health_import	2023-05-31 23:00:00+00
6589	1	steps	7461.00	count	apple_health_import	2023-06-01 23:00:00+00
6590	1	steps	10345.00	count	apple_health_import	2023-06-02 23:00:00+00
6591	1	steps	3913.00	count	apple_health_import	2023-06-03 23:00:00+00
6592	1	steps	3744.63	count	apple_health_import	2023-06-04 23:00:00+00
6593	1	steps	10231.17	count	apple_health_import	2023-06-05 23:00:00+00
6594	1	steps	9892.15	count	apple_health_import	2023-06-06 23:00:00+00
6595	1	steps	9531.88	count	apple_health_import	2023-06-07 23:00:00+00
6596	1	steps	9275.65	count	apple_health_import	2023-06-08 23:00:00+00
6597	1	steps	7080.00	count	apple_health_import	2023-06-09 23:00:00+00
6598	1	steps	652.00	count	apple_health_import	2023-06-10 23:00:00+00
6599	1	steps	11451.00	count	apple_health_import	2023-06-11 23:00:00+00
6600	1	steps	9195.00	count	apple_health_import	2023-06-12 23:00:00+00
6601	1	steps	9656.18	count	apple_health_import	2023-06-13 23:00:00+00
6602	1	steps	10951.82	count	apple_health_import	2023-06-14 23:00:00+00
6603	1	steps	10760.00	count	apple_health_import	2023-06-15 23:00:00+00
6604	1	steps	3498.00	count	apple_health_import	2023-06-16 23:00:00+00
6605	1	steps	1256.02	count	apple_health_import	2023-06-17 23:00:00+00
6606	1	steps	990.00	count	apple_health_import	2023-06-18 23:00:00+00
6607	1	steps	12383.61	count	apple_health_import	2023-06-19 23:00:00+00
6608	1	steps	11816.23	count	apple_health_import	2023-06-20 23:00:00+00
6609	1	steps	4311.00	count	apple_health_import	2023-06-21 23:00:00+00
6610	1	steps	2576.92	count	apple_health_import	2023-06-22 23:00:00+00
6611	1	steps	10129.77	count	apple_health_import	2023-06-23 23:00:00+00
6612	1	steps	7245.99	count	apple_health_import	2023-06-24 23:00:00+00
6613	1	steps	4371.30	count	apple_health_import	2023-06-25 23:00:00+00
6614	1	steps	14439.92	count	apple_health_import	2023-06-26 23:00:00+00
6615	1	steps	16150.50	count	apple_health_import	2023-06-27 23:00:00+00
6616	1	steps	12426.48	count	apple_health_import	2023-06-28 23:00:00+00
6617	1	steps	11924.15	count	apple_health_import	2023-06-29 23:00:00+00
6618	1	steps	5890.08	count	apple_health_import	2023-06-30 23:00:00+00
6619	1	steps	4802.43	count	apple_health_import	2023-07-01 23:00:00+00
6620	1	steps	9301.00	count	apple_health_import	2023-07-02 23:00:00+00
6621	1	steps	6953.00	count	apple_health_import	2023-07-03 23:00:00+00
6622	1	steps	9192.72	count	apple_health_import	2023-07-04 23:00:00+00
6623	1	steps	75.00	count	apple_health_import	2023-07-05 23:00:00+00
6624	1	steps	4594.00	count	apple_health_import	2023-07-06 23:00:00+00
6625	1	steps	10509.00	count	apple_health_import	2023-07-07 23:00:00+00
6626	1	steps	3944.29	count	apple_health_import	2023-07-08 23:00:00+00
6627	1	steps	10744.36	count	apple_health_import	2023-07-09 23:00:00+00
6628	1	steps	11248.20	count	apple_health_import	2023-07-10 23:00:00+00
6629	1	steps	3768.00	count	apple_health_import	2023-07-11 23:00:00+00
6630	1	steps	8164.00	count	apple_health_import	2023-07-12 23:00:00+00
6631	1	steps	13882.00	count	apple_health_import	2023-07-13 23:00:00+00
6632	1	steps	2436.42	count	apple_health_import	2023-07-14 23:00:00+00
6633	1	steps	11410.23	count	apple_health_import	2023-07-15 23:00:00+00
6634	1	steps	2908.00	count	apple_health_import	2023-07-16 23:00:00+00
6635	1	steps	9831.27	count	apple_health_import	2023-07-17 23:00:00+00
6636	1	steps	7955.54	count	apple_health_import	2023-07-18 23:00:00+00
6637	1	steps	11419.00	count	apple_health_import	2023-07-19 23:00:00+00
6638	1	steps	5355.72	count	apple_health_import	2023-07-20 23:00:00+00
6639	1	steps	4012.00	count	apple_health_import	2023-07-21 23:00:00+00
6640	1	steps	2866.00	count	apple_health_import	2023-07-22 23:00:00+00
6641	1	steps	11077.00	count	apple_health_import	2023-07-23 23:00:00+00
6642	1	steps	10037.00	count	apple_health_import	2023-07-24 23:00:00+00
6643	1	steps	8857.00	count	apple_health_import	2023-07-25 23:00:00+00
6644	1	steps	9086.00	count	apple_health_import	2023-07-26 23:00:00+00
6645	1	steps	10959.81	count	apple_health_import	2023-07-27 23:00:00+00
6646	1	steps	5590.43	count	apple_health_import	2023-07-28 23:00:00+00
6647	1	steps	4219.00	count	apple_health_import	2023-07-29 23:00:00+00
6648	1	steps	10894.52	count	apple_health_import	2023-07-30 23:00:00+00
6649	1	steps	8693.22	count	apple_health_import	2023-07-31 23:00:00+00
6650	1	steps	12322.66	count	apple_health_import	2023-08-01 23:00:00+00
6651	1	steps	10859.00	count	apple_health_import	2023-08-02 23:00:00+00
6652	1	steps	9912.00	count	apple_health_import	2023-08-03 23:00:00+00
6653	1	steps	1040.00	count	apple_health_import	2023-08-04 23:00:00+00
6654	1	steps	3606.06	count	apple_health_import	2023-08-05 23:00:00+00
6655	1	steps	3920.95	count	apple_health_import	2023-08-06 23:00:00+00
6656	1	steps	14352.82	count	apple_health_import	2023-08-07 23:00:00+00
6657	1	steps	7841.43	count	apple_health_import	2023-08-08 23:00:00+00
6658	1	steps	8393.00	count	apple_health_import	2023-08-09 23:00:00+00
6659	1	steps	7702.70	count	apple_health_import	2023-08-10 23:00:00+00
6660	1	steps	15057.67	count	apple_health_import	2023-08-11 23:00:00+00
6661	1	steps	3262.01	count	apple_health_import	2023-08-12 23:00:00+00
6662	1	steps	5080.00	count	apple_health_import	2023-08-13 23:00:00+00
6663	1	steps	9477.26	count	apple_health_import	2023-08-14 23:00:00+00
6664	1	steps	10104.55	count	apple_health_import	2023-08-15 23:00:00+00
6665	1	steps	10554.81	count	apple_health_import	2023-08-16 23:00:00+00
6666	1	steps	10144.24	count	apple_health_import	2023-08-17 23:00:00+00
6667	1	steps	4253.08	count	apple_health_import	2023-08-18 23:00:00+00
6668	1	steps	3275.00	count	apple_health_import	2023-08-19 23:00:00+00
6669	1	steps	13815.29	count	apple_health_import	2023-08-20 23:00:00+00
6670	1	steps	13613.00	count	apple_health_import	2023-08-21 23:00:00+00
6671	1	steps	15472.38	count	apple_health_import	2023-08-22 23:00:00+00
6672	1	steps	11964.00	count	apple_health_import	2023-08-23 23:00:00+00
6673	1	steps	6745.13	count	apple_health_import	2023-08-24 23:00:00+00
6674	1	steps	3034.25	count	apple_health_import	2023-08-25 23:00:00+00
6675	1	steps	1400.00	count	apple_health_import	2023-08-26 23:00:00+00
6676	1	steps	1546.92	count	apple_health_import	2023-08-27 23:00:00+00
6677	1	steps	1909.07	count	apple_health_import	2023-08-28 23:00:00+00
6678	1	steps	3183.00	count	apple_health_import	2023-08-29 23:00:00+00
6679	1	steps	3214.08	count	apple_health_import	2023-08-30 23:00:00+00
6680	1	steps	1163.00	count	apple_health_import	2023-08-31 23:00:00+00
6681	1	steps	7645.48	count	apple_health_import	2023-09-01 23:00:00+00
6682	1	steps	7602.00	count	apple_health_import	2023-09-02 23:00:00+00
6683	1	steps	2993.12	count	apple_health_import	2023-09-03 23:00:00+00
6684	1	steps	876.00	count	apple_health_import	2023-09-04 23:00:00+00
6685	1	steps	6086.63	count	apple_health_import	2023-09-05 23:00:00+00
6686	1	steps	8711.13	count	apple_health_import	2023-09-06 23:00:00+00
6687	1	steps	6764.00	count	apple_health_import	2023-09-07 23:00:00+00
6688	1	steps	3759.43	count	apple_health_import	2023-09-08 23:00:00+00
6689	1	steps	6266.00	count	apple_health_import	2023-09-09 23:00:00+00
6690	1	steps	11832.91	count	apple_health_import	2023-09-10 23:00:00+00
6691	1	steps	1301.22	count	apple_health_import	2023-09-11 23:00:00+00
6692	1	steps	2147.43	count	apple_health_import	2023-09-12 23:00:00+00
6693	1	steps	2743.17	count	apple_health_import	2023-09-13 23:00:00+00
6694	1	steps	1614.00	count	apple_health_import	2023-09-14 23:00:00+00
6695	1	steps	1218.00	count	apple_health_import	2023-09-15 23:00:00+00
6696	1	steps	67.00	count	apple_health_import	2023-09-16 23:00:00+00
6697	1	steps	5087.00	count	apple_health_import	2023-09-17 23:00:00+00
6698	1	steps	3175.65	count	apple_health_import	2023-09-18 23:00:00+00
6699	1	steps	4397.19	count	apple_health_import	2023-09-19 23:00:00+00
6700	1	steps	1125.00	count	apple_health_import	2023-09-20 23:00:00+00
6701	1	steps	1635.00	count	apple_health_import	2023-09-21 23:00:00+00
6702	1	steps	4363.93	count	apple_health_import	2023-09-22 23:00:00+00
6703	1	steps	1782.63	count	apple_health_import	2023-09-23 23:00:00+00
6704	1	steps	2305.00	count	apple_health_import	2023-09-24 23:00:00+00
6705	1	steps	1897.82	count	apple_health_import	2023-09-25 23:00:00+00
6706	1	steps	1444.51	count	apple_health_import	2023-09-26 23:00:00+00
6707	1	steps	2027.00	count	apple_health_import	2023-09-27 23:00:00+00
6708	1	steps	4017.47	count	apple_health_import	2023-09-28 23:00:00+00
6709	1	steps	788.55	count	apple_health_import	2023-09-29 23:00:00+00
6710	1	steps	1548.00	count	apple_health_import	2023-09-30 23:00:00+00
6711	1	steps	4861.77	count	apple_health_import	2023-10-01 23:00:00+00
6712	1	steps	2444.00	count	apple_health_import	2023-10-02 23:00:00+00
6713	1	steps	2556.00	count	apple_health_import	2023-10-03 23:00:00+00
6714	1	steps	3772.00	count	apple_health_import	2023-10-04 23:00:00+00
6715	1	steps	1325.00	count	apple_health_import	2023-10-05 23:00:00+00
6716	1	steps	7872.00	count	apple_health_import	2023-10-06 23:00:00+00
6717	1	steps	2274.00	count	apple_health_import	2023-10-07 23:00:00+00
6718	1	steps	10651.00	count	apple_health_import	2023-10-08 23:00:00+00
6719	1	steps	569.01	count	apple_health_import	2023-10-09 23:00:00+00
6720	1	steps	3218.56	count	apple_health_import	2023-10-10 23:00:00+00
6721	1	steps	4463.28	count	apple_health_import	2023-10-11 23:00:00+00
6722	1	steps	6656.00	count	apple_health_import	2023-10-12 23:00:00+00
6723	1	steps	3619.43	count	apple_health_import	2023-10-13 23:00:00+00
6724	1	steps	785.00	count	apple_health_import	2023-10-14 23:00:00+00
6725	1	steps	1353.52	count	apple_health_import	2023-10-15 23:00:00+00
6726	1	steps	2805.31	count	apple_health_import	2023-10-16 23:00:00+00
6727	1	steps	2343.34	count	apple_health_import	2023-10-17 23:00:00+00
6728	1	steps	5859.00	count	apple_health_import	2023-10-18 23:00:00+00
6729	1	steps	5740.00	count	apple_health_import	2023-10-19 23:00:00+00
6730	1	steps	6208.00	count	apple_health_import	2023-10-20 23:00:00+00
6731	1	steps	9106.79	count	apple_health_import	2023-10-21 23:00:00+00
6732	1	steps	7830.36	count	apple_health_import	2023-10-22 23:00:00+00
6733	1	steps	5426.00	count	apple_health_import	2023-10-23 23:00:00+00
6734	1	steps	5502.96	count	apple_health_import	2023-10-24 23:00:00+00
6735	1	steps	9466.21	count	apple_health_import	2023-10-25 23:00:00+00
6736	1	steps	6231.00	count	apple_health_import	2023-10-26 23:00:00+00
6737	1	steps	12563.00	count	apple_health_import	2023-10-27 23:00:00+00
6738	1	steps	8348.00	count	apple_health_import	2023-10-28 23:00:00+00
6739	1	steps	9865.00	count	apple_health_import	2023-10-30 00:00:00+00
6740	1	steps	1261.00	count	apple_health_import	2023-10-31 00:00:00+00
6741	1	steps	2825.00	count	apple_health_import	2023-11-01 00:00:00+00
6742	1	steps	757.00	count	apple_health_import	2023-11-02 00:00:00+00
6743	1	steps	3449.85	count	apple_health_import	2023-11-03 00:00:00+00
6744	1	steps	1538.00	count	apple_health_import	2023-11-04 00:00:00+00
6745	1	steps	1181.59	count	apple_health_import	2023-11-05 00:00:00+00
6746	1	steps	3111.74	count	apple_health_import	2023-11-06 00:00:00+00
6747	1	steps	1592.99	count	apple_health_import	2023-11-07 00:00:00+00
6748	1	steps	906.99	count	apple_health_import	2023-11-08 00:00:00+00
6749	1	steps	784.47	count	apple_health_import	2023-11-09 00:00:00+00
6750	1	steps	2828.00	count	apple_health_import	2023-11-10 00:00:00+00
6751	1	steps	1875.00	count	apple_health_import	2023-11-11 00:00:00+00
6752	1	steps	2732.41	count	apple_health_import	2023-11-12 00:00:00+00
6753	1	steps	2949.00	count	apple_health_import	2023-11-13 00:00:00+00
6754	1	steps	3778.16	count	apple_health_import	2023-11-14 00:00:00+00
6755	1	steps	2766.84	count	apple_health_import	2023-11-15 00:00:00+00
6756	1	steps	4314.69	count	apple_health_import	2023-11-16 00:00:00+00
6757	1	steps	1746.77	count	apple_health_import	2023-11-17 00:00:00+00
6758	1	steps	6341.91	count	apple_health_import	2023-11-18 00:00:00+00
6759	1	steps	3086.35	count	apple_health_import	2023-11-19 00:00:00+00
6760	1	steps	2682.00	count	apple_health_import	2023-11-20 00:00:00+00
6761	1	steps	7181.69	count	apple_health_import	2023-11-21 00:00:00+00
6762	1	steps	3418.46	count	apple_health_import	2023-11-22 00:00:00+00
6763	1	steps	3182.39	count	apple_health_import	2023-11-23 00:00:00+00
6764	1	steps	1410.00	count	apple_health_import	2023-11-24 00:00:00+00
6765	1	steps	4079.01	count	apple_health_import	2023-11-25 00:00:00+00
6766	1	steps	5339.00	count	apple_health_import	2023-11-26 00:00:00+00
6767	1	steps	1878.98	count	apple_health_import	2023-11-27 00:00:00+00
6768	1	steps	5954.00	count	apple_health_import	2023-11-28 00:00:00+00
6769	1	steps	3720.24	count	apple_health_import	2023-11-29 00:00:00+00
6770	1	steps	5732.16	count	apple_health_import	2023-11-30 00:00:00+00
6771	1	steps	931.00	count	apple_health_import	2023-12-01 00:00:00+00
6772	1	steps	3489.38	count	apple_health_import	2023-12-02 00:00:00+00
6773	1	steps	1512.00	count	apple_health_import	2023-12-03 00:00:00+00
6774	1	steps	10833.39	count	apple_health_import	2023-12-04 00:00:00+00
6775	1	steps	9229.16	count	apple_health_import	2023-12-05 00:00:00+00
6776	1	steps	14313.48	count	apple_health_import	2023-12-06 00:00:00+00
6777	1	steps	15732.12	count	apple_health_import	2023-12-07 00:00:00+00
6778	1	steps	1796.49	count	apple_health_import	2023-12-08 00:00:00+00
6779	1	steps	920.51	count	apple_health_import	2023-12-09 00:00:00+00
6780	1	steps	758.78	count	apple_health_import	2023-12-10 00:00:00+00
6781	1	steps	16705.51	count	apple_health_import	2023-12-11 00:00:00+00
6782	1	steps	7969.87	count	apple_health_import	2023-12-12 00:00:00+00
6783	1	steps	3375.99	count	apple_health_import	2023-12-13 00:00:00+00
6784	1	steps	16423.03	count	apple_health_import	2023-12-14 00:00:00+00
6785	1	steps	7012.36	count	apple_health_import	2023-12-15 00:00:00+00
6786	1	steps	18951.47	count	apple_health_import	2023-12-16 00:00:00+00
6787	1	steps	9883.13	count	apple_health_import	2023-12-17 00:00:00+00
6788	1	steps	12845.60	count	apple_health_import	2023-12-18 00:00:00+00
6789	1	steps	18112.44	count	apple_health_import	2023-12-19 00:00:00+00
6790	1	steps	6855.58	count	apple_health_import	2023-12-20 00:00:00+00
6791	1	steps	11184.67	count	apple_health_import	2023-12-21 00:00:00+00
6792	1	steps	10197.48	count	apple_health_import	2023-12-22 00:00:00+00
6793	1	steps	9859.71	count	apple_health_import	2023-12-23 00:00:00+00
6794	1	steps	611.00	count	apple_health_import	2023-12-24 00:00:00+00
6795	1	steps	11945.00	count	apple_health_import	2023-12-25 00:00:00+00
6796	1	steps	14942.84	count	apple_health_import	2023-12-26 00:00:00+00
6797	1	steps	6555.91	count	apple_health_import	2023-12-27 00:00:00+00
6798	1	steps	13013.00	count	apple_health_import	2023-12-28 00:00:00+00
6799	1	steps	9649.29	count	apple_health_import	2023-12-29 00:00:00+00
6800	1	steps	14359.33	count	apple_health_import	2023-12-30 00:00:00+00
6801	1	steps	10159.34	count	apple_health_import	2023-12-31 00:00:00+00
6802	1	steps	2420.54	count	apple_health_import	2024-01-01 00:00:00+00
6803	1	steps	7743.26	count	apple_health_import	2024-01-02 00:00:00+00
6804	1	steps	11723.02	count	apple_health_import	2024-01-03 00:00:00+00
6805	1	steps	10344.00	count	apple_health_import	2024-01-04 00:00:00+00
6806	1	steps	12335.66	count	apple_health_import	2024-01-05 00:00:00+00
6807	1	steps	16425.81	count	apple_health_import	2024-01-06 00:00:00+00
6808	1	steps	3395.96	count	apple_health_import	2024-01-07 00:00:00+00
6809	1	steps	11781.76	count	apple_health_import	2024-01-08 00:00:00+00
6810	1	steps	2939.72	count	apple_health_import	2024-01-09 00:00:00+00
6811	1	steps	629.00	count	apple_health_import	2024-01-10 00:00:00+00
6812	1	steps	3007.97	count	apple_health_import	2024-01-11 00:00:00+00
6813	1	steps	3797.43	count	apple_health_import	2024-01-12 00:00:00+00
6814	1	steps	1198.57	count	apple_health_import	2024-01-13 00:00:00+00
6815	1	heart_rate_avg	71.54	bpm	apple_health_import	2022-07-19 23:00:00+00
6816	1	heart_rate_avg	72.70	bpm	apple_health_import	2022-07-20 23:00:00+00
6817	1	heart_rate_avg	67.67	bpm	apple_health_import	2022-07-21 23:00:00+00
6818	1	heart_rate_avg	58.94	bpm	apple_health_import	2022-07-22 23:00:00+00
6819	1	heart_rate_avg	85.93	bpm	apple_health_import	2022-07-23 23:00:00+00
6820	1	heart_rate_avg	71.18	bpm	apple_health_import	2022-07-24 23:00:00+00
6821	1	heart_rate_avg	73.17	bpm	apple_health_import	2022-07-25 23:00:00+00
6822	1	heart_rate_avg	51.76	bpm	apple_health_import	2022-07-26 23:00:00+00
6823	1	heart_rate_avg	66.43	bpm	apple_health_import	2022-07-27 23:00:00+00
6824	1	heart_rate_avg	93.05	bpm	apple_health_import	2022-07-28 23:00:00+00
6825	1	heart_rate_avg	64.33	bpm	apple_health_import	2022-07-29 23:00:00+00
6826	1	heart_rate_avg	63.16	bpm	apple_health_import	2022-07-30 23:00:00+00
6827	1	heart_rate_avg	73.46	bpm	apple_health_import	2022-07-31 23:00:00+00
6828	1	heart_rate_avg	101.37	bpm	apple_health_import	2022-08-01 23:00:00+00
6829	1	heart_rate_avg	67.98	bpm	apple_health_import	2022-08-02 23:00:00+00
6830	1	heart_rate_avg	60.32	bpm	apple_health_import	2022-08-03 23:00:00+00
6831	1	heart_rate_avg	61.79	bpm	apple_health_import	2022-08-04 23:00:00+00
6832	1	heart_rate_avg	93.99	bpm	apple_health_import	2022-08-05 23:00:00+00
6833	1	heart_rate_avg	64.73	bpm	apple_health_import	2022-08-06 23:00:00+00
6834	1	heart_rate_avg	54.77	bpm	apple_health_import	2022-08-07 23:00:00+00
6835	1	heart_rate_avg	61.66	bpm	apple_health_import	2022-08-11 23:00:00+00
6836	1	heart_rate_avg	51.85	bpm	apple_health_import	2022-08-12 23:00:00+00
6837	1	heart_rate_avg	54.54	bpm	apple_health_import	2022-08-13 23:00:00+00
6838	1	heart_rate_avg	61.16	bpm	apple_health_import	2022-08-14 23:00:00+00
6839	1	heart_rate_avg	82.57	bpm	apple_health_import	2022-08-15 23:00:00+00
6840	1	heart_rate_avg	72.07	bpm	apple_health_import	2022-08-18 23:00:00+00
6841	1	heart_rate_avg	62.31	bpm	apple_health_import	2022-08-19 23:00:00+00
6842	1	heart_rate_avg	77.88	bpm	apple_health_import	2022-08-24 23:00:00+00
6843	1	heart_rate_avg	57.76	bpm	apple_health_import	2022-08-25 23:00:00+00
6844	1	heart_rate_avg	55.28	bpm	apple_health_import	2022-08-26 23:00:00+00
6845	1	heart_rate_avg	77.50	bpm	apple_health_import	2022-08-28 23:00:00+00
6846	1	heart_rate_avg	75.90	bpm	apple_health_import	2022-08-29 23:00:00+00
6847	1	heart_rate_avg	63.56	bpm	apple_health_import	2022-08-30 23:00:00+00
6848	1	heart_rate_avg	96.00	bpm	apple_health_import	2022-09-04 23:00:00+00
6849	1	heart_rate_avg	66.19	bpm	apple_health_import	2022-09-05 23:00:00+00
6850	1	heart_rate_avg	56.80	bpm	apple_health_import	2022-09-06 23:00:00+00
6851	1	heart_rate_avg	76.51	bpm	apple_health_import	2022-09-08 23:00:00+00
6852	1	heart_rate_avg	84.97	bpm	apple_health_import	2022-09-09 23:00:00+00
6853	1	heart_rate_avg	56.27	bpm	apple_health_import	2022-09-10 23:00:00+00
6854	1	heart_rate_avg	85.39	bpm	apple_health_import	2022-09-11 23:00:00+00
6855	1	heart_rate_avg	77.91	bpm	apple_health_import	2022-09-12 23:00:00+00
6856	1	heart_rate_avg	60.24	bpm	apple_health_import	2022-09-13 23:00:00+00
6857	1	heart_rate_avg	70.45	bpm	apple_health_import	2022-09-17 23:00:00+00
6858	1	heart_rate_avg	62.59	bpm	apple_health_import	2022-09-18 23:00:00+00
6859	1	heart_rate_avg	69.53	bpm	apple_health_import	2022-09-19 23:00:00+00
6860	1	heart_rate_avg	80.59	bpm	apple_health_import	2022-09-20 23:00:00+00
6861	1	heart_rate_avg	107.16	bpm	apple_health_import	2022-09-21 23:00:00+00
6862	1	heart_rate_avg	86.64	bpm	apple_health_import	2022-09-22 23:00:00+00
6863	1	heart_rate_avg	59.38	bpm	apple_health_import	2022-09-23 23:00:00+00
6864	1	heart_rate_avg	77.43	bpm	apple_health_import	2022-09-25 23:00:00+00
6865	1	heart_rate_avg	61.87	bpm	apple_health_import	2022-09-26 23:00:00+00
6866	1	heart_rate_avg	79.85	bpm	apple_health_import	2022-09-27 23:00:00+00
6867	1	heart_rate_avg	89.28	bpm	apple_health_import	2022-09-28 23:00:00+00
6868	1	heart_rate_avg	88.81	bpm	apple_health_import	2022-09-29 23:00:00+00
6869	1	heart_rate_avg	75.20	bpm	apple_health_import	2022-10-01 23:00:00+00
6870	1	heart_rate_avg	74.54	bpm	apple_health_import	2022-10-02 23:00:00+00
6871	1	heart_rate_avg	97.33	bpm	apple_health_import	2022-10-03 23:00:00+00
6872	1	heart_rate_avg	72.56	bpm	apple_health_import	2022-10-04 23:00:00+00
6873	1	heart_rate_avg	74.86	bpm	apple_health_import	2022-10-05 23:00:00+00
6874	1	heart_rate_avg	67.15	bpm	apple_health_import	2022-10-06 23:00:00+00
6875	1	heart_rate_avg	51.54	bpm	apple_health_import	2022-10-08 23:00:00+00
6876	1	heart_rate_avg	80.32	bpm	apple_health_import	2022-10-09 23:00:00+00
6877	1	heart_rate_avg	72.70	bpm	apple_health_import	2022-10-10 23:00:00+00
6878	1	heart_rate_avg	53.79	bpm	apple_health_import	2022-10-11 23:00:00+00
6879	1	heart_rate_avg	86.75	bpm	apple_health_import	2022-10-12 23:00:00+00
6880	1	heart_rate_avg	84.12	bpm	apple_health_import	2022-10-13 23:00:00+00
6881	1	heart_rate_avg	76.10	bpm	apple_health_import	2022-10-14 23:00:00+00
6882	1	heart_rate_avg	61.16	bpm	apple_health_import	2022-10-15 23:00:00+00
6883	1	heart_rate_avg	100.70	bpm	apple_health_import	2022-10-16 23:00:00+00
6884	1	heart_rate_avg	62.61	bpm	apple_health_import	2022-10-17 23:00:00+00
6885	1	heart_rate_avg	87.47	bpm	apple_health_import	2022-10-18 23:00:00+00
6886	1	heart_rate_avg	63.82	bpm	apple_health_import	2022-10-19 23:00:00+00
6887	1	heart_rate_avg	69.92	bpm	apple_health_import	2022-10-20 23:00:00+00
6888	1	heart_rate_avg	76.04	bpm	apple_health_import	2022-10-28 23:00:00+00
6889	1	heart_rate_avg	57.94	bpm	apple_health_import	2022-10-29 23:00:00+00
6890	1	heart_rate_avg	70.73	bpm	apple_health_import	2022-11-02 00:00:00+00
6891	1	heart_rate_avg	76.46	bpm	apple_health_import	2022-11-03 00:00:00+00
6892	1	heart_rate_avg	70.32	bpm	apple_health_import	2022-11-04 00:00:00+00
6893	1	heart_rate_avg	54.70	bpm	apple_health_import	2022-11-05 00:00:00+00
6894	1	heart_rate_avg	72.04	bpm	apple_health_import	2022-11-06 00:00:00+00
6895	1	heart_rate_avg	86.26	bpm	apple_health_import	2022-11-07 00:00:00+00
6896	1	heart_rate_avg	74.89	bpm	apple_health_import	2022-11-08 00:00:00+00
6897	1	heart_rate_avg	76.30	bpm	apple_health_import	2022-11-09 00:00:00+00
6898	1	heart_rate_avg	73.45	bpm	apple_health_import	2022-11-10 00:00:00+00
6899	1	heart_rate_avg	99.40	bpm	apple_health_import	2022-11-14 00:00:00+00
6900	1	heart_rate_avg	79.11	bpm	apple_health_import	2022-11-15 00:00:00+00
6901	1	heart_rate_avg	87.03	bpm	apple_health_import	2022-11-16 00:00:00+00
6902	1	heart_rate_avg	70.09	bpm	apple_health_import	2022-11-17 00:00:00+00
6903	1	heart_rate_avg	88.22	bpm	apple_health_import	2022-11-18 00:00:00+00
6904	1	heart_rate_avg	60.89	bpm	apple_health_import	2022-11-19 00:00:00+00
6905	1	heart_rate_avg	76.19	bpm	apple_health_import	2022-11-20 00:00:00+00
6906	1	heart_rate_avg	84.04	bpm	apple_health_import	2022-11-21 00:00:00+00
6907	1	heart_rate_avg	78.31	bpm	apple_health_import	2022-11-22 00:00:00+00
6908	1	heart_rate_avg	81.94	bpm	apple_health_import	2022-11-23 00:00:00+00
6909	1	heart_rate_avg	87.99	bpm	apple_health_import	2022-11-24 00:00:00+00
6910	1	heart_rate_avg	89.55	bpm	apple_health_import	2022-11-25 00:00:00+00
6911	1	heart_rate_avg	98.41	bpm	apple_health_import	2022-11-26 00:00:00+00
6912	1	heart_rate_avg	68.65	bpm	apple_health_import	2022-11-27 00:00:00+00
6913	1	heart_rate_avg	84.72	bpm	apple_health_import	2022-11-28 00:00:00+00
6914	1	heart_rate_avg	67.60	bpm	apple_health_import	2022-11-29 00:00:00+00
6915	1	heart_rate_avg	94.01	bpm	apple_health_import	2022-11-30 00:00:00+00
6916	1	heart_rate_avg	75.44	bpm	apple_health_import	2022-12-01 00:00:00+00
6917	1	heart_rate_avg	99.98	bpm	apple_health_import	2022-12-02 00:00:00+00
6918	1	heart_rate_avg	64.35	bpm	apple_health_import	2022-12-03 00:00:00+00
6919	1	heart_rate_avg	76.21	bpm	apple_health_import	2022-12-05 00:00:00+00
6920	1	heart_rate_avg	92.59	bpm	apple_health_import	2022-12-06 00:00:00+00
6921	1	heart_rate_avg	79.85	bpm	apple_health_import	2022-12-07 00:00:00+00
6922	1	heart_rate_avg	79.73	bpm	apple_health_import	2022-12-08 00:00:00+00
6923	1	heart_rate_avg	83.95	bpm	apple_health_import	2022-12-09 00:00:00+00
6924	1	heart_rate_avg	76.83	bpm	apple_health_import	2022-12-11 00:00:00+00
6925	1	heart_rate_avg	77.80	bpm	apple_health_import	2022-12-12 00:00:00+00
6926	1	heart_rate_avg	79.87	bpm	apple_health_import	2022-12-13 00:00:00+00
6927	1	heart_rate_avg	70.23	bpm	apple_health_import	2022-12-14 00:00:00+00
6928	1	heart_rate_avg	84.78	bpm	apple_health_import	2022-12-15 00:00:00+00
6929	1	heart_rate_avg	61.77	bpm	apple_health_import	2022-12-16 00:00:00+00
6930	1	heart_rate_avg	63.71	bpm	apple_health_import	2022-12-19 00:00:00+00
6931	1	heart_rate_avg	71.30	bpm	apple_health_import	2022-12-20 00:00:00+00
6932	1	heart_rate_avg	79.86	bpm	apple_health_import	2022-12-21 00:00:00+00
6933	1	heart_rate_avg	68.22	bpm	apple_health_import	2022-12-22 00:00:00+00
6934	1	heart_rate_avg	61.13	bpm	apple_health_import	2022-12-23 00:00:00+00
6935	1	heart_rate_avg	67.51	bpm	apple_health_import	2022-12-24 00:00:00+00
6936	1	heart_rate_avg	66.96	bpm	apple_health_import	2022-12-25 00:00:00+00
6937	1	heart_rate_avg	61.13	bpm	apple_health_import	2022-12-26 00:00:00+00
6938	1	heart_rate_avg	105.09	bpm	apple_health_import	2022-12-27 00:00:00+00
6939	1	heart_rate_avg	79.77	bpm	apple_health_import	2022-12-28 00:00:00+00
6940	1	heart_rate_avg	75.06	bpm	apple_health_import	2022-12-29 00:00:00+00
6941	1	heart_rate_avg	71.27	bpm	apple_health_import	2022-12-30 00:00:00+00
6942	1	heart_rate_avg	100.61	bpm	apple_health_import	2022-12-31 00:00:00+00
6943	1	heart_rate_avg	88.92	bpm	apple_health_import	2023-01-01 00:00:00+00
6944	1	heart_rate_avg	73.93	bpm	apple_health_import	2023-01-02 00:00:00+00
6945	1	heart_rate_avg	85.26	bpm	apple_health_import	2023-01-03 00:00:00+00
6946	1	heart_rate_avg	77.51	bpm	apple_health_import	2023-01-04 00:00:00+00
6947	1	heart_rate_avg	63.32	bpm	apple_health_import	2023-01-05 00:00:00+00
6948	1	heart_rate_avg	75.49	bpm	apple_health_import	2023-01-06 00:00:00+00
6949	1	heart_rate_avg	63.15	bpm	apple_health_import	2023-01-07 00:00:00+00
6950	1	heart_rate_avg	75.10	bpm	apple_health_import	2023-01-08 00:00:00+00
6951	1	heart_rate_avg	79.08	bpm	apple_health_import	2023-01-09 00:00:00+00
6952	1	heart_rate_avg	102.38	bpm	apple_health_import	2023-01-10 00:00:00+00
6953	1	heart_rate_avg	81.87	bpm	apple_health_import	2023-01-11 00:00:00+00
6954	1	heart_rate_avg	73.14	bpm	apple_health_import	2023-01-12 00:00:00+00
6955	1	heart_rate_avg	92.31	bpm	apple_health_import	2023-01-13 00:00:00+00
6956	1	heart_rate_avg	67.63	bpm	apple_health_import	2023-01-14 00:00:00+00
6957	1	heart_rate_avg	87.17	bpm	apple_health_import	2023-01-17 00:00:00+00
6958	1	heart_rate_avg	78.59	bpm	apple_health_import	2023-01-18 00:00:00+00
6959	1	heart_rate_avg	83.22	bpm	apple_health_import	2023-01-19 00:00:00+00
6960	1	heart_rate_avg	60.32	bpm	apple_health_import	2023-01-20 00:00:00+00
6961	1	heart_rate_avg	86.53	bpm	apple_health_import	2023-01-21 00:00:00+00
6962	1	heart_rate_avg	67.53	bpm	apple_health_import	2023-01-22 00:00:00+00
6963	1	heart_rate_avg	71.55	bpm	apple_health_import	2023-01-23 00:00:00+00
6964	1	heart_rate_avg	63.34	bpm	apple_health_import	2023-01-24 00:00:00+00
6965	1	heart_rate_avg	62.95	bpm	apple_health_import	2023-01-25 00:00:00+00
6966	1	heart_rate_avg	66.74	bpm	apple_health_import	2023-01-26 00:00:00+00
6967	1	heart_rate_avg	68.21	bpm	apple_health_import	2023-01-27 00:00:00+00
6968	1	heart_rate_avg	55.46	bpm	apple_health_import	2023-01-28 00:00:00+00
6969	1	heart_rate_avg	83.64	bpm	apple_health_import	2023-01-29 00:00:00+00
6970	1	heart_rate_avg	77.56	bpm	apple_health_import	2023-01-30 00:00:00+00
6971	1	heart_rate_avg	76.01	bpm	apple_health_import	2023-01-31 00:00:00+00
6972	1	heart_rate_avg	79.29	bpm	apple_health_import	2023-02-01 00:00:00+00
6973	1	heart_rate_avg	66.45	bpm	apple_health_import	2023-02-02 00:00:00+00
6974	1	heart_rate_avg	86.18	bpm	apple_health_import	2023-02-03 00:00:00+00
6975	1	heart_rate_avg	81.53	bpm	apple_health_import	2023-02-04 00:00:00+00
6976	1	heart_rate_avg	65.89	bpm	apple_health_import	2023-02-05 00:00:00+00
6977	1	heart_rate_avg	71.95	bpm	apple_health_import	2023-02-06 00:00:00+00
6978	1	heart_rate_avg	79.21	bpm	apple_health_import	2023-02-07 00:00:00+00
6979	1	heart_rate_avg	77.39	bpm	apple_health_import	2023-02-08 00:00:00+00
6980	1	heart_rate_avg	80.99	bpm	apple_health_import	2023-02-09 00:00:00+00
6981	1	heart_rate_avg	69.49	bpm	apple_health_import	2023-02-10 00:00:00+00
6982	1	heart_rate_avg	66.34	bpm	apple_health_import	2023-02-11 00:00:00+00
6983	1	heart_rate_avg	70.27	bpm	apple_health_import	2023-02-12 00:00:00+00
6984	1	heart_rate_avg	79.22	bpm	apple_health_import	2023-02-13 00:00:00+00
6985	1	heart_rate_avg	81.49	bpm	apple_health_import	2023-02-14 00:00:00+00
6986	1	heart_rate_avg	73.85	bpm	apple_health_import	2023-02-15 00:00:00+00
6987	1	heart_rate_avg	81.54	bpm	apple_health_import	2023-02-16 00:00:00+00
6988	1	heart_rate_avg	73.96	bpm	apple_health_import	2023-02-17 00:00:00+00
6989	1	heart_rate_avg	66.16	bpm	apple_health_import	2023-02-18 00:00:00+00
6990	1	heart_rate_avg	58.82	bpm	apple_health_import	2023-02-19 00:00:00+00
6991	1	heart_rate_avg	84.38	bpm	apple_health_import	2023-02-20 00:00:00+00
6992	1	heart_rate_avg	73.72	bpm	apple_health_import	2023-02-21 00:00:00+00
6993	1	heart_rate_avg	78.64	bpm	apple_health_import	2023-02-22 00:00:00+00
6994	1	heart_rate_avg	64.62	bpm	apple_health_import	2023-02-23 00:00:00+00
6995	1	heart_rate_avg	67.60	bpm	apple_health_import	2023-02-24 00:00:00+00
6996	1	heart_rate_avg	62.82	bpm	apple_health_import	2023-02-25 00:00:00+00
6997	1	heart_rate_avg	59.68	bpm	apple_health_import	2023-02-26 00:00:00+00
6998	1	heart_rate_avg	77.32	bpm	apple_health_import	2023-02-27 00:00:00+00
6999	1	heart_rate_avg	64.18	bpm	apple_health_import	2023-02-28 00:00:00+00
7000	1	heart_rate_avg	70.43	bpm	apple_health_import	2023-03-01 00:00:00+00
7001	1	heart_rate_avg	62.09	bpm	apple_health_import	2023-03-02 00:00:00+00
7002	1	heart_rate_avg	73.04	bpm	apple_health_import	2023-03-03 00:00:00+00
7003	1	heart_rate_avg	66.65	bpm	apple_health_import	2023-03-04 00:00:00+00
7004	1	heart_rate_avg	64.23	bpm	apple_health_import	2023-03-05 00:00:00+00
7005	1	heart_rate_avg	79.53	bpm	apple_health_import	2023-03-06 00:00:00+00
7006	1	heart_rate_avg	67.30	bpm	apple_health_import	2023-03-07 00:00:00+00
7007	1	heart_rate_avg	89.89	bpm	apple_health_import	2023-03-08 00:00:00+00
7008	1	heart_rate_avg	66.20	bpm	apple_health_import	2023-03-09 00:00:00+00
7009	1	heart_rate_avg	89.20	bpm	apple_health_import	2023-03-10 00:00:00+00
7010	1	heart_rate_avg	56.86	bpm	apple_health_import	2023-03-11 00:00:00+00
7011	1	heart_rate_avg	94.52	bpm	apple_health_import	2023-03-12 00:00:00+00
7012	1	heart_rate_avg	60.60	bpm	apple_health_import	2023-03-13 00:00:00+00
7013	1	heart_rate_avg	90.73	bpm	apple_health_import	2023-03-15 00:00:00+00
7014	1	heart_rate_avg	63.15	bpm	apple_health_import	2023-03-16 00:00:00+00
7015	1	heart_rate_avg	65.34	bpm	apple_health_import	2023-03-17 00:00:00+00
7016	1	heart_rate_avg	57.19	bpm	apple_health_import	2023-03-18 00:00:00+00
7017	1	heart_rate_avg	69.71	bpm	apple_health_import	2023-03-19 00:00:00+00
7018	1	heart_rate_avg	80.02	bpm	apple_health_import	2023-03-20 00:00:00+00
7019	1	heart_rate_avg	71.85	bpm	apple_health_import	2023-03-21 00:00:00+00
7020	1	heart_rate_avg	65.57	bpm	apple_health_import	2023-03-22 00:00:00+00
7021	1	heart_rate_avg	83.97	bpm	apple_health_import	2023-03-23 00:00:00+00
7022	1	heart_rate_avg	60.88	bpm	apple_health_import	2023-03-25 00:00:00+00
7023	1	heart_rate_avg	66.34	bpm	apple_health_import	2023-03-26 00:00:00+00
7024	1	heart_rate_avg	88.48	bpm	apple_health_import	2023-03-26 23:00:00+00
7025	1	heart_rate_avg	76.45	bpm	apple_health_import	2023-03-27 23:00:00+00
7026	1	heart_rate_avg	69.19	bpm	apple_health_import	2023-03-28 23:00:00+00
7027	1	heart_rate_avg	81.64	bpm	apple_health_import	2023-03-29 23:00:00+00
7028	1	heart_rate_avg	106.61	bpm	apple_health_import	2023-04-02 23:00:00+00
7029	1	heart_rate_avg	72.90	bpm	apple_health_import	2023-04-03 23:00:00+00
7030	1	heart_rate_avg	113.39	bpm	apple_health_import	2023-04-04 23:00:00+00
7031	1	heart_rate_avg	73.96	bpm	apple_health_import	2023-04-05 23:00:00+00
7032	1	heart_rate_avg	75.21	bpm	apple_health_import	2023-04-06 23:00:00+00
7033	1	heart_rate_avg	67.95	bpm	apple_health_import	2023-04-07 23:00:00+00
7034	1	heart_rate_avg	81.44	bpm	apple_health_import	2023-06-04 23:00:00+00
7035	1	heart_rate_avg	70.73	bpm	apple_health_import	2023-06-05 23:00:00+00
7036	1	heart_rate_avg	75.07	bpm	apple_health_import	2023-06-06 23:00:00+00
7037	1	heart_rate_avg	69.34	bpm	apple_health_import	2023-06-07 23:00:00+00
7038	1	heart_rate_avg	68.84	bpm	apple_health_import	2023-06-08 23:00:00+00
7039	1	heart_rate_avg	64.63	bpm	apple_health_import	2023-06-09 23:00:00+00
7040	1	heart_rate_avg	66.52	bpm	apple_health_import	2023-06-10 23:00:00+00
7041	1	heart_rate_avg	70.37	bpm	apple_health_import	2023-06-11 23:00:00+00
7042	1	heart_rate_avg	53.87	bpm	apple_health_import	2023-06-12 23:00:00+00
7043	1	heart_rate_avg	70.31	bpm	apple_health_import	2023-06-15 23:00:00+00
7044	1	heart_rate_avg	86.90	bpm	apple_health_import	2023-06-16 23:00:00+00
7045	1	heart_rate_avg	66.14	bpm	apple_health_import	2023-06-17 23:00:00+00
7046	1	heart_rate_avg	64.03	bpm	apple_health_import	2023-06-18 23:00:00+00
7047	1	heart_rate_avg	88.52	bpm	apple_health_import	2023-06-19 23:00:00+00
7048	1	heart_rate_avg	85.23	bpm	apple_health_import	2023-06-20 23:00:00+00
7049	1	heart_rate_avg	71.27	bpm	apple_health_import	2023-06-21 23:00:00+00
7050	1	heart_rate_avg	70.45	bpm	apple_health_import	2023-06-22 23:00:00+00
7051	1	heart_rate_avg	82.68	bpm	apple_health_import	2023-06-23 23:00:00+00
7052	1	heart_rate_avg	65.49	bpm	apple_health_import	2023-06-24 23:00:00+00
7053	1	heart_rate_avg	71.95	bpm	apple_health_import	2023-06-25 23:00:00+00
7054	1	heart_rate_avg	93.16	bpm	apple_health_import	2023-06-26 23:00:00+00
7055	1	heart_rate_avg	78.28	bpm	apple_health_import	2023-06-27 23:00:00+00
7056	1	heart_rate_avg	77.74	bpm	apple_health_import	2023-06-28 23:00:00+00
7057	1	heart_rate_avg	76.02	bpm	apple_health_import	2023-06-29 23:00:00+00
7058	1	heart_rate_avg	85.32	bpm	apple_health_import	2023-06-30 23:00:00+00
7059	1	heart_rate_avg	69.28	bpm	apple_health_import	2023-07-01 23:00:00+00
7060	1	heart_rate_avg	73.79	bpm	apple_health_import	2023-07-02 23:00:00+00
7061	1	heart_rate_avg	81.47	bpm	apple_health_import	2023-07-03 23:00:00+00
7062	1	heart_rate_avg	68.65	bpm	apple_health_import	2023-07-04 23:00:00+00
7063	1	heart_rate_avg	74.61	bpm	apple_health_import	2023-07-08 23:00:00+00
7064	1	heart_rate_avg	77.38	bpm	apple_health_import	2023-07-09 23:00:00+00
7065	1	heart_rate_avg	79.12	bpm	apple_health_import	2023-07-10 23:00:00+00
7066	1	heart_rate_avg	77.99	bpm	apple_health_import	2023-07-11 23:00:00+00
7067	1	heart_rate_avg	93.00	bpm	apple_health_import	2023-07-12 23:00:00+00
7068	1	heart_rate_avg	106.41	bpm	apple_health_import	2023-07-14 23:00:00+00
7069	1	heart_rate_avg	103.03	bpm	apple_health_import	2023-07-15 23:00:00+00
7070	1	heart_rate_avg	97.49	bpm	apple_health_import	2023-07-17 23:00:00+00
7071	1	heart_rate_avg	77.42	bpm	apple_health_import	2023-07-18 23:00:00+00
7072	1	heart_rate_avg	82.52	bpm	apple_health_import	2023-07-19 23:00:00+00
7073	1	heart_rate_avg	74.08	bpm	apple_health_import	2023-07-20 23:00:00+00
7074	1	heart_rate_avg	50.73	bpm	apple_health_import	2023-07-21 23:00:00+00
7075	1	heart_rate_avg	83.75	bpm	apple_health_import	2023-07-24 23:00:00+00
7076	1	heart_rate_avg	64.86	bpm	apple_health_import	2023-07-25 23:00:00+00
7077	1	heart_rate_avg	80.71	bpm	apple_health_import	2023-07-26 23:00:00+00
7078	1	heart_rate_avg	75.35	bpm	apple_health_import	2023-07-27 23:00:00+00
7079	1	heart_rate_avg	51.46	bpm	apple_health_import	2023-07-28 23:00:00+00
7080	1	heart_rate_avg	78.14	bpm	apple_health_import	2023-07-30 23:00:00+00
7081	1	heart_rate_avg	60.49	bpm	apple_health_import	2023-07-31 23:00:00+00
7082	1	heart_rate_avg	77.77	bpm	apple_health_import	2023-08-01 23:00:00+00
7083	1	heart_rate_avg	50.58	bpm	apple_health_import	2023-08-02 23:00:00+00
7084	1	heart_rate_avg	58.93	bpm	apple_health_import	2023-08-04 23:00:00+00
7085	1	heart_rate_avg	66.87	bpm	apple_health_import	2023-08-05 23:00:00+00
7086	1	heart_rate_avg	73.66	bpm	apple_health_import	2023-08-06 23:00:00+00
7087	1	heart_rate_avg	76.22	bpm	apple_health_import	2023-08-07 23:00:00+00
7088	1	heart_rate_avg	77.41	bpm	apple_health_import	2023-08-08 23:00:00+00
7089	1	heart_rate_avg	89.68	bpm	apple_health_import	2023-08-09 23:00:00+00
7090	1	heart_rate_avg	84.59	bpm	apple_health_import	2023-08-10 23:00:00+00
7091	1	heart_rate_avg	89.94	bpm	apple_health_import	2023-08-11 23:00:00+00
7092	1	heart_rate_avg	114.06	bpm	apple_health_import	2023-08-13 23:00:00+00
7093	1	heart_rate_avg	87.88	bpm	apple_health_import	2023-08-14 23:00:00+00
7094	1	heart_rate_avg	67.93	bpm	apple_health_import	2023-08-15 23:00:00+00
7095	1	heart_rate_avg	70.54	bpm	apple_health_import	2023-08-16 23:00:00+00
7096	1	heart_rate_avg	76.18	bpm	apple_health_import	2023-08-17 23:00:00+00
7097	1	heart_rate_avg	70.40	bpm	apple_health_import	2023-08-18 23:00:00+00
7098	1	heart_rate_avg	58.74	bpm	apple_health_import	2023-08-19 23:00:00+00
7099	1	heart_rate_avg	79.69	bpm	apple_health_import	2023-08-20 23:00:00+00
7100	1	heart_rate_avg	74.38	bpm	apple_health_import	2023-08-21 23:00:00+00
7101	1	heart_rate_avg	79.19	bpm	apple_health_import	2023-08-22 23:00:00+00
7102	1	heart_rate_avg	63.59	bpm	apple_health_import	2023-08-23 23:00:00+00
7103	1	heart_rate_avg	65.63	bpm	apple_health_import	2023-08-24 23:00:00+00
7104	1	heart_rate_avg	61.79	bpm	apple_health_import	2023-08-25 23:00:00+00
7105	1	heart_rate_avg	75.64	bpm	apple_health_import	2023-08-26 23:00:00+00
7106	1	heart_rate_avg	84.48	bpm	apple_health_import	2023-08-27 23:00:00+00
7107	1	heart_rate_avg	63.64	bpm	apple_health_import	2023-08-28 23:00:00+00
7108	1	heart_rate_avg	64.22	bpm	apple_health_import	2023-08-29 23:00:00+00
7109	1	heart_rate_avg	69.81	bpm	apple_health_import	2023-08-30 23:00:00+00
7110	1	heart_rate_avg	49.95	bpm	apple_health_import	2023-08-31 23:00:00+00
7111	1	heart_rate_avg	82.27	bpm	apple_health_import	2023-09-01 23:00:00+00
7112	1	heart_rate_avg	56.72	bpm	apple_health_import	2023-09-02 23:00:00+00
7113	1	heart_rate_avg	94.30	bpm	apple_health_import	2023-09-03 23:00:00+00
7114	1	heart_rate_avg	60.90	bpm	apple_health_import	2023-09-04 23:00:00+00
7115	1	heart_rate_avg	75.42	bpm	apple_health_import	2023-09-05 23:00:00+00
7116	1	heart_rate_avg	82.19	bpm	apple_health_import	2023-09-06 23:00:00+00
7117	1	heart_rate_avg	73.62	bpm	apple_health_import	2023-09-07 23:00:00+00
7118	1	heart_rate_avg	58.21	bpm	apple_health_import	2023-09-08 23:00:00+00
7119	1	heart_rate_avg	90.76	bpm	apple_health_import	2023-09-10 23:00:00+00
7120	1	heart_rate_avg	59.72	bpm	apple_health_import	2023-09-11 23:00:00+00
7121	1	heart_rate_avg	66.88	bpm	apple_health_import	2023-09-12 23:00:00+00
7122	1	heart_rate_avg	62.57	bpm	apple_health_import	2023-09-13 23:00:00+00
7123	1	heart_rate_avg	99.81	bpm	apple_health_import	2023-09-17 23:00:00+00
7124	1	heart_rate_avg	65.12	bpm	apple_health_import	2023-09-18 23:00:00+00
7125	1	heart_rate_avg	68.66	bpm	apple_health_import	2023-09-19 23:00:00+00
7126	1	heart_rate_avg	58.92	bpm	apple_health_import	2023-09-20 23:00:00+00
7127	1	heart_rate_avg	53.54	bpm	apple_health_import	2023-09-21 23:00:00+00
7128	1	heart_rate_avg	95.49	bpm	apple_health_import	2023-09-22 23:00:00+00
7129	1	heart_rate_avg	60.84	bpm	apple_health_import	2023-09-23 23:00:00+00
7130	1	heart_rate_avg	66.33	bpm	apple_health_import	2023-09-24 23:00:00+00
7131	1	heart_rate_avg	61.93	bpm	apple_health_import	2023-09-25 23:00:00+00
7132	1	heart_rate_avg	75.16	bpm	apple_health_import	2023-09-26 23:00:00+00
7133	1	heart_rate_avg	61.89	bpm	apple_health_import	2023-09-27 23:00:00+00
7134	1	heart_rate_avg	62.72	bpm	apple_health_import	2023-09-28 23:00:00+00
7135	1	heart_rate_avg	72.61	bpm	apple_health_import	2023-09-29 23:00:00+00
7136	1	heart_rate_avg	75.34	bpm	apple_health_import	2023-09-30 23:00:00+00
7137	1	heart_rate_avg	72.19	bpm	apple_health_import	2023-10-01 23:00:00+00
7138	1	heart_rate_avg	63.02	bpm	apple_health_import	2023-10-02 23:00:00+00
7139	1	heart_rate_avg	65.58	bpm	apple_health_import	2023-10-04 23:00:00+00
7140	1	heart_rate_avg	111.98	bpm	apple_health_import	2023-10-08 23:00:00+00
7141	1	heart_rate_avg	54.55	bpm	apple_health_import	2023-10-09 23:00:00+00
7142	1	heart_rate_avg	89.13	bpm	apple_health_import	2023-10-10 23:00:00+00
7143	1	heart_rate_avg	72.23	bpm	apple_health_import	2023-10-11 23:00:00+00
7144	1	heart_rate_avg	49.51	bpm	apple_health_import	2023-10-12 23:00:00+00
7145	1	heart_rate_avg	60.35	bpm	apple_health_import	2023-10-13 23:00:00+00
7146	1	heart_rate_avg	61.72	bpm	apple_health_import	2023-10-14 23:00:00+00
7147	1	heart_rate_avg	58.44	bpm	apple_health_import	2023-10-15 23:00:00+00
7148	1	heart_rate_avg	64.83	bpm	apple_health_import	2023-10-16 23:00:00+00
7149	1	heart_rate_avg	81.51	bpm	apple_health_import	2023-10-17 23:00:00+00
7150	1	heart_rate_avg	82.63	bpm	apple_health_import	2023-10-21 23:00:00+00
7151	1	heart_rate_avg	69.57	bpm	apple_health_import	2023-10-22 23:00:00+00
7152	1	heart_rate_avg	68.28	bpm	apple_health_import	2023-10-23 23:00:00+00
7153	1	heart_rate_avg	68.35	bpm	apple_health_import	2023-10-24 23:00:00+00
7154	1	heart_rate_avg	80.05	bpm	apple_health_import	2023-10-25 23:00:00+00
7155	1	heart_rate_avg	80.48	bpm	apple_health_import	2023-10-31 00:00:00+00
7156	1	heart_rate_avg	74.25	bpm	apple_health_import	2023-11-01 00:00:00+00
7157	1	heart_rate_avg	84.47	bpm	apple_health_import	2023-11-02 00:00:00+00
7158	1	heart_rate_avg	79.97	bpm	apple_health_import	2023-11-03 00:00:00+00
7159	1	heart_rate_avg	83.35	bpm	apple_health_import	2023-11-04 00:00:00+00
7160	1	heart_rate_avg	64.88	bpm	apple_health_import	2023-11-05 00:00:00+00
7161	1	heart_rate_avg	68.72	bpm	apple_health_import	2023-11-06 00:00:00+00
7162	1	heart_rate_avg	75.73	bpm	apple_health_import	2023-11-07 00:00:00+00
7163	1	heart_rate_avg	60.74	bpm	apple_health_import	2023-11-08 00:00:00+00
7164	1	heart_rate_avg	52.18	bpm	apple_health_import	2023-11-09 00:00:00+00
7165	1	heart_rate_avg	51.50	bpm	apple_health_import	2023-11-10 00:00:00+00
7166	1	heart_rate_avg	56.69	bpm	apple_health_import	2023-11-11 00:00:00+00
7167	1	heart_rate_avg	103.28	bpm	apple_health_import	2023-11-12 00:00:00+00
7168	1	heart_rate_avg	67.47	bpm	apple_health_import	2023-11-13 00:00:00+00
7169	1	heart_rate_avg	71.98	bpm	apple_health_import	2023-11-16 00:00:00+00
7170	1	heart_rate_avg	64.78	bpm	apple_health_import	2023-11-17 00:00:00+00
7171	1	heart_rate_avg	71.12	bpm	apple_health_import	2023-11-18 00:00:00+00
7172	1	heart_rate_avg	79.01	bpm	apple_health_import	2023-11-19 00:00:00+00
7173	1	heart_rate_avg	63.85	bpm	apple_health_import	2023-11-20 00:00:00+00
7174	1	heart_rate_avg	78.74	bpm	apple_health_import	2023-11-21 00:00:00+00
7175	1	heart_rate_avg	62.36	bpm	apple_health_import	2023-11-22 00:00:00+00
7176	1	heart_rate_avg	65.04	bpm	apple_health_import	2023-11-23 00:00:00+00
7177	1	heart_rate_avg	66.27	bpm	apple_health_import	2023-11-24 00:00:00+00
7178	1	heart_rate_avg	63.79	bpm	apple_health_import	2023-11-25 00:00:00+00
7179	1	heart_rate_avg	71.67	bpm	apple_health_import	2023-11-26 00:00:00+00
7180	1	heart_rate_avg	66.89	bpm	apple_health_import	2023-11-27 00:00:00+00
7181	1	heart_rate_avg	53.96	bpm	apple_health_import	2023-11-28 00:00:00+00
7182	1	heart_rate_avg	77.53	bpm	apple_health_import	2023-11-29 00:00:00+00
7183	1	heart_rate_avg	67.53	bpm	apple_health_import	2023-11-30 00:00:00+00
7184	1	heart_rate_avg	74.75	bpm	apple_health_import	2023-12-01 00:00:00+00
7185	1	heart_rate_avg	64.28	bpm	apple_health_import	2023-12-02 00:00:00+00
7186	1	heart_rate_avg	81.33	bpm	apple_health_import	2023-12-03 00:00:00+00
7187	1	heart_rate_avg	104.24	bpm	apple_health_import	2023-12-04 00:00:00+00
7188	1	heart_rate_avg	108.24	bpm	apple_health_import	2023-12-05 00:00:00+00
7189	1	heart_rate_avg	90.25	bpm	apple_health_import	2023-12-06 00:00:00+00
7190	1	heart_rate_avg	93.54	bpm	apple_health_import	2023-12-07 00:00:00+00
7191	1	heart_rate_avg	61.59	bpm	apple_health_import	2023-12-08 00:00:00+00
7192	1	heart_rate_avg	68.16	bpm	apple_health_import	2023-12-09 00:00:00+00
7193	1	heart_rate_avg	58.76	bpm	apple_health_import	2023-12-10 00:00:00+00
7194	1	heart_rate_avg	92.95	bpm	apple_health_import	2023-12-11 00:00:00+00
7195	1	heart_rate_avg	74.19	bpm	apple_health_import	2023-12-12 00:00:00+00
7196	1	heart_rate_avg	61.28	bpm	apple_health_import	2023-12-13 00:00:00+00
7197	1	heart_rate_avg	92.96	bpm	apple_health_import	2023-12-14 00:00:00+00
7198	1	heart_rate_avg	74.62	bpm	apple_health_import	2023-12-15 00:00:00+00
7199	1	heart_rate_avg	83.29	bpm	apple_health_import	2023-12-16 00:00:00+00
7200	1	heart_rate_avg	73.44	bpm	apple_health_import	2023-12-17 00:00:00+00
7201	1	heart_rate_avg	88.65	bpm	apple_health_import	2023-12-18 00:00:00+00
7202	1	heart_rate_avg	87.82	bpm	apple_health_import	2023-12-19 00:00:00+00
7203	1	heart_rate_avg	70.27	bpm	apple_health_import	2023-12-20 00:00:00+00
7204	1	heart_rate_avg	83.93	bpm	apple_health_import	2023-12-21 00:00:00+00
7205	1	heart_rate_avg	77.19	bpm	apple_health_import	2023-12-22 00:00:00+00
7206	1	heart_rate_avg	75.93	bpm	apple_health_import	2023-12-23 00:00:00+00
7207	1	heart_rate_avg	53.77	bpm	apple_health_import	2023-12-24 00:00:00+00
7208	1	heart_rate_avg	99.04	bpm	apple_health_import	2023-12-25 00:00:00+00
7209	1	heart_rate_avg	90.87	bpm	apple_health_import	2023-12-26 00:00:00+00
7210	1	heart_rate_avg	93.66	bpm	apple_health_import	2023-12-27 00:00:00+00
7211	1	heart_rate_avg	85.45	bpm	apple_health_import	2023-12-28 00:00:00+00
7212	1	heart_rate_avg	73.93	bpm	apple_health_import	2023-12-29 00:00:00+00
7213	1	heart_rate_avg	81.18	bpm	apple_health_import	2023-12-30 00:00:00+00
7214	1	heart_rate_avg	69.64	bpm	apple_health_import	2023-12-31 00:00:00+00
7215	1	heart_rate_avg	63.31	bpm	apple_health_import	2024-01-01 00:00:00+00
7216	1	heart_rate_avg	72.68	bpm	apple_health_import	2024-01-02 00:00:00+00
7217	1	heart_rate_avg	80.00	bpm	apple_health_import	2024-01-03 00:00:00+00
7218	1	heart_rate_avg	53.46	bpm	apple_health_import	2024-01-04 00:00:00+00
7219	1	heart_rate_avg	74.26	bpm	apple_health_import	2024-01-05 00:00:00+00
7220	1	heart_rate_avg	78.53	bpm	apple_health_import	2024-01-06 00:00:00+00
7221	1	heart_rate_avg	62.30	bpm	apple_health_import	2024-01-07 00:00:00+00
7222	1	heart_rate_avg	82.33	bpm	apple_health_import	2024-01-08 00:00:00+00
7223	1	heart_rate_avg	69.38	bpm	apple_health_import	2024-01-09 00:00:00+00
7224	1	heart_rate_avg	57.96	bpm	apple_health_import	2024-01-10 00:00:00+00
7225	1	heart_rate_avg	69.12	bpm	apple_health_import	2024-01-11 00:00:00+00
7226	1	heart_rate_avg	72.89	bpm	apple_health_import	2024-01-12 00:00:00+00
7227	1	heart_rate_avg	61.28	bpm	apple_health_import	2024-01-13 00:00:00+00
7228	1	spo2	97.00	%	apple_health_import	2022-07-19 23:00:00+00
7229	1	spo2	95.50	%	apple_health_import	2022-07-20 23:00:00+00
7230	1	spo2	100.00	%	apple_health_import	2022-07-21 23:00:00+00
7231	1	spo2	94.36	%	apple_health_import	2022-07-22 23:00:00+00
7232	1	spo2	95.83	%	apple_health_import	2022-07-23 23:00:00+00
7233	1	spo2	95.00	%	apple_health_import	2022-07-24 23:00:00+00
7234	1	spo2	97.00	%	apple_health_import	2022-07-25 23:00:00+00
7235	1	spo2	96.00	%	apple_health_import	2022-07-27 23:00:00+00
7236	1	spo2	95.00	%	apple_health_import	2022-07-28 23:00:00+00
7237	1	spo2	94.50	%	apple_health_import	2022-07-29 23:00:00+00
7238	1	spo2	94.88	%	apple_health_import	2022-07-30 23:00:00+00
7239	1	spo2	94.14	%	apple_health_import	2022-07-31 23:00:00+00
7240	1	spo2	97.50	%	apple_health_import	2022-08-01 23:00:00+00
7241	1	spo2	94.71	%	apple_health_import	2022-08-02 23:00:00+00
7242	1	spo2	92.83	%	apple_health_import	2022-08-03 23:00:00+00
7243	1	spo2	92.88	%	apple_health_import	2022-08-04 23:00:00+00
7244	1	spo2	100.00	%	apple_health_import	2022-08-05 23:00:00+00
7245	1	spo2	94.91	%	apple_health_import	2022-08-06 23:00:00+00
7246	1	spo2	94.42	%	apple_health_import	2022-08-07 23:00:00+00
7247	1	spo2	93.15	%	apple_health_import	2022-08-11 23:00:00+00
7248	1	spo2	97.00	%	apple_health_import	2022-08-12 23:00:00+00
7249	1	spo2	96.80	%	apple_health_import	2022-08-13 23:00:00+00
7250	1	spo2	95.83	%	apple_health_import	2022-08-14 23:00:00+00
7251	1	spo2	96.00	%	apple_health_import	2022-08-15 23:00:00+00
7252	1	spo2	95.00	%	apple_health_import	2022-08-18 23:00:00+00
7253	1	spo2	95.86	%	apple_health_import	2022-08-19 23:00:00+00
7254	1	spo2	95.20	%	apple_health_import	2022-08-25 23:00:00+00
7255	1	spo2	95.83	%	apple_health_import	2022-08-26 23:00:00+00
7256	1	spo2	97.29	%	apple_health_import	2022-08-29 23:00:00+00
7257	1	spo2	95.80	%	apple_health_import	2022-08-30 23:00:00+00
7258	1	spo2	94.42	%	apple_health_import	2022-09-05 23:00:00+00
7259	1	spo2	94.60	%	apple_health_import	2022-09-06 23:00:00+00
7260	1	spo2	95.00	%	apple_health_import	2022-09-09 23:00:00+00
7261	1	spo2	94.36	%	apple_health_import	2022-09-10 23:00:00+00
7262	1	spo2	96.00	%	apple_health_import	2022-09-11 23:00:00+00
7263	1	spo2	94.75	%	apple_health_import	2022-09-12 23:00:00+00
7264	1	spo2	95.40	%	apple_health_import	2022-09-13 23:00:00+00
7265	1	spo2	98.14	%	apple_health_import	2022-09-17 23:00:00+00
7266	1	spo2	95.00	%	apple_health_import	2022-09-18 23:00:00+00
7267	1	spo2	98.17	%	apple_health_import	2022-09-19 23:00:00+00
7268	1	spo2	99.00	%	apple_health_import	2022-09-20 23:00:00+00
7269	1	spo2	97.40	%	apple_health_import	2022-09-22 23:00:00+00
7270	1	spo2	95.75	%	apple_health_import	2022-09-23 23:00:00+00
7271	1	spo2	94.00	%	apple_health_import	2022-09-25 23:00:00+00
7272	1	spo2	98.00	%	apple_health_import	2022-09-26 23:00:00+00
7273	1	spo2	97.50	%	apple_health_import	2022-09-28 23:00:00+00
7274	1	spo2	99.00	%	apple_health_import	2022-09-29 23:00:00+00
7275	1	spo2	96.10	%	apple_health_import	2022-10-01 23:00:00+00
7276	1	spo2	96.00	%	apple_health_import	2022-10-02 23:00:00+00
7277	1	spo2	98.00	%	apple_health_import	2022-10-03 23:00:00+00
7278	1	spo2	96.09	%	apple_health_import	2022-10-04 23:00:00+00
7279	1	spo2	95.57	%	apple_health_import	2022-10-05 23:00:00+00
7280	1	spo2	97.40	%	apple_health_import	2022-10-06 23:00:00+00
7281	1	spo2	96.12	%	apple_health_import	2022-10-08 23:00:00+00
7282	1	spo2	96.50	%	apple_health_import	2022-10-09 23:00:00+00
7283	1	spo2	97.83	%	apple_health_import	2022-10-10 23:00:00+00
7284	1	spo2	95.67	%	apple_health_import	2022-10-11 23:00:00+00
7285	1	spo2	95.60	%	apple_health_import	2022-10-12 23:00:00+00
7286	1	spo2	95.00	%	apple_health_import	2022-10-13 23:00:00+00
7287	1	spo2	95.90	%	apple_health_import	2022-10-15 23:00:00+00
7288	1	spo2	96.00	%	apple_health_import	2022-10-16 23:00:00+00
7289	1	spo2	96.43	%	apple_health_import	2022-10-17 23:00:00+00
7290	1	spo2	95.00	%	apple_health_import	2022-10-18 23:00:00+00
7291	1	spo2	97.00	%	apple_health_import	2022-10-19 23:00:00+00
7292	1	spo2	97.73	%	apple_health_import	2022-10-20 23:00:00+00
7293	1	spo2	93.44	%	apple_health_import	2022-10-28 23:00:00+00
7294	1	spo2	97.43	%	apple_health_import	2022-10-29 23:00:00+00
7295	1	spo2	97.53	%	apple_health_import	2022-11-02 00:00:00+00
7296	1	spo2	97.63	%	apple_health_import	2022-11-03 00:00:00+00
7297	1	spo2	97.80	%	apple_health_import	2022-11-04 00:00:00+00
7298	1	spo2	95.73	%	apple_health_import	2022-11-05 00:00:00+00
7299	1	spo2	97.91	%	apple_health_import	2022-11-07 00:00:00+00
7300	1	spo2	97.50	%	apple_health_import	2022-11-08 00:00:00+00
7301	1	spo2	96.50	%	apple_health_import	2022-11-09 00:00:00+00
7302	1	spo2	95.25	%	apple_health_import	2022-11-10 00:00:00+00
7303	1	spo2	97.00	%	apple_health_import	2022-11-14 00:00:00+00
7304	1	spo2	96.25	%	apple_health_import	2022-11-15 00:00:00+00
7305	1	spo2	96.75	%	apple_health_import	2022-11-16 00:00:00+00
7306	1	spo2	96.91	%	apple_health_import	2022-11-17 00:00:00+00
7307	1	spo2	97.33	%	apple_health_import	2022-11-18 00:00:00+00
7308	1	spo2	96.72	%	apple_health_import	2022-11-19 00:00:00+00
7309	1	spo2	97.80	%	apple_health_import	2022-11-20 00:00:00+00
7310	1	spo2	96.75	%	apple_health_import	2022-11-21 00:00:00+00
7311	1	spo2	97.82	%	apple_health_import	2022-11-22 00:00:00+00
7312	1	spo2	97.07	%	apple_health_import	2022-11-23 00:00:00+00
7313	1	spo2	98.80	%	apple_health_import	2022-11-24 00:00:00+00
7314	1	spo2	97.86	%	apple_health_import	2022-11-25 00:00:00+00
7315	1	spo2	98.14	%	apple_health_import	2022-11-27 00:00:00+00
7316	1	spo2	98.08	%	apple_health_import	2022-11-28 00:00:00+00
7317	1	spo2	97.33	%	apple_health_import	2022-11-29 00:00:00+00
7318	1	spo2	99.33	%	apple_health_import	2022-11-30 00:00:00+00
7319	1	spo2	97.81	%	apple_health_import	2022-12-01 00:00:00+00
7320	1	spo2	99.00	%	apple_health_import	2022-12-02 00:00:00+00
7321	1	spo2	97.36	%	apple_health_import	2022-12-03 00:00:00+00
7322	1	spo2	100.00	%	apple_health_import	2022-12-05 00:00:00+00
7323	1	spo2	99.33	%	apple_health_import	2022-12-06 00:00:00+00
7324	1	spo2	97.58	%	apple_health_import	2022-12-07 00:00:00+00
7325	1	spo2	95.75	%	apple_health_import	2022-12-08 00:00:00+00
7326	1	spo2	98.27	%	apple_health_import	2022-12-09 00:00:00+00
7327	1	spo2	98.38	%	apple_health_import	2022-12-11 00:00:00+00
7328	1	spo2	97.41	%	apple_health_import	2022-12-12 00:00:00+00
7329	1	spo2	98.00	%	apple_health_import	2022-12-13 00:00:00+00
7330	1	spo2	96.63	%	apple_health_import	2022-12-14 00:00:00+00
7331	1	spo2	97.67	%	apple_health_import	2022-12-15 00:00:00+00
7332	1	spo2	97.25	%	apple_health_import	2022-12-16 00:00:00+00
7333	1	spo2	98.56	%	apple_health_import	2022-12-19 00:00:00+00
7334	1	spo2	99.50	%	apple_health_import	2022-12-20 00:00:00+00
7335	1	spo2	98.62	%	apple_health_import	2022-12-21 00:00:00+00
7336	1	spo2	97.43	%	apple_health_import	2022-12-22 00:00:00+00
7337	1	spo2	97.36	%	apple_health_import	2022-12-23 00:00:00+00
7338	1	spo2	97.94	%	apple_health_import	2022-12-24 00:00:00+00
7339	1	spo2	97.17	%	apple_health_import	2022-12-25 00:00:00+00
7340	1	spo2	97.85	%	apple_health_import	2022-12-26 00:00:00+00
7341	1	spo2	97.33	%	apple_health_import	2022-12-28 00:00:00+00
7342	1	spo2	97.43	%	apple_health_import	2022-12-29 00:00:00+00
7343	1	spo2	97.42	%	apple_health_import	2022-12-30 00:00:00+00
7344	1	spo2	99.00	%	apple_health_import	2022-12-31 00:00:00+00
7345	1	spo2	95.00	%	apple_health_import	2023-01-01 00:00:00+00
7346	1	spo2	99.00	%	apple_health_import	2023-01-02 00:00:00+00
7347	1	spo2	98.42	%	apple_health_import	2023-01-03 00:00:00+00
7348	1	spo2	98.67	%	apple_health_import	2023-01-04 00:00:00+00
7349	1	spo2	97.45	%	apple_health_import	2023-01-05 00:00:00+00
7350	1	spo2	98.06	%	apple_health_import	2023-01-06 00:00:00+00
7351	1	spo2	97.74	%	apple_health_import	2023-01-07 00:00:00+00
7352	1	spo2	99.00	%	apple_health_import	2023-01-08 00:00:00+00
7353	1	spo2	97.86	%	apple_health_import	2023-01-09 00:00:00+00
7354	1	spo2	96.00	%	apple_health_import	2023-01-10 00:00:00+00
7355	1	spo2	97.25	%	apple_health_import	2023-01-11 00:00:00+00
7356	1	spo2	97.30	%	apple_health_import	2023-01-12 00:00:00+00
7357	1	spo2	98.00	%	apple_health_import	2023-01-13 00:00:00+00
7358	1	spo2	98.33	%	apple_health_import	2023-01-14 00:00:00+00
7359	1	spo2	97.21	%	apple_health_import	2023-01-17 00:00:00+00
7360	1	spo2	96.60	%	apple_health_import	2023-01-18 00:00:00+00
7361	1	spo2	97.09	%	apple_health_import	2023-01-19 00:00:00+00
7362	1	spo2	97.50	%	apple_health_import	2023-01-20 00:00:00+00
7363	1	spo2	99.15	%	apple_health_import	2023-01-21 00:00:00+00
7364	1	spo2	99.00	%	apple_health_import	2023-01-22 00:00:00+00
7365	1	spo2	98.00	%	apple_health_import	2023-01-23 00:00:00+00
7366	1	spo2	98.76	%	apple_health_import	2023-01-24 00:00:00+00
7367	1	spo2	97.14	%	apple_health_import	2023-01-25 00:00:00+00
7368	1	spo2	97.91	%	apple_health_import	2023-01-26 00:00:00+00
7369	1	spo2	97.94	%	apple_health_import	2023-01-27 00:00:00+00
7370	1	spo2	98.50	%	apple_health_import	2023-01-28 00:00:00+00
7371	1	spo2	98.53	%	apple_health_import	2023-01-30 00:00:00+00
7372	1	spo2	97.88	%	apple_health_import	2023-01-31 00:00:00+00
7373	1	spo2	97.75	%	apple_health_import	2023-02-01 00:00:00+00
7374	1	spo2	97.82	%	apple_health_import	2023-02-02 00:00:00+00
7375	1	spo2	98.89	%	apple_health_import	2023-02-03 00:00:00+00
7376	1	spo2	98.56	%	apple_health_import	2023-02-04 00:00:00+00
7377	1	spo2	97.89	%	apple_health_import	2023-02-05 00:00:00+00
7378	1	spo2	98.13	%	apple_health_import	2023-02-06 00:00:00+00
7379	1	spo2	98.82	%	apple_health_import	2023-02-07 00:00:00+00
7380	1	spo2	98.64	%	apple_health_import	2023-02-08 00:00:00+00
7381	1	spo2	97.71	%	apple_health_import	2023-02-09 00:00:00+00
7382	1	spo2	98.38	%	apple_health_import	2023-02-10 00:00:00+00
7383	1	spo2	98.62	%	apple_health_import	2023-02-11 00:00:00+00
7384	1	spo2	97.42	%	apple_health_import	2023-02-12 00:00:00+00
7385	1	spo2	98.38	%	apple_health_import	2023-02-13 00:00:00+00
7386	1	spo2	98.00	%	apple_health_import	2023-02-14 00:00:00+00
7387	1	spo2	97.92	%	apple_health_import	2023-02-15 00:00:00+00
7388	1	spo2	97.86	%	apple_health_import	2023-02-16 00:00:00+00
7389	1	spo2	97.50	%	apple_health_import	2023-02-17 00:00:00+00
7390	1	spo2	96.62	%	apple_health_import	2023-02-18 00:00:00+00
7391	1	spo2	97.42	%	apple_health_import	2023-02-19 00:00:00+00
7392	1	spo2	98.67	%	apple_health_import	2023-02-20 00:00:00+00
7393	1	spo2	97.00	%	apple_health_import	2023-02-21 00:00:00+00
7394	1	spo2	97.87	%	apple_health_import	2023-02-22 00:00:00+00
7395	1	spo2	96.45	%	apple_health_import	2023-02-23 00:00:00+00
7396	1	spo2	97.85	%	apple_health_import	2023-02-24 00:00:00+00
7397	1	spo2	97.13	%	apple_health_import	2023-02-25 00:00:00+00
7398	1	spo2	98.52	%	apple_health_import	2023-02-26 00:00:00+00
7399	1	spo2	97.78	%	apple_health_import	2023-02-27 00:00:00+00
7400	1	spo2	98.38	%	apple_health_import	2023-02-28 00:00:00+00
7401	1	spo2	98.50	%	apple_health_import	2023-03-01 00:00:00+00
7402	1	spo2	97.30	%	apple_health_import	2023-03-02 00:00:00+00
7403	1	spo2	97.81	%	apple_health_import	2023-03-03 00:00:00+00
7404	1	spo2	97.42	%	apple_health_import	2023-03-04 00:00:00+00
7405	1	spo2	97.67	%	apple_health_import	2023-03-05 00:00:00+00
7406	1	spo2	98.63	%	apple_health_import	2023-03-06 00:00:00+00
7407	1	spo2	97.79	%	apple_health_import	2023-03-07 00:00:00+00
7408	1	spo2	96.55	%	apple_health_import	2023-03-09 00:00:00+00
7409	1	spo2	96.00	%	apple_health_import	2023-03-10 00:00:00+00
7410	1	spo2	96.50	%	apple_health_import	2023-03-11 00:00:00+00
7411	1	spo2	97.00	%	apple_health_import	2023-03-12 00:00:00+00
7412	1	spo2	98.79	%	apple_health_import	2023-03-13 00:00:00+00
7413	1	spo2	97.33	%	apple_health_import	2023-03-16 00:00:00+00
7414	1	spo2	97.92	%	apple_health_import	2023-03-17 00:00:00+00
7415	1	spo2	97.50	%	apple_health_import	2023-03-18 00:00:00+00
7416	1	spo2	98.56	%	apple_health_import	2023-03-19 00:00:00+00
7417	1	spo2	97.43	%	apple_health_import	2023-03-20 00:00:00+00
7418	1	spo2	97.14	%	apple_health_import	2023-03-21 00:00:00+00
7419	1	spo2	97.21	%	apple_health_import	2023-03-22 00:00:00+00
7420	1	spo2	96.50	%	apple_health_import	2023-03-23 00:00:00+00
7421	1	spo2	97.93	%	apple_health_import	2023-03-25 00:00:00+00
7422	1	spo2	98.15	%	apple_health_import	2023-03-26 00:00:00+00
7423	1	spo2	98.50	%	apple_health_import	2023-03-26 23:00:00+00
7424	1	spo2	97.00	%	apple_health_import	2023-03-27 23:00:00+00
7425	1	spo2	98.00	%	apple_health_import	2023-03-28 23:00:00+00
7426	1	spo2	100.00	%	apple_health_import	2023-03-29 23:00:00+00
7427	1	spo2	94.00	%	apple_health_import	2023-04-02 23:00:00+00
7428	1	spo2	97.25	%	apple_health_import	2023-04-03 23:00:00+00
7429	1	spo2	100.00	%	apple_health_import	2023-04-04 23:00:00+00
7430	1	spo2	97.00	%	apple_health_import	2023-04-05 23:00:00+00
7431	1	spo2	99.00	%	apple_health_import	2023-04-06 23:00:00+00
7432	1	spo2	97.09	%	apple_health_import	2023-04-07 23:00:00+00
7433	1	spo2	100.00	%	apple_health_import	2023-06-04 23:00:00+00
7434	1	spo2	98.25	%	apple_health_import	2023-06-05 23:00:00+00
7435	1	spo2	95.86	%	apple_health_import	2023-06-06 23:00:00+00
7436	1	spo2	97.57	%	apple_health_import	2023-06-07 23:00:00+00
7437	1	spo2	96.46	%	apple_health_import	2023-06-08 23:00:00+00
7438	1	spo2	97.80	%	apple_health_import	2023-06-09 23:00:00+00
7439	1	spo2	97.28	%	apple_health_import	2023-06-10 23:00:00+00
7440	1	spo2	95.60	%	apple_health_import	2023-06-11 23:00:00+00
7441	1	spo2	95.92	%	apple_health_import	2023-06-12 23:00:00+00
7442	1	spo2	96.67	%	apple_health_import	2023-06-15 23:00:00+00
7443	1	spo2	95.64	%	apple_health_import	2023-06-16 23:00:00+00
7444	1	spo2	95.58	%	apple_health_import	2023-06-17 23:00:00+00
7445	1	spo2	96.70	%	apple_health_import	2023-06-18 23:00:00+00
7446	1	spo2	94.50	%	apple_health_import	2023-06-19 23:00:00+00
7447	1	spo2	96.09	%	apple_health_import	2023-06-20 23:00:00+00
7448	1	spo2	95.15	%	apple_health_import	2023-06-21 23:00:00+00
7449	1	spo2	94.59	%	apple_health_import	2023-06-22 23:00:00+00
7450	1	spo2	95.80	%	apple_health_import	2023-06-23 23:00:00+00
7451	1	spo2	95.71	%	apple_health_import	2023-06-24 23:00:00+00
7452	1	spo2	95.22	%	apple_health_import	2023-06-25 23:00:00+00
7453	1	spo2	96.00	%	apple_health_import	2023-06-26 23:00:00+00
7454	1	spo2	94.50	%	apple_health_import	2023-06-27 23:00:00+00
7455	1	spo2	97.00	%	apple_health_import	2023-06-28 23:00:00+00
7456	1	spo2	97.00	%	apple_health_import	2023-06-29 23:00:00+00
7457	1	spo2	99.50	%	apple_health_import	2023-06-30 23:00:00+00
7458	1	spo2	97.37	%	apple_health_import	2023-07-01 23:00:00+00
7459	1	spo2	96.20	%	apple_health_import	2023-07-03 23:00:00+00
7460	1	spo2	97.13	%	apple_health_import	2023-07-04 23:00:00+00
7461	1	spo2	95.33	%	apple_health_import	2023-07-08 23:00:00+00
7462	1	spo2	96.47	%	apple_health_import	2023-07-09 23:00:00+00
7463	1	spo2	96.57	%	apple_health_import	2023-07-10 23:00:00+00
7464	1	spo2	97.00	%	apple_health_import	2023-07-15 23:00:00+00
7465	1	spo2	97.25	%	apple_health_import	2023-07-17 23:00:00+00
7466	1	spo2	98.00	%	apple_health_import	2023-07-18 23:00:00+00
7467	1	spo2	97.00	%	apple_health_import	2023-07-19 23:00:00+00
7468	1	spo2	97.75	%	apple_health_import	2023-07-20 23:00:00+00
7469	1	spo2	97.27	%	apple_health_import	2023-07-21 23:00:00+00
7470	1	spo2	98.33	%	apple_health_import	2023-07-24 23:00:00+00
7471	1	spo2	98.50	%	apple_health_import	2023-07-26 23:00:00+00
7472	1	spo2	91.60	%	apple_health_import	2023-07-27 23:00:00+00
7473	1	spo2	94.00	%	apple_health_import	2023-07-28 23:00:00+00
7474	1	spo2	95.10	%	apple_health_import	2023-07-30 23:00:00+00
7475	1	spo2	97.50	%	apple_health_import	2023-07-31 23:00:00+00
7476	1	spo2	94.63	%	apple_health_import	2023-08-01 23:00:00+00
7477	1	spo2	97.50	%	apple_health_import	2023-08-02 23:00:00+00
7478	1	spo2	97.20	%	apple_health_import	2023-08-04 23:00:00+00
7479	1	spo2	97.83	%	apple_health_import	2023-08-05 23:00:00+00
7480	1	spo2	98.15	%	apple_health_import	2023-08-06 23:00:00+00
7481	1	spo2	97.89	%	apple_health_import	2023-08-07 23:00:00+00
7482	1	spo2	96.93	%	apple_health_import	2023-08-08 23:00:00+00
7483	1	spo2	96.00	%	apple_health_import	2023-08-09 23:00:00+00
7484	1	spo2	95.00	%	apple_health_import	2023-08-11 23:00:00+00
7485	1	spo2	98.00	%	apple_health_import	2023-08-14 23:00:00+00
7486	1	spo2	96.21	%	apple_health_import	2023-08-15 23:00:00+00
7487	1	spo2	94.73	%	apple_health_import	2023-08-16 23:00:00+00
7488	1	spo2	97.44	%	apple_health_import	2023-08-17 23:00:00+00
7489	1	spo2	97.00	%	apple_health_import	2023-08-18 23:00:00+00
7490	1	spo2	92.40	%	apple_health_import	2023-08-19 23:00:00+00
7491	1	spo2	96.86	%	apple_health_import	2023-08-20 23:00:00+00
7492	1	spo2	96.75	%	apple_health_import	2023-08-21 23:00:00+00
7493	1	spo2	95.33	%	apple_health_import	2023-08-22 23:00:00+00
7494	1	spo2	95.47	%	apple_health_import	2023-08-23 23:00:00+00
7495	1	spo2	95.78	%	apple_health_import	2023-08-24 23:00:00+00
7496	1	spo2	96.18	%	apple_health_import	2023-08-25 23:00:00+00
7497	1	spo2	91.00	%	apple_health_import	2023-08-26 23:00:00+00
7498	1	spo2	96.80	%	apple_health_import	2023-08-27 23:00:00+00
7499	1	spo2	97.11	%	apple_health_import	2023-08-28 23:00:00+00
7500	1	spo2	97.82	%	apple_health_import	2023-08-29 23:00:00+00
7501	1	spo2	97.40	%	apple_health_import	2023-08-30 23:00:00+00
7502	1	spo2	97.69	%	apple_health_import	2023-08-31 23:00:00+00
7503	1	spo2	96.60	%	apple_health_import	2023-09-01 23:00:00+00
7504	1	spo2	96.43	%	apple_health_import	2023-09-02 23:00:00+00
7505	1	spo2	98.00	%	apple_health_import	2023-09-03 23:00:00+00
7506	1	spo2	97.46	%	apple_health_import	2023-09-04 23:00:00+00
7507	1	spo2	98.00	%	apple_health_import	2023-09-05 23:00:00+00
7508	1	spo2	98.88	%	apple_health_import	2023-09-06 23:00:00+00
7509	1	spo2	97.44	%	apple_health_import	2023-09-07 23:00:00+00
7510	1	spo2	94.63	%	apple_health_import	2023-09-08 23:00:00+00
7511	1	spo2	95.25	%	apple_health_import	2023-09-10 23:00:00+00
7512	1	spo2	96.50	%	apple_health_import	2023-09-11 23:00:00+00
7513	1	spo2	95.30	%	apple_health_import	2023-09-12 23:00:00+00
7514	1	spo2	98.07	%	apple_health_import	2023-09-13 23:00:00+00
7515	1	spo2	99.33	%	apple_health_import	2023-09-17 23:00:00+00
7516	1	spo2	97.69	%	apple_health_import	2023-09-18 23:00:00+00
7517	1	spo2	98.04	%	apple_health_import	2023-09-19 23:00:00+00
7518	1	spo2	97.68	%	apple_health_import	2023-09-20 23:00:00+00
7519	1	spo2	98.00	%	apple_health_import	2023-09-21 23:00:00+00
7520	1	spo2	100.00	%	apple_health_import	2023-09-22 23:00:00+00
7521	1	spo2	96.86	%	apple_health_import	2023-09-23 23:00:00+00
7522	1	spo2	97.20	%	apple_health_import	2023-09-24 23:00:00+00
7523	1	spo2	96.79	%	apple_health_import	2023-09-25 23:00:00+00
7524	1	spo2	97.64	%	apple_health_import	2023-09-26 23:00:00+00
7525	1	spo2	98.07	%	apple_health_import	2023-09-27 23:00:00+00
7526	1	spo2	97.84	%	apple_health_import	2023-09-28 23:00:00+00
7527	1	spo2	98.50	%	apple_health_import	2023-09-29 23:00:00+00
7528	1	spo2	97.67	%	apple_health_import	2023-09-30 23:00:00+00
7529	1	spo2	96.17	%	apple_health_import	2023-10-01 23:00:00+00
7530	1	spo2	96.58	%	apple_health_import	2023-10-02 23:00:00+00
7531	1	spo2	98.50	%	apple_health_import	2023-10-08 23:00:00+00
7532	1	spo2	97.86	%	apple_health_import	2023-10-09 23:00:00+00
7533	1	spo2	96.75	%	apple_health_import	2023-10-10 23:00:00+00
7534	1	spo2	98.25	%	apple_health_import	2023-10-11 23:00:00+00
7535	1	spo2	96.80	%	apple_health_import	2023-10-12 23:00:00+00
7536	1	spo2	97.50	%	apple_health_import	2023-10-13 23:00:00+00
7537	1	spo2	97.00	%	apple_health_import	2023-10-14 23:00:00+00
7538	1	spo2	96.44	%	apple_health_import	2023-10-15 23:00:00+00
7539	1	spo2	98.25	%	apple_health_import	2023-10-16 23:00:00+00
7540	1	spo2	99.40	%	apple_health_import	2023-10-17 23:00:00+00
7541	1	spo2	98.11	%	apple_health_import	2023-10-22 23:00:00+00
7542	1	spo2	97.74	%	apple_health_import	2023-10-23 23:00:00+00
7543	1	spo2	98.53	%	apple_health_import	2023-10-24 23:00:00+00
7544	1	spo2	97.75	%	apple_health_import	2023-10-25 23:00:00+00
7545	1	spo2	97.67	%	apple_health_import	2023-10-31 00:00:00+00
7546	1	spo2	96.21	%	apple_health_import	2023-11-01 00:00:00+00
7547	1	spo2	97.08	%	apple_health_import	2023-11-02 00:00:00+00
7548	1	spo2	97.03	%	apple_health_import	2023-11-03 00:00:00+00
7549	1	spo2	97.00	%	apple_health_import	2023-11-04 00:00:00+00
7550	1	spo2	96.19	%	apple_health_import	2023-11-05 00:00:00+00
7551	1	spo2	97.46	%	apple_health_import	2023-11-06 00:00:00+00
7552	1	spo2	98.25	%	apple_health_import	2023-11-07 00:00:00+00
7553	1	spo2	97.53	%	apple_health_import	2023-11-08 00:00:00+00
7554	1	spo2	97.78	%	apple_health_import	2023-11-09 00:00:00+00
7555	1	spo2	96.87	%	apple_health_import	2023-11-11 00:00:00+00
7556	1	spo2	99.00	%	apple_health_import	2023-11-12 00:00:00+00
7557	1	spo2	97.67	%	apple_health_import	2023-11-13 00:00:00+00
7558	1	spo2	97.25	%	apple_health_import	2023-11-16 00:00:00+00
7559	1	spo2	97.47	%	apple_health_import	2023-11-17 00:00:00+00
7560	1	spo2	97.09	%	apple_health_import	2023-11-18 00:00:00+00
7561	1	spo2	96.58	%	apple_health_import	2023-11-19 00:00:00+00
7562	1	spo2	97.76	%	apple_health_import	2023-11-20 00:00:00+00
7563	1	spo2	97.38	%	apple_health_import	2023-11-21 00:00:00+00
7564	1	spo2	97.78	%	apple_health_import	2023-11-22 00:00:00+00
7565	1	spo2	97.74	%	apple_health_import	2023-11-23 00:00:00+00
7566	1	spo2	97.64	%	apple_health_import	2023-11-24 00:00:00+00
7567	1	spo2	97.25	%	apple_health_import	2023-11-25 00:00:00+00
7568	1	spo2	98.00	%	apple_health_import	2023-11-26 00:00:00+00
7569	1	spo2	98.90	%	apple_health_import	2023-11-27 00:00:00+00
7570	1	spo2	97.69	%	apple_health_import	2023-11-28 00:00:00+00
7571	1	spo2	97.22	%	apple_health_import	2023-11-29 00:00:00+00
7572	1	spo2	96.80	%	apple_health_import	2023-11-30 00:00:00+00
7573	1	spo2	99.67	%	apple_health_import	2023-12-01 00:00:00+00
7574	1	spo2	97.43	%	apple_health_import	2023-12-02 00:00:00+00
7575	1	spo2	98.83	%	apple_health_import	2023-12-03 00:00:00+00
7576	1	spo2	97.73	%	apple_health_import	2023-12-04 00:00:00+00
7577	1	spo2	97.54	%	apple_health_import	2023-12-05 00:00:00+00
7578	1	spo2	97.53	%	apple_health_import	2023-12-06 00:00:00+00
7579	1	spo2	96.95	%	apple_health_import	2023-12-07 00:00:00+00
7580	1	spo2	97.05	%	apple_health_import	2023-12-08 00:00:00+00
7581	1	spo2	97.10	%	apple_health_import	2023-12-09 00:00:00+00
7582	1	spo2	96.78	%	apple_health_import	2023-12-10 00:00:00+00
7583	1	spo2	97.64	%	apple_health_import	2023-12-11 00:00:00+00
7584	1	spo2	97.58	%	apple_health_import	2023-12-12 00:00:00+00
7585	1	spo2	98.06	%	apple_health_import	2023-12-13 00:00:00+00
7586	1	spo2	98.62	%	apple_health_import	2023-12-14 00:00:00+00
7587	1	spo2	98.60	%	apple_health_import	2023-12-15 00:00:00+00
7588	1	spo2	97.00	%	apple_health_import	2023-12-16 00:00:00+00
7589	1	spo2	98.08	%	apple_health_import	2023-12-17 00:00:00+00
7590	1	spo2	97.47	%	apple_health_import	2023-12-18 00:00:00+00
7591	1	spo2	98.15	%	apple_health_import	2023-12-19 00:00:00+00
7592	1	spo2	97.05	%	apple_health_import	2023-12-20 00:00:00+00
7593	1	spo2	97.36	%	apple_health_import	2023-12-21 00:00:00+00
7594	1	spo2	98.43	%	apple_health_import	2023-12-22 00:00:00+00
7595	1	spo2	98.05	%	apple_health_import	2023-12-23 00:00:00+00
7596	1	spo2	94.00	%	apple_health_import	2023-12-24 00:00:00+00
7597	1	spo2	98.09	%	apple_health_import	2023-12-25 00:00:00+00
7598	1	spo2	98.15	%	apple_health_import	2023-12-26 00:00:00+00
7599	1	spo2	97.00	%	apple_health_import	2023-12-27 00:00:00+00
7600	1	spo2	96.40	%	apple_health_import	2023-12-28 00:00:00+00
7601	1	spo2	97.27	%	apple_health_import	2023-12-29 00:00:00+00
7602	1	spo2	96.89	%	apple_health_import	2023-12-30 00:00:00+00
7603	1	spo2	97.22	%	apple_health_import	2023-12-31 00:00:00+00
7604	1	spo2	98.93	%	apple_health_import	2024-01-01 00:00:00+00
7605	1	spo2	97.50	%	apple_health_import	2024-01-02 00:00:00+00
7606	1	spo2	98.00	%	apple_health_import	2024-01-03 00:00:00+00
7607	1	spo2	98.38	%	apple_health_import	2024-01-04 00:00:00+00
7608	1	spo2	97.07	%	apple_health_import	2024-01-05 00:00:00+00
7609	1	spo2	98.15	%	apple_health_import	2024-01-06 00:00:00+00
7610	1	spo2	97.70	%	apple_health_import	2024-01-07 00:00:00+00
7611	1	spo2	98.55	%	apple_health_import	2024-01-08 00:00:00+00
7612	1	spo2	99.07	%	apple_health_import	2024-01-09 00:00:00+00
7613	1	spo2	98.40	%	apple_health_import	2024-01-10 00:00:00+00
7614	1	spo2	98.67	%	apple_health_import	2024-01-11 00:00:00+00
7615	1	spo2	97.53	%	apple_health_import	2024-01-12 00:00:00+00
7616	1	spo2	98.91	%	apple_health_import	2024-01-13 00:00:00+00
7617	1	respiratory_rate	17.72	breaths/min	apple_health_import	2022-07-19 23:00:00+00
7618	1	respiratory_rate	14.92	breaths/min	apple_health_import	2022-07-22 23:00:00+00
7619	1	respiratory_rate	16.25	breaths/min	apple_health_import	2022-07-30 23:00:00+00
7620	1	respiratory_rate	16.70	breaths/min	apple_health_import	2022-07-31 23:00:00+00
7621	1	respiratory_rate	12.00	breaths/min	apple_health_import	2022-08-01 23:00:00+00
7622	1	respiratory_rate	15.02	breaths/min	apple_health_import	2022-08-02 23:00:00+00
7623	1	respiratory_rate	14.34	breaths/min	apple_health_import	2022-08-03 23:00:00+00
7624	1	respiratory_rate	14.21	breaths/min	apple_health_import	2022-08-04 23:00:00+00
7625	1	respiratory_rate	14.53	breaths/min	apple_health_import	2022-08-06 23:00:00+00
7626	1	respiratory_rate	13.85	breaths/min	apple_health_import	2022-08-07 23:00:00+00
7627	1	respiratory_rate	13.02	breaths/min	apple_health_import	2022-08-11 23:00:00+00
7628	1	respiratory_rate	14.39	breaths/min	apple_health_import	2022-08-12 23:00:00+00
7629	1	respiratory_rate	14.66	breaths/min	apple_health_import	2022-08-13 23:00:00+00
7630	1	respiratory_rate	13.76	breaths/min	apple_health_import	2022-08-14 23:00:00+00
7631	1	respiratory_rate	14.72	breaths/min	apple_health_import	2022-08-18 23:00:00+00
7632	1	respiratory_rate	14.19	breaths/min	apple_health_import	2022-08-19 23:00:00+00
7633	1	respiratory_rate	19.25	breaths/min	apple_health_import	2022-08-24 23:00:00+00
7634	1	respiratory_rate	15.09	breaths/min	apple_health_import	2022-08-25 23:00:00+00
7635	1	respiratory_rate	16.41	breaths/min	apple_health_import	2022-08-26 23:00:00+00
7636	1	respiratory_rate	14.29	breaths/min	apple_health_import	2022-08-29 23:00:00+00
7637	1	respiratory_rate	15.09	breaths/min	apple_health_import	2022-08-30 23:00:00+00
7638	1	respiratory_rate	14.73	breaths/min	apple_health_import	2022-09-05 23:00:00+00
7639	1	respiratory_rate	13.85	breaths/min	apple_health_import	2022-09-06 23:00:00+00
7640	1	respiratory_rate	14.76	breaths/min	apple_health_import	2022-09-10 23:00:00+00
7641	1	respiratory_rate	14.93	breaths/min	apple_health_import	2022-09-12 23:00:00+00
7642	1	respiratory_rate	13.18	breaths/min	apple_health_import	2022-09-13 23:00:00+00
7643	1	respiratory_rate	14.18	breaths/min	apple_health_import	2022-09-17 23:00:00+00
7644	1	respiratory_rate	14.04	breaths/min	apple_health_import	2022-09-18 23:00:00+00
7645	1	respiratory_rate	14.32	breaths/min	apple_health_import	2022-09-19 23:00:00+00
7646	1	respiratory_rate	15.00	breaths/min	apple_health_import	2022-09-20 23:00:00+00
7647	1	respiratory_rate	14.30	breaths/min	apple_health_import	2022-09-22 23:00:00+00
7648	1	respiratory_rate	12.04	breaths/min	apple_health_import	2022-09-23 23:00:00+00
7649	1	respiratory_rate	14.33	breaths/min	apple_health_import	2022-09-25 23:00:00+00
7650	1	respiratory_rate	14.08	breaths/min	apple_health_import	2022-09-26 23:00:00+00
7651	1	respiratory_rate	14.57	breaths/min	apple_health_import	2022-10-01 23:00:00+00
7652	1	respiratory_rate	15.06	breaths/min	apple_health_import	2022-10-02 23:00:00+00
7653	1	respiratory_rate	13.83	breaths/min	apple_health_import	2022-10-03 23:00:00+00
7654	1	respiratory_rate	13.15	breaths/min	apple_health_import	2022-10-04 23:00:00+00
7655	1	respiratory_rate	13.87	breaths/min	apple_health_import	2022-10-05 23:00:00+00
7656	1	respiratory_rate	13.13	breaths/min	apple_health_import	2022-10-06 23:00:00+00
7657	1	respiratory_rate	15.05	breaths/min	apple_health_import	2022-10-08 23:00:00+00
7658	1	respiratory_rate	13.52	breaths/min	apple_health_import	2022-10-09 23:00:00+00
7659	1	respiratory_rate	14.70	breaths/min	apple_health_import	2022-10-10 23:00:00+00
7660	1	respiratory_rate	13.38	breaths/min	apple_health_import	2022-10-11 23:00:00+00
7661	1	respiratory_rate	14.12	breaths/min	apple_health_import	2022-10-12 23:00:00+00
7662	1	respiratory_rate	14.03	breaths/min	apple_health_import	2022-10-13 23:00:00+00
7663	1	respiratory_rate	12.83	breaths/min	apple_health_import	2022-10-14 23:00:00+00
7664	1	respiratory_rate	13.31	breaths/min	apple_health_import	2022-10-15 23:00:00+00
7665	1	respiratory_rate	18.50	breaths/min	apple_health_import	2022-10-16 23:00:00+00
7666	1	respiratory_rate	13.38	breaths/min	apple_health_import	2022-10-17 23:00:00+00
7667	1	respiratory_rate	13.79	breaths/min	apple_health_import	2022-10-19 23:00:00+00
7668	1	respiratory_rate	13.49	breaths/min	apple_health_import	2022-10-20 23:00:00+00
7669	1	respiratory_rate	15.63	breaths/min	apple_health_import	2022-10-28 23:00:00+00
7670	1	respiratory_rate	14.96	breaths/min	apple_health_import	2022-10-29 23:00:00+00
7671	1	respiratory_rate	14.52	breaths/min	apple_health_import	2022-11-02 00:00:00+00
7672	1	respiratory_rate	13.67	breaths/min	apple_health_import	2022-11-03 00:00:00+00
7673	1	respiratory_rate	13.83	breaths/min	apple_health_import	2022-11-04 00:00:00+00
7674	1	respiratory_rate	14.16	breaths/min	apple_health_import	2022-11-05 00:00:00+00
7675	1	respiratory_rate	15.42	breaths/min	apple_health_import	2022-11-07 00:00:00+00
7676	1	respiratory_rate	13.90	breaths/min	apple_health_import	2022-11-09 00:00:00+00
7677	1	respiratory_rate	14.46	breaths/min	apple_health_import	2022-11-10 00:00:00+00
7678	1	respiratory_rate	12.79	breaths/min	apple_health_import	2022-11-15 00:00:00+00
7679	1	respiratory_rate	18.17	breaths/min	apple_health_import	2022-11-16 00:00:00+00
7680	1	respiratory_rate	14.12	breaths/min	apple_health_import	2022-11-17 00:00:00+00
7681	1	respiratory_rate	15.04	breaths/min	apple_health_import	2022-11-19 00:00:00+00
7682	1	respiratory_rate	14.53	breaths/min	apple_health_import	2022-11-20 00:00:00+00
7683	1	respiratory_rate	14.55	breaths/min	apple_health_import	2022-11-21 00:00:00+00
7684	1	respiratory_rate	14.15	breaths/min	apple_health_import	2022-11-22 00:00:00+00
7685	1	respiratory_rate	14.33	breaths/min	apple_health_import	2022-11-23 00:00:00+00
7686	1	respiratory_rate	14.54	breaths/min	apple_health_import	2022-11-24 00:00:00+00
7687	1	respiratory_rate	15.13	breaths/min	apple_health_import	2022-11-27 00:00:00+00
7688	1	respiratory_rate	14.91	breaths/min	apple_health_import	2022-11-28 00:00:00+00
7689	1	respiratory_rate	16.43	breaths/min	apple_health_import	2022-11-29 00:00:00+00
7690	1	respiratory_rate	14.21	breaths/min	apple_health_import	2022-12-01 00:00:00+00
7691	1	respiratory_rate	13.98	breaths/min	apple_health_import	2022-12-03 00:00:00+00
7692	1	respiratory_rate	15.77	breaths/min	apple_health_import	2022-12-07 00:00:00+00
7693	1	respiratory_rate	15.25	breaths/min	apple_health_import	2022-12-08 00:00:00+00
7694	1	respiratory_rate	14.81	breaths/min	apple_health_import	2022-12-11 00:00:00+00
7695	1	respiratory_rate	14.23	breaths/min	apple_health_import	2022-12-12 00:00:00+00
7696	1	respiratory_rate	12.83	breaths/min	apple_health_import	2022-12-13 00:00:00+00
7697	1	respiratory_rate	13.09	breaths/min	apple_health_import	2022-12-14 00:00:00+00
7698	1	respiratory_rate	12.17	breaths/min	apple_health_import	2022-12-15 00:00:00+00
7699	1	respiratory_rate	13.63	breaths/min	apple_health_import	2022-12-16 00:00:00+00
7700	1	respiratory_rate	13.75	breaths/min	apple_health_import	2022-12-19 00:00:00+00
7701	1	respiratory_rate	14.68	breaths/min	apple_health_import	2022-12-21 00:00:00+00
7702	1	respiratory_rate	14.04	breaths/min	apple_health_import	2022-12-22 00:00:00+00
7703	1	respiratory_rate	14.71	breaths/min	apple_health_import	2022-12-23 00:00:00+00
7704	1	respiratory_rate	15.50	breaths/min	apple_health_import	2022-12-24 00:00:00+00
7705	1	respiratory_rate	14.24	breaths/min	apple_health_import	2022-12-25 00:00:00+00
7706	1	respiratory_rate	14.39	breaths/min	apple_health_import	2022-12-26 00:00:00+00
7707	1	respiratory_rate	16.06	breaths/min	apple_health_import	2022-12-28 00:00:00+00
7708	1	respiratory_rate	15.58	breaths/min	apple_health_import	2022-12-29 00:00:00+00
7709	1	respiratory_rate	17.29	breaths/min	apple_health_import	2022-12-30 00:00:00+00
7710	1	respiratory_rate	21.17	breaths/min	apple_health_import	2022-12-31 00:00:00+00
7711	1	respiratory_rate	17.16	breaths/min	apple_health_import	2023-01-02 00:00:00+00
7712	1	respiratory_rate	16.83	breaths/min	apple_health_import	2023-01-03 00:00:00+00
7713	1	respiratory_rate	16.69	breaths/min	apple_health_import	2023-01-04 00:00:00+00
7714	1	respiratory_rate	16.11	breaths/min	apple_health_import	2023-01-05 00:00:00+00
7715	1	respiratory_rate	16.09	breaths/min	apple_health_import	2023-01-06 00:00:00+00
7716	1	respiratory_rate	15.66	breaths/min	apple_health_import	2023-01-07 00:00:00+00
7717	1	respiratory_rate	18.42	breaths/min	apple_health_import	2023-01-08 00:00:00+00
7718	1	respiratory_rate	16.45	breaths/min	apple_health_import	2023-01-09 00:00:00+00
7719	1	respiratory_rate	16.33	breaths/min	apple_health_import	2023-01-10 00:00:00+00
7720	1	respiratory_rate	15.98	breaths/min	apple_health_import	2023-01-11 00:00:00+00
7721	1	respiratory_rate	14.09	breaths/min	apple_health_import	2023-01-12 00:00:00+00
7722	1	respiratory_rate	14.29	breaths/min	apple_health_import	2023-01-14 00:00:00+00
7723	1	respiratory_rate	14.95	breaths/min	apple_health_import	2023-01-17 00:00:00+00
7724	1	respiratory_rate	14.91	breaths/min	apple_health_import	2023-01-18 00:00:00+00
7725	1	respiratory_rate	15.30	breaths/min	apple_health_import	2023-01-19 00:00:00+00
7726	1	respiratory_rate	14.68	breaths/min	apple_health_import	2023-01-20 00:00:00+00
7727	1	respiratory_rate	14.43	breaths/min	apple_health_import	2023-01-21 00:00:00+00
7728	1	respiratory_rate	16.96	breaths/min	apple_health_import	2023-01-22 00:00:00+00
7729	1	respiratory_rate	15.02	breaths/min	apple_health_import	2023-01-23 00:00:00+00
7730	1	respiratory_rate	13.66	breaths/min	apple_health_import	2023-01-24 00:00:00+00
7731	1	respiratory_rate	14.20	breaths/min	apple_health_import	2023-01-25 00:00:00+00
7732	1	respiratory_rate	14.28	breaths/min	apple_health_import	2023-01-26 00:00:00+00
7733	1	respiratory_rate	14.11	breaths/min	apple_health_import	2023-01-27 00:00:00+00
7734	1	respiratory_rate	14.60	breaths/min	apple_health_import	2023-01-28 00:00:00+00
7735	1	respiratory_rate	14.53	breaths/min	apple_health_import	2023-01-30 00:00:00+00
7736	1	respiratory_rate	14.60	breaths/min	apple_health_import	2023-01-31 00:00:00+00
7737	1	respiratory_rate	14.71	breaths/min	apple_health_import	2023-02-01 00:00:00+00
7738	1	respiratory_rate	14.78	breaths/min	apple_health_import	2023-02-02 00:00:00+00
7739	1	respiratory_rate	14.34	breaths/min	apple_health_import	2023-02-03 00:00:00+00
7740	1	respiratory_rate	11.06	breaths/min	apple_health_import	2023-02-04 00:00:00+00
7741	1	respiratory_rate	14.37	breaths/min	apple_health_import	2023-02-05 00:00:00+00
7742	1	respiratory_rate	14.06	breaths/min	apple_health_import	2023-02-06 00:00:00+00
7743	1	respiratory_rate	14.19	breaths/min	apple_health_import	2023-02-07 00:00:00+00
7744	1	respiratory_rate	14.54	breaths/min	apple_health_import	2023-02-08 00:00:00+00
7745	1	respiratory_rate	14.63	breaths/min	apple_health_import	2023-02-09 00:00:00+00
7746	1	respiratory_rate	13.98	breaths/min	apple_health_import	2023-02-10 00:00:00+00
7747	1	respiratory_rate	14.10	breaths/min	apple_health_import	2023-02-11 00:00:00+00
7748	1	respiratory_rate	16.63	breaths/min	apple_health_import	2023-02-12 00:00:00+00
7749	1	respiratory_rate	16.71	breaths/min	apple_health_import	2023-02-13 00:00:00+00
7750	1	respiratory_rate	15.16	breaths/min	apple_health_import	2023-02-14 00:00:00+00
7751	1	respiratory_rate	14.72	breaths/min	apple_health_import	2023-02-15 00:00:00+00
7752	1	respiratory_rate	14.30	breaths/min	apple_health_import	2023-02-16 00:00:00+00
7753	1	respiratory_rate	15.23	breaths/min	apple_health_import	2023-02-17 00:00:00+00
7754	1	respiratory_rate	13.98	breaths/min	apple_health_import	2023-02-18 00:00:00+00
7755	1	respiratory_rate	18.14	breaths/min	apple_health_import	2023-02-19 00:00:00+00
7756	1	respiratory_rate	18.00	breaths/min	apple_health_import	2023-02-20 00:00:00+00
7757	1	respiratory_rate	16.60	breaths/min	apple_health_import	2023-02-21 00:00:00+00
7758	1	respiratory_rate	15.29	breaths/min	apple_health_import	2023-02-22 00:00:00+00
7759	1	respiratory_rate	14.09	breaths/min	apple_health_import	2023-02-23 00:00:00+00
7760	1	respiratory_rate	14.58	breaths/min	apple_health_import	2023-02-24 00:00:00+00
7761	1	respiratory_rate	14.90	breaths/min	apple_health_import	2023-02-25 00:00:00+00
7762	1	respiratory_rate	18.45	breaths/min	apple_health_import	2023-02-26 00:00:00+00
7763	1	respiratory_rate	16.15	breaths/min	apple_health_import	2023-02-27 00:00:00+00
7764	1	respiratory_rate	15.06	breaths/min	apple_health_import	2023-02-28 00:00:00+00
7765	1	respiratory_rate	19.33	breaths/min	apple_health_import	2023-03-01 00:00:00+00
7766	1	respiratory_rate	15.19	breaths/min	apple_health_import	2023-03-02 00:00:00+00
7767	1	respiratory_rate	14.42	breaths/min	apple_health_import	2023-03-03 00:00:00+00
7768	1	respiratory_rate	15.91	breaths/min	apple_health_import	2023-03-04 00:00:00+00
7769	1	respiratory_rate	18.06	breaths/min	apple_health_import	2023-03-05 00:00:00+00
7770	1	respiratory_rate	16.05	breaths/min	apple_health_import	2023-03-06 00:00:00+00
7771	1	respiratory_rate	14.66	breaths/min	apple_health_import	2023-03-07 00:00:00+00
7772	1	respiratory_rate	15.74	breaths/min	apple_health_import	2023-03-09 00:00:00+00
7773	1	respiratory_rate	20.00	breaths/min	apple_health_import	2023-03-10 00:00:00+00
7774	1	respiratory_rate	14.44	breaths/min	apple_health_import	2023-03-11 00:00:00+00
7775	1	respiratory_rate	21.75	breaths/min	apple_health_import	2023-03-12 00:00:00+00
7776	1	respiratory_rate	16.30	breaths/min	apple_health_import	2023-03-13 00:00:00+00
7777	1	respiratory_rate	14.63	breaths/min	apple_health_import	2023-03-16 00:00:00+00
7778	1	respiratory_rate	18.42	breaths/min	apple_health_import	2023-03-17 00:00:00+00
7779	1	respiratory_rate	15.03	breaths/min	apple_health_import	2023-03-18 00:00:00+00
7780	1	respiratory_rate	18.63	breaths/min	apple_health_import	2023-03-19 00:00:00+00
7781	1	respiratory_rate	18.02	breaths/min	apple_health_import	2023-03-20 00:00:00+00
7782	1	respiratory_rate	14.90	breaths/min	apple_health_import	2023-03-21 00:00:00+00
7783	1	respiratory_rate	14.14	breaths/min	apple_health_import	2023-03-22 00:00:00+00
7784	1	respiratory_rate	17.03	breaths/min	apple_health_import	2023-03-25 00:00:00+00
7785	1	respiratory_rate	17.22	breaths/min	apple_health_import	2023-03-26 00:00:00+00
7786	1	respiratory_rate	14.37	breaths/min	apple_health_import	2023-03-27 23:00:00+00
7787	1	respiratory_rate	14.88	breaths/min	apple_health_import	2023-03-28 23:00:00+00
7788	1	respiratory_rate	14.41	breaths/min	apple_health_import	2023-04-03 23:00:00+00
7789	1	respiratory_rate	15.45	breaths/min	apple_health_import	2023-04-05 23:00:00+00
7790	1	respiratory_rate	15.52	breaths/min	apple_health_import	2023-04-06 23:00:00+00
7791	1	respiratory_rate	14.89	breaths/min	apple_health_import	2023-04-07 23:00:00+00
7792	1	respiratory_rate	16.61	breaths/min	apple_health_import	2023-06-04 23:00:00+00
7793	1	respiratory_rate	13.77	breaths/min	apple_health_import	2023-06-05 23:00:00+00
7794	1	respiratory_rate	14.63	breaths/min	apple_health_import	2023-06-06 23:00:00+00
7795	1	respiratory_rate	14.34	breaths/min	apple_health_import	2023-06-07 23:00:00+00
7796	1	respiratory_rate	13.81	breaths/min	apple_health_import	2023-06-08 23:00:00+00
7797	1	respiratory_rate	13.98	breaths/min	apple_health_import	2023-06-09 23:00:00+00
7798	1	respiratory_rate	15.17	breaths/min	apple_health_import	2023-06-10 23:00:00+00
7799	1	respiratory_rate	16.85	breaths/min	apple_health_import	2023-06-11 23:00:00+00
7800	1	respiratory_rate	13.69	breaths/min	apple_health_import	2023-06-12 23:00:00+00
7801	1	respiratory_rate	15.03	breaths/min	apple_health_import	2023-06-15 23:00:00+00
7802	1	respiratory_rate	16.13	breaths/min	apple_health_import	2023-06-16 23:00:00+00
7803	1	respiratory_rate	15.65	breaths/min	apple_health_import	2023-06-17 23:00:00+00
7804	1	respiratory_rate	16.55	breaths/min	apple_health_import	2023-06-18 23:00:00+00
7805	1	respiratory_rate	19.75	breaths/min	apple_health_import	2023-06-19 23:00:00+00
7806	1	respiratory_rate	14.81	breaths/min	apple_health_import	2023-06-22 23:00:00+00
7807	1	respiratory_rate	15.57	breaths/min	apple_health_import	2023-06-23 23:00:00+00
7808	1	respiratory_rate	15.97	breaths/min	apple_health_import	2023-06-24 23:00:00+00
7809	1	respiratory_rate	17.58	breaths/min	apple_health_import	2023-06-29 23:00:00+00
7810	1	respiratory_rate	18.17	breaths/min	apple_health_import	2023-06-30 23:00:00+00
7811	1	respiratory_rate	14.01	breaths/min	apple_health_import	2023-07-01 23:00:00+00
7812	1	respiratory_rate	14.79	breaths/min	apple_health_import	2023-07-20 23:00:00+00
7813	1	respiratory_rate	13.47	breaths/min	apple_health_import	2023-07-21 23:00:00+00
7814	1	respiratory_rate	19.50	breaths/min	apple_health_import	2023-07-27 23:00:00+00
7815	1	respiratory_rate	12.79	breaths/min	apple_health_import	2023-07-28 23:00:00+00
7816	1	respiratory_rate	14.06	breaths/min	apple_health_import	2023-08-04 23:00:00+00
7817	1	respiratory_rate	14.43	breaths/min	apple_health_import	2023-08-05 23:00:00+00
7818	1	respiratory_rate	13.21	breaths/min	apple_health_import	2023-08-08 23:00:00+00
7819	1	respiratory_rate	14.93	breaths/min	apple_health_import	2023-08-18 23:00:00+00
7820	1	respiratory_rate	12.75	breaths/min	apple_health_import	2023-08-19 23:00:00+00
7821	1	respiratory_rate	14.51	breaths/min	apple_health_import	2023-08-25 23:00:00+00
7822	1	respiratory_rate	13.87	breaths/min	apple_health_import	2023-09-02 23:00:00+00
7823	1	respiratory_rate	14.63	breaths/min	apple_health_import	2023-09-05 23:00:00+00
7824	1	respiratory_rate	14.42	breaths/min	apple_health_import	2023-09-06 23:00:00+00
7825	1	respiratory_rate	14.31	breaths/min	apple_health_import	2023-09-07 23:00:00+00
7826	1	respiratory_rate	13.96	breaths/min	apple_health_import	2023-09-08 23:00:00+00
7827	1	respiratory_rate	18.25	breaths/min	apple_health_import	2023-09-10 23:00:00+00
7828	1	respiratory_rate	14.01	breaths/min	apple_health_import	2023-09-11 23:00:00+00
7829	1	respiratory_rate	17.00	breaths/min	apple_health_import	2023-09-12 23:00:00+00
7830	1	respiratory_rate	15.20	breaths/min	apple_health_import	2023-09-13 23:00:00+00
7831	1	respiratory_rate	15.95	breaths/min	apple_health_import	2023-09-17 23:00:00+00
7832	1	respiratory_rate	14.95	breaths/min	apple_health_import	2023-09-18 23:00:00+00
7833	1	respiratory_rate	14.11	breaths/min	apple_health_import	2023-09-19 23:00:00+00
7834	1	respiratory_rate	14.53	breaths/min	apple_health_import	2023-09-20 23:00:00+00
7835	1	respiratory_rate	15.79	breaths/min	apple_health_import	2023-09-21 23:00:00+00
7836	1	respiratory_rate	15.53	breaths/min	apple_health_import	2023-09-23 23:00:00+00
7837	1	respiratory_rate	16.14	breaths/min	apple_health_import	2023-09-24 23:00:00+00
7838	1	respiratory_rate	16.24	breaths/min	apple_health_import	2023-09-25 23:00:00+00
7839	1	respiratory_rate	15.58	breaths/min	apple_health_import	2023-09-26 23:00:00+00
7840	1	respiratory_rate	17.13	breaths/min	apple_health_import	2023-09-27 23:00:00+00
7841	1	respiratory_rate	15.11	breaths/min	apple_health_import	2023-09-28 23:00:00+00
7842	1	respiratory_rate	17.70	breaths/min	apple_health_import	2023-09-29 23:00:00+00
7843	1	respiratory_rate	17.39	breaths/min	apple_health_import	2023-09-30 23:00:00+00
7844	1	respiratory_rate	17.99	breaths/min	apple_health_import	2023-10-01 23:00:00+00
7845	1	respiratory_rate	16.04	breaths/min	apple_health_import	2023-10-02 23:00:00+00
7846	1	respiratory_rate	16.17	breaths/min	apple_health_import	2023-10-09 23:00:00+00
7847	1	respiratory_rate	16.08	breaths/min	apple_health_import	2023-10-10 23:00:00+00
7848	1	respiratory_rate	15.61	breaths/min	apple_health_import	2023-10-11 23:00:00+00
7849	1	respiratory_rate	14.50	breaths/min	apple_health_import	2023-10-12 23:00:00+00
7850	1	respiratory_rate	14.50	breaths/min	apple_health_import	2023-10-14 23:00:00+00
7851	1	respiratory_rate	15.46	breaths/min	apple_health_import	2023-10-15 23:00:00+00
7852	1	respiratory_rate	16.36	breaths/min	apple_health_import	2023-10-16 23:00:00+00
7853	1	respiratory_rate	17.36	breaths/min	apple_health_import	2023-10-17 23:00:00+00
7854	1	respiratory_rate	20.13	breaths/min	apple_health_import	2023-10-21 23:00:00+00
7855	1	respiratory_rate	14.40	breaths/min	apple_health_import	2023-10-22 23:00:00+00
7856	1	respiratory_rate	14.97	breaths/min	apple_health_import	2023-10-23 23:00:00+00
7857	1	respiratory_rate	15.50	breaths/min	apple_health_import	2023-10-24 23:00:00+00
7858	1	respiratory_rate	15.08	breaths/min	apple_health_import	2023-10-25 23:00:00+00
7859	1	respiratory_rate	19.47	breaths/min	apple_health_import	2023-10-31 00:00:00+00
7860	1	respiratory_rate	15.67	breaths/min	apple_health_import	2023-11-01 00:00:00+00
7861	1	respiratory_rate	18.89	breaths/min	apple_health_import	2023-11-02 00:00:00+00
7862	1	respiratory_rate	20.97	breaths/min	apple_health_import	2023-11-03 00:00:00+00
7863	1	respiratory_rate	20.77	breaths/min	apple_health_import	2023-11-04 00:00:00+00
7864	1	respiratory_rate	14.21	breaths/min	apple_health_import	2023-11-05 00:00:00+00
7865	1	respiratory_rate	16.21	breaths/min	apple_health_import	2023-11-06 00:00:00+00
7866	1	respiratory_rate	15.13	breaths/min	apple_health_import	2023-11-07 00:00:00+00
7867	1	respiratory_rate	16.06	breaths/min	apple_health_import	2023-11-08 00:00:00+00
7868	1	respiratory_rate	15.03	breaths/min	apple_health_import	2023-11-09 00:00:00+00
7869	1	respiratory_rate	17.35	breaths/min	apple_health_import	2023-11-11 00:00:00+00
7870	1	respiratory_rate	21.83	breaths/min	apple_health_import	2023-11-16 00:00:00+00
7871	1	respiratory_rate	14.47	breaths/min	apple_health_import	2023-11-17 00:00:00+00
7872	1	respiratory_rate	15.29	breaths/min	apple_health_import	2023-11-18 00:00:00+00
7873	1	respiratory_rate	15.78	breaths/min	apple_health_import	2023-11-19 00:00:00+00
7874	1	respiratory_rate	14.47	breaths/min	apple_health_import	2023-11-20 00:00:00+00
7875	1	respiratory_rate	14.41	breaths/min	apple_health_import	2023-11-21 00:00:00+00
7876	1	respiratory_rate	14.26	breaths/min	apple_health_import	2023-11-22 00:00:00+00
7877	1	respiratory_rate	15.03	breaths/min	apple_health_import	2023-11-23 00:00:00+00
7878	1	respiratory_rate	15.02	breaths/min	apple_health_import	2023-11-24 00:00:00+00
7879	1	respiratory_rate	13.97	breaths/min	apple_health_import	2023-11-25 00:00:00+00
7880	1	respiratory_rate	14.76	breaths/min	apple_health_import	2023-11-26 00:00:00+00
7881	1	respiratory_rate	14.59	breaths/min	apple_health_import	2023-11-27 00:00:00+00
7882	1	respiratory_rate	14.09	breaths/min	apple_health_import	2023-11-28 00:00:00+00
7883	1	respiratory_rate	13.97	breaths/min	apple_health_import	2023-11-29 00:00:00+00
7884	1	respiratory_rate	14.71	breaths/min	apple_health_import	2023-11-30 00:00:00+00
7885	1	respiratory_rate	14.50	breaths/min	apple_health_import	2023-12-01 00:00:00+00
7886	1	respiratory_rate	16.17	breaths/min	apple_health_import	2023-12-02 00:00:00+00
7887	1	respiratory_rate	16.81	breaths/min	apple_health_import	2023-12-03 00:00:00+00
7888	1	respiratory_rate	16.07	breaths/min	apple_health_import	2023-12-04 00:00:00+00
7889	1	respiratory_rate	15.30	breaths/min	apple_health_import	2023-12-05 00:00:00+00
7890	1	respiratory_rate	15.35	breaths/min	apple_health_import	2023-12-06 00:00:00+00
7891	1	respiratory_rate	15.76	breaths/min	apple_health_import	2023-12-07 00:00:00+00
7892	1	respiratory_rate	15.67	breaths/min	apple_health_import	2023-12-08 00:00:00+00
7893	1	respiratory_rate	16.62	breaths/min	apple_health_import	2023-12-09 00:00:00+00
7894	1	respiratory_rate	15.86	breaths/min	apple_health_import	2023-12-10 00:00:00+00
7895	1	respiratory_rate	15.87	breaths/min	apple_health_import	2023-12-11 00:00:00+00
7896	1	respiratory_rate	14.74	breaths/min	apple_health_import	2023-12-12 00:00:00+00
7897	1	respiratory_rate	15.79	breaths/min	apple_health_import	2023-12-13 00:00:00+00
7898	1	respiratory_rate	14.69	breaths/min	apple_health_import	2023-12-14 00:00:00+00
7899	1	respiratory_rate	13.88	breaths/min	apple_health_import	2023-12-15 00:00:00+00
7900	1	respiratory_rate	15.67	breaths/min	apple_health_import	2023-12-17 00:00:00+00
7901	1	respiratory_rate	14.39	breaths/min	apple_health_import	2023-12-18 00:00:00+00
7902	1	respiratory_rate	15.70	breaths/min	apple_health_import	2023-12-19 00:00:00+00
7903	1	respiratory_rate	15.54	breaths/min	apple_health_import	2023-12-20 00:00:00+00
7904	1	respiratory_rate	14.55	breaths/min	apple_health_import	2023-12-21 00:00:00+00
7905	1	respiratory_rate	14.27	breaths/min	apple_health_import	2023-12-22 00:00:00+00
7906	1	respiratory_rate	14.30	breaths/min	apple_health_import	2023-12-23 00:00:00+00
7907	1	respiratory_rate	13.25	breaths/min	apple_health_import	2023-12-24 00:00:00+00
7908	1	respiratory_rate	14.05	breaths/min	apple_health_import	2023-12-25 00:00:00+00
7909	1	respiratory_rate	13.93	breaths/min	apple_health_import	2023-12-26 00:00:00+00
7910	1	respiratory_rate	16.88	breaths/min	apple_health_import	2023-12-27 00:00:00+00
7911	1	respiratory_rate	14.36	breaths/min	apple_health_import	2023-12-28 00:00:00+00
7912	1	respiratory_rate	13.83	breaths/min	apple_health_import	2023-12-29 00:00:00+00
7913	1	respiratory_rate	14.98	breaths/min	apple_health_import	2023-12-30 00:00:00+00
7914	1	respiratory_rate	15.08	breaths/min	apple_health_import	2023-12-31 00:00:00+00
7915	1	respiratory_rate	15.20	breaths/min	apple_health_import	2024-01-01 00:00:00+00
7916	1	respiratory_rate	12.89	breaths/min	apple_health_import	2024-01-02 00:00:00+00
7917	1	respiratory_rate	13.53	breaths/min	apple_health_import	2024-01-03 00:00:00+00
7918	1	respiratory_rate	14.72	breaths/min	apple_health_import	2024-01-04 00:00:00+00
7919	1	respiratory_rate	14.60	breaths/min	apple_health_import	2024-01-05 00:00:00+00
7920	1	respiratory_rate	14.61	breaths/min	apple_health_import	2024-01-06 00:00:00+00
7921	1	respiratory_rate	14.43	breaths/min	apple_health_import	2024-01-07 00:00:00+00
7922	1	respiratory_rate	14.42	breaths/min	apple_health_import	2024-01-08 00:00:00+00
7923	1	respiratory_rate	14.44	breaths/min	apple_health_import	2024-01-09 00:00:00+00
7924	1	respiratory_rate	14.14	breaths/min	apple_health_import	2024-01-10 00:00:00+00
7925	1	respiratory_rate	17.23	breaths/min	apple_health_import	2024-01-11 00:00:00+00
7926	1	respiratory_rate	14.35	breaths/min	apple_health_import	2024-01-12 00:00:00+00
7927	1	respiratory_rate	14.30	breaths/min	apple_health_import	2024-01-13 00:00:00+00
7931	1	sleep_hrs	10.82	hours	fitbit_backfill	2024-05-24 00:00:00+00
7932	1	resting_hr	54.00	bpm	fitbit_backfill	2024-05-24 00:00:00+00
7933	1	steps	339.00	count	fitbit_backfill	2024-05-24 00:00:00+00
7935	1	sleep_hrs	10.42	hours	fitbit_backfill	2024-05-25 00:00:00+00
7936	1	resting_hr	53.00	bpm	fitbit_backfill	2024-05-25 00:00:00+00
7937	1	steps	9658.00	count	fitbit_backfill	2024-05-25 00:00:00+00
7938	1	body_fat	2.00	%	apple_health_import	2023-06-06 23:00:00+00
7939	1	cycling_distance	1.39	km	apple_health_import	2022-07-25 23:00:00+00
7940	1	cycling_distance	2.17	km	apple_health_import	2022-07-28 23:00:00+00
7941	1	cycling_distance	8.24	km	apple_health_import	2022-08-01 23:00:00+00
7942	1	cycling_distance	5.98	km	apple_health_import	2022-08-05 23:00:00+00
7943	1	cycling_distance	1.31	km	apple_health_import	2022-08-07 23:00:00+00
7944	1	cycling_distance	1.28	km	apple_health_import	2022-08-11 23:00:00+00
7945	1	cycling_distance	2.39	km	apple_health_import	2022-08-15 23:00:00+00
7946	1	cycling_distance	1.20	km	apple_health_import	2022-08-19 23:00:00+00
7947	1	cycling_distance	1.14	km	apple_health_import	2022-08-30 23:00:00+00
7948	1	cycling_distance	1.97	km	apple_health_import	2022-09-22 23:00:00+00
7949	1	cycling_distance	1.21	km	apple_health_import	2023-06-08 23:00:00+00
7950	1	cycling_distance	1.07	km	apple_health_import	2023-06-12 23:00:00+00
7951	1	cycling_distance	5.35	km	apple_health_import	2023-06-16 23:00:00+00
7952	1	cycling_distance	0.82	km	apple_health_import	2023-06-22 23:00:00+00
7953	1	cycling_distance	2.56	km	apple_health_import	2023-06-29 23:00:00+00
7954	1	cycling_distance	1.33	km	apple_health_import	2023-07-04 23:00:00+00
7955	1	cycling_distance	4.51	km	apple_health_import	2023-07-24 23:00:00+00
7956	1	cycling_distance	1.33	km	apple_health_import	2023-07-27 23:00:00+00
7957	1	cycling_distance	7.71	km	apple_health_import	2023-08-01 23:00:00+00
7958	1	cycling_distance	1.12	km	apple_health_import	2023-08-09 23:00:00+00
7959	1	cycling_distance	2.91	km	apple_health_import	2023-08-18 23:00:00+00
7960	1	cycling_distance	2.42	km	apple_health_import	2023-08-24 23:00:00+00
7961	1	cycling_distance	4.62	km	apple_health_import	2023-08-30 23:00:00+00
7962	1	cycling_distance	10.25	km	apple_health_import	2023-09-01 23:00:00+00
7963	1	cycling_distance	2.45	km	apple_health_import	2023-09-03 23:00:00+00
7964	1	cycling_distance	2.58	km	apple_health_import	2023-09-07 23:00:00+00
7965	1	cycling_distance	1.22	km	apple_health_import	2023-09-13 23:00:00+00
7966	1	cycling_distance	6.78	km	apple_health_import	2023-09-17 23:00:00+00
7967	1	cycling_distance	2.09	km	apple_health_import	2023-09-20 23:00:00+00
7968	1	cycling_distance	2.09	km	apple_health_import	2023-09-26 23:00:00+00
7969	1	cycling_distance	4.58	km	apple_health_import	2023-10-01 23:00:00+00
7970	1	cycling_distance	2.42	km	apple_health_import	2023-10-11 23:00:00+00
7971	1	cycling_distance	3.95	km	apple_health_import	2023-10-17 23:00:00+00
7972	1	cycling_distance	1.61	km	apple_health_import	2023-10-24 23:00:00+00
7973	1	basal_energy	4312.95	kJ	apple_health_import	2022-08-15 23:00:00+00
7974	1	basal_energy	6092.80	kJ	apple_health_import	2022-08-19 23:00:00+00
7975	1	basal_energy	2172.47	kJ	apple_health_import	2022-08-26 23:00:00+00
7976	1	basal_energy	4365.34	kJ	apple_health_import	2022-08-30 23:00:00+00
7977	1	basal_energy	2699.38	kJ	apple_health_import	2022-09-06 23:00:00+00
7978	1	basal_energy	4310.63	kJ	apple_health_import	2022-09-13 23:00:00+00
7979	1	basal_energy	5925.34	kJ	apple_health_import	2022-09-23 23:00:00+00
7980	1	basal_energy	5468.18	kJ	apple_health_import	2022-09-29 23:00:00+00
7981	1	basal_energy	6867.82	kJ	apple_health_import	2022-10-06 23:00:00+00
7982	1	basal_energy	7132.90	kJ	apple_health_import	2022-10-20 23:00:00+00
7983	1	basal_energy	4401.35	kJ	apple_health_import	2022-10-29 23:00:00+00
7984	1	basal_energy	1978.44	kJ	apple_health_import	2023-03-29 23:00:00+00
7985	1	basal_energy	4457.05	kJ	apple_health_import	2023-04-07 23:00:00+00
7986	1	basal_energy	5789.94	kJ	apple_health_import	2023-04-15 23:00:00+00
7987	1	basal_energy	6.05	kJ	apple_health_import	2023-04-21 23:00:00+00
7988	1	basal_energy	6292.21	kJ	apple_health_import	2023-06-13 23:00:00+00
7989	1	basal_energy	6937.69	kJ	apple_health_import	2023-07-04 23:00:00+00
7990	1	basal_energy	6228.40	kJ	apple_health_import	2023-07-15 23:00:00+00
7991	1	basal_energy	2757.79	kJ	apple_health_import	2023-07-21 23:00:00+00
7992	1	basal_energy	5856.92	kJ	apple_health_import	2023-07-28 23:00:00+00
7993	1	basal_energy	1583.03	kJ	apple_health_import	2023-08-02 23:00:00+00
7994	1	basal_energy	2058.05	kJ	apple_health_import	2023-08-11 23:00:00+00
7928	1	sleep_hrs	8.17	hours	fitbit_backfill	2024-05-23 00:00:00+00
7929	1	resting_hr	55.00	bpm	fitbit_backfill	2024-05-23 00:00:00+00
7930	1	steps	5115.00	count	fitbit_backfill	2024-05-23 00:00:00+00
7934	1	steps	412.00	steps	fitbit-auto	2026-05-03 20:19:29.029478+00
7995	1	basal_energy	6874.24	kJ	apple_health_import	2023-09-13 23:00:00+00
7996	1	basal_energy	4605.53	kJ	apple_health_import	2023-10-02 23:00:00+00
7997	1	basal_energy	1146.08	kJ	apple_health_import	2023-10-05 23:00:00+00
7998	1	basal_energy	2448.35	kJ	apple_health_import	2023-10-17 23:00:00+00
7999	1	basal_energy	3707.48	kJ	apple_health_import	2023-10-26 23:00:00+00
8000	1	active_energy	3.65	kJ	apple_health_import	2022-08-09 23:00:00+00
8001	1	active_energy	284.56	kJ	apple_health_import	2022-08-15 23:00:00+00
8002	1	active_energy	746.75	kJ	apple_health_import	2022-08-19 23:00:00+00
8003	1	active_energy	100.99	kJ	apple_health_import	2022-08-26 23:00:00+00
8004	1	active_energy	553.30	kJ	apple_health_import	2022-08-30 23:00:00+00
8005	1	active_energy	376.55	kJ	apple_health_import	2022-09-06 23:00:00+00
8006	1	active_energy	728.08	kJ	apple_health_import	2022-09-13 23:00:00+00
8007	1	active_energy	650.28	kJ	apple_health_import	2022-09-23 23:00:00+00
8008	1	active_energy	1802.47	kJ	apple_health_import	2022-09-29 23:00:00+00
8009	1	active_energy	1337.57	kJ	apple_health_import	2022-10-06 23:00:00+00
8010	1	active_energy	2389.22	kJ	apple_health_import	2022-10-20 23:00:00+00
8011	1	active_energy	293.72	kJ	apple_health_import	2022-10-29 23:00:00+00
8012	1	active_energy	1451.85	kJ	apple_health_import	2023-03-31 23:00:00+00
8013	1	active_energy	1736.36	kJ	apple_health_import	2023-05-01 23:00:00+00
8014	1	active_energy	878.64	kJ	apple_health_import	2023-05-12 23:00:00+00
8015	1	active_energy	3029.22	kJ	apple_health_import	2023-10-28 23:00:00+00
8016	1	vo2_max	34.32	mL/kg/min	apple_health_import	2022-08-01 23:00:00+00
8017	1	vo2_max	35.61	mL/kg/min	apple_health_import	2022-08-18 23:00:00+00
8018	1	vo2_max	35.64	mL/kg/min	apple_health_import	2022-08-29 23:00:00+00
8019	1	vo2_max	37.08	mL/kg/min	apple_health_import	2022-09-05 23:00:00+00
8020	1	vo2_max	41.86	mL/kg/min	apple_health_import	2022-09-13 23:00:00+00
8021	1	vo2_max	42.19	mL/kg/min	apple_health_import	2022-09-17 23:00:00+00
8022	1	vo2_max	42.59	mL/kg/min	apple_health_import	2022-09-19 23:00:00+00
8023	1	vo2_max	41.49	mL/kg/min	apple_health_import	2022-09-22 23:00:00+00
8024	1	vo2_max	42.31	mL/kg/min	apple_health_import	2022-09-26 23:00:00+00
8025	1	vo2_max	42.20	mL/kg/min	apple_health_import	2022-09-29 23:00:00+00
8026	1	vo2_max	39.63	mL/kg/min	apple_health_import	2022-10-06 23:00:00+00
8027	1	vo2_max	39.05	mL/kg/min	apple_health_import	2022-10-10 23:00:00+00
8028	1	vo2_max	38.80	mL/kg/min	apple_health_import	2022-10-12 23:00:00+00
8029	1	vo2_max	39.21	mL/kg/min	apple_health_import	2022-10-14 23:00:00+00
8030	1	vo2_max	39.03	mL/kg/min	apple_health_import	2022-10-16 23:00:00+00
8031	1	vo2_max	38.96	mL/kg/min	apple_health_import	2022-10-20 23:00:00+00
8032	1	vo2_max	41.84	mL/kg/min	apple_health_import	2023-03-28 23:00:00+00
8033	1	vo2_max	42.35	mL/kg/min	apple_health_import	2023-04-05 23:00:00+00
8034	1	vo2_max	42.02	mL/kg/min	apple_health_import	2023-06-23 23:00:00+00
8035	1	vo2_max	42.06	mL/kg/min	apple_health_import	2023-07-01 23:00:00+00
8036	1	vo2_max	41.47	mL/kg/min	apple_health_import	2023-07-10 23:00:00+00
8037	1	vo2_max	41.04	mL/kg/min	apple_health_import	2023-07-17 23:00:00+00
8038	1	vo2_max	40.97	mL/kg/min	apple_health_import	2023-08-05 23:00:00+00
8039	1	vo2_max	41.08	mL/kg/min	apple_health_import	2023-08-25 23:00:00+00
8040	1	vo2_max	41.70	mL/kg/min	apple_health_import	2023-09-22 23:00:00+00
8041	1	vo2_max	42.11	mL/kg/min	apple_health_import	2023-09-30 23:00:00+00
8042	1	vo2_max	42.37	mL/kg/min	apple_health_import	2023-10-08 23:00:00+00
8043	1	vo2_max	41.70	mL/kg/min	apple_health_import	2023-10-11 23:00:00+00
8044	1	vo2_max	39.08	mL/kg/min	apple_health_import	2023-10-22 23:00:00+00
8045	1	vo2_max	38.92	mL/kg/min	apple_health_import	2023-10-25 23:00:00+00
8046	1	flights_climbed	1.00	count	apple_health_import	2017-08-06 23:00:00+00
8047	1	flights_climbed	11.00	count	apple_health_import	2017-08-21 23:00:00+00
8048	1	flights_climbed	6.00	count	apple_health_import	2017-08-30 23:00:00+00
8049	1	flights_climbed	3.00	count	apple_health_import	2017-09-04 23:00:00+00
8050	1	flights_climbed	4.00	count	apple_health_import	2017-09-06 23:00:00+00
8051	1	flights_climbed	13.00	count	apple_health_import	2017-09-11 23:00:00+00
8052	1	flights_climbed	35.00	count	apple_health_import	2017-09-13 23:00:00+00
8053	1	flights_climbed	6.00	count	apple_health_import	2017-09-20 23:00:00+00
8054	1	flights_climbed	6.00	count	apple_health_import	2017-09-27 23:00:00+00
8055	1	flights_climbed	5.00	count	apple_health_import	2017-10-04 23:00:00+00
8056	1	flights_climbed	74.00	count	apple_health_import	2017-10-11 23:00:00+00
8057	1	flights_climbed	44.00	count	apple_health_import	2017-10-18 23:00:00+00
8058	1	flights_climbed	16.00	count	apple_health_import	2018-06-13 23:00:00+00
8059	1	flights_climbed	6.00	count	apple_health_import	2018-06-19 23:00:00+00
8060	1	flights_climbed	17.00	count	apple_health_import	2018-06-25 23:00:00+00
8061	1	flights_climbed	6.00	count	apple_health_import	2018-07-04 23:00:00+00
8062	1	flights_climbed	7.00	count	apple_health_import	2018-07-11 23:00:00+00
8063	1	flights_climbed	34.00	count	apple_health_import	2018-07-14 23:00:00+00
8064	1	flights_climbed	5.00	count	apple_health_import	2018-08-10 23:00:00+00
8065	1	flights_climbed	28.00	count	apple_health_import	2018-09-09 23:00:00+00
8066	1	flights_climbed	25.00	count	apple_health_import	2018-09-12 23:00:00+00
8067	1	flights_climbed	14.00	count	apple_health_import	2018-09-27 23:00:00+00
8068	1	flights_climbed	7.00	count	apple_health_import	2018-10-17 23:00:00+00
8069	1	flights_climbed	50.40	count	apple_health_import	2018-10-25 23:00:00+00
8070	1	flights_climbed	8.00	count	apple_health_import	2019-03-31 23:00:00+00
8071	1	flights_climbed	22.00	count	apple_health_import	2019-04-07 23:00:00+00
8072	1	flights_climbed	27.00	count	apple_health_import	2019-04-14 23:00:00+00
8073	1	flights_climbed	2.47	count	apple_health_import	2019-04-19 23:00:00+00
8074	1	flights_climbed	12.00	count	apple_health_import	2019-04-29 23:00:00+00
8075	1	flights_climbed	34.00	count	apple_health_import	2019-05-02 23:00:00+00
8076	1	flights_climbed	10.00	count	apple_health_import	2019-05-09 23:00:00+00
8077	1	flights_climbed	1.00	count	apple_health_import	2019-05-17 23:00:00+00
8078	1	flights_climbed	1.00	count	apple_health_import	2019-05-19 23:00:00+00
8079	1	flights_climbed	1.87	count	apple_health_import	2019-05-25 23:00:00+00
8080	1	flights_climbed	2.00	count	apple_health_import	2019-06-04 23:00:00+00
8081	1	flights_climbed	5.00	count	apple_health_import	2019-06-11 23:00:00+00
8082	1	flights_climbed	6.00	count	apple_health_import	2019-06-14 23:00:00+00
8083	1	flights_climbed	4.00	count	apple_health_import	2019-06-20 23:00:00+00
8084	1	flights_climbed	12.00	count	apple_health_import	2019-06-23 23:00:00+00
8085	1	flights_climbed	1.00	count	apple_health_import	2019-06-26 23:00:00+00
8086	1	flights_climbed	6.00	count	apple_health_import	2019-07-04 23:00:00+00
8087	1	flights_climbed	1.00	count	apple_health_import	2019-07-07 23:00:00+00
8088	1	flights_climbed	0.15	count	apple_health_import	2019-07-11 23:00:00+00
8089	1	flights_climbed	2.00	count	apple_health_import	2019-07-20 23:00:00+00
8090	1	flights_climbed	1.00	count	apple_health_import	2019-07-25 23:00:00+00
8091	1	flights_climbed	6.00	count	apple_health_import	2019-08-01 23:00:00+00
8092	1	flights_climbed	1.00	count	apple_health_import	2019-08-04 23:00:00+00
8093	1	flights_climbed	3.00	count	apple_health_import	2019-08-11 23:00:00+00
8094	1	flights_climbed	22.00	count	apple_health_import	2019-08-13 23:00:00+00
8095	1	flights_climbed	1.00	count	apple_health_import	2019-08-17 23:00:00+00
8096	1	flights_climbed	2.00	count	apple_health_import	2019-08-19 23:00:00+00
8097	1	flights_climbed	2.00	count	apple_health_import	2019-08-21 23:00:00+00
8098	1	flights_climbed	2.00	count	apple_health_import	2019-08-27 23:00:00+00
8099	1	flights_climbed	11.00	count	apple_health_import	2019-09-01 23:00:00+00
8100	1	flights_climbed	8.00	count	apple_health_import	2019-09-05 23:00:00+00
8101	1	flights_climbed	5.72	count	apple_health_import	2019-09-08 23:00:00+00
8102	1	flights_climbed	1.00	count	apple_health_import	2019-09-10 23:00:00+00
8103	1	flights_climbed	2.00	count	apple_health_import	2019-09-17 23:00:00+00
8104	1	flights_climbed	20.00	count	apple_health_import	2019-09-19 23:00:00+00
8105	1	flights_climbed	1.00	count	apple_health_import	2019-09-24 23:00:00+00
8106	1	flights_climbed	1.00	count	apple_health_import	2019-09-29 23:00:00+00
8107	1	flights_climbed	1.00	count	apple_health_import	2019-10-07 23:00:00+00
8108	1	flights_climbed	1.00	count	apple_health_import	2019-10-11 23:00:00+00
8109	1	flights_climbed	4.00	count	apple_health_import	2019-10-13 23:00:00+00
8110	1	flights_climbed	1.00	count	apple_health_import	2019-10-15 23:00:00+00
8111	1	flights_climbed	3.00	count	apple_health_import	2019-10-17 23:00:00+00
8112	1	flights_climbed	1.00	count	apple_health_import	2020-04-03 23:00:00+00
8113	1	flights_climbed	1.00	count	apple_health_import	2020-04-07 23:00:00+00
8114	1	flights_climbed	2.00	count	apple_health_import	2020-04-12 23:00:00+00
8115	1	flights_climbed	1.00	count	apple_health_import	2020-04-18 23:00:00+00
8116	1	flights_climbed	3.00	count	apple_health_import	2020-04-20 23:00:00+00
8117	1	flights_climbed	3.00	count	apple_health_import	2020-05-03 23:00:00+00
8118	1	flights_climbed	2.00	count	apple_health_import	2020-05-06 23:00:00+00
8119	1	flights_climbed	1.00	count	apple_health_import	2020-05-09 23:00:00+00
8120	1	flights_climbed	1.00	count	apple_health_import	2020-05-14 23:00:00+00
8121	1	flights_climbed	1.00	count	apple_health_import	2020-05-20 23:00:00+00
8122	1	flights_climbed	1.00	count	apple_health_import	2020-05-27 23:00:00+00
8123	1	flights_climbed	1.00	count	apple_health_import	2020-06-02 23:00:00+00
8124	1	flights_climbed	1.00	count	apple_health_import	2020-06-09 23:00:00+00
8125	1	flights_climbed	1.00	count	apple_health_import	2020-06-25 23:00:00+00
8126	1	flights_climbed	1.00	count	apple_health_import	2020-06-28 23:00:00+00
8127	1	flights_climbed	1.00	count	apple_health_import	2020-07-03 23:00:00+00
8128	1	flights_climbed	1.00	count	apple_health_import	2020-07-11 23:00:00+00
8129	1	flights_climbed	1.00	count	apple_health_import	2020-07-21 23:00:00+00
8130	1	flights_climbed	1.00	count	apple_health_import	2020-07-25 23:00:00+00
8131	1	flights_climbed	10.00	count	apple_health_import	2020-07-27 23:00:00+00
8132	1	flights_climbed	3.00	count	apple_health_import	2020-08-02 23:00:00+00
8133	1	flights_climbed	3.00	count	apple_health_import	2020-08-14 23:00:00+00
8134	1	flights_climbed	9.00	count	apple_health_import	2020-08-18 23:00:00+00
8135	1	flights_climbed	1.00	count	apple_health_import	2020-08-21 23:00:00+00
8136	1	flights_climbed	1.00	count	apple_health_import	2020-08-23 23:00:00+00
8137	1	flights_climbed	4.00	count	apple_health_import	2020-08-25 23:00:00+00
8138	1	flights_climbed	2.00	count	apple_health_import	2020-09-03 23:00:00+00
8139	1	flights_climbed	1.00	count	apple_health_import	2020-09-07 23:00:00+00
8140	1	flights_climbed	2.00	count	apple_health_import	2020-09-10 23:00:00+00
8141	1	flights_climbed	1.00	count	apple_health_import	2020-09-14 23:00:00+00
8142	1	flights_climbed	2.00	count	apple_health_import	2020-09-16 23:00:00+00
8143	1	flights_climbed	2.00	count	apple_health_import	2020-10-01 23:00:00+00
8144	1	flights_climbed	9.00	count	apple_health_import	2020-10-09 23:00:00+00
8145	1	flights_climbed	30.00	count	apple_health_import	2020-10-21 23:00:00+00
8146	1	flights_climbed	4.00	count	apple_health_import	2020-10-24 23:00:00+00
8147	1	flights_climbed	1.00	count	apple_health_import	2021-03-30 23:00:00+00
8148	1	flights_climbed	3.00	count	apple_health_import	2022-08-20 23:00:00+00
8149	1	flights_climbed	1.00	count	apple_health_import	2022-09-05 23:00:00+00
8150	1	flights_climbed	4.00	count	apple_health_import	2022-10-06 23:00:00+00
8151	1	flights_climbed	1.00	count	apple_health_import	2022-10-29 23:00:00+00
8152	1	flights_climbed	1.00	count	apple_health_import	2023-03-31 23:00:00+00
8153	1	flights_climbed	3.00	count	apple_health_import	2023-04-07 23:00:00+00
8154	1	flights_climbed	6.00	count	apple_health_import	2023-04-12 23:00:00+00
8155	1	flights_climbed	6.00	count	apple_health_import	2023-04-20 23:00:00+00
8156	1	flights_climbed	6.00	count	apple_health_import	2023-05-01 23:00:00+00
8157	1	flights_climbed	12.00	count	apple_health_import	2023-05-06 23:00:00+00
8158	1	flights_climbed	5.00	count	apple_health_import	2023-05-20 23:00:00+00
8159	1	flights_climbed	4.00	count	apple_health_import	2023-05-23 23:00:00+00
8160	1	flights_climbed	5.99	count	apple_health_import	2023-06-12 23:00:00+00
8161	1	flights_climbed	2.00	count	apple_health_import	2023-06-14 23:00:00+00
8162	1	flights_climbed	7.33	count	apple_health_import	2023-07-10 23:00:00+00
8163	1	flights_climbed	2.00	count	apple_health_import	2023-07-12 23:00:00+00
8164	1	flights_climbed	7.52	count	apple_health_import	2023-07-15 23:00:00+00
8165	1	flights_climbed	2.00	count	apple_health_import	2023-08-24 23:00:00+00
8166	1	flights_climbed	2.00	count	apple_health_import	2023-09-15 23:00:00+00
8167	1	flights_climbed	12.00	count	apple_health_import	2023-09-18 23:00:00+00
8168	1	flights_climbed	2.00	count	apple_health_import	2023-09-29 23:00:00+00
8169	1	flights_climbed	1.00	count	apple_health_import	2023-10-08 23:00:00+00
8170	1	flights_climbed	7.00	count	apple_health_import	2023-10-28 23:00:00+00
8171	1	walking_distance	4.45	km	apple_health_import	2016-05-19 23:00:00+00
8172	1	walking_distance	1.08	km	apple_health_import	2016-05-27 23:00:00+00
8173	1	walking_distance	1.36	km	apple_health_import	2016-06-01 23:00:00+00
8174	1	walking_distance	1.16	km	apple_health_import	2016-06-03 23:00:00+00
8175	1	walking_distance	4.42	km	apple_health_import	2016-07-13 23:00:00+00
8176	1	walking_distance	0.54	km	apple_health_import	2016-09-04 23:00:00+00
8177	1	walking_distance	0.02	km	apple_health_import	2017-06-11 23:00:00+00
8178	1	walking_distance	0.03	km	apple_health_import	2017-06-20 23:00:00+00
8179	1	walking_distance	0.03	km	apple_health_import	2017-06-27 23:00:00+00
8180	1	walking_distance	0.00	km	apple_health_import	2017-07-06 23:00:00+00
8181	1	walking_distance	0.01	km	apple_health_import	2017-07-12 23:00:00+00
8182	1	walking_distance	0.01	km	apple_health_import	2017-07-14 23:00:00+00
8183	1	walking_distance	0.03	km	apple_health_import	2017-07-21 23:00:00+00
8184	1	walking_distance	0.01	km	apple_health_import	2017-07-30 23:00:00+00
8185	1	walking_distance	0.16	km	apple_health_import	2017-08-09 23:00:00+00
8186	1	walking_distance	0.02	km	apple_health_import	2017-08-13 23:00:00+00
8187	1	walking_distance	0.00	km	apple_health_import	2017-08-15 23:00:00+00
8188	1	walking_distance	0.70	km	apple_health_import	2017-08-25 23:00:00+00
8189	1	walking_distance	0.04	km	apple_health_import	2017-09-07 23:00:00+00
8190	1	walking_distance	0.02	km	apple_health_import	2017-09-23 23:00:00+00
8191	1	walking_distance	0.01	km	apple_health_import	2017-09-28 23:00:00+00
8192	1	walking_distance	0.18	km	apple_health_import	2017-10-05 23:00:00+00
8193	1	walking_distance	2.72	km	apple_health_import	2017-10-18 23:00:00+00
8194	1	walking_distance	0.01	km	apple_health_import	2017-10-22 23:00:00+00
8195	1	walking_distance	0.18	km	apple_health_import	2017-10-28 23:00:00+00
8196	1	walking_distance	3.51	km	apple_health_import	2018-03-28 23:00:00+00
8197	1	walking_distance	0.02	km	apple_health_import	2018-04-04 23:00:00+00
8198	1	walking_distance	0.04	km	apple_health_import	2018-04-08 23:00:00+00
8199	1	walking_distance	0.02	km	apple_health_import	2018-04-10 23:00:00+00
8200	1	walking_distance	0.00	km	apple_health_import	2018-04-20 23:00:00+00
8201	1	walking_distance	2.64	km	apple_health_import	2018-04-25 23:00:00+00
8202	1	walking_distance	0.01	km	apple_health_import	2018-05-04 23:00:00+00
8203	1	walking_distance	1.36	km	apple_health_import	2018-05-09 23:00:00+00
8204	1	walking_distance	0.19	km	apple_health_import	2018-05-16 23:00:00+00
8205	1	walking_distance	0.02	km	apple_health_import	2018-05-18 23:00:00+00
8206	1	walking_distance	0.01	km	apple_health_import	2018-05-24 23:00:00+00
8207	1	walking_distance	0.31	km	apple_health_import	2018-06-02 23:00:00+00
8208	1	walking_distance	1.99	km	apple_health_import	2018-06-05 23:00:00+00
8209	1	walking_distance	0.01	km	apple_health_import	2018-06-14 23:00:00+00
8210	1	walking_distance	2.56	km	apple_health_import	2018-06-19 23:00:00+00
8211	1	walking_distance	0.02	km	apple_health_import	2018-06-27 23:00:00+00
8212	1	walking_distance	1.71	km	apple_health_import	2018-06-29 23:00:00+00
8213	1	walking_distance	3.28	km	apple_health_import	2018-07-04 23:00:00+00
8214	1	walking_distance	0.02	km	apple_health_import	2018-07-07 23:00:00+00
8215	1	walking_distance	4.09	km	apple_health_import	2018-07-14 23:00:00+00
8216	1	walking_distance	0.01	km	apple_health_import	2018-07-17 23:00:00+00
8217	1	walking_distance	0.02	km	apple_health_import	2018-07-19 23:00:00+00
8218	1	walking_distance	0.00	km	apple_health_import	2018-07-27 23:00:00+00
8219	1	walking_distance	0.01	km	apple_health_import	2018-07-31 23:00:00+00
8220	1	walking_distance	0.05	km	apple_health_import	2018-08-08 23:00:00+00
8221	1	walking_distance	0.01	km	apple_health_import	2018-08-11 23:00:00+00
8222	1	walking_distance	0.01	km	apple_health_import	2018-08-24 23:00:00+00
8223	1	walking_distance	0.02	km	apple_health_import	2018-09-06 23:00:00+00
8224	1	walking_distance	2.76	km	apple_health_import	2018-09-09 23:00:00+00
8225	1	walking_distance	0.13	km	apple_health_import	2018-09-16 23:00:00+00
8226	1	walking_distance	1.72	km	apple_health_import	2018-09-27 23:00:00+00
8227	1	walking_distance	0.02	km	apple_health_import	2018-10-18 23:00:00+00
8228	1	walking_distance	0.02	km	apple_health_import	2018-10-27 23:00:00+00
8229	1	walking_distance	6.31	km	apple_health_import	2019-05-02 23:00:00+00
8230	1	walking_distance	4.27	km	apple_health_import	2019-05-09 23:00:00+00
8231	1	walking_distance	0.05	km	apple_health_import	2019-05-17 23:00:00+00
8232	1	walking_distance	0.00	km	apple_health_import	2019-05-20 23:00:00+00
8233	1	walking_distance	0.16	km	apple_health_import	2019-05-30 23:00:00+00
8234	1	walking_distance	0.45	km	apple_health_import	2019-06-14 23:00:00+00
8235	1	walking_distance	0.10	km	apple_health_import	2019-07-11 23:00:00+00
8236	1	walking_distance	0.24	km	apple_health_import	2019-07-17 23:00:00+00
8237	1	walking_distance	0.02	km	apple_health_import	2019-07-27 23:00:00+00
8238	1	walking_distance	0.59	km	apple_health_import	2019-08-01 23:00:00+00
8239	1	walking_distance	0.18	km	apple_health_import	2019-08-08 23:00:00+00
8240	1	walking_distance	0.02	km	apple_health_import	2019-08-17 23:00:00+00
8241	1	walking_distance	0.03	km	apple_health_import	2019-08-23 23:00:00+00
8242	1	walking_distance	0.01	km	apple_health_import	2019-08-25 23:00:00+00
8243	1	walking_distance	0.03	km	apple_health_import	2019-08-27 23:00:00+00
8244	1	walking_distance	1.16	km	apple_health_import	2019-09-01 23:00:00+00
8245	1	walking_distance	0.00	km	apple_health_import	2019-09-11 23:00:00+00
8246	1	walking_distance	0.01	km	apple_health_import	2019-10-02 23:00:00+00
8247	1	walking_distance	0.00	km	apple_health_import	2019-10-09 23:00:00+00
8248	1	walking_distance	3.34	km	apple_health_import	2019-10-17 23:00:00+00
8249	1	walking_distance	0.01	km	apple_health_import	2019-10-19 23:00:00+00
8250	1	walking_distance	0.08	km	apple_health_import	2019-10-21 23:00:00+00
8251	1	walking_distance	0.04	km	apple_health_import	2019-10-23 23:00:00+00
8252	1	walking_distance	0.16	km	apple_health_import	2019-10-26 23:00:00+00
8253	1	walking_distance	0.09	km	apple_health_import	2020-04-03 23:00:00+00
8254	1	walking_distance	0.03	km	apple_health_import	2020-04-07 23:00:00+00
8255	1	walking_distance	0.18	km	apple_health_import	2020-04-12 23:00:00+00
8256	1	walking_distance	0.00	km	apple_health_import	2020-04-14 23:00:00+00
8257	1	walking_distance	0.19	km	apple_health_import	2020-04-18 23:00:00+00
8258	1	walking_distance	0.18	km	apple_health_import	2020-04-20 23:00:00+00
8259	1	walking_distance	0.06	km	apple_health_import	2020-04-25 23:00:00+00
8260	1	walking_distance	0.06	km	apple_health_import	2020-04-28 23:00:00+00
8261	1	walking_distance	0.08	km	apple_health_import	2020-05-14 23:00:00+00
8262	1	walking_distance	0.01	km	apple_health_import	2020-05-23 23:00:00+00
8263	1	walking_distance	0.07	km	apple_health_import	2020-05-27 23:00:00+00
8264	1	walking_distance	0.08	km	apple_health_import	2020-06-02 23:00:00+00
8265	1	walking_distance	0.02	km	apple_health_import	2020-06-05 23:00:00+00
8266	1	walking_distance	0.05	km	apple_health_import	2020-06-09 23:00:00+00
8267	1	walking_distance	0.00	km	apple_health_import	2020-06-18 23:00:00+00
8268	1	walking_distance	0.00	km	apple_health_import	2020-06-21 23:00:00+00
8269	1	walking_distance	0.13	km	apple_health_import	2020-06-25 23:00:00+00
8270	1	walking_distance	0.03	km	apple_health_import	2020-06-29 23:00:00+00
8271	1	walking_distance	0.06	km	apple_health_import	2020-07-05 23:00:00+00
8272	1	walking_distance	0.00	km	apple_health_import	2020-07-07 23:00:00+00
8273	1	walking_distance	0.01	km	apple_health_import	2020-07-12 23:00:00+00
8274	1	walking_distance	0.01	km	apple_health_import	2020-07-16 23:00:00+00
8275	1	walking_distance	0.06	km	apple_health_import	2020-07-21 23:00:00+00
8276	1	walking_distance	0.03	km	apple_health_import	2020-07-25 23:00:00+00
8277	1	walking_distance	0.14	km	apple_health_import	2020-08-14 23:00:00+00
8278	1	walking_distance	0.55	km	apple_health_import	2020-08-21 23:00:00+00
8279	1	walking_distance	2.00	km	apple_health_import	2020-08-25 23:00:00+00
8280	1	walking_distance	0.23	km	apple_health_import	2020-09-10 23:00:00+00
8281	1	walking_distance	8.01	km	apple_health_import	2020-10-24 23:00:00+00
8282	1	walking_distance	1.87	km	apple_health_import	2021-03-30 23:00:00+00
8283	1	walking_distance	0.40	km	apple_health_import	2022-10-29 23:00:00+00
8284	1	walking_distance	7.70	km	apple_health_import	2023-05-01 23:00:00+00
8285	1	walking_distance	6.80	km	apple_health_import	2023-10-28 23:00:00+00
8286	1	weight	56.00	kg	apple_health_import	2017-08-20 23:00:00+00
8287	1	weight	65.00	kg	apple_health_import	2022-07-13 23:00:00+00
8288	1	weight	65.00	kg	apple_health_import	2022-07-26 23:00:00+00
8289	1	weight	59.00	kg	apple_health_import	2023-09-18 23:00:00+00
8290	1	resting_hr	50.00	bpm	apple_health_import	2022-07-20 23:00:00+00
8291	1	resting_hr	53.00	bpm	apple_health_import	2022-07-24 23:00:00+00
8292	1	resting_hr	43.00	bpm	apple_health_import	2022-08-07 23:00:00+00
8293	1	resting_hr	55.00	bpm	apple_health_import	2022-08-14 23:00:00+00
8294	1	resting_hr	56.00	bpm	apple_health_import	2022-08-18 23:00:00+00
8295	1	resting_hr	39.00	bpm	apple_health_import	2022-08-26 23:00:00+00
8296	1	resting_hr	42.00	bpm	apple_health_import	2022-08-30 23:00:00+00
8297	1	resting_hr	56.00	bpm	apple_health_import	2022-09-05 23:00:00+00
8298	1	resting_hr	49.00	bpm	apple_health_import	2022-09-13 23:00:00+00
8299	1	resting_hr	54.00	bpm	apple_health_import	2022-09-19 23:00:00+00
8300	1	resting_hr	50.00	bpm	apple_health_import	2022-09-23 23:00:00+00
8301	1	resting_hr	66.00	bpm	apple_health_import	2022-09-29 23:00:00+00
8302	1	resting_hr	66.00	bpm	apple_health_import	2022-10-06 23:00:00+00
8303	1	resting_hr	64.00	bpm	apple_health_import	2022-10-10 23:00:00+00
8304	1	resting_hr	53.00	bpm	apple_health_import	2022-10-20 23:00:00+00
8305	1	resting_hr	55.00	bpm	apple_health_import	2022-10-29 23:00:00+00
8306	1	resting_hr	65.00	bpm	apple_health_import	2023-03-29 23:00:00+00
8307	1	resting_hr	53.00	bpm	apple_health_import	2023-04-07 23:00:00+00
8308	1	resting_hr	41.00	bpm	apple_health_import	2023-06-12 23:00:00+00
8309	1	resting_hr	52.00	bpm	apple_health_import	2023-06-29 23:00:00+00
8310	1	resting_hr	44.00	bpm	apple_health_import	2023-07-01 23:00:00+00
8311	1	resting_hr	43.00	bpm	apple_health_import	2023-07-04 23:00:00+00
8312	1	resting_hr	65.00	bpm	apple_health_import	2023-07-10 23:00:00+00
8313	1	resting_hr	79.00	bpm	apple_health_import	2023-07-15 23:00:00+00
8314	1	resting_hr	50.00	bpm	apple_health_import	2023-07-20 23:00:00+00
8315	1	resting_hr	60.00	bpm	apple_health_import	2023-07-24 23:00:00+00
8316	1	resting_hr	45.00	bpm	apple_health_import	2023-07-27 23:00:00+00
8317	1	resting_hr	46.00	bpm	apple_health_import	2023-08-02 23:00:00+00
8318	1	resting_hr	64.00	bpm	apple_health_import	2023-08-11 23:00:00+00
8319	1	resting_hr	46.00	bpm	apple_health_import	2023-09-08 23:00:00+00
8320	1	resting_hr	44.00	bpm	apple_health_import	2023-09-13 23:00:00+00
8321	1	resting_hr	42.00	bpm	apple_health_import	2023-09-26 23:00:00+00
8322	1	resting_hr	55.00	bpm	apple_health_import	2023-10-02 23:00:00+00
8323	1	resting_hr	42.00	bpm	apple_health_import	2023-10-09 23:00:00+00
8324	1	resting_hr	47.00	bpm	apple_health_import	2023-10-11 23:00:00+00
8325	1	resting_hr	51.00	bpm	apple_health_import	2023-10-13 23:00:00+00
8326	1	resting_hr	58.00	bpm	apple_health_import	2023-10-17 23:00:00+00
8327	1	resting_hr	62.00	bpm	apple_health_import	2023-10-25 23:00:00+00
8328	1	hrv	64.89	ms	apple_health_import	2022-07-20 23:00:00+00
8329	1	hrv	76.15	ms	apple_health_import	2022-08-07 23:00:00+00
8330	1	hrv	75.30	ms	apple_health_import	2022-08-14 23:00:00+00
8331	1	hrv	124.74	ms	apple_health_import	2022-08-19 23:00:00+00
8332	1	hrv	71.12	ms	apple_health_import	2022-08-26 23:00:00+00
8333	1	hrv	74.83	ms	apple_health_import	2022-08-30 23:00:00+00
8334	1	hrv	63.19	ms	apple_health_import	2022-09-06 23:00:00+00
8335	1	hrv	82.33	ms	apple_health_import	2022-09-13 23:00:00+00
8336	1	hrv	59.87	ms	apple_health_import	2022-09-23 23:00:00+00
8337	1	hrv	43.81	ms	apple_health_import	2022-09-29 23:00:00+00
8338	1	hrv	43.47	ms	apple_health_import	2022-10-06 23:00:00+00
8339	1	hrv	87.21	ms	apple_health_import	2022-10-20 23:00:00+00
8340	1	hrv	56.23	ms	apple_health_import	2022-10-29 23:00:00+00
8341	1	hrv	26.72	ms	apple_health_import	2023-03-29 23:00:00+00
8342	1	hrv	56.63	ms	apple_health_import	2023-04-07 23:00:00+00
8343	1	hrv	69.34	ms	apple_health_import	2023-06-12 23:00:00+00
8344	1	hrv	77.97	ms	apple_health_import	2023-07-01 23:00:00+00
8345	1	hrv	53.15	ms	apple_health_import	2023-07-04 23:00:00+00
8346	1	hrv	23.37	ms	apple_health_import	2023-07-11 23:00:00+00
8347	1	hrv	39.82	ms	apple_health_import	2023-07-15 23:00:00+00
8348	1	hrv	50.49	ms	apple_health_import	2023-07-21 23:00:00+00
8349	1	hrv	64.83	ms	apple_health_import	2023-07-28 23:00:00+00
8350	1	hrv	76.50	ms	apple_health_import	2023-08-02 23:00:00+00
8351	1	hrv	63.28	ms	apple_health_import	2023-08-11 23:00:00+00
8352	1	hrv	61.43	ms	apple_health_import	2023-09-08 23:00:00+00
8353	1	hrv	92.39	ms	apple_health_import	2023-09-13 23:00:00+00
8354	1	hrv	81.39	ms	apple_health_import	2023-09-26 23:00:00+00
8355	1	hrv	99.53	ms	apple_health_import	2023-10-02 23:00:00+00
8356	1	hrv	97.80	ms	apple_health_import	2023-10-11 23:00:00+00
8357	1	hrv	117.16	ms	apple_health_import	2023-10-13 23:00:00+00
8358	1	hrv	97.07	ms	apple_health_import	2023-10-17 23:00:00+00
8359	1	hrv	66.01	ms	apple_health_import	2023-10-25 23:00:00+00
8360	1	steps	5625.00	count	apple_health_import	2016-05-19 23:00:00+00
8361	1	steps	1370.00	count	apple_health_import	2016-05-27 23:00:00+00
8362	1	steps	1663.00	count	apple_health_import	2016-06-01 23:00:00+00
8363	1	steps	1472.00	count	apple_health_import	2016-06-03 23:00:00+00
8364	1	steps	5717.00	count	apple_health_import	2016-07-13 23:00:00+00
8365	1	steps	627.00	count	apple_health_import	2016-09-04 23:00:00+00
8366	1	steps	29.00	count	apple_health_import	2017-06-11 23:00:00+00
8367	1	steps	44.00	count	apple_health_import	2017-06-20 23:00:00+00
8368	1	steps	58.00	count	apple_health_import	2017-06-27 23:00:00+00
8369	1	steps	13.00	count	apple_health_import	2017-07-06 23:00:00+00
8370	1	steps	18.00	count	apple_health_import	2017-07-12 23:00:00+00
8371	1	steps	15.00	count	apple_health_import	2017-07-14 23:00:00+00
8372	1	steps	54.00	count	apple_health_import	2017-07-21 23:00:00+00
8373	1	steps	15.00	count	apple_health_import	2017-07-30 23:00:00+00
8374	1	steps	226.00	count	apple_health_import	2017-08-09 23:00:00+00
8375	1	steps	52.00	count	apple_health_import	2017-08-13 23:00:00+00
8376	1	steps	8.00	count	apple_health_import	2017-08-15 23:00:00+00
8377	1	steps	95.00	count	apple_health_import	2017-09-07 23:00:00+00
8378	1	steps	18.00	count	apple_health_import	2017-09-23 23:00:00+00
8379	1	steps	18.00	count	apple_health_import	2017-09-28 23:00:00+00
8380	1	steps	343.00	count	apple_health_import	2017-10-05 23:00:00+00
8381	1	steps	4903.00	count	apple_health_import	2017-10-18 23:00:00+00
8382	1	steps	27.00	count	apple_health_import	2017-10-22 23:00:00+00
8383	1	steps	425.00	count	apple_health_import	2017-10-28 23:00:00+00
8384	1	steps	4907.00	count	apple_health_import	2018-03-28 23:00:00+00
8385	1	steps	10.00	count	apple_health_import	2018-04-05 23:00:00+00
8386	1	steps	90.00	count	apple_health_import	2018-04-08 23:00:00+00
8387	1	steps	21.00	count	apple_health_import	2018-04-10 23:00:00+00
8388	1	steps	36.00	count	apple_health_import	2018-04-20 23:00:00+00
8389	1	steps	3691.00	count	apple_health_import	2018-04-25 23:00:00+00
8390	1	steps	14.00	count	apple_health_import	2018-05-04 23:00:00+00
8391	1	steps	1836.00	count	apple_health_import	2018-05-09 23:00:00+00
8392	1	steps	328.00	count	apple_health_import	2018-05-16 23:00:00+00
8393	1	steps	19.00	count	apple_health_import	2018-05-18 23:00:00+00
8394	1	steps	15.00	count	apple_health_import	2018-05-24 23:00:00+00
8395	1	steps	770.00	count	apple_health_import	2018-06-02 23:00:00+00
8396	1	steps	2756.00	count	apple_health_import	2018-06-05 23:00:00+00
8397	1	steps	21.00	count	apple_health_import	2018-06-14 23:00:00+00
8398	1	steps	3823.00	count	apple_health_import	2018-06-19 23:00:00+00
8399	1	steps	3121.56	count	apple_health_import	2018-06-29 23:00:00+00
8400	1	steps	5315.37	count	apple_health_import	2018-07-04 23:00:00+00
8401	1	steps	33.00	count	apple_health_import	2018-07-07 23:00:00+00
8402	1	steps	7486.00	count	apple_health_import	2018-07-14 23:00:00+00
8403	1	steps	18.00	count	apple_health_import	2018-07-17 23:00:00+00
8404	1	steps	33.00	count	apple_health_import	2018-07-19 23:00:00+00
8405	1	steps	3.00	count	apple_health_import	2018-07-27 23:00:00+00
8406	1	steps	14.00	count	apple_health_import	2018-07-31 23:00:00+00
8407	1	steps	70.39	count	apple_health_import	2018-08-08 23:00:00+00
8408	1	steps	39.00	count	apple_health_import	2018-08-11 23:00:00+00
8409	1	steps	12.00	count	apple_health_import	2018-08-24 23:00:00+00
8410	1	steps	22.00	count	apple_health_import	2018-09-06 23:00:00+00
8411	1	steps	4914.58	count	apple_health_import	2018-09-09 23:00:00+00
8412	1	steps	314.00	count	apple_health_import	2018-09-16 23:00:00+00
8413	1	steps	3533.00	count	apple_health_import	2018-09-27 23:00:00+00
8414	1	steps	27.00	count	apple_health_import	2018-10-27 23:00:00+00
8415	1	steps	9620.00	count	apple_health_import	2019-05-02 23:00:00+00
8416	1	steps	6399.00	count	apple_health_import	2019-05-09 23:00:00+00
8417	1	steps	83.00	count	apple_health_import	2019-05-17 23:00:00+00
8418	1	steps	9.00	count	apple_health_import	2019-05-20 23:00:00+00
8419	1	steps	8.00	count	apple_health_import	2019-05-31 23:00:00+00
8420	1	steps	689.00	count	apple_health_import	2019-06-14 23:00:00+00
8421	1	steps	126.00	count	apple_health_import	2019-07-11 23:00:00+00
8422	1	steps	313.00	count	apple_health_import	2019-07-17 23:00:00+00
8423	1	steps	45.00	count	apple_health_import	2019-07-27 23:00:00+00
8424	1	steps	906.00	count	apple_health_import	2019-08-01 23:00:00+00
8425	1	steps	272.00	count	apple_health_import	2019-08-08 23:00:00+00
8426	1	steps	37.00	count	apple_health_import	2019-08-17 23:00:00+00
8427	1	steps	38.00	count	apple_health_import	2019-08-23 23:00:00+00
8428	1	steps	8.00	count	apple_health_import	2019-08-25 23:00:00+00
8429	1	steps	43.00	count	apple_health_import	2019-08-27 23:00:00+00
8430	1	steps	1864.00	count	apple_health_import	2019-09-01 23:00:00+00
8431	1	steps	4.00	count	apple_health_import	2019-09-11 23:00:00+00
8432	1	steps	16.00	count	apple_health_import	2019-10-02 23:00:00+00
8433	1	steps	5.00	count	apple_health_import	2019-10-09 23:00:00+00
8434	1	steps	5086.00	count	apple_health_import	2019-10-17 23:00:00+00
8435	1	steps	8.00	count	apple_health_import	2019-10-19 23:00:00+00
8436	1	steps	111.00	count	apple_health_import	2019-10-21 23:00:00+00
8437	1	steps	59.00	count	apple_health_import	2019-10-23 23:00:00+00
8438	1	steps	219.00	count	apple_health_import	2019-10-26 23:00:00+00
8439	1	steps	140.00	count	apple_health_import	2020-04-03 23:00:00+00
8440	1	steps	30.00	count	apple_health_import	2020-04-07 23:00:00+00
8441	1	steps	287.00	count	apple_health_import	2020-04-12 23:00:00+00
8442	1	steps	8.00	count	apple_health_import	2020-04-14 23:00:00+00
8443	1	steps	267.00	count	apple_health_import	2020-04-18 23:00:00+00
8444	1	steps	257.00	count	apple_health_import	2020-04-20 23:00:00+00
8445	1	steps	97.00	count	apple_health_import	2020-04-25 23:00:00+00
8446	1	steps	81.00	count	apple_health_import	2020-04-28 23:00:00+00
8447	1	steps	121.00	count	apple_health_import	2020-05-14 23:00:00+00
8448	1	steps	10.00	count	apple_health_import	2020-05-23 23:00:00+00
8449	1	steps	99.00	count	apple_health_import	2020-05-27 23:00:00+00
8450	1	steps	112.00	count	apple_health_import	2020-06-02 23:00:00+00
8451	1	steps	23.00	count	apple_health_import	2020-06-05 23:00:00+00
8452	1	steps	78.00	count	apple_health_import	2020-06-09 23:00:00+00
8453	1	steps	4.00	count	apple_health_import	2020-06-18 23:00:00+00
8454	1	steps	2.00	count	apple_health_import	2020-06-21 23:00:00+00
8455	1	steps	187.00	count	apple_health_import	2020-06-25 23:00:00+00
8456	1	steps	40.00	count	apple_health_import	2020-06-29 23:00:00+00
8457	1	steps	76.00	count	apple_health_import	2020-07-05 23:00:00+00
8458	1	steps	8.00	count	apple_health_import	2020-07-07 23:00:00+00
8459	1	steps	18.00	count	apple_health_import	2020-07-12 23:00:00+00
8460	1	steps	22.00	count	apple_health_import	2020-07-16 23:00:00+00
8461	1	steps	104.00	count	apple_health_import	2020-07-21 23:00:00+00
8462	1	steps	49.00	count	apple_health_import	2020-07-25 23:00:00+00
8463	1	steps	170.00	count	apple_health_import	2020-08-14 23:00:00+00
8464	1	steps	770.00	count	apple_health_import	2020-08-21 23:00:00+00
8465	1	steps	2933.00	count	apple_health_import	2020-08-25 23:00:00+00
8466	1	steps	322.00	count	apple_health_import	2020-09-10 23:00:00+00
8467	1	steps	12041.00	count	apple_health_import	2020-10-24 23:00:00+00
8468	1	steps	2985.00	count	apple_health_import	2021-03-30 23:00:00+00
8469	1	steps	324.89	count	apple_health_import	2022-10-29 23:00:00+00
8470	1	steps	8816.00	count	apple_health_import	2023-05-01 23:00:00+00
8471	1	steps	8348.00	count	apple_health_import	2023-10-28 23:00:00+00
8472	1	heart_rate_avg	54.77	bpm	apple_health_import	2022-08-07 23:00:00+00
8473	1	heart_rate_avg	82.57	bpm	apple_health_import	2022-08-15 23:00:00+00
8474	1	heart_rate_avg	62.31	bpm	apple_health_import	2022-08-19 23:00:00+00
8475	1	heart_rate_avg	55.28	bpm	apple_health_import	2022-08-26 23:00:00+00
8476	1	heart_rate_avg	63.56	bpm	apple_health_import	2022-08-30 23:00:00+00
8477	1	heart_rate_avg	56.80	bpm	apple_health_import	2022-09-06 23:00:00+00
8478	1	heart_rate_avg	60.24	bpm	apple_health_import	2022-09-13 23:00:00+00
8479	1	heart_rate_avg	59.38	bpm	apple_health_import	2022-09-23 23:00:00+00
8480	1	heart_rate_avg	88.81	bpm	apple_health_import	2022-09-29 23:00:00+00
8481	1	heart_rate_avg	67.15	bpm	apple_health_import	2022-10-06 23:00:00+00
8482	1	heart_rate_avg	69.92	bpm	apple_health_import	2022-10-20 23:00:00+00
8483	1	heart_rate_avg	57.94	bpm	apple_health_import	2022-10-29 23:00:00+00
8484	1	heart_rate_avg	81.64	bpm	apple_health_import	2023-03-29 23:00:00+00
8485	1	heart_rate_avg	67.95	bpm	apple_health_import	2023-04-07 23:00:00+00
8486	1	heart_rate_avg	53.87	bpm	apple_health_import	2023-06-12 23:00:00+00
8487	1	heart_rate_avg	68.65	bpm	apple_health_import	2023-07-04 23:00:00+00
8488	1	heart_rate_avg	93.00	bpm	apple_health_import	2023-07-12 23:00:00+00
8489	1	heart_rate_avg	103.03	bpm	apple_health_import	2023-07-15 23:00:00+00
8490	1	heart_rate_avg	50.73	bpm	apple_health_import	2023-07-21 23:00:00+00
8491	1	heart_rate_avg	51.46	bpm	apple_health_import	2023-07-28 23:00:00+00
8492	1	heart_rate_avg	50.58	bpm	apple_health_import	2023-08-02 23:00:00+00
8493	1	heart_rate_avg	89.94	bpm	apple_health_import	2023-08-11 23:00:00+00
8494	1	heart_rate_avg	58.21	bpm	apple_health_import	2023-09-08 23:00:00+00
8495	1	heart_rate_avg	62.57	bpm	apple_health_import	2023-09-13 23:00:00+00
8496	1	heart_rate_avg	63.02	bpm	apple_health_import	2023-10-02 23:00:00+00
8497	1	heart_rate_avg	65.58	bpm	apple_health_import	2023-10-04 23:00:00+00
8498	1	heart_rate_avg	81.51	bpm	apple_health_import	2023-10-17 23:00:00+00
8499	1	heart_rate_avg	80.05	bpm	apple_health_import	2023-10-25 23:00:00+00
8500	1	spo2	97.00	%	apple_health_import	2022-07-25 23:00:00+00
8501	1	spo2	94.42	%	apple_health_import	2022-08-07 23:00:00+00
8502	1	spo2	96.00	%	apple_health_import	2022-08-15 23:00:00+00
8503	1	spo2	95.86	%	apple_health_import	2022-08-19 23:00:00+00
8504	1	spo2	95.83	%	apple_health_import	2022-08-26 23:00:00+00
8505	1	spo2	95.80	%	apple_health_import	2022-08-30 23:00:00+00
8506	1	spo2	94.60	%	apple_health_import	2022-09-06 23:00:00+00
8507	1	spo2	95.40	%	apple_health_import	2022-09-13 23:00:00+00
8508	1	spo2	99.00	%	apple_health_import	2022-09-20 23:00:00+00
8509	1	spo2	95.75	%	apple_health_import	2022-09-23 23:00:00+00
8510	1	spo2	98.00	%	apple_health_import	2022-09-26 23:00:00+00
8511	1	spo2	99.00	%	apple_health_import	2022-09-29 23:00:00+00
8512	1	spo2	97.40	%	apple_health_import	2022-10-06 23:00:00+00
8513	1	spo2	95.00	%	apple_health_import	2022-10-13 23:00:00+00
8514	1	spo2	97.73	%	apple_health_import	2022-10-20 23:00:00+00
8515	1	spo2	97.43	%	apple_health_import	2022-10-29 23:00:00+00
8516	1	spo2	100.00	%	apple_health_import	2023-03-29 23:00:00+00
8517	1	spo2	97.09	%	apple_health_import	2023-04-07 23:00:00+00
8518	1	spo2	95.92	%	apple_health_import	2023-06-12 23:00:00+00
8519	1	spo2	97.37	%	apple_health_import	2023-07-01 23:00:00+00
8520	1	spo2	97.13	%	apple_health_import	2023-07-04 23:00:00+00
8521	1	spo2	96.57	%	apple_health_import	2023-07-10 23:00:00+00
8522	1	spo2	97.00	%	apple_health_import	2023-07-15 23:00:00+00
8523	1	spo2	97.27	%	apple_health_import	2023-07-21 23:00:00+00
8524	1	spo2	98.33	%	apple_health_import	2023-07-24 23:00:00+00
8525	1	spo2	94.00	%	apple_health_import	2023-07-28 23:00:00+00
8526	1	spo2	97.50	%	apple_health_import	2023-08-02 23:00:00+00
8527	1	spo2	96.00	%	apple_health_import	2023-08-09 23:00:00+00
8528	1	spo2	95.00	%	apple_health_import	2023-08-11 23:00:00+00
8529	1	spo2	94.63	%	apple_health_import	2023-09-08 23:00:00+00
8530	1	spo2	98.07	%	apple_health_import	2023-09-13 23:00:00+00
8531	1	spo2	96.58	%	apple_health_import	2023-10-02 23:00:00+00
8532	1	spo2	99.40	%	apple_health_import	2023-10-17 23:00:00+00
8533	1	spo2	97.75	%	apple_health_import	2023-10-25 23:00:00+00
8534	1	respiratory_rate	17.72	breaths/min	apple_health_import	2022-07-19 23:00:00+00
8535	1	respiratory_rate	14.92	breaths/min	apple_health_import	2022-07-22 23:00:00+00
8536	1	respiratory_rate	14.21	breaths/min	apple_health_import	2022-08-04 23:00:00+00
8537	1	respiratory_rate	13.85	breaths/min	apple_health_import	2022-08-07 23:00:00+00
8538	1	respiratory_rate	13.76	breaths/min	apple_health_import	2022-08-14 23:00:00+00
8539	1	respiratory_rate	14.19	breaths/min	apple_health_import	2022-08-19 23:00:00+00
8540	1	respiratory_rate	16.41	breaths/min	apple_health_import	2022-08-26 23:00:00+00
8541	1	respiratory_rate	15.09	breaths/min	apple_health_import	2022-08-30 23:00:00+00
8542	1	respiratory_rate	13.85	breaths/min	apple_health_import	2022-09-06 23:00:00+00
8543	1	respiratory_rate	14.76	breaths/min	apple_health_import	2022-09-10 23:00:00+00
8544	1	respiratory_rate	13.18	breaths/min	apple_health_import	2022-09-13 23:00:00+00
8545	1	respiratory_rate	15.00	breaths/min	apple_health_import	2022-09-20 23:00:00+00
8546	1	respiratory_rate	12.04	breaths/min	apple_health_import	2022-09-23 23:00:00+00
8547	1	respiratory_rate	14.08	breaths/min	apple_health_import	2022-09-26 23:00:00+00
8548	1	respiratory_rate	13.13	breaths/min	apple_health_import	2022-10-06 23:00:00+00
8549	1	respiratory_rate	13.38	breaths/min	apple_health_import	2022-10-17 23:00:00+00
8550	1	respiratory_rate	13.49	breaths/min	apple_health_import	2022-10-20 23:00:00+00
8551	1	respiratory_rate	14.96	breaths/min	apple_health_import	2022-10-29 23:00:00+00
8552	1	respiratory_rate	14.88	breaths/min	apple_health_import	2023-03-28 23:00:00+00
8553	1	respiratory_rate	14.41	breaths/min	apple_health_import	2023-04-03 23:00:00+00
8554	1	respiratory_rate	14.89	breaths/min	apple_health_import	2023-04-07 23:00:00+00
8555	1	respiratory_rate	13.69	breaths/min	apple_health_import	2023-06-12 23:00:00+00
8556	1	respiratory_rate	19.75	breaths/min	apple_health_import	2023-06-19 23:00:00+00
8557	1	respiratory_rate	15.97	breaths/min	apple_health_import	2023-06-24 23:00:00+00
8558	1	respiratory_rate	14.01	breaths/min	apple_health_import	2023-07-01 23:00:00+00
8559	1	respiratory_rate	13.47	breaths/min	apple_health_import	2023-07-21 23:00:00+00
8560	1	respiratory_rate	12.79	breaths/min	apple_health_import	2023-07-28 23:00:00+00
8561	1	respiratory_rate	14.43	breaths/min	apple_health_import	2023-08-05 23:00:00+00
8562	1	respiratory_rate	13.21	breaths/min	apple_health_import	2023-08-08 23:00:00+00
8563	1	respiratory_rate	12.75	breaths/min	apple_health_import	2023-08-19 23:00:00+00
8564	1	respiratory_rate	14.51	breaths/min	apple_health_import	2023-08-25 23:00:00+00
8565	1	respiratory_rate	13.87	breaths/min	apple_health_import	2023-09-02 23:00:00+00
8566	1	respiratory_rate	13.96	breaths/min	apple_health_import	2023-09-08 23:00:00+00
8567	1	respiratory_rate	15.20	breaths/min	apple_health_import	2023-09-13 23:00:00+00
8568	1	respiratory_rate	15.79	breaths/min	apple_health_import	2023-09-21 23:00:00+00
8569	1	respiratory_rate	16.04	breaths/min	apple_health_import	2023-10-02 23:00:00+00
8570	1	respiratory_rate	14.50	breaths/min	apple_health_import	2023-10-12 23:00:00+00
8571	1	respiratory_rate	17.36	breaths/min	apple_health_import	2023-10-17 23:00:00+00
8572	1	respiratory_rate	15.08	breaths/min	apple_health_import	2023-10-25 23:00:00+00
8573	1	sleep_hrs	0.64	hrs	apple_health_import	2017-09-19 08:25:12+00
8574	1	sleep_hrs	1.57	hrs	apple_health_import	2017-09-20 08:25:13+00
8575	1	sleep_hrs	5.30	hrs	apple_health_import	2017-09-25 13:57:12+00
8576	1	sleep_hrs	12.83	hrs	apple_health_import	2017-09-26 03:20:22+00
8577	1	sleep_hrs	11.52	hrs	apple_health_import	2017-09-27 03:20:30+00
8578	1	sleep_hrs	12.43	hrs	apple_health_import	2017-09-28 03:20:12+00
8579	1	sleep_hrs	9.05	hrs	apple_health_import	2018-10-07 08:00:10+00
8580	1	sleep_hrs	9.84	hrs	apple_health_import	2018-10-13 08:00:08+00
8581	1	sleep_hrs	10.17	hrs	apple_health_import	2018-10-14 08:09:57+00
8582	1	sleep_hrs	1.24	hrs	apple_health_import	2018-10-20 08:00:10+00
8583	1	sleep_hrs	6.39	hrs	apple_health_import	2018-10-21 08:00:08+00
8584	1	sleep_hrs	7.56	hrs	apple_health_import	2018-10-27 08:07:20+00
8585	1	sleep_hrs	9.33	hrs	apple_health_import	2018-10-28 11:12:12+00
8586	1	sleep_hrs	9.18	hrs	apple_health_import	2018-11-03 09:00:12+00
8587	1	sleep_hrs	9.51	hrs	apple_health_import	2018-11-04 09:00:08+00
8588	1	sleep_hrs	0.07	hrs	apple_health_import	2018-11-09 23:29:56+00
8589	1	sleep_hrs	9.54	hrs	apple_health_import	2018-11-11 09:00:13+00
8590	1	sleep_hrs	6.21	hrs	apple_health_import	2018-11-17 07:00:19+00
8591	1	sleep_hrs	6.70	hrs	apple_health_import	2018-11-18 07:00:12+00
8592	1	sleep_hrs	8.01	hrs	apple_health_import	2018-11-24 07:00:21+00
8593	1	sleep_hrs	8.01	hrs	apple_health_import	2018-11-25 07:00:17+00
8594	1	sleep_hrs	0.86	hrs	apple_health_import	2019-01-20 10:00:08+00
8595	1	sleep_hrs	1.88	hrs	apple_health_import	2019-01-21 10:00:00+00
8596	1	sleep_hrs	6.31	hrs	apple_health_import	2019-01-22 10:00:55+00
8597	1	sleep_hrs	6.48	hrs	apple_health_import	2019-01-23 10:00:16+00
8598	1	sleep_hrs	0.11	hrs	apple_health_import	2019-01-24 10:00:03+00
8599	1	sleep_hrs	1.06	hrs	apple_health_import	2019-01-25 10:00:06+00
8600	1	sleep_hrs	0.00	hrs	apple_health_import	2019-01-26 10:00:20+00
8601	1	sleep_hrs	4.21	hrs	apple_health_import	2019-01-27 10:00:00+00
8602	1	sleep_hrs	0.11	hrs	apple_health_import	2019-01-28 10:00:08+00
8603	1	sleep_hrs	6.46	hrs	apple_health_import	2019-01-29 10:00:21+00
8604	1	sleep_hrs	4.58	hrs	apple_health_import	2019-01-31 08:00:09+00
8605	1	sleep_hrs	1.50	hrs	apple_health_import	2019-02-01 08:12:41+00
8606	1	sleep_hrs	6.21	hrs	apple_health_import	2019-02-02 08:09:35+00
8607	1	sleep_hrs	3.79	hrs	apple_health_import	2019-02-03 08:00:22+00
8608	1	sleep_hrs	2.98	hrs	apple_health_import	2019-02-04 08:00:05+00
8609	1	sleep_hrs	7.36	hrs	apple_health_import	2019-02-05 08:00:16+00
8610	1	sleep_hrs	6.53	hrs	apple_health_import	2019-02-06 08:25:42+00
8611	1	sleep_hrs	1.61	hrs	apple_health_import	2019-02-07 08:00:38+00
8612	1	sleep_hrs	8.19	hrs	apple_health_import	2019-02-08 08:09:40+00
8613	1	sleep_hrs	5.93	hrs	apple_health_import	2019-02-09 08:00:20+00
8614	1	sleep_hrs	6.41	hrs	apple_health_import	2019-02-10 08:00:17+00
8615	1	sleep_hrs	5.17	hrs	apple_health_import	2019-02-11 08:00:25+00
8616	1	sleep_hrs	3.50	hrs	apple_health_import	2019-02-12 08:00:10+00
8617	1	sleep_hrs	0.54	hrs	apple_health_import	2019-02-13 08:00:12+00
8618	1	sleep_hrs	6.64	hrs	apple_health_import	2019-02-14 08:00:12+00
8619	1	sleep_hrs	0.34	hrs	apple_health_import	2019-02-15 08:00:14+00
8620	1	sleep_hrs	12.17	hrs	apple_health_import	2019-02-16 08:00:29+00
8621	1	sleep_hrs	5.42	hrs	apple_health_import	2019-02-17 08:00:18+00
8622	1	sleep_hrs	3.38	hrs	apple_health_import	2019-02-18 10:21:07+00
8623	1	sleep_hrs	4.22	hrs	apple_health_import	2019-02-19 08:13:22+00
8624	1	sleep_hrs	1.73	hrs	apple_health_import	2019-02-20 08:00:54+00
8625	1	sleep_hrs	4.02	hrs	apple_health_import	2019-02-21 08:00:23+00
8626	1	sleep_hrs	1.01	hrs	apple_health_import	2020-11-11 06:00:00+00
8627	1	sleep_hrs	1.20	hrs	apple_health_import	2020-11-12 06:00:00+00
8628	1	sleep_hrs	2.30	hrs	apple_health_import	2020-11-13 06:00:01+00
8629	1	sleep_hrs	0.11	hrs	apple_health_import	2020-11-14 06:00:01+00
8630	1	sleep_hrs	2.39	hrs	apple_health_import	2020-11-15 06:00:01+00
8631	1	sleep_hrs	0.22	hrs	apple_health_import	2020-11-16 06:00:01+00
8632	1	sleep_hrs	0.76	hrs	apple_health_import	2020-11-17 06:00:01+00
8633	1	sleep_hrs	0.02	hrs	apple_health_import	2020-11-18 06:00:01+00
8634	1	sleep_hrs	2.43	hrs	apple_health_import	2020-11-19 06:00:01+00
8635	1	sleep_hrs	0.61	hrs	apple_health_import	2020-11-20 06:00:01+00
8636	1	sleep_hrs	0.92	hrs	apple_health_import	2020-11-21 06:00:00+00
8637	1	sleep_hrs	0.07	hrs	apple_health_import	2020-11-22 06:00:00+00
8638	1	sleep_hrs	1.35	hrs	apple_health_import	2020-11-23 05:50:12+00
8639	1	sleep_hrs	4.66	hrs	apple_health_import	2020-11-24 06:00:00+00
8640	1	sleep_hrs	2.63	hrs	apple_health_import	2020-11-25 06:00:00+00
8641	1	sleep_hrs	0.03	hrs	apple_health_import	2020-11-26 06:00:01+00
8642	1	sleep_hrs	3.21	hrs	apple_health_import	2020-11-27 06:00:00+00
8643	1	sleep_hrs	2.93	hrs	apple_health_import	2020-11-28 06:00:00+00
8644	1	sleep_hrs	0.19	hrs	apple_health_import	2020-11-29 05:54:44+00
8645	1	sleep_hrs	0.10	hrs	apple_health_import	2020-11-30 06:00:00+00
8646	1	sleep_hrs	1.42	hrs	apple_health_import	2020-12-01 06:00:00+00
8647	1	sleep_hrs	1.39	hrs	apple_health_import	2020-12-02 06:00:00+00
8648	1	sleep_hrs	0.04	hrs	apple_health_import	2020-12-03 06:00:00+00
8649	1	sleep_hrs	0.29	hrs	apple_health_import	2020-12-04 06:00:00+00
8650	1	sleep_hrs	0.81	hrs	apple_health_import	2020-12-05 06:00:01+00
8651	1	sleep_hrs	2.03	hrs	apple_health_import	2020-12-06 06:00:01+00
8652	1	sleep_hrs	4.94	hrs	apple_health_import	2020-12-07 06:00:00+00
8653	1	sleep_hrs	0.31	hrs	apple_health_import	2020-12-08 06:00:00+00
8654	1	sleep_hrs	1.98	hrs	apple_health_import	2020-12-09 06:00:00+00
8655	1	sleep_hrs	0.42	hrs	apple_health_import	2020-12-10 06:00:00+00
8656	1	sleep_hrs	3.72	hrs	apple_health_import	2020-12-11 06:00:00+00
8657	1	sleep_hrs	4.46	hrs	apple_health_import	2020-12-12 06:00:00+00
8658	1	sleep_hrs	1.92	hrs	apple_health_import	2020-12-13 06:00:00+00
8659	1	sleep_hrs	1.52	hrs	apple_health_import	2020-12-14 06:00:00+00
8660	1	sleep_hrs	0.04	hrs	apple_health_import	2020-12-15 05:59:46+00
8661	1	sleep_hrs	0.05	hrs	apple_health_import	2020-12-16 06:00:01+00
8662	1	sleep_hrs	0.53	hrs	apple_health_import	2020-12-17 06:00:01+00
8663	1	sleep_hrs	6.98	hrs	apple_health_import	2020-12-18 06:00:01+00
8664	1	sleep_hrs	0.04	hrs	apple_health_import	2020-12-19 06:00:01+00
8665	1	sleep_hrs	2.27	hrs	apple_health_import	2020-12-20 06:00:00+00
8666	1	sleep_hrs	0.35	hrs	apple_health_import	2020-12-21 06:00:01+00
8667	1	sleep_hrs	6.95	hrs	apple_health_import	2020-12-22 06:00:00+00
8668	1	sleep_hrs	5.32	hrs	apple_health_import	2020-12-23 06:00:00+00
8669	1	sleep_hrs	4.12	hrs	apple_health_import	2020-12-24 06:00:00+00
8670	1	sleep_hrs	1.87	hrs	apple_health_import	2020-12-25 06:00:00+00
8671	1	sleep_hrs	2.61	hrs	apple_health_import	2020-12-26 06:00:01+00
8672	1	sleep_hrs	5.27	hrs	apple_health_import	2020-12-27 06:00:00+00
8673	1	sleep_hrs	0.66	hrs	apple_health_import	2020-12-28 06:00:00+00
8674	1	sleep_hrs	0.10	hrs	apple_health_import	2020-12-29 06:00:00+00
8675	1	sleep_hrs	5.03	hrs	apple_health_import	2020-12-30 06:00:02+00
8676	1	sleep_hrs	0.52	hrs	apple_health_import	2020-12-31 05:51:50+00
8677	1	sleep_hrs	4.61	hrs	apple_health_import	2021-01-01 06:00:00+00
8678	1	sleep_hrs	0.05	hrs	apple_health_import	2021-01-02 06:00:00+00
8679	1	sleep_hrs	6.62	hrs	apple_health_import	2021-01-03 06:00:02+00
8680	1	sleep_hrs	0.28	hrs	apple_health_import	2021-01-04 06:00:01+00
8681	1	sleep_hrs	2.90	hrs	apple_health_import	2021-01-06 06:00:01+00
8682	1	sleep_hrs	4.75	hrs	apple_health_import	2021-01-07 05:56:45+00
8683	1	sleep_hrs	5.25	hrs	apple_health_import	2021-01-08 06:00:00+00
8684	1	sleep_hrs	0.33	hrs	apple_health_import	2021-01-09 06:00:00+00
8685	1	sleep_hrs	4.75	hrs	apple_health_import	2021-01-10 05:29:12+00
8686	1	sleep_hrs	4.02	hrs	apple_health_import	2021-01-11 06:00:00+00
8687	1	sleep_hrs	0.53	hrs	apple_health_import	2021-01-12 06:00:01+00
8688	1	sleep_hrs	1.53	hrs	apple_health_import	2021-01-13 06:00:00+00
8689	1	sleep_hrs	4.86	hrs	apple_health_import	2021-01-14 06:00:00+00
8690	1	sleep_hrs	4.90	hrs	apple_health_import	2021-01-15 06:00:00+00
8691	1	sleep_hrs	4.96	hrs	apple_health_import	2021-01-16 06:00:01+00
8692	1	sleep_hrs	0.76	hrs	apple_health_import	2021-01-17 06:00:01+00
8693	1	sleep_hrs	0.98	hrs	apple_health_import	2021-01-18 06:00:00+00
8694	1	sleep_hrs	0.65	hrs	apple_health_import	2021-01-19 06:00:01+00
8695	1	sleep_hrs	0.09	hrs	apple_health_import	2021-01-20 06:00:00+00
8696	1	sleep_hrs	0.65	hrs	apple_health_import	2021-01-21 06:00:01+00
8697	1	sleep_hrs	5.95	hrs	apple_health_import	2021-01-22 06:00:00+00
8698	1	sleep_hrs	5.46	hrs	apple_health_import	2021-01-23 06:00:02+00
8699	1	sleep_hrs	3.66	hrs	apple_health_import	2021-01-24 06:00:00+00
8700	1	sleep_hrs	0.73	hrs	apple_health_import	2021-01-25 06:00:00+00
8701	1	sleep_hrs	0.41	hrs	apple_health_import	2021-01-26 06:00:00+00
8702	1	sleep_hrs	6.50	hrs	apple_health_import	2021-01-27 06:00:00+00
8703	1	sleep_hrs	0.93	hrs	apple_health_import	2021-01-28 06:00:01+00
8704	1	sleep_hrs	3.81	hrs	apple_health_import	2021-01-29 06:00:00+00
8705	1	sleep_hrs	4.30	hrs	apple_health_import	2021-01-30 06:00:02+00
8706	1	sleep_hrs	6.22	hrs	apple_health_import	2021-01-31 06:00:01+00
8707	1	sleep_hrs	5.91	hrs	apple_health_import	2021-02-01 06:00:01+00
8708	1	sleep_hrs	6.99	hrs	apple_health_import	2021-02-02 06:00:01+00
8709	1	sleep_hrs	0.33	hrs	apple_health_import	2021-02-03 05:50:14+00
8710	1	sleep_hrs	2.13	hrs	apple_health_import	2021-02-04 06:00:00+00
8711	1	sleep_hrs	6.98	hrs	apple_health_import	2021-02-05 06:00:00+00
8712	1	sleep_hrs	4.27	hrs	apple_health_import	2021-02-06 06:00:00+00
8713	1	sleep_hrs	6.96	hrs	apple_health_import	2021-02-07 06:00:02+00
8714	1	sleep_hrs	1.68	hrs	apple_health_import	2021-02-08 06:00:00+00
8715	1	sleep_hrs	2.94	hrs	apple_health_import	2021-02-09 06:00:00+00
8716	1	sleep_hrs	5.20	hrs	apple_health_import	2021-02-10 05:59:14+00
8717	1	sleep_hrs	2.20	hrs	apple_health_import	2021-02-11 06:00:02+00
8718	1	sleep_hrs	0.89	hrs	apple_health_import	2021-02-12 06:00:03+00
8719	1	sleep_hrs	0.88	hrs	apple_health_import	2021-02-13 06:00:01+00
8720	1	sleep_hrs	0.96	hrs	apple_health_import	2021-02-14 06:00:01+00
8721	1	sleep_hrs	1.09	hrs	apple_health_import	2021-02-15 06:00:01+00
8722	1	sleep_hrs	7.00	hrs	apple_health_import	2021-02-16 06:00:02+00
8723	1	sleep_hrs	2.99	hrs	apple_health_import	2021-02-17 06:00:01+00
8724	1	sleep_hrs	0.59	hrs	apple_health_import	2021-02-18 06:00:00+00
8725	1	sleep_hrs	6.95	hrs	apple_health_import	2021-02-19 05:58:25+00
8726	1	sleep_hrs	6.95	hrs	apple_health_import	2021-02-20 06:00:01+00
8727	1	sleep_hrs	0.57	hrs	apple_health_import	2021-02-21 06:00:00+00
8728	1	sleep_hrs	0.23	hrs	apple_health_import	2021-02-22 05:49:32+00
8729	1	sleep_hrs	5.88	hrs	apple_health_import	2021-02-23 06:00:01+00
8730	1	sleep_hrs	7.00	hrs	apple_health_import	2021-02-24 06:00:00+00
8731	1	sleep_hrs	6.93	hrs	apple_health_import	2021-02-25 06:00:01+00
8732	1	sleep_hrs	0.26	hrs	apple_health_import	2021-02-26 06:00:00+00
8733	1	sleep_hrs	5.89	hrs	apple_health_import	2021-02-27 06:00:02+00
8734	1	sleep_hrs	6.99	hrs	apple_health_import	2021-02-28 06:00:01+00
8735	1	sleep_hrs	0.99	hrs	apple_health_import	2021-03-01 06:00:01+00
8736	1	sleep_hrs	0.00	hrs	apple_health_import	2021-03-02 05:44:56+00
8737	1	sleep_hrs	2.26	hrs	apple_health_import	2021-03-03 06:00:01+00
8738	1	sleep_hrs	2.02	hrs	apple_health_import	2021-03-04 06:00:01+00
8739	1	sleep_hrs	2.19	hrs	apple_health_import	2021-03-05 06:00:00+00
8740	1	sleep_hrs	0.36	hrs	apple_health_import	2021-03-06 05:53:17+00
8741	1	sleep_hrs	2.78	hrs	apple_health_import	2021-03-07 05:52:13+00
8742	1	sleep_hrs	1.43	hrs	apple_health_import	2021-03-08 06:00:01+00
8743	1	sleep_hrs	1.19	hrs	apple_health_import	2021-03-09 06:00:01+00
8744	1	sleep_hrs	0.02	hrs	apple_health_import	2021-03-10 06:00:01+00
8745	1	sleep_hrs	0.61	hrs	apple_health_import	2021-03-11 06:00:00+00
8746	1	sleep_hrs	6.96	hrs	apple_health_import	2021-03-12 06:00:01+00
8747	1	sleep_hrs	0.44	hrs	apple_health_import	2021-03-13 06:00:00+00
8748	1	sleep_hrs	2.78	hrs	apple_health_import	2021-03-14 06:00:00+00
8749	1	sleep_hrs	2.58	hrs	apple_health_import	2021-03-15 06:00:02+00
8750	1	sleep_hrs	5.24	hrs	apple_health_import	2021-03-16 06:00:01+00
8751	1	sleep_hrs	1.03	hrs	apple_health_import	2021-03-17 06:00:01+00
8752	1	sleep_hrs	1.00	hrs	apple_health_import	2021-03-18 06:00:01+00
8753	1	sleep_hrs	5.78	hrs	apple_health_import	2021-03-19 06:00:02+00
8754	1	sleep_hrs	5.85	hrs	apple_health_import	2021-03-20 06:00:00+00
8755	1	sleep_hrs	6.24	hrs	apple_health_import	2021-03-21 06:00:00+00
8756	1	sleep_hrs	0.16	hrs	apple_health_import	2021-03-22 05:58:54+00
8757	1	sleep_hrs	6.99	hrs	apple_health_import	2021-03-23 06:00:00+00
8758	1	sleep_hrs	5.51	hrs	apple_health_import	2021-03-24 06:00:02+00
8759	1	sleep_hrs	1.11	hrs	apple_health_import	2021-03-25 06:00:02+00
8760	1	sleep_hrs	1.11	hrs	apple_health_import	2021-03-26 06:00:00+00
8761	1	sleep_hrs	4.42	hrs	apple_health_import	2021-03-27 06:00:01+00
8762	1	sleep_hrs	2.09	hrs	apple_health_import	2021-03-28 05:00:00+00
8763	1	sleep_hrs	2.57	hrs	apple_health_import	2021-03-29 05:00:00+00
8764	1	sleep_hrs	6.00	hrs	apple_health_import	2021-03-30 04:59:28+00
8765	1	sleep_hrs	6.47	hrs	apple_health_import	2021-03-31 05:00:00+00
8766	1	sleep_hrs	7.00	hrs	apple_health_import	2021-04-01 05:00:02+00
8767	1	sleep_hrs	4.08	hrs	apple_health_import	2022-07-14 04:19:48+00
8768	1	sleep_hrs	1.30	hrs	apple_health_import	2022-07-15 03:30:07+00
8769	1	sleep_hrs	2.26	hrs	apple_health_import	2022-07-16 03:30:14+00
8770	1	sleep_hrs	6.92	hrs	apple_health_import	2022-07-17 08:49:38+00
8771	1	sleep_hrs	6.01	hrs	apple_health_import	2022-07-18 03:30:51+00
8772	1	sleep_hrs	1.69	hrs	apple_health_import	2022-07-19 20:01:11+00
8773	1	sleep_hrs	2.50	hrs	apple_health_import	2022-07-20 19:41:50+00
8774	1	sleep_hrs	2.89	hrs	apple_health_import	2022-07-21 20:24:07+00
8775	1	sleep_hrs	6.68	hrs	apple_health_import	2022-07-22 19:41:49+00
8776	1	sleep_hrs	1.56	hrs	apple_health_import	2022-08-01 03:53:07+00
8777	1	sleep_hrs	5.90	hrs	apple_health_import	2022-08-02 04:18:53+00
8778	1	sleep_hrs	2.76	hrs	apple_health_import	2022-08-03 04:34:47+00
8779	1	sleep_hrs	7.04	hrs	apple_health_import	2022-08-04 04:09:32+00
8780	1	sleep_hrs	6.38	hrs	apple_health_import	2022-08-05 04:09:19+00
8781	1	sleep_hrs	8.84	hrs	apple_health_import	2022-08-06 08:20:48+00
8782	1	sleep_hrs	7.79	hrs	apple_health_import	2022-08-07 08:14:14+00
8783	1	sleep_hrs	6.21	hrs	apple_health_import	2022-08-08 10:17:00+00
8784	1	sleep_hrs	2.89	hrs	apple_health_import	2022-08-09 03:41:28+00
8785	1	sleep_hrs	10.28	hrs	apple_health_import	2022-08-10 10:47:32+00
8786	1	sleep_hrs	9.81	hrs	apple_health_import	2022-08-11 10:39:36+00
8787	1	sleep_hrs	8.35	hrs	apple_health_import	2022-08-12 12:00:14+00
8788	1	sleep_hrs	5.91	hrs	apple_health_import	2022-08-13 08:00:20+00
8789	1	sleep_hrs	4.43	hrs	apple_health_import	2022-08-14 08:09:31+00
8790	1	sleep_hrs	3.66	hrs	apple_health_import	2022-08-15 10:54:42+00
8791	1	sleep_hrs	7.03	hrs	apple_health_import	2022-08-16 04:00:07+00
8792	1	sleep_hrs	5.34	hrs	apple_health_import	2022-08-17 04:00:20+00
8793	1	sleep_hrs	8.50	hrs	apple_health_import	2022-08-18 04:00:09+00
8794	1	sleep_hrs	5.94	hrs	apple_health_import	2022-08-19 04:00:12+00
8795	1	sleep_hrs	5.93	hrs	apple_health_import	2022-08-20 04:18:36+00
8796	1	sleep_hrs	7.78	hrs	apple_health_import	2022-08-21 07:17:01+00
8797	1	sleep_hrs	7.28	hrs	apple_health_import	2022-08-22 04:00:40+00
8798	1	sleep_hrs	5.30	hrs	apple_health_import	2022-08-23 05:57:58+00
8799	1	sleep_hrs	3.63	hrs	apple_health_import	2022-08-24 04:00:10+00
8800	1	sleep_hrs	3.33	hrs	apple_health_import	2022-08-25 04:00:01+00
8801	1	sleep_hrs	7.14	hrs	apple_health_import	2022-08-26 10:09:40+00
8802	1	sleep_hrs	6.95	hrs	apple_health_import	2022-08-31 04:00:19+00
8803	1	sleep_hrs	3.33	hrs	apple_health_import	2022-09-01 04:00:12+00
8804	1	sleep_hrs	8.06	hrs	apple_health_import	2022-09-02 03:33:30+00
8805	1	sleep_hrs	7.72	hrs	apple_health_import	2022-09-03 03:14:09+00
8806	1	sleep_hrs	6.29	hrs	apple_health_import	2022-09-04 03:09:26+00
8807	1	sleep_hrs	11.61	hrs	apple_health_import	2022-09-05 08:50:27+00
8808	1	sleep_hrs	7.51	hrs	apple_health_import	2022-09-06 08:36:16+00
8809	1	sleep_hrs	7.91	hrs	apple_health_import	2022-09-07 08:24:34+00
8810	1	sleep_hrs	8.37	hrs	apple_health_import	2022-09-08 08:30:20+00
8811	1	sleep_hrs	9.44	hrs	apple_health_import	2022-09-09 09:27:45+00
8812	1	sleep_hrs	9.01	hrs	apple_health_import	2022-09-10 08:30:16+00
8813	1	sleep_hrs	6.68	hrs	apple_health_import	2022-09-11 08:30:12+00
8814	1	sleep_hrs	1.08	hrs	apple_health_import	2022-09-12 03:20:17+00
8815	1	sleep_hrs	7.07	hrs	apple_health_import	2022-09-13 03:45:43+00
8816	1	sleep_hrs	5.29	hrs	apple_health_import	2022-09-14 03:45:19+00
8817	1	sleep_hrs	7.25	hrs	apple_health_import	2022-09-15 03:45:06+00
8818	1	sleep_hrs	5.83	hrs	apple_health_import	2022-09-16 03:45:23+00
8819	1	sleep_hrs	5.09	hrs	apple_health_import	2022-09-17 04:00:15+00
8820	1	sleep_hrs	7.30	hrs	apple_health_import	2022-09-18 03:00:17+00
8821	1	sleep_hrs	9.48	hrs	apple_health_import	2022-09-19 08:32:19+00
8822	1	sleep_hrs	10.58	hrs	apple_health_import	2022-09-20 09:04:48+00
8823	1	sleep_hrs	11.94	hrs	apple_health_import	2022-09-21 09:00:27+00
8824	1	sleep_hrs	10.10	hrs	apple_health_import	2022-09-22 09:12:33+00
8825	1	sleep_hrs	8.84	hrs	apple_health_import	2022-09-23 09:00:05+00
8826	1	sleep_hrs	8.87	hrs	apple_health_import	2022-09-24 08:57:52+00
8827	1	sleep_hrs	7.55	hrs	apple_health_import	2022-09-25 09:00:00+00
8828	1	sleep_hrs	6.87	hrs	apple_health_import	2022-09-26 03:39:16+00
8829	1	sleep_hrs	6.34	hrs	apple_health_import	2022-09-27 03:30:28+00
8830	1	sleep_hrs	7.25	hrs	apple_health_import	2022-09-28 04:05:29+00
8831	1	sleep_hrs	6.91	hrs	apple_health_import	2022-09-29 04:03:41+00
8832	1	sleep_hrs	7.51	hrs	apple_health_import	2022-09-30 04:15:50+00
8833	1	sleep_hrs	4.32	hrs	apple_health_import	2022-10-01 03:30:00+00
8834	1	sleep_hrs	9.01	hrs	apple_health_import	2022-10-02 09:00:16+00
8835	1	sleep_hrs	5.94	hrs	apple_health_import	2022-10-03 03:28:35+00
8836	1	sleep_hrs	5.62	hrs	apple_health_import	2022-10-04 03:30:08+00
8837	1	sleep_hrs	7.31	hrs	apple_health_import	2022-10-05 12:20:04+00
8838	1	sleep_hrs	8.46	hrs	apple_health_import	2022-10-06 13:04:11+00
8839	1	sleep_hrs	6.43	hrs	apple_health_import	2022-10-07 12:00:11+00
8840	1	sleep_hrs	9.48	hrs	apple_health_import	2022-10-08 12:00:01+00
8841	1	sleep_hrs	5.83	hrs	apple_health_import	2022-10-09 08:00:13+00
8842	1	sleep_hrs	5.32	hrs	apple_health_import	2022-10-10 03:54:25+00
8843	1	sleep_hrs	6.44	hrs	apple_health_import	2022-10-11 03:00:16+00
8844	1	sleep_hrs	6.39	hrs	apple_health_import	2022-10-13 03:36:43+00
8845	1	sleep_hrs	6.24	hrs	apple_health_import	2022-10-14 03:46:24+00
8846	1	sleep_hrs	9.07	hrs	apple_health_import	2022-10-15 08:00:00+00
8847	1	sleep_hrs	8.83	hrs	apple_health_import	2022-10-16 07:58:04+00
8848	1	sleep_hrs	7.30	hrs	apple_health_import	2022-10-17 03:00:11+00
8849	1	sleep_hrs	7.25	hrs	apple_health_import	2022-10-18 11:00:25+00
8850	1	sleep_hrs	3.93	hrs	apple_health_import	2022-10-19 07:28:46+00
8851	1	sleep_hrs	5.67	hrs	apple_health_import	2022-10-20 11:00:22+00
8852	1	sleep_hrs	6.23	hrs	apple_health_import	2022-10-21 11:00:10+00
8853	1	sleep_hrs	7.91	hrs	apple_health_import	2022-10-22 08:00:15+00
8854	1	sleep_hrs	7.92	hrs	apple_health_import	2022-10-23 08:00:12+00
8855	1	sleep_hrs	7.41	hrs	apple_health_import	2022-10-24 03:30:09+00
8856	1	sleep_hrs	7.59	hrs	apple_health_import	2022-10-25 03:30:18+00
8857	1	sleep_hrs	7.45	hrs	apple_health_import	2022-10-26 03:57:35+00
8858	1	sleep_hrs	6.87	hrs	apple_health_import	2022-10-27 03:30:19+00
8859	1	sleep_hrs	7.87	hrs	apple_health_import	2022-10-28 03:30:15+00
8860	1	sleep_hrs	9.46	hrs	apple_health_import	2022-10-30 09:06:05+00
8861	1	sleep_hrs	5.52	hrs	apple_health_import	2022-10-31 09:21:45+00
8862	1	sleep_hrs	6.43	hrs	apple_health_import	2022-11-01 10:00:04+00
8863	1	sleep_hrs	8.23	hrs	apple_health_import	2022-11-02 14:58:58+00
8864	1	sleep_hrs	5.57	hrs	apple_health_import	2022-11-03 10:57:19+00
8865	1	sleep_hrs	4.99	hrs	apple_health_import	2022-11-04 11:03:53+00
8866	1	sleep_hrs	6.25	hrs	apple_health_import	2022-11-05 08:56:51+00
8867	1	sleep_hrs	6.40	hrs	apple_health_import	2022-11-06 09:00:20+00
8868	1	sleep_hrs	3.55	hrs	apple_health_import	2022-11-09 04:48:37+00
8869	1	sleep_hrs	7.58	hrs	apple_health_import	2022-11-10 04:30:18+00
8870	1	sleep_hrs	7.83	hrs	apple_health_import	2022-11-11 04:30:17+00
8871	1	sleep_hrs	7.94	hrs	apple_health_import	2022-11-12 09:00:10+00
8872	1	sleep_hrs	9.36	hrs	apple_health_import	2022-11-13 08:56:11+00
8873	1	sleep_hrs	7.05	hrs	apple_health_import	2022-11-14 04:30:07+00
8874	1	sleep_hrs	7.06	hrs	apple_health_import	2022-11-15 12:30:16+00
8875	1	sleep_hrs	8.39	hrs	apple_health_import	2022-11-16 12:09:18+00
8876	1	sleep_hrs	5.90	hrs	apple_health_import	2022-11-17 12:30:10+00
8877	1	sleep_hrs	8.01	hrs	apple_health_import	2022-11-18 12:30:25+00
8878	1	sleep_hrs	5.84	hrs	apple_health_import	2022-11-19 10:09:53+00
8879	1	sleep_hrs	3.18	hrs	apple_health_import	2022-11-20 10:00:40+00
8880	1	sleep_hrs	6.76	hrs	apple_health_import	2022-11-22 04:57:58+00
8881	1	sleep_hrs	4.48	hrs	apple_health_import	2022-11-23 05:16:21+00
8882	1	sleep_hrs	7.04	hrs	apple_health_import	2022-11-24 04:57:51+00
8883	1	sleep_hrs	6.91	hrs	apple_health_import	2022-11-25 04:57:36+00
8884	1	sleep_hrs	10.34	hrs	apple_health_import	2022-11-26 10:00:09+00
8885	1	sleep_hrs	8.50	hrs	apple_health_import	2022-11-27 11:10:45+00
8886	1	sleep_hrs	6.40	hrs	apple_health_import	2022-11-28 04:39:24+00
8887	1	sleep_hrs	2.00	hrs	apple_health_import	2022-11-29 04:30:18+00
8888	1	sleep_hrs	7.71	hrs	apple_health_import	2022-11-30 09:20:10+00
8889	1	sleep_hrs	7.50	hrs	apple_health_import	2022-12-01 09:45:10+00
8890	1	sleep_hrs	9.43	hrs	apple_health_import	2022-12-02 11:34:27+00
8891	1	sleep_hrs	6.73	hrs	apple_health_import	2022-12-03 09:52:05+00
8892	1	sleep_hrs	7.48	hrs	apple_health_import	2022-12-05 09:20:24+00
8893	1	sleep_hrs	6.87	hrs	apple_health_import	2022-12-06 09:29:55+00
8894	1	sleep_hrs	3.39	hrs	apple_health_import	2022-12-07 03:49:20+00
8895	1	sleep_hrs	4.78	hrs	apple_health_import	2022-12-08 04:06:34+00
8896	1	sleep_hrs	5.12	hrs	apple_health_import	2022-12-09 05:00:06+00
8897	1	sleep_hrs	8.51	hrs	apple_health_import	2022-12-10 09:55:17+00
8898	1	sleep_hrs	5.93	hrs	apple_health_import	2022-12-11 10:00:19+00
8899	1	sleep_hrs	6.27	hrs	apple_health_import	2022-12-12 09:32:05+00
8900	1	sleep_hrs	6.84	hrs	apple_health_import	2022-12-13 09:35:16+00
8901	1	sleep_hrs	6.43	hrs	apple_health_import	2022-12-14 12:46:18+00
8902	1	sleep_hrs	5.88	hrs	apple_health_import	2022-12-15 10:02:19+00
8903	1	sleep_hrs	10.23	hrs	apple_health_import	2022-12-16 12:00:14+00
8904	1	sleep_hrs	8.85	hrs	apple_health_import	2022-12-17 10:00:10+00
8905	1	sleep_hrs	9.63	hrs	apple_health_import	2022-12-18 10:09:13+00
8906	1	sleep_hrs	8.44	hrs	apple_health_import	2022-12-19 14:00:05+00
8907	1	sleep_hrs	11.66	hrs	apple_health_import	2022-12-20 13:58:29+00
8908	1	sleep_hrs	3.96	hrs	apple_health_import	2022-12-21 09:15:34+00
8909	1	sleep_hrs	7.78	hrs	apple_health_import	2022-12-22 13:56:01+00
8910	1	sleep_hrs	13.79	hrs	apple_health_import	2022-12-23 14:17:31+00
8911	1	sleep_hrs	5.19	hrs	apple_health_import	2022-12-24 10:00:15+00
8912	1	sleep_hrs	5.06	hrs	apple_health_import	2022-12-25 10:00:16+00
8913	1	sleep_hrs	8.90	hrs	apple_health_import	2022-12-26 13:53:20+00
8914	1	sleep_hrs	10.78	hrs	apple_health_import	2022-12-27 14:00:04+00
8915	1	sleep_hrs	5.69	hrs	apple_health_import	2022-12-28 11:27:05+00
8916	1	sleep_hrs	4.64	hrs	apple_health_import	2022-12-29 13:15:31+00
8917	1	sleep_hrs	8.02	hrs	apple_health_import	2022-12-30 13:53:35+00
8918	1	sleep_hrs	8.91	hrs	apple_health_import	2022-12-31 10:00:07+00
8919	1	sleep_hrs	9.43	hrs	apple_health_import	2023-01-01 10:00:13+00
8920	1	sleep_hrs	5.66	hrs	apple_health_import	2023-01-02 13:57:05+00
8921	1	sleep_hrs	2.95	hrs	apple_health_import	2023-01-03 04:49:14+00
8922	1	sleep_hrs	4.63	hrs	apple_health_import	2023-01-04 05:00:23+00
8923	1	sleep_hrs	5.48	hrs	apple_health_import	2023-01-05 05:00:19+00
8924	1	sleep_hrs	5.89	hrs	apple_health_import	2023-01-06 06:55:24+00
8925	1	sleep_hrs	7.40	hrs	apple_health_import	2023-01-07 09:56:35+00
8926	1	sleep_hrs	9.54	hrs	apple_health_import	2023-01-08 10:00:15+00
8927	1	sleep_hrs	1.83	hrs	apple_health_import	2023-01-09 10:20:00+00
8928	1	sleep_hrs	8.87	hrs	apple_health_import	2023-01-10 10:30:07+00
8929	1	sleep_hrs	16.50	hrs	apple_health_import	2023-01-11 12:39:21+00
8930	1	sleep_hrs	8.57	hrs	apple_health_import	2023-01-12 11:00:07+00
8931	1	sleep_hrs	8.37	hrs	apple_health_import	2023-01-13 11:09:21+00
8932	1	sleep_hrs	0.03	hrs	apple_health_import	2023-01-14 06:17:00+00
8933	1	sleep_hrs	9.70	hrs	apple_health_import	2023-01-15 05:20:13+00
8934	1	sleep_hrs	9.39	hrs	apple_health_import	2023-01-16 11:02:17+00
8935	1	sleep_hrs	9.19	hrs	apple_health_import	2023-01-17 04:00:13+00
8936	1	sleep_hrs	6.33	hrs	apple_health_import	2023-01-18 04:39:26+00
8937	1	sleep_hrs	9.47	hrs	apple_health_import	2023-01-19 04:28:03+00
8938	1	sleep_hrs	5.67	hrs	apple_health_import	2023-01-20 04:30:27+00
8939	1	sleep_hrs	5.48	hrs	apple_health_import	2023-01-21 04:32:51+00
8940	1	sleep_hrs	9.53	hrs	apple_health_import	2023-01-22 05:20:14+00
8941	1	sleep_hrs	4.30	hrs	apple_health_import	2023-01-23 04:31:22+00
8942	1	sleep_hrs	4.10	hrs	apple_health_import	2023-01-24 11:30:00+00
8943	1	sleep_hrs	5.62	hrs	apple_health_import	2023-01-25 10:34:25+00
8944	1	sleep_hrs	4.34	hrs	apple_health_import	2023-01-26 11:42:45+00
8945	1	sleep_hrs	5.00	hrs	apple_health_import	2023-01-27 11:39:24+00
8946	1	sleep_hrs	12.23	hrs	apple_health_import	2023-01-28 12:00:19+00
8947	1	sleep_hrs	10.34	hrs	apple_health_import	2023-01-29 12:00:12+00
8948	1	sleep_hrs	3.14	hrs	apple_health_import	2023-01-30 17:58:16+00
8949	1	sleep_hrs	6.43	hrs	apple_health_import	2023-01-31 02:03:46+00
8950	1	sleep_hrs	7.92	hrs	apple_health_import	2023-02-01 06:30:11+00
8951	1	sleep_hrs	5.76	hrs	apple_health_import	2023-02-02 04:50:17+00
8952	1	sleep_hrs	4.98	hrs	apple_health_import	2023-02-03 05:25:00+00
8953	1	sleep_hrs	7.25	hrs	apple_health_import	2023-02-04 05:00:22+00
8954	1	sleep_hrs	6.02	hrs	apple_health_import	2023-02-05 11:49:51+00
8955	1	sleep_hrs	4.44	hrs	apple_health_import	2023-02-06 05:28:46+00
8956	1	sleep_hrs	5.53	hrs	apple_health_import	2023-02-07 14:45:26+00
8957	1	sleep_hrs	5.57	hrs	apple_health_import	2023-02-08 14:27:10+00
8958	1	sleep_hrs	6.33	hrs	apple_health_import	2023-02-09 16:01:40+00
8959	1	sleep_hrs	7.06	hrs	apple_health_import	2023-02-10 16:34:05+00
8960	1	sleep_hrs	3.60	hrs	apple_health_import	2023-02-11 12:00:18+00
8961	1	sleep_hrs	4.25	hrs	apple_health_import	2023-02-12 12:00:09+00
8962	1	sleep_hrs	15.00	hrs	apple_health_import	2023-02-13 15:50:00+00
8963	1	sleep_hrs	7.43	hrs	apple_health_import	2023-02-14 17:39:16+00
8964	1	sleep_hrs	4.62	hrs	apple_health_import	2023-02-15 17:05:41+00
8965	1	sleep_hrs	12.33	hrs	apple_health_import	2023-02-16 17:59:13+00
8966	1	sleep_hrs	6.07	hrs	apple_health_import	2023-02-17 17:33:11+00
8967	1	sleep_hrs	4.82	hrs	apple_health_import	2023-02-18 17:38:13+00
8968	1	sleep_hrs	3.03	hrs	apple_health_import	2023-02-19 13:36:11+00
8969	1	sleep_hrs	2.23	hrs	apple_health_import	2023-02-20 16:08:33+00
8970	1	sleep_hrs	3.03	hrs	apple_health_import	2023-02-21 15:30:19+00
8971	1	sleep_hrs	5.34	hrs	apple_health_import	2023-02-22 15:15:13+00
8972	1	sleep_hrs	4.32	hrs	apple_health_import	2023-02-23 15:25:24+00
8973	1	sleep_hrs	3.38	hrs	apple_health_import	2023-02-24 12:57:21+00
8974	1	sleep_hrs	7.61	hrs	apple_health_import	2023-02-25 14:09:16+00
8975	1	sleep_hrs	3.68	hrs	apple_health_import	2023-02-26 14:01:35+00
8976	1	sleep_hrs	2.68	hrs	apple_health_import	2023-02-27 17:50:24+00
8977	1	sleep_hrs	4.87	hrs	apple_health_import	2023-02-28 15:28:13+00
8978	1	sleep_hrs	5.24	hrs	apple_health_import	2023-03-01 14:48:36+00
8979	1	sleep_hrs	2.12	hrs	apple_health_import	2023-03-02 17:59:41+00
8980	1	sleep_hrs	6.81	hrs	apple_health_import	2023-03-03 17:46:04+00
8981	1	sleep_hrs	3.30	hrs	apple_health_import	2023-03-04 14:00:22+00
8982	1	sleep_hrs	2.34	hrs	apple_health_import	2023-03-05 13:52:21+00
8983	1	sleep_hrs	3.08	hrs	apple_health_import	2023-03-06 17:57:53+00
8984	1	sleep_hrs	7.73	hrs	apple_health_import	2023-03-07 17:49:14+00
8985	1	sleep_hrs	5.48	hrs	apple_health_import	2023-03-09 16:09:36+00
8986	1	sleep_hrs	7.98	hrs	apple_health_import	2023-03-10 16:00:03+00
8987	1	sleep_hrs	3.42	hrs	apple_health_import	2023-03-11 14:00:16+00
8988	1	sleep_hrs	5.50	hrs	apple_health_import	2023-03-12 14:00:12+00
8989	1	sleep_hrs	4.09	hrs	apple_health_import	2023-03-13 15:22:19+00
8990	1	sleep_hrs	4.10	hrs	apple_health_import	2023-03-14 15:58:10+00
8991	1	sleep_hrs	7.57	hrs	apple_health_import	2023-03-15 16:00:11+00
8992	1	sleep_hrs	2.80	hrs	apple_health_import	2023-03-16 15:40:35+00
8993	1	sleep_hrs	7.49	hrs	apple_health_import	2023-03-17 15:42:47+00
8994	1	sleep_hrs	3.88	hrs	apple_health_import	2023-03-18 13:05:23+00
8995	1	sleep_hrs	6.18	hrs	apple_health_import	2023-03-19 13:56:23+00
8996	1	sleep_hrs	7.28	hrs	apple_health_import	2023-03-20 15:54:01+00
8997	1	sleep_hrs	4.68	hrs	apple_health_import	2023-03-21 17:50:18+00
8998	1	sleep_hrs	5.92	hrs	apple_health_import	2023-03-22 16:01:33+00
8999	1	sleep_hrs	7.16	hrs	apple_health_import	2023-03-23 15:17:22+00
9000	1	sleep_hrs	12.47	hrs	apple_health_import	2023-03-24 17:00:10+00
9001	1	sleep_hrs	4.44	hrs	apple_health_import	2023-03-25 13:40:02+00
9002	1	sleep_hrs	3.05	hrs	apple_health_import	2023-03-26 13:00:14+00
9003	1	sleep_hrs	6.21	hrs	apple_health_import	2023-03-27 16:00:09+00
9004	1	sleep_hrs	2.61	hrs	apple_health_import	2023-03-28 15:42:37+00
9005	1	sleep_hrs	3.04	hrs	apple_health_import	2023-03-29 14:54:05+00
9006	1	sleep_hrs	9.20	hrs	apple_health_import	2023-03-30 16:00:03+00
9007	1	sleep_hrs	9.03	hrs	apple_health_import	2023-03-31 16:00:03+00
9008	1	sleep_hrs	6.00	hrs	apple_health_import	2023-04-01 13:00:17+00
9009	1	sleep_hrs	7.44	hrs	apple_health_import	2023-04-02 13:00:07+00
9010	1	sleep_hrs	7.46	hrs	apple_health_import	2023-04-03 16:00:16+00
9011	1	sleep_hrs	6.03	hrs	apple_health_import	2023-04-04 15:57:04+00
9012	1	sleep_hrs	7.72	hrs	apple_health_import	2023-04-05 16:00:07+00
9013	1	sleep_hrs	5.58	hrs	apple_health_import	2023-04-06 16:03:22+00
9014	1	sleep_hrs	6.54	hrs	apple_health_import	2023-04-07 13:00:07+00
9015	1	sleep_hrs	4.78	hrs	apple_health_import	2023-04-08 13:00:26+00
9016	1	sleep_hrs	4.57	hrs	apple_health_import	2023-04-09 13:00:08+00
9017	1	sleep_hrs	4.19	hrs	apple_health_import	2023-04-10 13:00:05+00
9018	1	sleep_hrs	7.19	hrs	apple_health_import	2023-04-11 13:00:09+00
9019	1	sleep_hrs	7.97	hrs	apple_health_import	2023-04-12 11:30:18+00
9020	1	sleep_hrs	7.51	hrs	apple_health_import	2023-04-13 11:00:03+00
9021	1	sleep_hrs	7.95	hrs	apple_health_import	2023-04-14 11:00:06+00
9022	1	sleep_hrs	5.31	hrs	apple_health_import	2023-04-15 13:31:28+00
9023	1	sleep_hrs	6.32	hrs	apple_health_import	2023-04-16 13:50:21+00
9024	1	sleep_hrs	8.09	hrs	apple_health_import	2023-04-17 04:00:08+00
9025	1	sleep_hrs	9.45	hrs	apple_health_import	2023-04-18 04:00:08+00
9026	1	sleep_hrs	8.02	hrs	apple_health_import	2023-04-19 04:00:08+00
9027	1	sleep_hrs	7.76	hrs	apple_health_import	2023-04-20 03:30:10+00
9028	1	sleep_hrs	7.98	hrs	apple_health_import	2023-04-21 04:00:15+00
9029	1	sleep_hrs	7.37	hrs	apple_health_import	2023-04-22 13:40:14+00
9030	1	sleep_hrs	7.50	hrs	apple_health_import	2023-04-23 13:40:13+00
9031	1	sleep_hrs	8.91	hrs	apple_health_import	2023-04-24 04:00:15+00
9032	1	sleep_hrs	6.84	hrs	apple_health_import	2023-04-25 04:00:17+00
9033	1	sleep_hrs	7.79	hrs	apple_health_import	2023-04-26 04:00:18+00
9034	1	sleep_hrs	8.67	hrs	apple_health_import	2023-04-27 14:30:07+00
9035	1	sleep_hrs	7.30	hrs	apple_health_import	2023-04-28 04:00:21+00
9036	1	sleep_hrs	6.06	hrs	apple_health_import	2023-04-29 13:40:06+00
9037	1	sleep_hrs	6.74	hrs	apple_health_import	2023-04-30 13:40:06+00
9038	1	sleep_hrs	7.87	hrs	apple_health_import	2023-05-01 04:00:06+00
9039	1	sleep_hrs	7.40	hrs	apple_health_import	2023-05-02 04:00:07+00
9040	1	sleep_hrs	7.49	hrs	apple_health_import	2023-05-03 04:00:10+00
9041	1	sleep_hrs	7.87	hrs	apple_health_import	2023-05-04 11:03:25+00
9042	1	sleep_hrs	8.84	hrs	apple_health_import	2023-05-05 04:00:15+00
9043	1	sleep_hrs	5.53	hrs	apple_health_import	2023-05-06 13:41:18+00
9044	1	sleep_hrs	7.34	hrs	apple_health_import	2023-05-07 13:42:26+00
9045	1	sleep_hrs	7.69	hrs	apple_health_import	2023-05-08 04:00:19+00
9046	1	sleep_hrs	8.44	hrs	apple_health_import	2023-05-09 04:00:07+00
9047	1	sleep_hrs	8.97	hrs	apple_health_import	2023-05-10 04:00:12+00
9048	1	sleep_hrs	6.44	hrs	apple_health_import	2023-05-11 04:09:11+00
9049	1	sleep_hrs	5.62	hrs	apple_health_import	2023-05-12 04:30:05+00
9050	1	sleep_hrs	6.91	hrs	apple_health_import	2023-05-13 13:40:04+00
9051	1	sleep_hrs	6.87	hrs	apple_health_import	2023-05-14 13:40:14+00
9052	1	sleep_hrs	8.65	hrs	apple_health_import	2023-05-15 04:30:30+00
9053	1	sleep_hrs	9.39	hrs	apple_health_import	2023-05-16 13:31:16+00
9054	1	sleep_hrs	8.00	hrs	apple_health_import	2023-05-17 13:30:18+00
9055	1	sleep_hrs	7.90	hrs	apple_health_import	2023-05-18 13:39:10+00
9056	1	sleep_hrs	7.96	hrs	apple_health_import	2023-05-19 13:30:14+00
9057	1	sleep_hrs	8.18	hrs	apple_health_import	2023-05-20 15:07:50+00
9058	1	sleep_hrs	8.85	hrs	apple_health_import	2023-05-22 13:30:19+00
9059	1	sleep_hrs	7.90	hrs	apple_health_import	2023-05-23 13:31:00+00
9060	1	sleep_hrs	9.16	hrs	apple_health_import	2023-05-24 13:39:31+00
9061	1	sleep_hrs	9.18	hrs	apple_health_import	2023-05-25 13:33:11+00
9062	1	sleep_hrs	9.20	hrs	apple_health_import	2023-05-26 13:31:05+00
9063	1	sleep_hrs	9.20	hrs	apple_health_import	2023-05-27 15:00:05+00
9064	1	sleep_hrs	7.75	hrs	apple_health_import	2023-05-28 15:00:13+00
9065	1	sleep_hrs	9.50	hrs	apple_health_import	2023-05-29 13:30:06+00
9066	1	sleep_hrs	7.51	hrs	apple_health_import	2023-05-30 04:30:06+00
9067	1	sleep_hrs	9.52	hrs	apple_health_import	2023-05-31 04:35:19+00
9068	1	sleep_hrs	8.13	hrs	apple_health_import	2023-06-01 04:30:16+00
9069	1	sleep_hrs	8.28	hrs	apple_health_import	2023-06-02 04:30:18+00
9070	1	sleep_hrs	9.08	hrs	apple_health_import	2023-06-03 15:00:07+00
9071	1	sleep_hrs	8.16	hrs	apple_health_import	2023-06-04 15:09:42+00
9072	1	sleep_hrs	9.09	hrs	apple_health_import	2023-06-05 15:10:44+00
9073	1	sleep_hrs	7.83	hrs	apple_health_import	2023-06-06 15:00:18+00
9074	1	sleep_hrs	5.03	hrs	apple_health_import	2023-06-07 15:00:07+00
9075	1	sleep_hrs	4.33	hrs	apple_health_import	2023-06-08 15:00:07+00
9076	1	sleep_hrs	3.18	hrs	apple_health_import	2023-06-09 15:00:08+00
9077	1	sleep_hrs	5.69	hrs	apple_health_import	2023-06-10 14:59:03+00
9078	1	sleep_hrs	5.77	hrs	apple_health_import	2023-06-11 16:30:05+00
9079	1	sleep_hrs	2.29	hrs	apple_health_import	2023-06-12 16:35:10+00
9080	1	sleep_hrs	3.11	hrs	apple_health_import	2023-06-13 16:35:42+00
9081	1	sleep_hrs	11.58	hrs	apple_health_import	2023-06-14 16:32:08+00
9082	1	sleep_hrs	12.78	hrs	apple_health_import	2023-06-15 16:31:23+00
9083	1	sleep_hrs	2.95	hrs	apple_health_import	2023-06-16 16:56:53+00
9084	1	sleep_hrs	11.17	hrs	apple_health_import	2023-06-17 15:00:12+00
9085	1	sleep_hrs	4.90	hrs	apple_health_import	2023-06-18 14:59:03+00
9086	1	sleep_hrs	8.13	hrs	apple_health_import	2023-06-21 03:40:10+00
9087	1	sleep_hrs	11.63	hrs	apple_health_import	2023-06-24 10:00:11+00
9088	1	sleep_hrs	11.98	hrs	apple_health_import	2023-06-25 10:00:16+00
9089	1	sleep_hrs	7.91	hrs	apple_health_import	2023-07-01 10:00:17+00
9090	1	sleep_hrs	3.11	hrs	apple_health_import	2023-07-02 09:58:40+00
9091	1	sleep_hrs	10.88	hrs	apple_health_import	2023-07-08 10:00:00+00
9092	1	sleep_hrs	10.73	hrs	apple_health_import	2023-07-09 10:00:09+00
9093	1	sleep_hrs	11.75	hrs	apple_health_import	2023-07-15 09:00:23+00
9094	1	sleep_hrs	11.25	hrs	apple_health_import	2023-07-22 10:02:58+00
9095	1	sleep_hrs	12.16	hrs	apple_health_import	2023-07-23 10:00:23+00
9096	1	sleep_hrs	10.22	hrs	apple_health_import	2023-07-29 10:00:20+00
9097	1	sleep_hrs	12.50	hrs	apple_health_import	2023-07-30 10:00:10+00
9098	1	sleep_hrs	9.10	hrs	apple_health_import	2023-08-05 10:08:53+00
9099	1	sleep_hrs	7.43	hrs	apple_health_import	2023-08-06 07:14:04+00
9100	1	sleep_hrs	3.28	hrs	apple_health_import	2023-08-09 13:00:21+00
9101	1	sleep_hrs	4.35	hrs	apple_health_import	2023-08-12 11:00:18+00
9102	1	sleep_hrs	6.39	hrs	apple_health_import	2023-08-13 11:00:04+00
9103	1	sleep_hrs	4.51	hrs	apple_health_import	2023-08-19 10:59:03+00
9104	1	sleep_hrs	5.02	hrs	apple_health_import	2023-08-20 11:00:11+00
9105	1	sleep_hrs	4.63	hrs	apple_health_import	2023-08-26 11:00:19+00
9106	1	sleep_hrs	6.06	hrs	apple_health_import	2023-08-27 11:01:58+00
9107	1	sleep_hrs	5.02	hrs	apple_health_import	2023-09-02 11:00:37+00
9108	1	sleep_hrs	4.62	hrs	apple_health_import	2023-09-03 07:00:23+00
9109	1	sleep_hrs	11.47	hrs	apple_health_import	2023-09-06 09:00:14+00
9110	1	sleep_hrs	7.46	hrs	apple_health_import	2023-09-07 08:30:16+00
9111	1	sleep_hrs	5.61	hrs	apple_health_import	2023-09-08 08:48:57+00
9112	1	sleep_hrs	5.11	hrs	apple_health_import	2023-09-09 08:30:36+00
9113	1	sleep_hrs	9.71	hrs	apple_health_import	2023-09-10 08:30:11+00
9114	1	sleep_hrs	6.19	hrs	apple_health_import	2023-09-11 04:00:09+00
9115	1	sleep_hrs	3.42	hrs	apple_health_import	2023-09-12 04:09:36+00
9116	1	sleep_hrs	6.07	hrs	apple_health_import	2023-09-13 04:09:29+00
9117	1	sleep_hrs	4.48	hrs	apple_health_import	2023-09-14 06:18:33+00
9118	1	sleep_hrs	6.24	hrs	apple_health_import	2023-09-15 04:00:56+00
9119	1	sleep_hrs	7.41	hrs	apple_health_import	2023-09-16 11:00:10+00
9120	1	sleep_hrs	7.00	hrs	apple_health_import	2023-09-17 03:36:33+00
9121	1	sleep_hrs	6.48	hrs	apple_health_import	2023-09-18 04:00:08+00
9122	1	sleep_hrs	2.08	hrs	apple_health_import	2023-09-19 03:53:15+00
9123	1	sleep_hrs	4.76	hrs	apple_health_import	2023-09-20 10:04:13+00
9124	1	sleep_hrs	2.35	hrs	apple_health_import	2023-09-21 04:09:35+00
9125	1	sleep_hrs	2.71	hrs	apple_health_import	2023-09-22 04:00:12+00
9126	1	sleep_hrs	4.33	hrs	apple_health_import	2023-09-23 04:18:44+00
9127	1	sleep_hrs	7.53	hrs	apple_health_import	2023-09-24 04:05:23+00
9128	1	sleep_hrs	5.82	hrs	apple_health_import	2023-09-25 04:00:13+00
9129	1	sleep_hrs	2.28	hrs	apple_health_import	2023-09-26 05:03:22+00
9130	1	sleep_hrs	5.02	hrs	apple_health_import	2023-09-27 05:00:00+00
9131	1	sleep_hrs	1.82	hrs	apple_health_import	2023-09-28 05:00:01+00
9132	1	sleep_hrs	2.13	hrs	apple_health_import	2023-09-29 05:10:29+00
9133	1	sleep_hrs	1.19	hrs	apple_health_import	2023-09-30 03:45:31+00
9134	1	sleep_hrs	6.07	hrs	apple_health_import	2023-10-01 05:00:21+00
9135	1	sleep_hrs	6.39	hrs	apple_health_import	2023-10-02 05:00:12+00
9136	1	sleep_hrs	1.04	hrs	apple_health_import	2023-10-03 12:45:47+00
9137	1	sleep_hrs	9.41	hrs	apple_health_import	2023-10-04 12:55:06+00
9138	1	sleep_hrs	7.88	hrs	apple_health_import	2023-10-05 13:00:18+00
9139	1	sleep_hrs	8.59	hrs	apple_health_import	2023-10-06 13:00:13+00
9140	1	sleep_hrs	8.25	hrs	apple_health_import	2023-10-07 13:00:06+00
9141	1	sleep_hrs	9.50	hrs	apple_health_import	2023-10-08 13:00:11+00
9142	1	sleep_hrs	7.60	hrs	apple_health_import	2023-10-09 13:09:20+00
9143	1	sleep_hrs	5.15	hrs	apple_health_import	2023-10-10 15:00:00+00
9144	1	sleep_hrs	4.93	hrs	apple_health_import	2023-10-11 13:00:17+00
9145	1	sleep_hrs	2.56	hrs	apple_health_import	2023-10-12 13:00:10+00
9146	1	sleep_hrs	3.83	hrs	apple_health_import	2023-10-13 13:00:06+00
9147	1	sleep_hrs	6.26	hrs	apple_health_import	2023-10-14 13:00:07+00
9148	1	sleep_hrs	9.51	hrs	apple_health_import	2023-10-15 13:00:20+00
9149	1	sleep_hrs	3.18	hrs	apple_health_import	2023-10-16 13:00:15+00
9150	1	sleep_hrs	3.41	hrs	apple_health_import	2023-10-17 12:58:58+00
9151	1	sleep_hrs	6.74	hrs	apple_health_import	2023-10-18 13:01:10+00
9152	1	sleep_hrs	5.18	hrs	apple_health_import	2023-10-19 12:36:28+00
9153	1	sleep_hrs	7.98	hrs	apple_health_import	2023-10-20 04:45:07+00
9154	1	sleep_hrs	7.55	hrs	apple_health_import	2023-10-21 04:52:32+00
9155	1	sleep_hrs	8.19	hrs	apple_health_import	2023-10-22 04:45:06+00
9156	1	sleep_hrs	7.31	hrs	apple_health_import	2023-10-23 04:45:15+00
9157	1	sleep_hrs	4.85	hrs	apple_health_import	2023-10-24 04:07:51+00
9158	1	sleep_hrs	5.78	hrs	apple_health_import	2023-10-25 04:45:18+00
9159	1	sleep_hrs	6.73	hrs	apple_health_import	2023-10-26 05:00:00+00
9160	1	sleep_hrs	8.31	hrs	apple_health_import	2023-10-27 04:00:57+00
9161	1	sleep_hrs	7.88	hrs	apple_health_import	2023-10-28 04:00:12+00
9162	1	sleep_hrs	9.66	hrs	apple_health_import	2023-10-29 05:00:11+00
9163	1	sleep_hrs	8.26	hrs	apple_health_import	2023-10-30 05:02:35+00
9164	1	sleep_hrs	7.52	hrs	apple_health_import	2023-10-31 06:00:13+00
9165	1	sleep_hrs	3.83	hrs	apple_health_import	2023-11-01 06:06:01+00
9166	1	sleep_hrs	6.21	hrs	apple_health_import	2023-11-02 06:27:59+00
9167	1	sleep_hrs	9.79	hrs	apple_health_import	2023-11-03 09:25:43+00
9168	1	sleep_hrs	6.55	hrs	apple_health_import	2023-11-04 06:00:16+00
9169	1	sleep_hrs	7.34	hrs	apple_health_import	2023-11-05 09:32:59+00
9170	1	sleep_hrs	6.51	hrs	apple_health_import	2023-11-06 08:28:37+00
9171	1	sleep_hrs	9.17	hrs	apple_health_import	2023-11-07 08:30:11+00
9172	1	sleep_hrs	6.38	hrs	apple_health_import	2023-11-08 07:40:29+00
9173	1	sleep_hrs	5.17	hrs	apple_health_import	2023-11-09 08:30:25+00
9174	1	sleep_hrs	5.69	hrs	apple_health_import	2023-11-10 08:30:10+00
9175	1	sleep_hrs	1.59	hrs	apple_health_import	2023-11-11 08:28:29+00
9176	1	sleep_hrs	8.41	hrs	apple_health_import	2023-11-12 08:30:12+00
9177	1	sleep_hrs	6.39	hrs	apple_health_import	2023-11-13 06:01:10+00
9178	1	sleep_hrs	7.75	hrs	apple_health_import	2023-11-14 08:30:00+00
9179	1	sleep_hrs	7.93	hrs	apple_health_import	2023-11-15 08:30:16+00
9180	1	sleep_hrs	8.16	hrs	apple_health_import	2023-11-16 08:30:14+00
9181	1	sleep_hrs	2.93	hrs	apple_health_import	2023-11-17 08:30:17+00
9182	1	sleep_hrs	7.13	hrs	apple_health_import	2023-11-18 14:07:50+00
9183	1	sleep_hrs	4.98	hrs	apple_health_import	2023-11-19 08:30:15+00
9184	1	sleep_hrs	6.35	hrs	apple_health_import	2023-11-20 08:30:17+00
9185	1	sleep_hrs	6.03	hrs	apple_health_import	2023-11-21 09:07:34+00
9186	1	sleep_hrs	6.78	hrs	apple_health_import	2023-11-22 08:58:58+00
9187	1	sleep_hrs	7.00	hrs	apple_health_import	2023-11-23 09:59:52+00
9188	1	sleep_hrs	8.28	hrs	apple_health_import	2023-11-24 09:58:38+00
9189	1	sleep_hrs	7.31	hrs	apple_health_import	2023-11-25 10:00:15+00
9190	1	sleep_hrs	6.13	hrs	apple_health_import	2023-11-26 10:09:29+00
9191	1	sleep_hrs	3.35	hrs	apple_health_import	2023-11-27 09:00:58+00
9192	1	sleep_hrs	6.84	hrs	apple_health_import	2023-11-28 10:00:18+00
9193	1	sleep_hrs	7.79	hrs	apple_health_import	2023-11-29 10:00:15+00
9194	1	sleep_hrs	7.80	hrs	apple_health_import	2023-11-30 10:00:11+00
9195	1	sleep_hrs	10.65	hrs	apple_health_import	2023-12-01 10:00:11+00
9196	1	sleep_hrs	8.28	hrs	apple_health_import	2023-12-02 10:00:14+00
9197	1	sleep_hrs	11.33	hrs	apple_health_import	2023-12-03 10:00:21+00
9198	1	sleep_hrs	3.23	hrs	apple_health_import	2023-12-04 10:00:14+00
9199	1	sleep_hrs	4.41	hrs	apple_health_import	2023-12-05 07:58:54+00
9200	1	sleep_hrs	3.99	hrs	apple_health_import	2023-12-06 08:09:45+00
9201	1	sleep_hrs	4.32	hrs	apple_health_import	2023-12-07 08:00:00+00
9202	1	sleep_hrs	5.68	hrs	apple_health_import	2023-12-08 10:00:30+00
9203	1	sleep_hrs	3.78	hrs	apple_health_import	2023-12-09 09:40:10+00
9204	1	sleep_hrs	4.49	hrs	apple_health_import	2023-12-10 09:40:16+00
9205	1	sleep_hrs	3.99	hrs	apple_health_import	2023-12-11 07:58:47+00
9206	1	sleep_hrs	5.70	hrs	apple_health_import	2023-12-12 08:09:37+00
9207	1	sleep_hrs	4.73	hrs	apple_health_import	2023-12-13 05:27:48+00
9208	1	sleep_hrs	5.50	hrs	apple_health_import	2023-12-14 08:00:00+00
9209	1	sleep_hrs	3.18	hrs	apple_health_import	2023-12-15 04:29:10+00
9210	1	sleep_hrs	6.23	hrs	apple_health_import	2023-12-16 05:00:20+00
9211	1	sleep_hrs	2.17	hrs	apple_health_import	2023-12-17 05:01:32+00
9212	1	sleep_hrs	5.38	hrs	apple_health_import	2023-12-19 02:28:56+00
9213	1	sleep_hrs	4.54	hrs	apple_health_import	2023-12-18 17:50:15+00
9214	1	sleep_hrs	3.68	hrs	apple_health_import	2023-12-20 05:00:19+00
9215	1	sleep_hrs	4.04	hrs	apple_health_import	2023-12-21 17:54:18+00
9216	1	sleep_hrs	6.64	hrs	apple_health_import	2023-12-22 04:00:39+00
9217	1	sleep_hrs	7.05	hrs	apple_health_import	2023-12-23 17:58:49+00
9218	1	sleep_hrs	6.45	hrs	apple_health_import	2023-12-24 09:47:00+00
9219	1	sleep_hrs	6.77	hrs	apple_health_import	2023-12-25 05:01:55+00
9220	1	sleep_hrs	6.68	hrs	apple_health_import	2023-12-26 04:00:17+00
9221	1	sleep_hrs	8.83	hrs	apple_health_import	2023-12-27 04:00:16+00
9222	1	sleep_hrs	4.39	hrs	apple_health_import	2023-12-28 05:09:24+00
9223	1	sleep_hrs	4.28	hrs	apple_health_import	2023-12-29 17:46:49+00
9224	1	sleep_hrs	6.03	hrs	apple_health_import	2023-12-30 03:00:15+00
9225	1	sleep_hrs	4.78	hrs	apple_health_import	2023-12-31 09:56:00+00
9226	1	sleep_hrs	4.82	hrs	apple_health_import	2024-01-01 05:00:19+00
9227	1	sleep_hrs	10.12	hrs	apple_health_import	2024-01-02 05:09:20+00
9228	1	sleep_hrs	3.47	hrs	apple_health_import	2024-01-03 05:25:18+00
9229	1	sleep_hrs	3.21	hrs	apple_health_import	2024-01-04 07:00:22+00
9230	1	sleep_hrs	2.68	hrs	apple_health_import	2024-01-05 07:42:00+00
9231	1	sleep_hrs	4.93	hrs	apple_health_import	2024-01-06 07:56:18+00
9232	1	sleep_hrs	6.99	hrs	apple_health_import	2024-01-07 08:00:21+00
9233	1	sleep_hrs	1.85	hrs	apple_health_import	2024-01-08 08:20:00+00
9234	1	sleep_hrs	7.02	hrs	apple_health_import	2024-01-09 06:29:22+00
9235	1	sleep_hrs	2.90	hrs	apple_health_import	2024-01-10 09:24:00+00
9236	1	sleep_hrs	8.77	hrs	apple_health_import	2024-01-11 06:30:15+00
9237	1	sleep_hrs	5.53	hrs	apple_health_import	2024-01-12 06:30:17+00
9238	1	sleep_hrs	3.31	hrs	apple_health_import	2024-01-13 06:28:08+00
9239	1	sleep_hrs	8.87	hours	fitbit_backfill	2024-05-26 00:00:00+00
9240	1	resting_hr	53.00	bpm	fitbit_backfill	2024-05-26 00:00:00+00
9241	1	steps	10590.00	count	fitbit_backfill	2024-05-26 00:00:00+00
9242	1	body_fat	2.00	%	apple_health_import	2023-06-06 23:00:00+00
9243	1	cycling_distance	1.39	km	apple_health_import	2022-07-25 23:00:00+00
9244	1	cycling_distance	2.17	km	apple_health_import	2022-07-28 23:00:00+00
9245	1	cycling_distance	8.24	km	apple_health_import	2022-08-01 23:00:00+00
9246	1	cycling_distance	5.98	km	apple_health_import	2022-08-05 23:00:00+00
9247	1	cycling_distance	1.31	km	apple_health_import	2022-08-07 23:00:00+00
9248	1	cycling_distance	1.28	km	apple_health_import	2022-08-11 23:00:00+00
9249	1	cycling_distance	2.39	km	apple_health_import	2022-08-15 23:00:00+00
9250	1	cycling_distance	1.20	km	apple_health_import	2022-08-19 23:00:00+00
9251	1	cycling_distance	1.14	km	apple_health_import	2022-08-30 23:00:00+00
9252	1	cycling_distance	1.97	km	apple_health_import	2022-09-22 23:00:00+00
9253	1	cycling_distance	1.21	km	apple_health_import	2023-06-08 23:00:00+00
9254	1	cycling_distance	1.07	km	apple_health_import	2023-06-12 23:00:00+00
9255	1	cycling_distance	5.35	km	apple_health_import	2023-06-16 23:00:00+00
9256	1	cycling_distance	0.82	km	apple_health_import	2023-06-22 23:00:00+00
9257	1	cycling_distance	2.56	km	apple_health_import	2023-06-29 23:00:00+00
9258	1	cycling_distance	1.33	km	apple_health_import	2023-07-04 23:00:00+00
9259	1	cycling_distance	4.51	km	apple_health_import	2023-07-24 23:00:00+00
9260	1	cycling_distance	1.33	km	apple_health_import	2023-07-27 23:00:00+00
9261	1	cycling_distance	7.71	km	apple_health_import	2023-08-01 23:00:00+00
9262	1	cycling_distance	1.12	km	apple_health_import	2023-08-09 23:00:00+00
9263	1	cycling_distance	2.91	km	apple_health_import	2023-08-18 23:00:00+00
9264	1	cycling_distance	2.42	km	apple_health_import	2023-08-24 23:00:00+00
9265	1	cycling_distance	4.62	km	apple_health_import	2023-08-30 23:00:00+00
9266	1	cycling_distance	10.25	km	apple_health_import	2023-09-01 23:00:00+00
9267	1	cycling_distance	2.45	km	apple_health_import	2023-09-03 23:00:00+00
9268	1	cycling_distance	2.58	km	apple_health_import	2023-09-07 23:00:00+00
9269	1	cycling_distance	1.22	km	apple_health_import	2023-09-13 23:00:00+00
9270	1	cycling_distance	6.78	km	apple_health_import	2023-09-17 23:00:00+00
9271	1	cycling_distance	2.09	km	apple_health_import	2023-09-20 23:00:00+00
9272	1	cycling_distance	2.09	km	apple_health_import	2023-09-26 23:00:00+00
9273	1	cycling_distance	4.58	km	apple_health_import	2023-10-01 23:00:00+00
9274	1	cycling_distance	2.42	km	apple_health_import	2023-10-11 23:00:00+00
9275	1	cycling_distance	3.95	km	apple_health_import	2023-10-17 23:00:00+00
9276	1	cycling_distance	1.61	km	apple_health_import	2023-10-24 23:00:00+00
9277	1	basal_energy	4312.95	kJ	apple_health_import	2022-08-15 23:00:00+00
9278	1	basal_energy	6092.80	kJ	apple_health_import	2022-08-19 23:00:00+00
9279	1	basal_energy	2172.47	kJ	apple_health_import	2022-08-26 23:00:00+00
9280	1	basal_energy	4365.34	kJ	apple_health_import	2022-08-30 23:00:00+00
9281	1	basal_energy	2699.38	kJ	apple_health_import	2022-09-06 23:00:00+00
9282	1	basal_energy	4310.63	kJ	apple_health_import	2022-09-13 23:00:00+00
9283	1	basal_energy	5925.34	kJ	apple_health_import	2022-09-23 23:00:00+00
9284	1	basal_energy	5468.18	kJ	apple_health_import	2022-09-29 23:00:00+00
9285	1	basal_energy	6867.82	kJ	apple_health_import	2022-10-06 23:00:00+00
9286	1	basal_energy	7132.90	kJ	apple_health_import	2022-10-20 23:00:00+00
9287	1	basal_energy	4401.35	kJ	apple_health_import	2022-10-29 23:00:00+00
9288	1	basal_energy	1978.44	kJ	apple_health_import	2023-03-29 23:00:00+00
9289	1	basal_energy	4457.05	kJ	apple_health_import	2023-04-07 23:00:00+00
9290	1	basal_energy	5789.94	kJ	apple_health_import	2023-04-15 23:00:00+00
9291	1	basal_energy	6.05	kJ	apple_health_import	2023-04-21 23:00:00+00
9292	1	basal_energy	6292.21	kJ	apple_health_import	2023-06-13 23:00:00+00
9293	1	basal_energy	6937.69	kJ	apple_health_import	2023-07-04 23:00:00+00
9294	1	basal_energy	6228.40	kJ	apple_health_import	2023-07-15 23:00:00+00
9295	1	basal_energy	2757.79	kJ	apple_health_import	2023-07-21 23:00:00+00
9296	1	basal_energy	5856.92	kJ	apple_health_import	2023-07-28 23:00:00+00
9297	1	basal_energy	1583.03	kJ	apple_health_import	2023-08-02 23:00:00+00
9298	1	basal_energy	2058.05	kJ	apple_health_import	2023-08-11 23:00:00+00
9299	1	basal_energy	6874.24	kJ	apple_health_import	2023-09-13 23:00:00+00
9300	1	basal_energy	4605.53	kJ	apple_health_import	2023-10-02 23:00:00+00
9301	1	basal_energy	1146.08	kJ	apple_health_import	2023-10-05 23:00:00+00
9302	1	basal_energy	2448.35	kJ	apple_health_import	2023-10-17 23:00:00+00
9303	1	basal_energy	3707.48	kJ	apple_health_import	2023-10-26 23:00:00+00
9304	1	active_energy	3.65	kJ	apple_health_import	2022-08-09 23:00:00+00
9305	1	active_energy	284.56	kJ	apple_health_import	2022-08-15 23:00:00+00
9306	1	active_energy	746.75	kJ	apple_health_import	2022-08-19 23:00:00+00
9307	1	active_energy	100.99	kJ	apple_health_import	2022-08-26 23:00:00+00
9308	1	active_energy	553.30	kJ	apple_health_import	2022-08-30 23:00:00+00
9309	1	active_energy	376.55	kJ	apple_health_import	2022-09-06 23:00:00+00
9310	1	active_energy	728.08	kJ	apple_health_import	2022-09-13 23:00:00+00
9311	1	active_energy	650.28	kJ	apple_health_import	2022-09-23 23:00:00+00
9312	1	active_energy	1802.47	kJ	apple_health_import	2022-09-29 23:00:00+00
9313	1	active_energy	1337.57	kJ	apple_health_import	2022-10-06 23:00:00+00
9314	1	active_energy	2389.22	kJ	apple_health_import	2022-10-20 23:00:00+00
9315	1	active_energy	293.72	kJ	apple_health_import	2022-10-29 23:00:00+00
9316	1	active_energy	1451.85	kJ	apple_health_import	2023-03-31 23:00:00+00
9317	1	active_energy	1736.36	kJ	apple_health_import	2023-05-01 23:00:00+00
9318	1	active_energy	878.64	kJ	apple_health_import	2023-05-12 23:00:00+00
9319	1	active_energy	3029.22	kJ	apple_health_import	2023-10-28 23:00:00+00
9320	1	vo2_max	34.32	mL/kg/min	apple_health_import	2022-08-01 23:00:00+00
9321	1	vo2_max	35.61	mL/kg/min	apple_health_import	2022-08-18 23:00:00+00
9322	1	vo2_max	35.64	mL/kg/min	apple_health_import	2022-08-29 23:00:00+00
9323	1	vo2_max	37.08	mL/kg/min	apple_health_import	2022-09-05 23:00:00+00
9324	1	vo2_max	41.86	mL/kg/min	apple_health_import	2022-09-13 23:00:00+00
9325	1	vo2_max	42.19	mL/kg/min	apple_health_import	2022-09-17 23:00:00+00
9326	1	vo2_max	42.59	mL/kg/min	apple_health_import	2022-09-19 23:00:00+00
9327	1	vo2_max	41.49	mL/kg/min	apple_health_import	2022-09-22 23:00:00+00
9328	1	vo2_max	42.31	mL/kg/min	apple_health_import	2022-09-26 23:00:00+00
9329	1	vo2_max	42.20	mL/kg/min	apple_health_import	2022-09-29 23:00:00+00
9330	1	vo2_max	39.63	mL/kg/min	apple_health_import	2022-10-06 23:00:00+00
9331	1	vo2_max	39.05	mL/kg/min	apple_health_import	2022-10-10 23:00:00+00
9332	1	vo2_max	38.80	mL/kg/min	apple_health_import	2022-10-12 23:00:00+00
9333	1	vo2_max	39.21	mL/kg/min	apple_health_import	2022-10-14 23:00:00+00
9334	1	vo2_max	39.03	mL/kg/min	apple_health_import	2022-10-16 23:00:00+00
9335	1	vo2_max	38.96	mL/kg/min	apple_health_import	2022-10-20 23:00:00+00
9336	1	vo2_max	41.84	mL/kg/min	apple_health_import	2023-03-28 23:00:00+00
9337	1	vo2_max	42.35	mL/kg/min	apple_health_import	2023-04-05 23:00:00+00
9338	1	vo2_max	42.02	mL/kg/min	apple_health_import	2023-06-23 23:00:00+00
9339	1	vo2_max	42.06	mL/kg/min	apple_health_import	2023-07-01 23:00:00+00
9340	1	vo2_max	41.47	mL/kg/min	apple_health_import	2023-07-10 23:00:00+00
9341	1	vo2_max	41.04	mL/kg/min	apple_health_import	2023-07-17 23:00:00+00
9342	1	vo2_max	40.97	mL/kg/min	apple_health_import	2023-08-05 23:00:00+00
9343	1	vo2_max	41.08	mL/kg/min	apple_health_import	2023-08-25 23:00:00+00
9344	1	vo2_max	41.70	mL/kg/min	apple_health_import	2023-09-22 23:00:00+00
9345	1	vo2_max	42.11	mL/kg/min	apple_health_import	2023-09-30 23:00:00+00
9346	1	vo2_max	42.37	mL/kg/min	apple_health_import	2023-10-08 23:00:00+00
9347	1	vo2_max	41.70	mL/kg/min	apple_health_import	2023-10-11 23:00:00+00
9348	1	vo2_max	39.08	mL/kg/min	apple_health_import	2023-10-22 23:00:00+00
9349	1	vo2_max	38.92	mL/kg/min	apple_health_import	2023-10-25 23:00:00+00
9350	1	flights_climbed	1.00	count	apple_health_import	2017-08-06 23:00:00+00
9351	1	flights_climbed	11.00	count	apple_health_import	2017-08-21 23:00:00+00
9352	1	flights_climbed	6.00	count	apple_health_import	2017-08-30 23:00:00+00
9353	1	flights_climbed	3.00	count	apple_health_import	2017-09-04 23:00:00+00
9354	1	flights_climbed	4.00	count	apple_health_import	2017-09-06 23:00:00+00
9355	1	flights_climbed	13.00	count	apple_health_import	2017-09-11 23:00:00+00
9356	1	flights_climbed	35.00	count	apple_health_import	2017-09-13 23:00:00+00
9357	1	flights_climbed	6.00	count	apple_health_import	2017-09-20 23:00:00+00
9358	1	flights_climbed	6.00	count	apple_health_import	2017-09-27 23:00:00+00
9359	1	flights_climbed	5.00	count	apple_health_import	2017-10-04 23:00:00+00
9360	1	flights_climbed	74.00	count	apple_health_import	2017-10-11 23:00:00+00
9361	1	flights_climbed	44.00	count	apple_health_import	2017-10-18 23:00:00+00
9362	1	flights_climbed	16.00	count	apple_health_import	2018-06-13 23:00:00+00
9363	1	flights_climbed	6.00	count	apple_health_import	2018-06-19 23:00:00+00
9364	1	flights_climbed	17.00	count	apple_health_import	2018-06-25 23:00:00+00
9365	1	flights_climbed	6.00	count	apple_health_import	2018-07-04 23:00:00+00
9366	1	flights_climbed	7.00	count	apple_health_import	2018-07-11 23:00:00+00
9367	1	flights_climbed	34.00	count	apple_health_import	2018-07-14 23:00:00+00
9368	1	flights_climbed	5.00	count	apple_health_import	2018-08-10 23:00:00+00
9369	1	flights_climbed	28.00	count	apple_health_import	2018-09-09 23:00:00+00
9370	1	flights_climbed	25.00	count	apple_health_import	2018-09-12 23:00:00+00
9371	1	flights_climbed	14.00	count	apple_health_import	2018-09-27 23:00:00+00
9372	1	flights_climbed	7.00	count	apple_health_import	2018-10-17 23:00:00+00
9373	1	flights_climbed	50.40	count	apple_health_import	2018-10-25 23:00:00+00
9374	1	flights_climbed	8.00	count	apple_health_import	2019-03-31 23:00:00+00
9375	1	flights_climbed	22.00	count	apple_health_import	2019-04-07 23:00:00+00
9376	1	flights_climbed	27.00	count	apple_health_import	2019-04-14 23:00:00+00
9377	1	flights_climbed	2.47	count	apple_health_import	2019-04-19 23:00:00+00
9378	1	flights_climbed	12.00	count	apple_health_import	2019-04-29 23:00:00+00
9379	1	flights_climbed	34.00	count	apple_health_import	2019-05-02 23:00:00+00
9380	1	flights_climbed	10.00	count	apple_health_import	2019-05-09 23:00:00+00
9381	1	flights_climbed	1.00	count	apple_health_import	2019-05-17 23:00:00+00
9382	1	flights_climbed	1.00	count	apple_health_import	2019-05-19 23:00:00+00
9383	1	flights_climbed	1.87	count	apple_health_import	2019-05-25 23:00:00+00
9384	1	flights_climbed	2.00	count	apple_health_import	2019-06-04 23:00:00+00
9385	1	flights_climbed	5.00	count	apple_health_import	2019-06-11 23:00:00+00
9386	1	flights_climbed	6.00	count	apple_health_import	2019-06-14 23:00:00+00
9387	1	flights_climbed	4.00	count	apple_health_import	2019-06-20 23:00:00+00
9388	1	flights_climbed	12.00	count	apple_health_import	2019-06-23 23:00:00+00
9389	1	flights_climbed	1.00	count	apple_health_import	2019-06-26 23:00:00+00
9390	1	flights_climbed	6.00	count	apple_health_import	2019-07-04 23:00:00+00
9391	1	flights_climbed	1.00	count	apple_health_import	2019-07-07 23:00:00+00
9392	1	flights_climbed	0.15	count	apple_health_import	2019-07-11 23:00:00+00
9393	1	flights_climbed	2.00	count	apple_health_import	2019-07-20 23:00:00+00
9394	1	flights_climbed	1.00	count	apple_health_import	2019-07-25 23:00:00+00
9395	1	flights_climbed	6.00	count	apple_health_import	2019-08-01 23:00:00+00
9396	1	flights_climbed	1.00	count	apple_health_import	2019-08-04 23:00:00+00
9397	1	flights_climbed	3.00	count	apple_health_import	2019-08-11 23:00:00+00
9398	1	flights_climbed	22.00	count	apple_health_import	2019-08-13 23:00:00+00
9399	1	flights_climbed	1.00	count	apple_health_import	2019-08-17 23:00:00+00
9400	1	flights_climbed	2.00	count	apple_health_import	2019-08-19 23:00:00+00
9401	1	flights_climbed	2.00	count	apple_health_import	2019-08-21 23:00:00+00
9402	1	flights_climbed	2.00	count	apple_health_import	2019-08-27 23:00:00+00
9403	1	flights_climbed	11.00	count	apple_health_import	2019-09-01 23:00:00+00
9404	1	flights_climbed	8.00	count	apple_health_import	2019-09-05 23:00:00+00
9405	1	flights_climbed	5.72	count	apple_health_import	2019-09-08 23:00:00+00
9406	1	flights_climbed	1.00	count	apple_health_import	2019-09-10 23:00:00+00
9407	1	flights_climbed	2.00	count	apple_health_import	2019-09-17 23:00:00+00
9408	1	flights_climbed	20.00	count	apple_health_import	2019-09-19 23:00:00+00
9409	1	flights_climbed	1.00	count	apple_health_import	2019-09-24 23:00:00+00
9410	1	flights_climbed	1.00	count	apple_health_import	2019-09-29 23:00:00+00
9411	1	flights_climbed	1.00	count	apple_health_import	2019-10-07 23:00:00+00
9412	1	flights_climbed	1.00	count	apple_health_import	2019-10-11 23:00:00+00
9413	1	flights_climbed	4.00	count	apple_health_import	2019-10-13 23:00:00+00
9414	1	flights_climbed	1.00	count	apple_health_import	2019-10-15 23:00:00+00
9415	1	flights_climbed	3.00	count	apple_health_import	2019-10-17 23:00:00+00
9416	1	flights_climbed	1.00	count	apple_health_import	2020-04-03 23:00:00+00
9417	1	flights_climbed	1.00	count	apple_health_import	2020-04-07 23:00:00+00
9418	1	flights_climbed	2.00	count	apple_health_import	2020-04-12 23:00:00+00
9419	1	flights_climbed	1.00	count	apple_health_import	2020-04-18 23:00:00+00
9420	1	flights_climbed	3.00	count	apple_health_import	2020-04-20 23:00:00+00
9421	1	flights_climbed	3.00	count	apple_health_import	2020-05-03 23:00:00+00
9422	1	flights_climbed	2.00	count	apple_health_import	2020-05-06 23:00:00+00
9423	1	flights_climbed	1.00	count	apple_health_import	2020-05-09 23:00:00+00
9424	1	flights_climbed	1.00	count	apple_health_import	2020-05-14 23:00:00+00
9425	1	flights_climbed	1.00	count	apple_health_import	2020-05-20 23:00:00+00
9426	1	flights_climbed	1.00	count	apple_health_import	2020-05-27 23:00:00+00
9427	1	flights_climbed	1.00	count	apple_health_import	2020-06-02 23:00:00+00
9428	1	flights_climbed	1.00	count	apple_health_import	2020-06-09 23:00:00+00
9429	1	flights_climbed	1.00	count	apple_health_import	2020-06-25 23:00:00+00
9430	1	flights_climbed	1.00	count	apple_health_import	2020-06-28 23:00:00+00
9431	1	flights_climbed	1.00	count	apple_health_import	2020-07-03 23:00:00+00
9432	1	flights_climbed	1.00	count	apple_health_import	2020-07-11 23:00:00+00
9433	1	flights_climbed	1.00	count	apple_health_import	2020-07-21 23:00:00+00
9434	1	flights_climbed	1.00	count	apple_health_import	2020-07-25 23:00:00+00
9435	1	flights_climbed	10.00	count	apple_health_import	2020-07-27 23:00:00+00
9436	1	flights_climbed	3.00	count	apple_health_import	2020-08-02 23:00:00+00
9437	1	flights_climbed	3.00	count	apple_health_import	2020-08-14 23:00:00+00
9438	1	flights_climbed	9.00	count	apple_health_import	2020-08-18 23:00:00+00
9439	1	flights_climbed	1.00	count	apple_health_import	2020-08-21 23:00:00+00
9440	1	flights_climbed	1.00	count	apple_health_import	2020-08-23 23:00:00+00
9441	1	flights_climbed	4.00	count	apple_health_import	2020-08-25 23:00:00+00
9442	1	flights_climbed	2.00	count	apple_health_import	2020-09-03 23:00:00+00
9443	1	flights_climbed	1.00	count	apple_health_import	2020-09-07 23:00:00+00
9444	1	flights_climbed	2.00	count	apple_health_import	2020-09-10 23:00:00+00
9445	1	flights_climbed	1.00	count	apple_health_import	2020-09-14 23:00:00+00
9446	1	flights_climbed	2.00	count	apple_health_import	2020-09-16 23:00:00+00
9447	1	flights_climbed	2.00	count	apple_health_import	2020-10-01 23:00:00+00
9448	1	flights_climbed	9.00	count	apple_health_import	2020-10-09 23:00:00+00
9449	1	flights_climbed	30.00	count	apple_health_import	2020-10-21 23:00:00+00
9450	1	flights_climbed	4.00	count	apple_health_import	2020-10-24 23:00:00+00
9451	1	flights_climbed	1.00	count	apple_health_import	2021-03-30 23:00:00+00
9452	1	flights_climbed	3.00	count	apple_health_import	2022-08-20 23:00:00+00
9453	1	flights_climbed	1.00	count	apple_health_import	2022-09-05 23:00:00+00
9454	1	flights_climbed	4.00	count	apple_health_import	2022-10-06 23:00:00+00
9455	1	flights_climbed	1.00	count	apple_health_import	2022-10-29 23:00:00+00
9456	1	flights_climbed	1.00	count	apple_health_import	2023-03-31 23:00:00+00
9457	1	flights_climbed	3.00	count	apple_health_import	2023-04-07 23:00:00+00
9458	1	flights_climbed	6.00	count	apple_health_import	2023-04-12 23:00:00+00
9459	1	flights_climbed	6.00	count	apple_health_import	2023-04-20 23:00:00+00
9460	1	flights_climbed	6.00	count	apple_health_import	2023-05-01 23:00:00+00
9461	1	flights_climbed	12.00	count	apple_health_import	2023-05-06 23:00:00+00
9462	1	flights_climbed	5.00	count	apple_health_import	2023-05-20 23:00:00+00
9463	1	flights_climbed	4.00	count	apple_health_import	2023-05-23 23:00:00+00
9464	1	flights_climbed	5.99	count	apple_health_import	2023-06-12 23:00:00+00
9465	1	flights_climbed	2.00	count	apple_health_import	2023-06-14 23:00:00+00
9466	1	flights_climbed	7.33	count	apple_health_import	2023-07-10 23:00:00+00
9467	1	flights_climbed	2.00	count	apple_health_import	2023-07-12 23:00:00+00
9468	1	flights_climbed	7.52	count	apple_health_import	2023-07-15 23:00:00+00
9469	1	flights_climbed	2.00	count	apple_health_import	2023-08-24 23:00:00+00
9470	1	flights_climbed	2.00	count	apple_health_import	2023-09-15 23:00:00+00
9471	1	flights_climbed	12.00	count	apple_health_import	2023-09-18 23:00:00+00
9472	1	flights_climbed	2.00	count	apple_health_import	2023-09-29 23:00:00+00
9473	1	flights_climbed	1.00	count	apple_health_import	2023-10-08 23:00:00+00
9474	1	flights_climbed	7.00	count	apple_health_import	2023-10-28 23:00:00+00
9475	1	walking_distance	4.45	km	apple_health_import	2016-05-19 23:00:00+00
9476	1	walking_distance	1.08	km	apple_health_import	2016-05-27 23:00:00+00
9477	1	walking_distance	1.36	km	apple_health_import	2016-06-01 23:00:00+00
9478	1	walking_distance	1.16	km	apple_health_import	2016-06-03 23:00:00+00
9479	1	walking_distance	4.42	km	apple_health_import	2016-07-13 23:00:00+00
9480	1	walking_distance	0.54	km	apple_health_import	2016-09-04 23:00:00+00
9481	1	walking_distance	0.02	km	apple_health_import	2017-06-11 23:00:00+00
9482	1	walking_distance	0.03	km	apple_health_import	2017-06-20 23:00:00+00
9483	1	walking_distance	0.03	km	apple_health_import	2017-06-27 23:00:00+00
9484	1	walking_distance	0.00	km	apple_health_import	2017-07-06 23:00:00+00
9485	1	walking_distance	0.01	km	apple_health_import	2017-07-12 23:00:00+00
9486	1	walking_distance	0.01	km	apple_health_import	2017-07-14 23:00:00+00
9487	1	walking_distance	0.03	km	apple_health_import	2017-07-21 23:00:00+00
9488	1	walking_distance	0.01	km	apple_health_import	2017-07-30 23:00:00+00
9489	1	walking_distance	0.16	km	apple_health_import	2017-08-09 23:00:00+00
9490	1	walking_distance	0.02	km	apple_health_import	2017-08-13 23:00:00+00
9491	1	walking_distance	0.00	km	apple_health_import	2017-08-15 23:00:00+00
9492	1	walking_distance	0.70	km	apple_health_import	2017-08-25 23:00:00+00
9493	1	walking_distance	0.04	km	apple_health_import	2017-09-07 23:00:00+00
9494	1	walking_distance	0.02	km	apple_health_import	2017-09-23 23:00:00+00
9495	1	walking_distance	0.01	km	apple_health_import	2017-09-28 23:00:00+00
9496	1	walking_distance	0.18	km	apple_health_import	2017-10-05 23:00:00+00
9497	1	walking_distance	2.72	km	apple_health_import	2017-10-18 23:00:00+00
9498	1	walking_distance	0.01	km	apple_health_import	2017-10-22 23:00:00+00
9499	1	walking_distance	0.18	km	apple_health_import	2017-10-28 23:00:00+00
9500	1	walking_distance	3.51	km	apple_health_import	2018-03-28 23:00:00+00
9501	1	walking_distance	0.02	km	apple_health_import	2018-04-04 23:00:00+00
9502	1	walking_distance	0.04	km	apple_health_import	2018-04-08 23:00:00+00
9503	1	walking_distance	0.02	km	apple_health_import	2018-04-10 23:00:00+00
9504	1	walking_distance	0.00	km	apple_health_import	2018-04-20 23:00:00+00
9505	1	walking_distance	2.64	km	apple_health_import	2018-04-25 23:00:00+00
9506	1	walking_distance	0.01	km	apple_health_import	2018-05-04 23:00:00+00
9507	1	walking_distance	1.36	km	apple_health_import	2018-05-09 23:00:00+00
9508	1	walking_distance	0.19	km	apple_health_import	2018-05-16 23:00:00+00
9509	1	walking_distance	0.02	km	apple_health_import	2018-05-18 23:00:00+00
9510	1	walking_distance	0.01	km	apple_health_import	2018-05-24 23:00:00+00
9511	1	walking_distance	0.31	km	apple_health_import	2018-06-02 23:00:00+00
9512	1	walking_distance	1.99	km	apple_health_import	2018-06-05 23:00:00+00
9513	1	walking_distance	0.01	km	apple_health_import	2018-06-14 23:00:00+00
9514	1	walking_distance	2.56	km	apple_health_import	2018-06-19 23:00:00+00
9515	1	walking_distance	0.02	km	apple_health_import	2018-06-27 23:00:00+00
9516	1	walking_distance	1.71	km	apple_health_import	2018-06-29 23:00:00+00
9517	1	walking_distance	3.28	km	apple_health_import	2018-07-04 23:00:00+00
9518	1	walking_distance	0.02	km	apple_health_import	2018-07-07 23:00:00+00
9519	1	walking_distance	4.09	km	apple_health_import	2018-07-14 23:00:00+00
9520	1	walking_distance	0.01	km	apple_health_import	2018-07-17 23:00:00+00
9521	1	walking_distance	0.02	km	apple_health_import	2018-07-19 23:00:00+00
9522	1	walking_distance	0.00	km	apple_health_import	2018-07-27 23:00:00+00
9523	1	walking_distance	0.01	km	apple_health_import	2018-07-31 23:00:00+00
9524	1	walking_distance	0.05	km	apple_health_import	2018-08-08 23:00:00+00
9525	1	walking_distance	0.01	km	apple_health_import	2018-08-11 23:00:00+00
9526	1	walking_distance	0.01	km	apple_health_import	2018-08-24 23:00:00+00
9527	1	walking_distance	0.02	km	apple_health_import	2018-09-06 23:00:00+00
9528	1	walking_distance	2.76	km	apple_health_import	2018-09-09 23:00:00+00
9529	1	walking_distance	0.13	km	apple_health_import	2018-09-16 23:00:00+00
9530	1	walking_distance	1.72	km	apple_health_import	2018-09-27 23:00:00+00
9531	1	walking_distance	0.02	km	apple_health_import	2018-10-18 23:00:00+00
9532	1	walking_distance	0.02	km	apple_health_import	2018-10-27 23:00:00+00
9533	1	walking_distance	6.31	km	apple_health_import	2019-05-02 23:00:00+00
9534	1	walking_distance	4.27	km	apple_health_import	2019-05-09 23:00:00+00
9535	1	walking_distance	0.05	km	apple_health_import	2019-05-17 23:00:00+00
9536	1	walking_distance	0.00	km	apple_health_import	2019-05-20 23:00:00+00
9537	1	walking_distance	0.16	km	apple_health_import	2019-05-30 23:00:00+00
9538	1	walking_distance	0.45	km	apple_health_import	2019-06-14 23:00:00+00
9539	1	walking_distance	0.10	km	apple_health_import	2019-07-11 23:00:00+00
9540	1	walking_distance	0.24	km	apple_health_import	2019-07-17 23:00:00+00
9541	1	walking_distance	0.02	km	apple_health_import	2019-07-27 23:00:00+00
9542	1	walking_distance	0.59	km	apple_health_import	2019-08-01 23:00:00+00
9543	1	walking_distance	0.18	km	apple_health_import	2019-08-08 23:00:00+00
9544	1	walking_distance	0.02	km	apple_health_import	2019-08-17 23:00:00+00
9545	1	walking_distance	0.03	km	apple_health_import	2019-08-23 23:00:00+00
9546	1	walking_distance	0.01	km	apple_health_import	2019-08-25 23:00:00+00
9547	1	walking_distance	0.03	km	apple_health_import	2019-08-27 23:00:00+00
9548	1	walking_distance	1.16	km	apple_health_import	2019-09-01 23:00:00+00
9549	1	walking_distance	0.00	km	apple_health_import	2019-09-11 23:00:00+00
9550	1	walking_distance	0.01	km	apple_health_import	2019-10-02 23:00:00+00
9551	1	walking_distance	0.00	km	apple_health_import	2019-10-09 23:00:00+00
9552	1	walking_distance	3.34	km	apple_health_import	2019-10-17 23:00:00+00
9553	1	walking_distance	0.01	km	apple_health_import	2019-10-19 23:00:00+00
9554	1	walking_distance	0.08	km	apple_health_import	2019-10-21 23:00:00+00
9555	1	walking_distance	0.04	km	apple_health_import	2019-10-23 23:00:00+00
9556	1	walking_distance	0.16	km	apple_health_import	2019-10-26 23:00:00+00
9557	1	walking_distance	0.09	km	apple_health_import	2020-04-03 23:00:00+00
9558	1	walking_distance	0.03	km	apple_health_import	2020-04-07 23:00:00+00
9559	1	walking_distance	0.18	km	apple_health_import	2020-04-12 23:00:00+00
9560	1	walking_distance	0.00	km	apple_health_import	2020-04-14 23:00:00+00
9561	1	walking_distance	0.19	km	apple_health_import	2020-04-18 23:00:00+00
9562	1	walking_distance	0.18	km	apple_health_import	2020-04-20 23:00:00+00
9563	1	walking_distance	0.06	km	apple_health_import	2020-04-25 23:00:00+00
9564	1	walking_distance	0.06	km	apple_health_import	2020-04-28 23:00:00+00
9565	1	walking_distance	0.08	km	apple_health_import	2020-05-14 23:00:00+00
9566	1	walking_distance	0.01	km	apple_health_import	2020-05-23 23:00:00+00
9567	1	walking_distance	0.07	km	apple_health_import	2020-05-27 23:00:00+00
9568	1	walking_distance	0.08	km	apple_health_import	2020-06-02 23:00:00+00
9569	1	walking_distance	0.02	km	apple_health_import	2020-06-05 23:00:00+00
9570	1	walking_distance	0.05	km	apple_health_import	2020-06-09 23:00:00+00
9571	1	walking_distance	0.00	km	apple_health_import	2020-06-18 23:00:00+00
9572	1	walking_distance	0.00	km	apple_health_import	2020-06-21 23:00:00+00
9573	1	walking_distance	0.13	km	apple_health_import	2020-06-25 23:00:00+00
9574	1	walking_distance	0.03	km	apple_health_import	2020-06-29 23:00:00+00
9575	1	walking_distance	0.06	km	apple_health_import	2020-07-05 23:00:00+00
9576	1	walking_distance	0.00	km	apple_health_import	2020-07-07 23:00:00+00
9577	1	walking_distance	0.01	km	apple_health_import	2020-07-12 23:00:00+00
9578	1	walking_distance	0.01	km	apple_health_import	2020-07-16 23:00:00+00
9579	1	walking_distance	0.06	km	apple_health_import	2020-07-21 23:00:00+00
9580	1	walking_distance	0.03	km	apple_health_import	2020-07-25 23:00:00+00
9581	1	walking_distance	0.14	km	apple_health_import	2020-08-14 23:00:00+00
9582	1	walking_distance	0.55	km	apple_health_import	2020-08-21 23:00:00+00
9583	1	walking_distance	2.00	km	apple_health_import	2020-08-25 23:00:00+00
9584	1	walking_distance	0.23	km	apple_health_import	2020-09-10 23:00:00+00
9585	1	walking_distance	8.01	km	apple_health_import	2020-10-24 23:00:00+00
9586	1	walking_distance	1.87	km	apple_health_import	2021-03-30 23:00:00+00
9587	1	walking_distance	0.40	km	apple_health_import	2022-10-29 23:00:00+00
9588	1	walking_distance	7.70	km	apple_health_import	2023-05-01 23:00:00+00
9589	1	walking_distance	6.80	km	apple_health_import	2023-10-28 23:00:00+00
9590	1	weight	56.00	kg	apple_health_import	2017-08-20 23:00:00+00
9591	1	weight	65.00	kg	apple_health_import	2022-07-13 23:00:00+00
9592	1	weight	65.00	kg	apple_health_import	2022-07-26 23:00:00+00
9593	1	weight	59.00	kg	apple_health_import	2023-09-18 23:00:00+00
9594	1	resting_hr	50.00	bpm	apple_health_import	2022-07-20 23:00:00+00
9595	1	resting_hr	53.00	bpm	apple_health_import	2022-07-24 23:00:00+00
9596	1	resting_hr	43.00	bpm	apple_health_import	2022-08-07 23:00:00+00
9597	1	resting_hr	55.00	bpm	apple_health_import	2022-08-14 23:00:00+00
9598	1	resting_hr	56.00	bpm	apple_health_import	2022-08-18 23:00:00+00
9599	1	resting_hr	39.00	bpm	apple_health_import	2022-08-26 23:00:00+00
9600	1	resting_hr	42.00	bpm	apple_health_import	2022-08-30 23:00:00+00
9601	1	resting_hr	56.00	bpm	apple_health_import	2022-09-05 23:00:00+00
9602	1	resting_hr	49.00	bpm	apple_health_import	2022-09-13 23:00:00+00
9603	1	resting_hr	54.00	bpm	apple_health_import	2022-09-19 23:00:00+00
9604	1	resting_hr	50.00	bpm	apple_health_import	2022-09-23 23:00:00+00
9605	1	resting_hr	66.00	bpm	apple_health_import	2022-09-29 23:00:00+00
9606	1	resting_hr	66.00	bpm	apple_health_import	2022-10-06 23:00:00+00
9607	1	resting_hr	64.00	bpm	apple_health_import	2022-10-10 23:00:00+00
9608	1	resting_hr	53.00	bpm	apple_health_import	2022-10-20 23:00:00+00
9609	1	resting_hr	55.00	bpm	apple_health_import	2022-10-29 23:00:00+00
9610	1	resting_hr	65.00	bpm	apple_health_import	2023-03-29 23:00:00+00
9611	1	resting_hr	53.00	bpm	apple_health_import	2023-04-07 23:00:00+00
9612	1	resting_hr	41.00	bpm	apple_health_import	2023-06-12 23:00:00+00
9613	1	resting_hr	52.00	bpm	apple_health_import	2023-06-29 23:00:00+00
9614	1	resting_hr	44.00	bpm	apple_health_import	2023-07-01 23:00:00+00
9615	1	resting_hr	43.00	bpm	apple_health_import	2023-07-04 23:00:00+00
9616	1	resting_hr	65.00	bpm	apple_health_import	2023-07-10 23:00:00+00
9617	1	resting_hr	79.00	bpm	apple_health_import	2023-07-15 23:00:00+00
9618	1	resting_hr	50.00	bpm	apple_health_import	2023-07-20 23:00:00+00
9619	1	resting_hr	60.00	bpm	apple_health_import	2023-07-24 23:00:00+00
9620	1	resting_hr	45.00	bpm	apple_health_import	2023-07-27 23:00:00+00
9621	1	resting_hr	46.00	bpm	apple_health_import	2023-08-02 23:00:00+00
9622	1	resting_hr	64.00	bpm	apple_health_import	2023-08-11 23:00:00+00
9623	1	resting_hr	46.00	bpm	apple_health_import	2023-09-08 23:00:00+00
9624	1	resting_hr	44.00	bpm	apple_health_import	2023-09-13 23:00:00+00
9625	1	resting_hr	42.00	bpm	apple_health_import	2023-09-26 23:00:00+00
9626	1	resting_hr	55.00	bpm	apple_health_import	2023-10-02 23:00:00+00
9627	1	resting_hr	42.00	bpm	apple_health_import	2023-10-09 23:00:00+00
9628	1	resting_hr	47.00	bpm	apple_health_import	2023-10-11 23:00:00+00
9629	1	resting_hr	51.00	bpm	apple_health_import	2023-10-13 23:00:00+00
9630	1	resting_hr	58.00	bpm	apple_health_import	2023-10-17 23:00:00+00
9631	1	resting_hr	62.00	bpm	apple_health_import	2023-10-25 23:00:00+00
9632	1	hrv	64.89	ms	apple_health_import	2022-07-20 23:00:00+00
9633	1	hrv	76.15	ms	apple_health_import	2022-08-07 23:00:00+00
9634	1	hrv	75.30	ms	apple_health_import	2022-08-14 23:00:00+00
9635	1	hrv	124.74	ms	apple_health_import	2022-08-19 23:00:00+00
9636	1	hrv	71.12	ms	apple_health_import	2022-08-26 23:00:00+00
9637	1	hrv	74.83	ms	apple_health_import	2022-08-30 23:00:00+00
9638	1	hrv	63.19	ms	apple_health_import	2022-09-06 23:00:00+00
9639	1	hrv	82.33	ms	apple_health_import	2022-09-13 23:00:00+00
9640	1	hrv	59.87	ms	apple_health_import	2022-09-23 23:00:00+00
9641	1	hrv	43.81	ms	apple_health_import	2022-09-29 23:00:00+00
9642	1	hrv	43.47	ms	apple_health_import	2022-10-06 23:00:00+00
9643	1	hrv	87.21	ms	apple_health_import	2022-10-20 23:00:00+00
9644	1	hrv	56.23	ms	apple_health_import	2022-10-29 23:00:00+00
9645	1	hrv	26.72	ms	apple_health_import	2023-03-29 23:00:00+00
9646	1	hrv	56.63	ms	apple_health_import	2023-04-07 23:00:00+00
9647	1	hrv	69.34	ms	apple_health_import	2023-06-12 23:00:00+00
9648	1	hrv	77.97	ms	apple_health_import	2023-07-01 23:00:00+00
9649	1	hrv	53.15	ms	apple_health_import	2023-07-04 23:00:00+00
9650	1	hrv	23.37	ms	apple_health_import	2023-07-11 23:00:00+00
9651	1	hrv	39.82	ms	apple_health_import	2023-07-15 23:00:00+00
9652	1	hrv	50.49	ms	apple_health_import	2023-07-21 23:00:00+00
9653	1	hrv	64.83	ms	apple_health_import	2023-07-28 23:00:00+00
9654	1	hrv	76.50	ms	apple_health_import	2023-08-02 23:00:00+00
9655	1	hrv	63.28	ms	apple_health_import	2023-08-11 23:00:00+00
9656	1	hrv	61.43	ms	apple_health_import	2023-09-08 23:00:00+00
9657	1	hrv	92.39	ms	apple_health_import	2023-09-13 23:00:00+00
9658	1	hrv	81.39	ms	apple_health_import	2023-09-26 23:00:00+00
9659	1	hrv	99.53	ms	apple_health_import	2023-10-02 23:00:00+00
9660	1	hrv	97.80	ms	apple_health_import	2023-10-11 23:00:00+00
9661	1	hrv	117.16	ms	apple_health_import	2023-10-13 23:00:00+00
9662	1	hrv	97.07	ms	apple_health_import	2023-10-17 23:00:00+00
9663	1	hrv	66.01	ms	apple_health_import	2023-10-25 23:00:00+00
9664	1	steps	5625.00	count	apple_health_import	2016-05-19 23:00:00+00
9665	1	steps	1370.00	count	apple_health_import	2016-05-27 23:00:00+00
9666	1	steps	1663.00	count	apple_health_import	2016-06-01 23:00:00+00
9667	1	steps	1472.00	count	apple_health_import	2016-06-03 23:00:00+00
9668	1	steps	5717.00	count	apple_health_import	2016-07-13 23:00:00+00
9669	1	steps	627.00	count	apple_health_import	2016-09-04 23:00:00+00
9670	1	steps	29.00	count	apple_health_import	2017-06-11 23:00:00+00
9671	1	steps	44.00	count	apple_health_import	2017-06-20 23:00:00+00
9672	1	steps	58.00	count	apple_health_import	2017-06-27 23:00:00+00
9673	1	steps	13.00	count	apple_health_import	2017-07-06 23:00:00+00
9674	1	steps	18.00	count	apple_health_import	2017-07-12 23:00:00+00
9675	1	steps	15.00	count	apple_health_import	2017-07-14 23:00:00+00
9676	1	steps	54.00	count	apple_health_import	2017-07-21 23:00:00+00
9677	1	steps	15.00	count	apple_health_import	2017-07-30 23:00:00+00
9678	1	steps	226.00	count	apple_health_import	2017-08-09 23:00:00+00
9679	1	steps	52.00	count	apple_health_import	2017-08-13 23:00:00+00
9680	1	steps	8.00	count	apple_health_import	2017-08-15 23:00:00+00
9681	1	steps	95.00	count	apple_health_import	2017-09-07 23:00:00+00
9682	1	steps	18.00	count	apple_health_import	2017-09-23 23:00:00+00
9683	1	steps	18.00	count	apple_health_import	2017-09-28 23:00:00+00
9684	1	steps	343.00	count	apple_health_import	2017-10-05 23:00:00+00
9685	1	steps	4903.00	count	apple_health_import	2017-10-18 23:00:00+00
9686	1	steps	27.00	count	apple_health_import	2017-10-22 23:00:00+00
9687	1	steps	425.00	count	apple_health_import	2017-10-28 23:00:00+00
9688	1	steps	4907.00	count	apple_health_import	2018-03-28 23:00:00+00
9689	1	steps	10.00	count	apple_health_import	2018-04-05 23:00:00+00
9690	1	steps	90.00	count	apple_health_import	2018-04-08 23:00:00+00
9691	1	steps	21.00	count	apple_health_import	2018-04-10 23:00:00+00
9692	1	steps	36.00	count	apple_health_import	2018-04-20 23:00:00+00
9693	1	steps	3691.00	count	apple_health_import	2018-04-25 23:00:00+00
9694	1	steps	14.00	count	apple_health_import	2018-05-04 23:00:00+00
9695	1	steps	1836.00	count	apple_health_import	2018-05-09 23:00:00+00
9696	1	steps	328.00	count	apple_health_import	2018-05-16 23:00:00+00
9697	1	steps	19.00	count	apple_health_import	2018-05-18 23:00:00+00
9698	1	steps	15.00	count	apple_health_import	2018-05-24 23:00:00+00
9699	1	steps	770.00	count	apple_health_import	2018-06-02 23:00:00+00
9700	1	steps	2756.00	count	apple_health_import	2018-06-05 23:00:00+00
9701	1	steps	21.00	count	apple_health_import	2018-06-14 23:00:00+00
9702	1	steps	3823.00	count	apple_health_import	2018-06-19 23:00:00+00
9703	1	steps	3121.56	count	apple_health_import	2018-06-29 23:00:00+00
9704	1	steps	5315.37	count	apple_health_import	2018-07-04 23:00:00+00
9705	1	steps	33.00	count	apple_health_import	2018-07-07 23:00:00+00
9706	1	steps	7486.00	count	apple_health_import	2018-07-14 23:00:00+00
9707	1	steps	18.00	count	apple_health_import	2018-07-17 23:00:00+00
9708	1	steps	33.00	count	apple_health_import	2018-07-19 23:00:00+00
9709	1	steps	3.00	count	apple_health_import	2018-07-27 23:00:00+00
9710	1	steps	14.00	count	apple_health_import	2018-07-31 23:00:00+00
9711	1	steps	70.39	count	apple_health_import	2018-08-08 23:00:00+00
9712	1	steps	39.00	count	apple_health_import	2018-08-11 23:00:00+00
9713	1	steps	12.00	count	apple_health_import	2018-08-24 23:00:00+00
9714	1	steps	22.00	count	apple_health_import	2018-09-06 23:00:00+00
9715	1	steps	4914.58	count	apple_health_import	2018-09-09 23:00:00+00
9716	1	steps	314.00	count	apple_health_import	2018-09-16 23:00:00+00
9717	1	steps	3533.00	count	apple_health_import	2018-09-27 23:00:00+00
9718	1	steps	27.00	count	apple_health_import	2018-10-27 23:00:00+00
9719	1	steps	9620.00	count	apple_health_import	2019-05-02 23:00:00+00
9720	1	steps	6399.00	count	apple_health_import	2019-05-09 23:00:00+00
9721	1	steps	83.00	count	apple_health_import	2019-05-17 23:00:00+00
9722	1	steps	9.00	count	apple_health_import	2019-05-20 23:00:00+00
9723	1	steps	8.00	count	apple_health_import	2019-05-31 23:00:00+00
9724	1	steps	689.00	count	apple_health_import	2019-06-14 23:00:00+00
9725	1	steps	126.00	count	apple_health_import	2019-07-11 23:00:00+00
9726	1	steps	313.00	count	apple_health_import	2019-07-17 23:00:00+00
9727	1	steps	45.00	count	apple_health_import	2019-07-27 23:00:00+00
9728	1	steps	906.00	count	apple_health_import	2019-08-01 23:00:00+00
9729	1	steps	272.00	count	apple_health_import	2019-08-08 23:00:00+00
9730	1	steps	37.00	count	apple_health_import	2019-08-17 23:00:00+00
9731	1	steps	38.00	count	apple_health_import	2019-08-23 23:00:00+00
9732	1	steps	8.00	count	apple_health_import	2019-08-25 23:00:00+00
9733	1	steps	43.00	count	apple_health_import	2019-08-27 23:00:00+00
9734	1	steps	1864.00	count	apple_health_import	2019-09-01 23:00:00+00
9735	1	steps	4.00	count	apple_health_import	2019-09-11 23:00:00+00
9736	1	steps	16.00	count	apple_health_import	2019-10-02 23:00:00+00
9737	1	steps	5.00	count	apple_health_import	2019-10-09 23:00:00+00
9738	1	steps	5086.00	count	apple_health_import	2019-10-17 23:00:00+00
9739	1	steps	8.00	count	apple_health_import	2019-10-19 23:00:00+00
9740	1	steps	111.00	count	apple_health_import	2019-10-21 23:00:00+00
9741	1	steps	59.00	count	apple_health_import	2019-10-23 23:00:00+00
9742	1	steps	219.00	count	apple_health_import	2019-10-26 23:00:00+00
9743	1	steps	140.00	count	apple_health_import	2020-04-03 23:00:00+00
9744	1	steps	30.00	count	apple_health_import	2020-04-07 23:00:00+00
9745	1	steps	287.00	count	apple_health_import	2020-04-12 23:00:00+00
9746	1	steps	8.00	count	apple_health_import	2020-04-14 23:00:00+00
9747	1	steps	267.00	count	apple_health_import	2020-04-18 23:00:00+00
9748	1	steps	257.00	count	apple_health_import	2020-04-20 23:00:00+00
9749	1	steps	97.00	count	apple_health_import	2020-04-25 23:00:00+00
9750	1	steps	81.00	count	apple_health_import	2020-04-28 23:00:00+00
9751	1	steps	121.00	count	apple_health_import	2020-05-14 23:00:00+00
9752	1	steps	10.00	count	apple_health_import	2020-05-23 23:00:00+00
9753	1	steps	99.00	count	apple_health_import	2020-05-27 23:00:00+00
9754	1	steps	112.00	count	apple_health_import	2020-06-02 23:00:00+00
9755	1	steps	23.00	count	apple_health_import	2020-06-05 23:00:00+00
9756	1	steps	78.00	count	apple_health_import	2020-06-09 23:00:00+00
9757	1	steps	4.00	count	apple_health_import	2020-06-18 23:00:00+00
9758	1	steps	2.00	count	apple_health_import	2020-06-21 23:00:00+00
9759	1	steps	187.00	count	apple_health_import	2020-06-25 23:00:00+00
9760	1	steps	40.00	count	apple_health_import	2020-06-29 23:00:00+00
9761	1	steps	76.00	count	apple_health_import	2020-07-05 23:00:00+00
9762	1	steps	8.00	count	apple_health_import	2020-07-07 23:00:00+00
9763	1	steps	18.00	count	apple_health_import	2020-07-12 23:00:00+00
9764	1	steps	22.00	count	apple_health_import	2020-07-16 23:00:00+00
9765	1	steps	104.00	count	apple_health_import	2020-07-21 23:00:00+00
9766	1	steps	49.00	count	apple_health_import	2020-07-25 23:00:00+00
9767	1	steps	170.00	count	apple_health_import	2020-08-14 23:00:00+00
9768	1	steps	770.00	count	apple_health_import	2020-08-21 23:00:00+00
9769	1	steps	2933.00	count	apple_health_import	2020-08-25 23:00:00+00
9770	1	steps	322.00	count	apple_health_import	2020-09-10 23:00:00+00
9771	1	steps	12041.00	count	apple_health_import	2020-10-24 23:00:00+00
9772	1	steps	2985.00	count	apple_health_import	2021-03-30 23:00:00+00
9773	1	steps	324.89	count	apple_health_import	2022-10-29 23:00:00+00
9774	1	steps	8816.00	count	apple_health_import	2023-05-01 23:00:00+00
9775	1	steps	8348.00	count	apple_health_import	2023-10-28 23:00:00+00
9776	1	heart_rate_avg	54.77	bpm	apple_health_import	2022-08-07 23:00:00+00
9777	1	heart_rate_avg	82.57	bpm	apple_health_import	2022-08-15 23:00:00+00
9778	1	heart_rate_avg	62.31	bpm	apple_health_import	2022-08-19 23:00:00+00
9779	1	heart_rate_avg	55.28	bpm	apple_health_import	2022-08-26 23:00:00+00
9780	1	heart_rate_avg	63.56	bpm	apple_health_import	2022-08-30 23:00:00+00
9781	1	heart_rate_avg	56.80	bpm	apple_health_import	2022-09-06 23:00:00+00
9782	1	heart_rate_avg	60.24	bpm	apple_health_import	2022-09-13 23:00:00+00
9783	1	heart_rate_avg	59.38	bpm	apple_health_import	2022-09-23 23:00:00+00
9784	1	heart_rate_avg	88.81	bpm	apple_health_import	2022-09-29 23:00:00+00
9785	1	heart_rate_avg	67.15	bpm	apple_health_import	2022-10-06 23:00:00+00
9786	1	heart_rate_avg	69.92	bpm	apple_health_import	2022-10-20 23:00:00+00
9787	1	heart_rate_avg	57.94	bpm	apple_health_import	2022-10-29 23:00:00+00
9788	1	heart_rate_avg	81.64	bpm	apple_health_import	2023-03-29 23:00:00+00
9789	1	heart_rate_avg	67.95	bpm	apple_health_import	2023-04-07 23:00:00+00
9790	1	heart_rate_avg	53.87	bpm	apple_health_import	2023-06-12 23:00:00+00
9791	1	heart_rate_avg	68.65	bpm	apple_health_import	2023-07-04 23:00:00+00
9792	1	heart_rate_avg	93.00	bpm	apple_health_import	2023-07-12 23:00:00+00
9793	1	heart_rate_avg	103.03	bpm	apple_health_import	2023-07-15 23:00:00+00
9794	1	heart_rate_avg	50.73	bpm	apple_health_import	2023-07-21 23:00:00+00
9795	1	heart_rate_avg	51.46	bpm	apple_health_import	2023-07-28 23:00:00+00
9796	1	heart_rate_avg	50.58	bpm	apple_health_import	2023-08-02 23:00:00+00
9797	1	heart_rate_avg	89.94	bpm	apple_health_import	2023-08-11 23:00:00+00
9798	1	heart_rate_avg	58.21	bpm	apple_health_import	2023-09-08 23:00:00+00
9799	1	heart_rate_avg	62.57	bpm	apple_health_import	2023-09-13 23:00:00+00
9800	1	heart_rate_avg	63.02	bpm	apple_health_import	2023-10-02 23:00:00+00
9801	1	heart_rate_avg	65.58	bpm	apple_health_import	2023-10-04 23:00:00+00
9802	1	heart_rate_avg	81.51	bpm	apple_health_import	2023-10-17 23:00:00+00
9803	1	heart_rate_avg	80.05	bpm	apple_health_import	2023-10-25 23:00:00+00
9804	1	spo2	97.00	%	apple_health_import	2022-07-25 23:00:00+00
9805	1	spo2	94.42	%	apple_health_import	2022-08-07 23:00:00+00
9806	1	spo2	96.00	%	apple_health_import	2022-08-15 23:00:00+00
9807	1	spo2	95.86	%	apple_health_import	2022-08-19 23:00:00+00
9808	1	spo2	95.83	%	apple_health_import	2022-08-26 23:00:00+00
9809	1	spo2	95.80	%	apple_health_import	2022-08-30 23:00:00+00
9810	1	spo2	94.60	%	apple_health_import	2022-09-06 23:00:00+00
9811	1	spo2	95.40	%	apple_health_import	2022-09-13 23:00:00+00
9812	1	spo2	99.00	%	apple_health_import	2022-09-20 23:00:00+00
9813	1	spo2	95.75	%	apple_health_import	2022-09-23 23:00:00+00
9814	1	spo2	98.00	%	apple_health_import	2022-09-26 23:00:00+00
9815	1	spo2	99.00	%	apple_health_import	2022-09-29 23:00:00+00
9816	1	spo2	97.40	%	apple_health_import	2022-10-06 23:00:00+00
9817	1	spo2	95.00	%	apple_health_import	2022-10-13 23:00:00+00
9818	1	spo2	97.73	%	apple_health_import	2022-10-20 23:00:00+00
9819	1	spo2	97.43	%	apple_health_import	2022-10-29 23:00:00+00
9820	1	spo2	100.00	%	apple_health_import	2023-03-29 23:00:00+00
9821	1	spo2	97.09	%	apple_health_import	2023-04-07 23:00:00+00
9822	1	spo2	95.92	%	apple_health_import	2023-06-12 23:00:00+00
9823	1	spo2	97.37	%	apple_health_import	2023-07-01 23:00:00+00
9824	1	spo2	97.13	%	apple_health_import	2023-07-04 23:00:00+00
9825	1	spo2	96.57	%	apple_health_import	2023-07-10 23:00:00+00
9826	1	spo2	97.00	%	apple_health_import	2023-07-15 23:00:00+00
9827	1	spo2	97.27	%	apple_health_import	2023-07-21 23:00:00+00
9828	1	spo2	98.33	%	apple_health_import	2023-07-24 23:00:00+00
9829	1	spo2	94.00	%	apple_health_import	2023-07-28 23:00:00+00
9830	1	spo2	97.50	%	apple_health_import	2023-08-02 23:00:00+00
9831	1	spo2	96.00	%	apple_health_import	2023-08-09 23:00:00+00
9832	1	spo2	95.00	%	apple_health_import	2023-08-11 23:00:00+00
9833	1	spo2	94.63	%	apple_health_import	2023-09-08 23:00:00+00
9834	1	spo2	98.07	%	apple_health_import	2023-09-13 23:00:00+00
9835	1	spo2	96.58	%	apple_health_import	2023-10-02 23:00:00+00
9836	1	spo2	99.40	%	apple_health_import	2023-10-17 23:00:00+00
9837	1	spo2	97.75	%	apple_health_import	2023-10-25 23:00:00+00
9838	1	respiratory_rate	17.72	breaths/min	apple_health_import	2022-07-19 23:00:00+00
9839	1	respiratory_rate	14.92	breaths/min	apple_health_import	2022-07-22 23:00:00+00
9840	1	respiratory_rate	14.21	breaths/min	apple_health_import	2022-08-04 23:00:00+00
9841	1	respiratory_rate	13.85	breaths/min	apple_health_import	2022-08-07 23:00:00+00
9842	1	respiratory_rate	13.76	breaths/min	apple_health_import	2022-08-14 23:00:00+00
9843	1	respiratory_rate	14.19	breaths/min	apple_health_import	2022-08-19 23:00:00+00
9844	1	respiratory_rate	16.41	breaths/min	apple_health_import	2022-08-26 23:00:00+00
9845	1	respiratory_rate	15.09	breaths/min	apple_health_import	2022-08-30 23:00:00+00
9846	1	respiratory_rate	13.85	breaths/min	apple_health_import	2022-09-06 23:00:00+00
9847	1	respiratory_rate	14.76	breaths/min	apple_health_import	2022-09-10 23:00:00+00
9848	1	respiratory_rate	13.18	breaths/min	apple_health_import	2022-09-13 23:00:00+00
9849	1	respiratory_rate	15.00	breaths/min	apple_health_import	2022-09-20 23:00:00+00
9850	1	respiratory_rate	12.04	breaths/min	apple_health_import	2022-09-23 23:00:00+00
9851	1	respiratory_rate	14.08	breaths/min	apple_health_import	2022-09-26 23:00:00+00
9852	1	respiratory_rate	13.13	breaths/min	apple_health_import	2022-10-06 23:00:00+00
9853	1	respiratory_rate	13.38	breaths/min	apple_health_import	2022-10-17 23:00:00+00
9854	1	respiratory_rate	13.49	breaths/min	apple_health_import	2022-10-20 23:00:00+00
9855	1	respiratory_rate	14.96	breaths/min	apple_health_import	2022-10-29 23:00:00+00
9856	1	respiratory_rate	14.88	breaths/min	apple_health_import	2023-03-28 23:00:00+00
9857	1	respiratory_rate	14.41	breaths/min	apple_health_import	2023-04-03 23:00:00+00
9858	1	respiratory_rate	14.89	breaths/min	apple_health_import	2023-04-07 23:00:00+00
9859	1	respiratory_rate	13.69	breaths/min	apple_health_import	2023-06-12 23:00:00+00
9860	1	respiratory_rate	19.75	breaths/min	apple_health_import	2023-06-19 23:00:00+00
9861	1	respiratory_rate	15.97	breaths/min	apple_health_import	2023-06-24 23:00:00+00
9862	1	respiratory_rate	14.01	breaths/min	apple_health_import	2023-07-01 23:00:00+00
9863	1	respiratory_rate	13.47	breaths/min	apple_health_import	2023-07-21 23:00:00+00
9864	1	respiratory_rate	12.79	breaths/min	apple_health_import	2023-07-28 23:00:00+00
9865	1	respiratory_rate	14.43	breaths/min	apple_health_import	2023-08-05 23:00:00+00
9866	1	respiratory_rate	13.21	breaths/min	apple_health_import	2023-08-08 23:00:00+00
9867	1	respiratory_rate	12.75	breaths/min	apple_health_import	2023-08-19 23:00:00+00
9868	1	respiratory_rate	14.51	breaths/min	apple_health_import	2023-08-25 23:00:00+00
9869	1	respiratory_rate	13.87	breaths/min	apple_health_import	2023-09-02 23:00:00+00
9870	1	respiratory_rate	13.96	breaths/min	apple_health_import	2023-09-08 23:00:00+00
9871	1	respiratory_rate	15.20	breaths/min	apple_health_import	2023-09-13 23:00:00+00
9872	1	respiratory_rate	15.79	breaths/min	apple_health_import	2023-09-21 23:00:00+00
9873	1	respiratory_rate	16.04	breaths/min	apple_health_import	2023-10-02 23:00:00+00
9874	1	respiratory_rate	14.50	breaths/min	apple_health_import	2023-10-12 23:00:00+00
9875	1	respiratory_rate	17.36	breaths/min	apple_health_import	2023-10-17 23:00:00+00
9876	1	respiratory_rate	15.08	breaths/min	apple_health_import	2023-10-25 23:00:00+00
10975	1	sleep_hrs	2.78	hours	fitbit_backfill	2025-07-21 00:00:00+00
10976	1	resting_hr	52.00	bpm	fitbit_backfill	2025-07-21 00:00:00+00
10977	1	steps	7291.00	count	fitbit_backfill	2025-07-21 00:00:00+00
10978	1	sleep_hrs	4.85	hours	fitbit_backfill	2025-07-22 00:00:00+00
10979	1	resting_hr	53.00	bpm	fitbit_backfill	2025-07-22 00:00:00+00
10980	1	steps	5850.00	count	fitbit_backfill	2025-07-22 00:00:00+00
9877	1	sleep_hrs	7.67	hours	fitbit_backfill	2024-05-27 00:00:00+00
9878	1	resting_hr	53.00	bpm	fitbit_backfill	2024-05-27 00:00:00+00
9879	1	steps	7187.00	count	fitbit_backfill	2024-05-27 00:00:00+00
9880	1	resting_hr	53.00	bpm	fitbit_backfill	2024-05-28 00:00:00+00
9881	1	steps	8915.00	count	fitbit_backfill	2024-05-28 00:00:00+00
9882	1	sleep_hrs	7.78	hours	fitbit_backfill	2024-05-29 00:00:00+00
9883	1	resting_hr	56.00	bpm	fitbit_backfill	2024-05-29 00:00:00+00
9884	1	steps	3684.00	count	fitbit_backfill	2024-05-29 00:00:00+00
9885	1	sleep_hrs	8.85	hours	fitbit_backfill	2024-05-30 00:00:00+00
9886	1	resting_hr	59.00	bpm	fitbit_backfill	2024-05-30 00:00:00+00
9887	1	steps	3646.00	count	fitbit_backfill	2024-05-30 00:00:00+00
9888	1	sleep_hrs	5.80	hours	fitbit_backfill	2024-05-31 00:00:00+00
9889	1	resting_hr	58.00	bpm	fitbit_backfill	2024-05-31 00:00:00+00
9890	1	steps	2985.00	count	fitbit_backfill	2024-05-31 00:00:00+00
9891	1	sleep_hrs	13.50	hours	fitbit_backfill	2024-06-01 00:00:00+00
9892	1	steps	3930.00	count	fitbit_backfill	2024-06-01 00:00:00+00
9893	1	sleep_hrs	11.78	hours	fitbit_backfill	2024-06-02 00:00:00+00
9894	1	resting_hr	58.00	bpm	fitbit_backfill	2024-06-02 00:00:00+00
9895	1	steps	1950.00	count	fitbit_backfill	2024-06-02 00:00:00+00
9896	1	steps	412.00	steps	fitbit-auto	2026-05-03 20:30:43.688067+00
9897	1	sleep_hrs	4.07	hours	fitbit_backfill	2024-06-03 00:00:00+00
9898	1	steps	41.00	count	fitbit_backfill	2024-06-03 00:00:00+00
9899	1	resting_hr	58.00	bpm	fitbit_backfill	2024-06-04 00:00:00+00
9900	1	sleep_hrs	10.82	hours	fitbit_backfill	2024-06-05 00:00:00+00
9901	1	resting_hr	56.00	bpm	fitbit_backfill	2024-06-05 00:00:00+00
9902	1	steps	7374.00	count	fitbit_backfill	2024-06-05 00:00:00+00
9903	1	sleep_hrs	8.15	hours	fitbit_backfill	2024-06-06 00:00:00+00
9904	1	resting_hr	53.00	bpm	fitbit_backfill	2024-06-06 00:00:00+00
9905	1	steps	8697.00	count	fitbit_backfill	2024-06-06 00:00:00+00
9906	1	sleep_hrs	7.52	hours	fitbit_backfill	2024-06-07 00:00:00+00
9907	1	steps	8613.00	count	fitbit_backfill	2024-06-07 00:00:00+00
9908	1	resting_hr	55.00	bpm	fitbit_backfill	2024-06-08 00:00:00+00
9909	1	steps	1917.00	count	fitbit_backfill	2024-06-08 00:00:00+00
9910	1	sleep_hrs	14.85	hours	fitbit_backfill	2024-06-09 00:00:00+00
9911	1	resting_hr	57.00	bpm	fitbit_backfill	2024-06-09 00:00:00+00
9912	1	steps	1383.00	count	fitbit_backfill	2024-06-09 00:00:00+00
9913	1	sleep_hrs	5.95	hours	fitbit_backfill	2024-06-10 00:00:00+00
9914	1	resting_hr	57.00	bpm	fitbit_backfill	2024-06-10 00:00:00+00
9915	1	steps	10457.00	count	fitbit_backfill	2024-06-10 00:00:00+00
9916	1	sleep_hrs	8.08	hours	fitbit_backfill	2024-06-11 00:00:00+00
9917	1	resting_hr	55.00	bpm	fitbit_backfill	2024-06-11 00:00:00+00
9918	1	steps	9189.00	count	fitbit_backfill	2024-06-12 00:00:00+00
9919	1	sleep_hrs	8.82	hours	fitbit_backfill	2024-06-13 00:00:00+00
9920	1	resting_hr	57.00	bpm	fitbit_backfill	2024-06-13 00:00:00+00
9921	1	sleep_hrs	7.12	hours	fitbit_backfill	2024-06-14 00:00:00+00
9922	1	resting_hr	54.00	bpm	fitbit_backfill	2024-06-14 00:00:00+00
9923	1	steps	8578.00	count	fitbit_backfill	2024-06-14 00:00:00+00
9924	1	sleep_hrs	11.18	hours	fitbit_backfill	2024-06-15 00:00:00+00
9925	1	sleep_hrs	8.28	hours	fitbit_backfill	2024-06-17 00:00:00+00
9926	1	resting_hr	54.00	bpm	fitbit_backfill	2024-06-17 00:00:00+00
9927	1	steps	11123.00	count	fitbit_backfill	2024-06-17 00:00:00+00
9928	1	resting_hr	51.00	bpm	fitbit_backfill	2024-06-18 00:00:00+00
9929	1	steps	8130.00	count	fitbit_backfill	2024-06-18 00:00:00+00
9930	1	sleep_hrs	8.25	hours	fitbit_backfill	2024-06-19 00:00:00+00
9931	1	resting_hr	53.00	bpm	fitbit_backfill	2024-06-19 00:00:00+00
9932	1	steps	0.00	count	fitbit_backfill	2024-06-20 00:00:00+00
9933	1	resting_hr	53.00	bpm	fitbit_backfill	2024-06-21 00:00:00+00
9934	1	resting_hr	53.00	bpm	fitbit_backfill	2024-06-22 00:00:00+00
9935	1	resting_hr	54.00	bpm	fitbit_backfill	2024-06-23 00:00:00+00
9936	1	steps	1102.00	count	fitbit_backfill	2024-06-23 00:00:00+00
9937	1	resting_hr	56.00	bpm	fitbit_backfill	2024-06-25 00:00:00+00
9938	1	steps	6734.00	count	fitbit_backfill	2024-06-25 00:00:00+00
9939	1	resting_hr	56.00	bpm	fitbit_backfill	2024-06-26 00:00:00+00
9940	1	steps	4124.00	count	fitbit_backfill	2024-06-26 00:00:00+00
9941	1	resting_hr	57.00	bpm	fitbit_backfill	2024-06-27 00:00:00+00
9942	1	steps	4043.00	count	fitbit_backfill	2024-06-27 00:00:00+00
9943	1	sleep_hrs	3.08	hours	fitbit_backfill	2024-06-28 00:00:00+00
9944	1	resting_hr	53.00	bpm	fitbit_backfill	2024-06-28 00:00:00+00
9945	1	steps	15306.00	count	fitbit_backfill	2024-06-28 00:00:00+00
9946	1	sleep_hrs	13.03	hours	fitbit_backfill	2024-06-29 00:00:00+00
9947	1	resting_hr	50.00	bpm	fitbit_backfill	2024-06-29 00:00:00+00
9948	1	steps	3070.00	count	fitbit_backfill	2024-06-29 00:00:00+00
9949	1	sleep_hrs	6.45	hours	fitbit_backfill	2024-06-30 00:00:00+00
9950	1	resting_hr	51.00	bpm	fitbit_backfill	2024-06-30 00:00:00+00
9951	1	steps	3074.00	count	fitbit_backfill	2024-06-30 00:00:00+00
9952	1	sleep_hrs	5.62	hours	fitbit_backfill	2024-07-01 00:00:00+00
9953	1	resting_hr	50.00	bpm	fitbit_backfill	2024-07-01 00:00:00+00
9954	1	steps	9055.00	count	fitbit_backfill	2024-07-01 00:00:00+00
9955	1	sleep_hrs	6.28	hours	fitbit_backfill	2024-07-02 00:00:00+00
9956	1	resting_hr	49.00	bpm	fitbit_backfill	2024-07-02 00:00:00+00
9957	1	steps	6743.00	count	fitbit_backfill	2024-07-02 00:00:00+00
9958	1	sleep_hrs	5.48	hours	fitbit_backfill	2024-07-03 00:00:00+00
9959	1	resting_hr	49.00	bpm	fitbit_backfill	2024-07-03 00:00:00+00
9960	1	steps	11301.00	count	fitbit_backfill	2024-07-03 00:00:00+00
9961	1	sleep_hrs	6.97	hours	fitbit_backfill	2024-07-04 00:00:00+00
9962	1	resting_hr	50.00	bpm	fitbit_backfill	2024-07-04 00:00:00+00
9963	1	steps	4494.00	count	fitbit_backfill	2024-07-04 00:00:00+00
9964	1	sleep_hrs	7.20	hours	fitbit_backfill	2024-07-05 00:00:00+00
9965	1	resting_hr	52.00	bpm	fitbit_backfill	2024-07-05 00:00:00+00
9966	1	steps	4415.00	count	fitbit_backfill	2024-07-05 00:00:00+00
9967	1	resting_hr	53.00	bpm	fitbit_backfill	2024-07-06 00:00:00+00
9968	1	steps	2703.00	count	fitbit_backfill	2024-07-06 00:00:00+00
9969	1	steps	0.00	count	fitbit_backfill	2024-07-07 00:00:00+00
9970	1	sleep_hrs	8.27	hours	fitbit_backfill	2024-07-08 00:00:00+00
9971	1	resting_hr	51.00	bpm	fitbit_backfill	2024-07-08 00:00:00+00
9972	1	steps	4497.00	count	fitbit_backfill	2024-07-08 00:00:00+00
9973	1	sleep_hrs	8.12	hours	fitbit_backfill	2024-07-09 00:00:00+00
9974	1	resting_hr	50.00	bpm	fitbit_backfill	2024-07-09 00:00:00+00
9975	1	steps	6089.00	count	fitbit_backfill	2024-07-09 00:00:00+00
9976	1	sleep_hrs	8.87	hours	fitbit_backfill	2024-07-10 00:00:00+00
9977	1	resting_hr	49.00	bpm	fitbit_backfill	2024-07-10 00:00:00+00
9978	1	steps	7680.00	count	fitbit_backfill	2024-07-10 00:00:00+00
9979	1	sleep_hrs	4.52	hours	fitbit_backfill	2024-07-11 00:00:00+00
9980	1	steps	5.00	count	fitbit_backfill	2024-07-11 00:00:00+00
9981	1	sleep_hrs	7.55	hours	fitbit_backfill	2024-07-12 00:00:00+00
9982	1	resting_hr	48.00	bpm	fitbit_backfill	2024-07-12 00:00:00+00
9983	1	steps	6422.00	count	fitbit_backfill	2024-07-12 00:00:00+00
9984	1	sleep_hrs	8.58	hours	fitbit_backfill	2024-07-13 00:00:00+00
9985	1	resting_hr	48.00	bpm	fitbit_backfill	2024-07-13 00:00:00+00
9986	1	steps	8.00	count	fitbit_backfill	2024-07-13 00:00:00+00
9987	1	sleep_hrs	1.88	hours	fitbit_backfill	2024-07-14 00:00:00+00
9988	1	resting_hr	49.00	bpm	fitbit_backfill	2024-07-14 00:00:00+00
9989	1	steps	3711.00	count	fitbit_backfill	2024-07-14 00:00:00+00
9990	1	sleep_hrs	6.35	hours	fitbit_backfill	2024-07-15 00:00:00+00
9991	1	resting_hr	49.00	bpm	fitbit_backfill	2024-07-15 00:00:00+00
9992	1	steps	2297.00	count	fitbit_backfill	2024-07-15 00:00:00+00
9993	1	steps	25.00	count	fitbit_backfill	2024-07-16 00:00:00+00
9994	1	sleep_hrs	8.13	hours	fitbit_backfill	2024-07-17 00:00:00+00
9995	1	resting_hr	48.00	bpm	fitbit_backfill	2024-07-17 00:00:00+00
9996	1	steps	9421.00	count	fitbit_backfill	2024-07-17 00:00:00+00
9997	1	sleep_hrs	7.93	hours	fitbit_backfill	2024-07-18 00:00:00+00
9998	1	resting_hr	49.00	bpm	fitbit_backfill	2024-07-18 00:00:00+00
9999	1	steps	7790.00	count	fitbit_backfill	2024-07-18 00:00:00+00
10000	1	steps	1478.00	count	fitbit_backfill	2024-07-19 00:00:00+00
10001	1	sleep_hrs	13.77	hours	fitbit_backfill	2024-07-20 00:00:00+00
10002	1	resting_hr	49.00	bpm	fitbit_backfill	2024-07-20 00:00:00+00
10003	1	steps	339.00	count	fitbit_backfill	2024-07-20 00:00:00+00
10004	1	sleep_hrs	9.72	hours	fitbit_backfill	2024-07-21 00:00:00+00
10005	1	resting_hr	48.00	bpm	fitbit_backfill	2024-07-21 00:00:00+00
10006	1	steps	920.00	count	fitbit_backfill	2024-07-21 00:00:00+00
10007	1	sleep_hrs	6.43	hours	fitbit_backfill	2024-07-22 00:00:00+00
10008	1	resting_hr	49.00	bpm	fitbit_backfill	2024-07-22 00:00:00+00
10009	1	steps	4507.00	count	fitbit_backfill	2024-07-22 00:00:00+00
10010	1	steps	0.00	count	fitbit_backfill	2024-07-23 00:00:00+00
10011	1	steps	8532.00	count	fitbit_backfill	2024-07-24 00:00:00+00
10012	1	sleep_hrs	7.12	hours	fitbit_backfill	2024-07-25 00:00:00+00
10013	1	resting_hr	49.00	bpm	fitbit_backfill	2024-07-25 00:00:00+00
10014	1	steps	2282.00	count	fitbit_backfill	2024-07-25 00:00:00+00
10015	1	resting_hr	51.00	bpm	fitbit_backfill	2024-07-26 00:00:00+00
10016	1	steps	5258.00	count	fitbit_backfill	2024-07-26 00:00:00+00
10017	1	sleep_hrs	11.00	hours	fitbit_backfill	2024-07-27 00:00:00+00
10018	1	resting_hr	52.00	bpm	fitbit_backfill	2024-07-27 00:00:00+00
10019	1	steps	3661.00	count	fitbit_backfill	2024-07-27 00:00:00+00
10020	1	resting_hr	53.00	bpm	fitbit_backfill	2024-07-28 00:00:00+00
10021	1	steps	2227.00	count	fitbit_backfill	2024-07-28 00:00:00+00
10022	1	sleep_hrs	7.77	hours	fitbit_backfill	2024-07-29 00:00:00+00
10023	1	resting_hr	51.00	bpm	fitbit_backfill	2024-07-29 00:00:00+00
10024	1	steps	3861.00	count	fitbit_backfill	2024-07-29 00:00:00+00
10025	1	resting_hr	52.00	bpm	fitbit_backfill	2024-07-30 00:00:00+00
10026	1	steps	8421.00	count	fitbit_backfill	2024-07-30 00:00:00+00
10027	1	sleep_hrs	7.45	hours	fitbit_backfill	2024-07-31 00:00:00+00
10028	1	steps	0.00	count	fitbit_backfill	2024-07-31 00:00:00+00
10029	1	steps	236.00	count	fitbit_backfill	2024-08-01 00:00:00+00
10030	1	sleep_hrs	8.00	hours	fitbit_backfill	2024-08-02 00:00:00+00
10031	1	resting_hr	52.00	bpm	fitbit_backfill	2024-08-02 00:00:00+00
10032	1	steps	11256.00	count	fitbit_backfill	2024-08-02 00:00:00+00
10033	1	sleep_hrs	11.58	hours	fitbit_backfill	2024-08-03 00:00:00+00
10034	1	resting_hr	50.00	bpm	fitbit_backfill	2024-08-03 00:00:00+00
10035	1	steps	2399.00	count	fitbit_backfill	2024-08-03 00:00:00+00
10036	1	sleep_hrs	14.42	hours	fitbit_backfill	2024-08-04 00:00:00+00
10037	1	resting_hr	51.00	bpm	fitbit_backfill	2024-08-04 00:00:00+00
10038	1	steps	3866.00	count	fitbit_backfill	2024-08-04 00:00:00+00
10039	1	sleep_hrs	7.73	hours	fitbit_backfill	2024-08-05 00:00:00+00
10040	1	resting_hr	50.00	bpm	fitbit_backfill	2024-08-05 00:00:00+00
10041	1	steps	6711.00	count	fitbit_backfill	2024-08-05 00:00:00+00
10042	1	sleep_hrs	5.68	hours	fitbit_backfill	2024-08-06 00:00:00+00
10043	1	resting_hr	50.00	bpm	fitbit_backfill	2024-08-06 00:00:00+00
10044	1	steps	10982.00	count	fitbit_backfill	2024-08-06 00:00:00+00
10045	1	sleep_hrs	7.23	hours	fitbit_backfill	2024-08-07 00:00:00+00
10046	1	resting_hr	49.00	bpm	fitbit_backfill	2024-08-07 00:00:00+00
10047	1	steps	2682.00	count	fitbit_backfill	2024-08-07 00:00:00+00
10048	1	sleep_hrs	1.13	hours	fitbit_backfill	2024-08-08 00:00:00+00
10049	1	resting_hr	50.00	bpm	fitbit_backfill	2024-08-08 00:00:00+00
10050	1	steps	12552.00	count	fitbit_backfill	2024-08-08 00:00:00+00
10051	1	sleep_hrs	8.45	hours	fitbit_backfill	2024-08-09 00:00:00+00
10052	1	resting_hr	51.00	bpm	fitbit_backfill	2024-08-09 00:00:00+00
10053	1	steps	9864.00	count	fitbit_backfill	2024-08-09 00:00:00+00
10054	1	steps	2.00	count	fitbit_backfill	2024-08-10 00:00:00+00
10055	1	sleep_hrs	9.57	hours	fitbit_backfill	2024-08-11 00:00:00+00
10056	1	resting_hr	52.00	bpm	fitbit_backfill	2024-08-11 00:00:00+00
10057	1	steps	7316.00	count	fitbit_backfill	2024-08-11 00:00:00+00
10058	1	sleep_hrs	6.43	hours	fitbit_backfill	2024-08-12 00:00:00+00
10059	1	resting_hr	51.00	bpm	fitbit_backfill	2024-08-12 00:00:00+00
10060	1	steps	4613.00	count	fitbit_backfill	2024-08-12 00:00:00+00
10061	1	sleep_hrs	3.80	hours	fitbit_backfill	2024-08-13 00:00:00+00
10062	1	resting_hr	52.00	bpm	fitbit_backfill	2024-08-13 00:00:00+00
10063	1	steps	386.00	count	fitbit_backfill	2024-08-13 00:00:00+00
10064	1	sleep_hrs	7.72	hours	fitbit_backfill	2024-08-14 00:00:00+00
10065	1	resting_hr	52.00	bpm	fitbit_backfill	2024-08-14 00:00:00+00
10066	1	steps	8853.00	count	fitbit_backfill	2024-08-14 00:00:00+00
10067	1	sleep_hrs	7.75	hours	fitbit_backfill	2024-08-15 00:00:00+00
10068	1	resting_hr	51.00	bpm	fitbit_backfill	2024-08-15 00:00:00+00
10069	1	steps	3765.00	count	fitbit_backfill	2024-08-15 00:00:00+00
10070	1	sleep_hrs	7.72	hours	fitbit_backfill	2024-08-16 00:00:00+00
10071	1	resting_hr	49.00	bpm	fitbit_backfill	2024-08-16 00:00:00+00
10072	1	steps	5178.00	count	fitbit_backfill	2024-08-16 00:00:00+00
10073	1	resting_hr	51.00	bpm	fitbit_backfill	2024-08-17 00:00:00+00
10074	1	steps	0.00	count	fitbit_backfill	2024-08-17 00:00:00+00
10075	1	steps	0.00	count	fitbit_backfill	2024-08-18 00:00:00+00
10076	1	sleep_hrs	6.77	hours	fitbit_backfill	2024-08-19 00:00:00+00
10077	1	steps	7282.00	count	fitbit_backfill	2024-08-19 00:00:00+00
10078	1	sleep_hrs	8.47	hours	fitbit_backfill	2024-08-20 00:00:00+00
10079	1	resting_hr	50.00	bpm	fitbit_backfill	2024-08-20 00:00:00+00
10080	1	steps	739.00	count	fitbit_backfill	2024-08-20 00:00:00+00
10081	1	sleep_hrs	7.78	hours	fitbit_backfill	2024-08-21 00:00:00+00
10082	1	resting_hr	50.00	bpm	fitbit_backfill	2024-08-21 00:00:00+00
10083	1	steps	3225.00	count	fitbit_backfill	2024-08-21 00:00:00+00
10084	1	sleep_hrs	10.75	hours	fitbit_backfill	2024-08-22 00:00:00+00
10085	1	resting_hr	51.00	bpm	fitbit_backfill	2024-08-22 00:00:00+00
10086	1	steps	1409.00	count	fitbit_backfill	2024-08-22 00:00:00+00
10087	1	steps	0.00	count	fitbit_backfill	2024-08-23 00:00:00+00
10088	1	steps	0.00	count	fitbit_backfill	2024-08-24 00:00:00+00
10089	1	steps	0.00	count	fitbit_backfill	2024-08-25 00:00:00+00
10090	1	steps	577.00	count	fitbit_backfill	2024-08-26 00:00:00+00
10091	1	resting_hr	51.00	bpm	fitbit_backfill	2024-08-27 00:00:00+00
10092	1	steps	779.00	count	fitbit_backfill	2024-08-27 00:00:00+00
10093	1	sleep_hrs	6.37	hours	fitbit_backfill	2024-08-28 00:00:00+00
10094	1	resting_hr	51.00	bpm	fitbit_backfill	2024-08-28 00:00:00+00
10095	1	steps	3254.00	count	fitbit_backfill	2024-08-28 00:00:00+00
10096	1	steps	5.00	count	fitbit_backfill	2024-08-29 00:00:00+00
10097	1	sleep_hrs	7.38	hours	fitbit_backfill	2024-08-30 00:00:00+00
10098	1	resting_hr	49.00	bpm	fitbit_backfill	2024-08-30 00:00:00+00
10099	1	steps	3115.00	count	fitbit_backfill	2024-08-30 00:00:00+00
10100	1	steps	0.00	count	fitbit_backfill	2024-08-31 00:00:00+00
10101	1	steps	0.00	count	fitbit_backfill	2024-09-01 00:00:00+00
10102	1	steps	2556.00	count	fitbit_backfill	2024-09-02 00:00:00+00
10103	1	resting_hr	52.00	bpm	fitbit_backfill	2024-09-03 00:00:00+00
10104	1	steps	5316.00	count	fitbit_backfill	2024-09-03 00:00:00+00
10105	1	sleep_hrs	8.47	hours	fitbit_backfill	2024-09-04 00:00:00+00
10106	1	resting_hr	50.00	bpm	fitbit_backfill	2024-09-04 00:00:00+00
10107	1	steps	10098.00	count	fitbit_backfill	2024-09-04 00:00:00+00
10108	1	resting_hr	51.00	bpm	fitbit_backfill	2024-09-05 00:00:00+00
10109	1	steps	4150.00	count	fitbit_backfill	2024-09-05 00:00:00+00
10110	1	resting_hr	52.00	bpm	fitbit_backfill	2024-09-06 00:00:00+00
10111	1	steps	1458.00	count	fitbit_backfill	2024-09-06 00:00:00+00
10112	1	sleep_hrs	12.70	hours	fitbit_backfill	2024-09-07 00:00:00+00
10113	1	resting_hr	51.00	bpm	fitbit_backfill	2024-09-07 00:00:00+00
10114	1	steps	7006.00	count	fitbit_backfill	2024-09-07 00:00:00+00
10115	1	sleep_hrs	9.77	hours	fitbit_backfill	2024-09-08 00:00:00+00
10116	1	resting_hr	50.00	bpm	fitbit_backfill	2024-09-08 00:00:00+00
10117	1	steps	20.00	count	fitbit_backfill	2024-09-08 00:00:00+00
10118	1	steps	9178.00	count	fitbit_backfill	2024-09-09 00:00:00+00
10119	1	sleep_hrs	6.53	hours	fitbit_backfill	2024-09-10 00:00:00+00
10120	1	resting_hr	51.00	bpm	fitbit_backfill	2024-09-10 00:00:00+00
10121	1	steps	6583.00	count	fitbit_backfill	2024-09-10 00:00:00+00
10122	1	resting_hr	52.00	bpm	fitbit_backfill	2024-09-11 00:00:00+00
10123	1	steps	7782.00	count	fitbit_backfill	2024-09-11 00:00:00+00
10124	1	sleep_hrs	7.43	hours	fitbit_backfill	2024-09-12 00:00:00+00
10125	1	resting_hr	53.00	bpm	fitbit_backfill	2024-09-12 00:00:00+00
10126	1	steps	7945.00	count	fitbit_backfill	2024-09-12 00:00:00+00
10127	1	sleep_hrs	8.85	hours	fitbit_backfill	2024-09-13 00:00:00+00
10128	1	resting_hr	54.00	bpm	fitbit_backfill	2024-09-13 00:00:00+00
10129	1	steps	0.00	count	fitbit_backfill	2024-09-13 00:00:00+00
10130	1	steps	0.00	count	fitbit_backfill	2024-09-14 00:00:00+00
10131	1	steps	6862.00	count	fitbit_backfill	2024-09-15 00:00:00+00
10132	1	resting_hr	55.00	bpm	fitbit_backfill	2024-09-16 00:00:00+00
10133	1	steps	4783.00	count	fitbit_backfill	2024-09-16 00:00:00+00
10134	1	sleep_hrs	8.72	hours	fitbit_backfill	2024-09-17 00:00:00+00
10135	1	resting_hr	55.00	bpm	fitbit_backfill	2024-09-17 00:00:00+00
10136	1	steps	7517.00	count	fitbit_backfill	2024-09-17 00:00:00+00
10137	1	sleep_hrs	4.53	hours	fitbit_backfill	2024-09-18 00:00:00+00
10138	1	resting_hr	56.00	bpm	fitbit_backfill	2024-09-18 00:00:00+00
10139	1	steps	10554.00	count	fitbit_backfill	2024-09-18 00:00:00+00
10140	1	sleep_hrs	8.35	hours	fitbit_backfill	2024-09-19 00:00:00+00
10141	1	resting_hr	57.00	bpm	fitbit_backfill	2024-09-19 00:00:00+00
10142	1	steps	2519.00	count	fitbit_backfill	2024-09-19 00:00:00+00
10143	1	sleep_hrs	1.07	hours	fitbit_backfill	2024-09-20 00:00:00+00
10144	1	resting_hr	59.00	bpm	fitbit_backfill	2024-09-20 00:00:00+00
10145	1	steps	0.00	count	fitbit_backfill	2024-09-20 00:00:00+00
10146	1	sleep_hrs	10.73	hours	fitbit_backfill	2024-09-21 00:00:00+00
10147	1	resting_hr	58.00	bpm	fitbit_backfill	2024-09-21 00:00:00+00
10148	1	steps	10236.00	count	fitbit_backfill	2024-09-21 00:00:00+00
10149	1	steps	0.00	count	fitbit_backfill	2024-09-22 00:00:00+00
10150	1	sleep_hrs	7.62	hours	fitbit_backfill	2024-09-23 00:00:00+00
10151	1	resting_hr	56.00	bpm	fitbit_backfill	2024-09-23 00:00:00+00
10152	1	steps	5960.00	count	fitbit_backfill	2024-09-23 00:00:00+00
10153	1	steps	0.00	count	fitbit_backfill	2024-09-24 00:00:00+00
10154	1	steps	7213.00	count	fitbit_backfill	2024-09-25 00:00:00+00
10155	1	sleep_hrs	9.05	hours	fitbit_backfill	2024-09-26 00:00:00+00
10156	1	resting_hr	55.00	bpm	fitbit_backfill	2024-09-26 00:00:00+00
10157	1	steps	8659.00	count	fitbit_backfill	2024-09-26 00:00:00+00
10158	1	resting_hr	54.00	bpm	fitbit_backfill	2024-09-27 00:00:00+00
10159	1	steps	132.00	count	fitbit_backfill	2024-09-27 00:00:00+00
10160	1	sleep_hrs	10.68	hours	fitbit_backfill	2024-09-28 00:00:00+00
10161	1	resting_hr	50.00	bpm	fitbit_backfill	2024-09-28 00:00:00+00
10162	1	steps	10673.00	count	fitbit_backfill	2024-09-28 00:00:00+00
10163	1	sleep_hrs	8.63	hours	fitbit_backfill	2024-09-29 00:00:00+00
10164	1	resting_hr	50.00	bpm	fitbit_backfill	2024-09-29 00:00:00+00
10165	1	steps	3843.00	count	fitbit_backfill	2024-09-29 00:00:00+00
10166	1	sleep_hrs	8.72	hours	fitbit_backfill	2024-09-30 00:00:00+00
10167	1	resting_hr	50.00	bpm	fitbit_backfill	2024-09-30 00:00:00+00
10168	1	steps	5293.00	count	fitbit_backfill	2024-09-30 00:00:00+00
10169	1	steps	0.00	count	fitbit_backfill	2024-10-01 00:00:00+00
10170	1	steps	0.00	count	fitbit_backfill	2024-10-02 00:00:00+00
10171	1	steps	0.00	count	fitbit_backfill	2024-10-03 00:00:00+00
10172	1	steps	9215.00	count	fitbit_backfill	2024-10-04 00:00:00+00
10173	1	sleep_hrs	6.33	hours	fitbit_backfill	2024-10-05 00:00:00+00
10174	1	resting_hr	50.00	bpm	fitbit_backfill	2024-10-05 00:00:00+00
10175	1	steps	10587.00	count	fitbit_backfill	2024-10-05 00:00:00+00
10176	1	sleep_hrs	1.97	hours	fitbit_backfill	2024-10-06 00:00:00+00
10177	1	steps	0.00	count	fitbit_backfill	2024-10-06 00:00:00+00
10178	1	steps	79.00	count	fitbit_backfill	2024-10-07 00:00:00+00
10179	1	sleep_hrs	8.53	hours	fitbit_backfill	2024-10-08 00:00:00+00
10180	1	resting_hr	51.00	bpm	fitbit_backfill	2024-10-08 00:00:00+00
10181	1	steps	8625.00	count	fitbit_backfill	2024-10-08 00:00:00+00
10182	1	sleep_hrs	8.10	hours	fitbit_backfill	2024-10-09 00:00:00+00
10183	1	resting_hr	50.00	bpm	fitbit_backfill	2024-10-09 00:00:00+00
10184	1	steps	10463.00	count	fitbit_backfill	2024-10-09 00:00:00+00
10185	1	resting_hr	50.00	bpm	fitbit_backfill	2024-10-10 00:00:00+00
10186	1	steps	10277.00	count	fitbit_backfill	2024-10-10 00:00:00+00
10187	1	sleep_hrs	10.57	hours	fitbit_backfill	2024-10-11 00:00:00+00
10188	1	resting_hr	49.00	bpm	fitbit_backfill	2024-10-11 00:00:00+00
10189	1	steps	7907.00	count	fitbit_backfill	2024-10-11 00:00:00+00
10190	1	resting_hr	50.00	bpm	fitbit_backfill	2024-10-12 00:00:00+00
10191	1	steps	9985.00	count	fitbit_backfill	2024-10-12 00:00:00+00
10192	1	sleep_hrs	12.23	hours	fitbit_backfill	2024-10-13 00:00:00+00
10193	1	resting_hr	49.00	bpm	fitbit_backfill	2024-10-13 00:00:00+00
10194	1	steps	4106.00	count	fitbit_backfill	2024-10-13 00:00:00+00
10195	1	sleep_hrs	7.75	hours	fitbit_backfill	2024-10-14 00:00:00+00
10196	1	resting_hr	50.00	bpm	fitbit_backfill	2024-10-14 00:00:00+00
10197	1	steps	16521.00	count	fitbit_backfill	2024-10-14 00:00:00+00
10198	1	resting_hr	50.00	bpm	fitbit_backfill	2024-10-15 00:00:00+00
10199	1	steps	7473.00	count	fitbit_backfill	2024-10-15 00:00:00+00
10200	1	sleep_hrs	8.33	hours	fitbit_backfill	2024-10-16 00:00:00+00
10201	1	resting_hr	52.00	bpm	fitbit_backfill	2024-10-16 00:00:00+00
10202	1	steps	8997.00	count	fitbit_backfill	2024-10-16 00:00:00+00
10203	1	resting_hr	53.00	bpm	fitbit_backfill	2024-10-17 00:00:00+00
10204	1	steps	8972.00	count	fitbit_backfill	2024-10-17 00:00:00+00
10205	1	sleep_hrs	8.98	hours	fitbit_backfill	2024-10-18 00:00:00+00
10206	1	resting_hr	53.00	bpm	fitbit_backfill	2024-10-18 00:00:00+00
10207	1	steps	11050.00	count	fitbit_backfill	2024-10-18 00:00:00+00
10208	1	sleep_hrs	10.15	hours	fitbit_backfill	2024-10-19 00:00:00+00
10209	1	resting_hr	53.00	bpm	fitbit_backfill	2024-10-19 00:00:00+00
10210	1	steps	7676.00	count	fitbit_backfill	2024-10-19 00:00:00+00
10211	1	sleep_hrs	9.67	hours	fitbit_backfill	2024-10-20 00:00:00+00
10212	1	resting_hr	53.00	bpm	fitbit_backfill	2024-10-20 00:00:00+00
10213	1	steps	771.00	count	fitbit_backfill	2024-10-20 00:00:00+00
10214	1	sleep_hrs	4.47	hours	fitbit_backfill	2024-10-21 00:00:00+00
10215	1	resting_hr	53.00	bpm	fitbit_backfill	2024-10-21 00:00:00+00
10216	1	steps	11386.00	count	fitbit_backfill	2024-10-21 00:00:00+00
10217	1	sleep_hrs	7.37	hours	fitbit_backfill	2024-10-22 00:00:00+00
10218	1	resting_hr	54.00	bpm	fitbit_backfill	2024-10-22 00:00:00+00
10219	1	steps	13140.00	count	fitbit_backfill	2024-10-22 00:00:00+00
10220	1	resting_hr	55.00	bpm	fitbit_backfill	2024-10-23 00:00:00+00
10221	1	steps	7627.00	count	fitbit_backfill	2024-10-23 00:00:00+00
10222	1	sleep_hrs	7.92	hours	fitbit_backfill	2024-10-24 00:00:00+00
10223	1	resting_hr	55.00	bpm	fitbit_backfill	2024-10-24 00:00:00+00
10224	1	steps	9951.00	count	fitbit_backfill	2024-10-24 00:00:00+00
10225	1	steps	0.00	count	fitbit_backfill	2024-10-25 00:00:00+00
10226	1	sleep_hrs	8.62	hours	fitbit_backfill	2024-10-26 00:00:00+00
10227	1	resting_hr	53.00	bpm	fitbit_backfill	2024-10-26 00:00:00+00
10228	1	steps	9705.00	count	fitbit_backfill	2024-10-26 00:00:00+00
10229	1	sleep_hrs	8.10	hours	fitbit_backfill	2024-10-27 00:00:00+00
10230	1	resting_hr	55.00	bpm	fitbit_backfill	2024-10-27 00:00:00+00
10231	1	steps	8834.00	count	fitbit_backfill	2024-10-27 00:00:00+00
10232	1	resting_hr	55.00	bpm	fitbit_backfill	2024-10-28 00:00:00+00
10233	1	steps	14375.00	count	fitbit_backfill	2024-10-28 00:00:00+00
10234	1	sleep_hrs	10.40	hours	fitbit_backfill	2024-10-29 00:00:00+00
10235	1	resting_hr	55.00	bpm	fitbit_backfill	2024-10-29 00:00:00+00
10236	1	steps	6229.00	count	fitbit_backfill	2024-10-29 00:00:00+00
10237	1	sleep_hrs	14.90	hours	fitbit_backfill	2024-10-30 00:00:00+00
10238	1	resting_hr	53.00	bpm	fitbit_backfill	2024-10-30 00:00:00+00
10239	1	steps	14135.00	count	fitbit_backfill	2024-10-30 00:00:00+00
10240	1	sleep_hrs	7.88	hours	fitbit_backfill	2024-10-31 00:00:00+00
10241	1	resting_hr	53.00	bpm	fitbit_backfill	2024-10-31 00:00:00+00
10242	1	steps	19159.00	count	fitbit_backfill	2024-10-31 00:00:00+00
10243	1	steps	111.00	count	fitbit_backfill	2024-11-01 00:00:00+00
10244	1	sleep_hrs	9.05	hours	fitbit_backfill	2024-11-02 00:00:00+00
10245	1	resting_hr	54.00	bpm	fitbit_backfill	2024-11-02 00:00:00+00
10246	1	steps	4506.00	count	fitbit_backfill	2024-11-02 00:00:00+00
10247	1	sleep_hrs	9.22	hours	fitbit_backfill	2024-11-03 00:00:00+00
10248	1	resting_hr	54.00	bpm	fitbit_backfill	2024-11-03 00:00:00+00
10249	1	steps	5918.00	count	fitbit_backfill	2024-11-03 00:00:00+00
10250	1	resting_hr	55.00	bpm	fitbit_backfill	2024-11-04 00:00:00+00
10251	1	steps	9502.00	count	fitbit_backfill	2024-11-04 00:00:00+00
10252	1	sleep_hrs	8.42	hours	fitbit_backfill	2024-11-05 00:00:00+00
10253	1	resting_hr	53.00	bpm	fitbit_backfill	2024-11-05 00:00:00+00
10254	1	steps	6591.00	count	fitbit_backfill	2024-11-05 00:00:00+00
10255	1	sleep_hrs	7.32	hours	fitbit_backfill	2024-11-06 00:00:00+00
10256	1	resting_hr	51.00	bpm	fitbit_backfill	2024-11-06 00:00:00+00
10257	1	steps	6540.00	count	fitbit_backfill	2024-11-06 00:00:00+00
10258	1	sleep_hrs	9.43	hours	fitbit_backfill	2024-11-07 00:00:00+00
10259	1	resting_hr	50.00	bpm	fitbit_backfill	2024-11-07 00:00:00+00
10260	1	steps	6348.00	count	fitbit_backfill	2024-11-07 00:00:00+00
10261	1	sleep_hrs	9.62	hours	fitbit_backfill	2024-11-08 00:00:00+00
10262	1	resting_hr	50.00	bpm	fitbit_backfill	2024-11-08 00:00:00+00
10263	1	steps	20.00	count	fitbit_backfill	2024-11-08 00:00:00+00
10264	1	resting_hr	51.00	bpm	fitbit_backfill	2024-11-09 00:00:00+00
10265	1	steps	5392.00	count	fitbit_backfill	2024-11-09 00:00:00+00
10266	1	sleep_hrs	12.70	hours	fitbit_backfill	2024-11-10 00:00:00+00
10267	1	resting_hr	51.00	bpm	fitbit_backfill	2024-11-10 00:00:00+00
10268	1	steps	348.00	count	fitbit_backfill	2024-11-10 00:00:00+00
10269	1	sleep_hrs	5.38	hours	fitbit_backfill	2024-11-11 00:00:00+00
10270	1	resting_hr	50.00	bpm	fitbit_backfill	2024-11-11 00:00:00+00
10271	1	steps	11709.00	count	fitbit_backfill	2024-11-11 00:00:00+00
10272	1	sleep_hrs	4.82	hours	fitbit_backfill	2024-11-12 00:00:00+00
10273	1	resting_hr	51.00	bpm	fitbit_backfill	2024-11-12 00:00:00+00
10274	1	steps	974.00	count	fitbit_backfill	2024-11-12 00:00:00+00
10275	1	sleep_hrs	8.12	hours	fitbit_backfill	2024-11-13 00:00:00+00
10276	1	resting_hr	52.00	bpm	fitbit_backfill	2024-11-13 00:00:00+00
10277	1	steps	6747.00	count	fitbit_backfill	2024-11-13 00:00:00+00
10278	1	sleep_hrs	9.43	hours	fitbit_backfill	2024-11-14 00:00:00+00
10279	1	resting_hr	52.00	bpm	fitbit_backfill	2024-11-14 00:00:00+00
10280	1	steps	7548.00	count	fitbit_backfill	2024-11-14 00:00:00+00
10281	1	sleep_hrs	8.93	hours	fitbit_backfill	2024-11-15 00:00:00+00
10282	1	resting_hr	52.00	bpm	fitbit_backfill	2024-11-15 00:00:00+00
10283	1	steps	10633.00	count	fitbit_backfill	2024-11-15 00:00:00+00
10284	1	sleep_hrs	3.88	hours	fitbit_backfill	2024-11-16 00:00:00+00
10285	1	resting_hr	54.00	bpm	fitbit_backfill	2024-11-16 00:00:00+00
10286	1	steps	2918.00	count	fitbit_backfill	2024-11-16 00:00:00+00
10287	1	sleep_hrs	12.55	hours	fitbit_backfill	2024-11-17 00:00:00+00
10288	1	resting_hr	54.00	bpm	fitbit_backfill	2024-11-17 00:00:00+00
10289	1	steps	6237.00	count	fitbit_backfill	2024-11-17 00:00:00+00
10290	1	sleep_hrs	6.77	hours	fitbit_backfill	2024-11-18 00:00:00+00
10291	1	resting_hr	53.00	bpm	fitbit_backfill	2024-11-18 00:00:00+00
10292	1	steps	10626.00	count	fitbit_backfill	2024-11-18 00:00:00+00
10293	1	sleep_hrs	9.93	hours	fitbit_backfill	2024-11-19 00:00:00+00
10294	1	resting_hr	51.00	bpm	fitbit_backfill	2024-11-19 00:00:00+00
10295	1	steps	11670.00	count	fitbit_backfill	2024-11-19 00:00:00+00
10296	1	sleep_hrs	8.33	hours	fitbit_backfill	2024-11-20 00:00:00+00
10297	1	resting_hr	51.00	bpm	fitbit_backfill	2024-11-20 00:00:00+00
10298	1	steps	11402.00	count	fitbit_backfill	2024-11-20 00:00:00+00
10299	1	sleep_hrs	8.65	hours	fitbit_backfill	2024-11-21 00:00:00+00
10300	1	resting_hr	51.00	bpm	fitbit_backfill	2024-11-21 00:00:00+00
10301	1	steps	12197.00	count	fitbit_backfill	2024-11-21 00:00:00+00
10302	1	sleep_hrs	11.60	hours	fitbit_backfill	2024-11-22 00:00:00+00
10303	1	resting_hr	50.00	bpm	fitbit_backfill	2024-11-22 00:00:00+00
10304	1	steps	4850.00	count	fitbit_backfill	2024-11-22 00:00:00+00
10305	1	sleep_hrs	10.65	hours	fitbit_backfill	2024-11-23 00:00:00+00
10306	1	resting_hr	51.00	bpm	fitbit_backfill	2024-11-23 00:00:00+00
10307	1	steps	5435.00	count	fitbit_backfill	2024-11-23 00:00:00+00
10308	1	sleep_hrs	9.58	hours	fitbit_backfill	2024-11-24 00:00:00+00
10309	1	resting_hr	51.00	bpm	fitbit_backfill	2024-11-24 00:00:00+00
10310	1	steps	2205.00	count	fitbit_backfill	2024-11-24 00:00:00+00
10311	1	sleep_hrs	6.23	hours	fitbit_backfill	2024-11-25 00:00:00+00
10312	1	resting_hr	51.00	bpm	fitbit_backfill	2024-11-25 00:00:00+00
10313	1	steps	10331.00	count	fitbit_backfill	2024-11-25 00:00:00+00
10314	1	sleep_hrs	4.25	hours	fitbit_backfill	2024-11-26 00:00:00+00
10315	1	resting_hr	51.00	bpm	fitbit_backfill	2024-11-26 00:00:00+00
10316	1	steps	17095.00	count	fitbit_backfill	2024-11-26 00:00:00+00
10317	1	sleep_hrs	11.52	hours	fitbit_backfill	2024-11-27 00:00:00+00
10318	1	resting_hr	52.00	bpm	fitbit_backfill	2024-11-27 00:00:00+00
10319	1	steps	12518.00	count	fitbit_backfill	2024-11-27 00:00:00+00
10320	1	resting_hr	53.00	bpm	fitbit_backfill	2024-11-28 00:00:00+00
10321	1	steps	9527.00	count	fitbit_backfill	2024-11-28 00:00:00+00
10322	1	sleep_hrs	8.75	hours	fitbit_backfill	2024-11-29 00:00:00+00
10323	1	resting_hr	50.00	bpm	fitbit_backfill	2024-11-29 00:00:00+00
10324	1	steps	8216.00	count	fitbit_backfill	2024-11-29 00:00:00+00
10325	1	resting_hr	52.00	bpm	fitbit_backfill	2024-11-30 00:00:00+00
10326	1	steps	4973.00	count	fitbit_backfill	2024-11-30 00:00:00+00
10327	1	sleep_hrs	10.52	hours	fitbit_backfill	2024-12-01 00:00:00+00
10328	1	resting_hr	53.00	bpm	fitbit_backfill	2024-12-01 00:00:00+00
10329	1	steps	6735.00	count	fitbit_backfill	2024-12-01 00:00:00+00
10330	1	sleep_hrs	4.45	hours	fitbit_backfill	2024-12-02 00:00:00+00
10331	1	resting_hr	51.00	bpm	fitbit_backfill	2024-12-02 00:00:00+00
10332	1	steps	11049.00	count	fitbit_backfill	2024-12-02 00:00:00+00
10333	1	sleep_hrs	7.53	hours	fitbit_backfill	2024-12-03 00:00:00+00
10334	1	resting_hr	53.00	bpm	fitbit_backfill	2024-12-03 00:00:00+00
10335	1	steps	5939.00	count	fitbit_backfill	2024-12-03 00:00:00+00
10336	1	sleep_hrs	4.68	hours	fitbit_backfill	2024-12-04 00:00:00+00
10337	1	resting_hr	53.00	bpm	fitbit_backfill	2024-12-04 00:00:00+00
10338	1	steps	12807.00	count	fitbit_backfill	2024-12-04 00:00:00+00
10339	1	sleep_hrs	1.48	hours	fitbit_backfill	2024-12-05 00:00:00+00
10340	1	resting_hr	53.00	bpm	fitbit_backfill	2024-12-05 00:00:00+00
10341	1	steps	7389.00	count	fitbit_backfill	2024-12-05 00:00:00+00
10342	1	sleep_hrs	8.03	hours	fitbit_backfill	2024-12-06 00:00:00+00
10343	1	resting_hr	50.00	bpm	fitbit_backfill	2024-12-06 00:00:00+00
10344	1	steps	12346.00	count	fitbit_backfill	2024-12-06 00:00:00+00
10345	1	sleep_hrs	10.18	hours	fitbit_backfill	2024-12-07 00:00:00+00
10346	1	resting_hr	51.00	bpm	fitbit_backfill	2024-12-07 00:00:00+00
10347	1	steps	10912.00	count	fitbit_backfill	2024-12-07 00:00:00+00
10348	1	sleep_hrs	9.68	hours	fitbit_backfill	2024-12-08 00:00:00+00
10349	1	resting_hr	51.00	bpm	fitbit_backfill	2024-12-08 00:00:00+00
10350	1	steps	5272.00	count	fitbit_backfill	2024-12-08 00:00:00+00
10351	1	sleep_hrs	5.58	hours	fitbit_backfill	2024-12-09 00:00:00+00
10352	1	resting_hr	53.00	bpm	fitbit_backfill	2024-12-09 00:00:00+00
10353	1	steps	16337.00	count	fitbit_backfill	2024-12-09 00:00:00+00
10354	1	sleep_hrs	7.37	hours	fitbit_backfill	2024-12-10 00:00:00+00
10355	1	resting_hr	51.00	bpm	fitbit_backfill	2024-12-10 00:00:00+00
10356	1	steps	8125.00	count	fitbit_backfill	2024-12-10 00:00:00+00
10357	1	sleep_hrs	7.37	hours	fitbit_backfill	2024-12-11 00:00:00+00
10358	1	resting_hr	53.00	bpm	fitbit_backfill	2024-12-11 00:00:00+00
10359	1	steps	7887.00	count	fitbit_backfill	2024-12-11 00:00:00+00
10360	1	sleep_hrs	8.85	hours	fitbit_backfill	2024-12-12 00:00:00+00
10361	1	resting_hr	51.00	bpm	fitbit_backfill	2024-12-12 00:00:00+00
10362	1	steps	9224.00	count	fitbit_backfill	2024-12-12 00:00:00+00
10363	1	sleep_hrs	8.95	hours	fitbit_backfill	2024-12-13 00:00:00+00
10364	1	resting_hr	53.00	bpm	fitbit_backfill	2024-12-13 00:00:00+00
10365	1	steps	11522.00	count	fitbit_backfill	2024-12-13 00:00:00+00
10366	1	sleep_hrs	11.58	hours	fitbit_backfill	2024-12-14 00:00:00+00
10367	1	resting_hr	53.00	bpm	fitbit_backfill	2024-12-14 00:00:00+00
10368	1	steps	4003.00	count	fitbit_backfill	2024-12-14 00:00:00+00
10369	1	sleep_hrs	12.00	hours	fitbit_backfill	2024-12-15 00:00:00+00
10370	1	resting_hr	54.00	bpm	fitbit_backfill	2024-12-15 00:00:00+00
10371	1	steps	6655.00	count	fitbit_backfill	2024-12-15 00:00:00+00
10372	1	sleep_hrs	2.25	hours	fitbit_backfill	2024-12-16 00:00:00+00
10373	1	resting_hr	56.00	bpm	fitbit_backfill	2024-12-16 00:00:00+00
10374	1	steps	11531.00	count	fitbit_backfill	2024-12-16 00:00:00+00
10375	1	sleep_hrs	7.05	hours	fitbit_backfill	2024-12-17 00:00:00+00
10376	1	resting_hr	53.00	bpm	fitbit_backfill	2024-12-17 00:00:00+00
10377	1	steps	11513.00	count	fitbit_backfill	2024-12-17 00:00:00+00
10378	1	sleep_hrs	7.23	hours	fitbit_backfill	2024-12-18 00:00:00+00
10379	1	resting_hr	54.00	bpm	fitbit_backfill	2024-12-18 00:00:00+00
10380	1	steps	13114.00	count	fitbit_backfill	2024-12-18 00:00:00+00
10381	1	sleep_hrs	8.02	hours	fitbit_backfill	2024-12-19 00:00:00+00
10382	1	resting_hr	54.00	bpm	fitbit_backfill	2024-12-19 00:00:00+00
10383	1	steps	12440.00	count	fitbit_backfill	2024-12-19 00:00:00+00
10384	1	sleep_hrs	6.28	hours	fitbit_backfill	2024-12-20 00:00:00+00
10385	1	resting_hr	52.00	bpm	fitbit_backfill	2024-12-20 00:00:00+00
10386	1	steps	13405.00	count	fitbit_backfill	2024-12-20 00:00:00+00
10387	1	sleep_hrs	15.67	hours	fitbit_backfill	2024-12-21 00:00:00+00
10388	1	resting_hr	55.00	bpm	fitbit_backfill	2024-12-21 00:00:00+00
10389	1	steps	1740.00	count	fitbit_backfill	2024-12-21 00:00:00+00
10390	1	sleep_hrs	7.25	hours	fitbit_backfill	2024-12-22 00:00:00+00
10391	1	resting_hr	56.00	bpm	fitbit_backfill	2024-12-22 00:00:00+00
10392	1	steps	4917.00	count	fitbit_backfill	2024-12-22 00:00:00+00
10393	1	sleep_hrs	8.77	hours	fitbit_backfill	2024-12-23 00:00:00+00
10394	1	resting_hr	55.00	bpm	fitbit_backfill	2024-12-23 00:00:00+00
10395	1	steps	9624.00	count	fitbit_backfill	2024-12-23 00:00:00+00
10396	1	resting_hr	56.00	bpm	fitbit_backfill	2024-12-24 00:00:00+00
10397	1	steps	1507.00	count	fitbit_backfill	2024-12-24 00:00:00+00
10398	1	steps	0.00	count	fitbit_backfill	2024-12-25 00:00:00+00
10399	1	resting_hr	57.00	bpm	fitbit_backfill	2024-12-26 00:00:00+00
10400	1	steps	420.00	count	fitbit_backfill	2024-12-26 00:00:00+00
10401	1	sleep_hrs	9.77	hours	fitbit_backfill	2024-12-27 00:00:00+00
10402	1	resting_hr	59.00	bpm	fitbit_backfill	2024-12-27 00:00:00+00
10403	1	steps	5709.00	count	fitbit_backfill	2024-12-27 00:00:00+00
10404	1	sleep_hrs	1.30	hours	fitbit_backfill	2024-12-28 00:00:00+00
10405	1	resting_hr	59.00	bpm	fitbit_backfill	2024-12-28 00:00:00+00
10406	1	steps	11834.00	count	fitbit_backfill	2024-12-28 00:00:00+00
10407	1	sleep_hrs	9.87	hours	fitbit_backfill	2024-12-29 00:00:00+00
10408	1	resting_hr	59.00	bpm	fitbit_backfill	2024-12-29 00:00:00+00
10409	1	steps	10098.00	count	fitbit_backfill	2024-12-29 00:00:00+00
10410	1	sleep_hrs	3.17	hours	fitbit_backfill	2024-12-30 00:00:00+00
10411	1	resting_hr	58.00	bpm	fitbit_backfill	2024-12-30 00:00:00+00
10412	1	steps	6053.00	count	fitbit_backfill	2024-12-30 00:00:00+00
10413	1	sleep_hrs	9.52	hours	fitbit_backfill	2024-12-31 00:00:00+00
10414	1	resting_hr	56.00	bpm	fitbit_backfill	2024-12-31 00:00:00+00
10415	1	steps	10330.00	count	fitbit_backfill	2024-12-31 00:00:00+00
10416	1	sleep_hrs	9.17	hours	fitbit_backfill	2025-01-01 00:00:00+00
10417	1	resting_hr	55.00	bpm	fitbit_backfill	2025-01-01 00:00:00+00
10418	1	steps	5188.00	count	fitbit_backfill	2025-01-01 00:00:00+00
10419	1	sleep_hrs	8.05	hours	fitbit_backfill	2025-01-02 00:00:00+00
10420	1	resting_hr	54.00	bpm	fitbit_backfill	2025-01-02 00:00:00+00
10421	1	steps	5473.00	count	fitbit_backfill	2025-01-02 00:00:00+00
10422	1	sleep_hrs	5.18	hours	fitbit_backfill	2025-01-03 00:00:00+00
10423	1	resting_hr	55.00	bpm	fitbit_backfill	2025-01-03 00:00:00+00
10424	1	steps	2877.00	count	fitbit_backfill	2025-01-03 00:00:00+00
10425	1	sleep_hrs	8.63	hours	fitbit_backfill	2025-01-04 00:00:00+00
10426	1	resting_hr	55.00	bpm	fitbit_backfill	2025-01-04 00:00:00+00
10427	1	steps	17943.00	count	fitbit_backfill	2025-01-04 00:00:00+00
10428	1	sleep_hrs	7.88	hours	fitbit_backfill	2025-01-05 00:00:00+00
10429	1	resting_hr	58.00	bpm	fitbit_backfill	2025-01-05 00:00:00+00
10430	1	steps	4468.00	count	fitbit_backfill	2025-01-05 00:00:00+00
10431	1	sleep_hrs	6.62	hours	fitbit_backfill	2025-01-06 00:00:00+00
10432	1	resting_hr	56.00	bpm	fitbit_backfill	2025-01-06 00:00:00+00
10433	1	steps	11411.00	count	fitbit_backfill	2025-01-06 00:00:00+00
10434	1	sleep_hrs	8.58	hours	fitbit_backfill	2025-01-07 00:00:00+00
10435	1	resting_hr	56.00	bpm	fitbit_backfill	2025-01-07 00:00:00+00
10436	1	steps	7559.00	count	fitbit_backfill	2025-01-07 00:00:00+00
10437	1	sleep_hrs	5.70	hours	fitbit_backfill	2025-01-08 00:00:00+00
10438	1	resting_hr	55.00	bpm	fitbit_backfill	2025-01-08 00:00:00+00
10439	1	steps	3473.00	count	fitbit_backfill	2025-01-08 00:00:00+00
10440	1	sleep_hrs	7.92	hours	fitbit_backfill	2025-01-09 00:00:00+00
10441	1	resting_hr	55.00	bpm	fitbit_backfill	2025-01-09 00:00:00+00
10442	1	steps	19132.00	count	fitbit_backfill	2025-01-09 00:00:00+00
10443	1	sleep_hrs	10.18	hours	fitbit_backfill	2025-01-10 00:00:00+00
10444	1	resting_hr	55.00	bpm	fitbit_backfill	2025-01-10 00:00:00+00
10445	1	steps	11937.00	count	fitbit_backfill	2025-01-10 00:00:00+00
10446	1	sleep_hrs	10.85	hours	fitbit_backfill	2025-01-11 00:00:00+00
10447	1	resting_hr	55.00	bpm	fitbit_backfill	2025-01-11 00:00:00+00
10448	1	steps	7028.00	count	fitbit_backfill	2025-01-11 00:00:00+00
10449	1	sleep_hrs	10.63	hours	fitbit_backfill	2025-01-12 00:00:00+00
10450	1	resting_hr	55.00	bpm	fitbit_backfill	2025-01-12 00:00:00+00
10451	1	steps	4465.00	count	fitbit_backfill	2025-01-12 00:00:00+00
10452	1	sleep_hrs	8.78	hours	fitbit_backfill	2025-01-13 00:00:00+00
10453	1	resting_hr	55.00	bpm	fitbit_backfill	2025-01-13 00:00:00+00
10454	1	steps	9974.00	count	fitbit_backfill	2025-01-13 00:00:00+00
10455	1	sleep_hrs	11.07	hours	fitbit_backfill	2025-01-14 00:00:00+00
10456	1	resting_hr	54.00	bpm	fitbit_backfill	2025-01-14 00:00:00+00
10457	1	steps	10447.00	count	fitbit_backfill	2025-01-14 00:00:00+00
10458	1	sleep_hrs	2.95	hours	fitbit_backfill	2025-01-15 00:00:00+00
10459	1	resting_hr	56.00	bpm	fitbit_backfill	2025-01-15 00:00:00+00
10460	1	steps	10676.00	count	fitbit_backfill	2025-01-15 00:00:00+00
10461	1	sleep_hrs	7.47	hours	fitbit_backfill	2025-01-16 00:00:00+00
10462	1	resting_hr	54.00	bpm	fitbit_backfill	2025-01-16 00:00:00+00
10463	1	steps	8582.00	count	fitbit_backfill	2025-01-16 00:00:00+00
10464	1	sleep_hrs	6.87	hours	fitbit_backfill	2025-01-17 00:00:00+00
10465	1	resting_hr	53.00	bpm	fitbit_backfill	2025-01-17 00:00:00+00
10466	1	steps	11369.00	count	fitbit_backfill	2025-01-17 00:00:00+00
10467	1	sleep_hrs	3.85	hours	fitbit_backfill	2025-01-18 00:00:00+00
10468	1	resting_hr	51.00	bpm	fitbit_backfill	2025-01-18 00:00:00+00
10469	1	steps	1496.00	count	fitbit_backfill	2025-01-18 00:00:00+00
10470	1	sleep_hrs	4.73	hours	fitbit_backfill	2025-01-19 00:00:00+00
10471	1	resting_hr	53.00	bpm	fitbit_backfill	2025-01-19 00:00:00+00
10472	1	steps	9299.00	count	fitbit_backfill	2025-01-19 00:00:00+00
10473	1	sleep_hrs	1.98	hours	fitbit_backfill	2025-01-20 00:00:00+00
10474	1	resting_hr	53.00	bpm	fitbit_backfill	2025-01-20 00:00:00+00
10475	1	steps	13728.00	count	fitbit_backfill	2025-01-20 00:00:00+00
10476	1	sleep_hrs	3.93	hours	fitbit_backfill	2025-01-21 00:00:00+00
10477	1	resting_hr	54.00	bpm	fitbit_backfill	2025-01-21 00:00:00+00
10478	1	steps	9510.00	count	fitbit_backfill	2025-01-21 00:00:00+00
10479	1	sleep_hrs	4.57	hours	fitbit_backfill	2025-01-22 00:00:00+00
10480	1	resting_hr	52.00	bpm	fitbit_backfill	2025-01-22 00:00:00+00
10481	1	steps	7979.00	count	fitbit_backfill	2025-01-22 00:00:00+00
10482	1	sleep_hrs	3.57	hours	fitbit_backfill	2025-01-23 00:00:00+00
10483	1	resting_hr	53.00	bpm	fitbit_backfill	2025-01-23 00:00:00+00
10484	1	steps	10186.00	count	fitbit_backfill	2025-01-23 00:00:00+00
10485	1	sleep_hrs	3.50	hours	fitbit_backfill	2025-01-24 00:00:00+00
10486	1	resting_hr	53.00	bpm	fitbit_backfill	2025-01-24 00:00:00+00
10487	1	steps	5825.00	count	fitbit_backfill	2025-01-24 00:00:00+00
10488	1	sleep_hrs	5.82	hours	fitbit_backfill	2025-01-25 00:00:00+00
10489	1	resting_hr	54.00	bpm	fitbit_backfill	2025-01-25 00:00:00+00
10490	1	steps	4713.00	count	fitbit_backfill	2025-01-25 00:00:00+00
10491	1	sleep_hrs	5.57	hours	fitbit_backfill	2025-01-26 00:00:00+00
10492	1	resting_hr	53.00	bpm	fitbit_backfill	2025-01-26 00:00:00+00
10493	1	steps	5689.00	count	fitbit_backfill	2025-01-26 00:00:00+00
10494	1	sleep_hrs	4.25	hours	fitbit_backfill	2025-01-27 00:00:00+00
10495	1	resting_hr	51.00	bpm	fitbit_backfill	2025-01-27 00:00:00+00
10496	1	steps	10282.00	count	fitbit_backfill	2025-01-27 00:00:00+00
10497	1	sleep_hrs	4.30	hours	fitbit_backfill	2025-01-28 00:00:00+00
10498	1	resting_hr	51.00	bpm	fitbit_backfill	2025-01-28 00:00:00+00
10499	1	steps	8230.00	count	fitbit_backfill	2025-01-28 00:00:00+00
10500	1	sleep_hrs	3.17	hours	fitbit_backfill	2025-01-29 00:00:00+00
10501	1	resting_hr	53.00	bpm	fitbit_backfill	2025-01-29 00:00:00+00
10502	1	steps	9627.00	count	fitbit_backfill	2025-01-29 00:00:00+00
10503	1	sleep_hrs	4.33	hours	fitbit_backfill	2025-01-30 00:00:00+00
10504	1	resting_hr	52.00	bpm	fitbit_backfill	2025-01-30 00:00:00+00
10505	1	steps	14828.00	count	fitbit_backfill	2025-01-30 00:00:00+00
10506	1	sleep_hrs	3.37	hours	fitbit_backfill	2025-01-31 00:00:00+00
10507	1	resting_hr	50.00	bpm	fitbit_backfill	2025-01-31 00:00:00+00
10508	1	steps	10189.00	count	fitbit_backfill	2025-01-31 00:00:00+00
10509	1	sleep_hrs	3.37	hours	fitbit_backfill	2025-02-01 00:00:00+00
10510	1	resting_hr	50.00	bpm	fitbit_backfill	2025-02-01 00:00:00+00
10511	1	steps	4701.00	count	fitbit_backfill	2025-02-01 00:00:00+00
10512	1	sleep_hrs	5.10	hours	fitbit_backfill	2025-02-02 00:00:00+00
10513	1	resting_hr	51.00	bpm	fitbit_backfill	2025-02-02 00:00:00+00
10514	1	steps	9167.00	count	fitbit_backfill	2025-02-02 00:00:00+00
10515	1	sleep_hrs	1.98	hours	fitbit_backfill	2025-02-03 00:00:00+00
10516	1	resting_hr	52.00	bpm	fitbit_backfill	2025-02-03 00:00:00+00
10517	1	steps	14006.00	count	fitbit_backfill	2025-02-03 00:00:00+00
10518	1	sleep_hrs	5.27	hours	fitbit_backfill	2025-02-04 00:00:00+00
10519	1	resting_hr	51.00	bpm	fitbit_backfill	2025-02-04 00:00:00+00
10520	1	steps	8301.00	count	fitbit_backfill	2025-02-04 00:00:00+00
10521	1	sleep_hrs	2.13	hours	fitbit_backfill	2025-02-05 00:00:00+00
10522	1	resting_hr	52.00	bpm	fitbit_backfill	2025-02-05 00:00:00+00
10523	1	steps	16309.00	count	fitbit_backfill	2025-02-05 00:00:00+00
10524	1	sleep_hrs	0.80	hours	fitbit_backfill	2025-02-06 00:00:00+00
10525	1	steps	2873.00	count	fitbit_backfill	2025-02-06 00:00:00+00
10526	1	sleep_hrs	3.75	hours	fitbit_backfill	2025-02-07 00:00:00+00
10527	1	resting_hr	54.00	bpm	fitbit_backfill	2025-02-07 00:00:00+00
10528	1	steps	19319.00	count	fitbit_backfill	2025-02-07 00:00:00+00
10529	1	sleep_hrs	6.93	hours	fitbit_backfill	2025-02-08 00:00:00+00
10530	1	resting_hr	55.00	bpm	fitbit_backfill	2025-02-08 00:00:00+00
10531	1	steps	2627.00	count	fitbit_backfill	2025-02-08 00:00:00+00
10532	1	sleep_hrs	4.40	hours	fitbit_backfill	2025-02-09 00:00:00+00
10533	1	resting_hr	56.00	bpm	fitbit_backfill	2025-02-09 00:00:00+00
10534	1	steps	7305.00	count	fitbit_backfill	2025-02-09 00:00:00+00
10535	1	sleep_hrs	2.88	hours	fitbit_backfill	2025-02-10 00:00:00+00
10536	1	resting_hr	56.00	bpm	fitbit_backfill	2025-02-10 00:00:00+00
10537	1	steps	12595.00	count	fitbit_backfill	2025-02-10 00:00:00+00
10538	1	sleep_hrs	3.52	hours	fitbit_backfill	2025-02-11 00:00:00+00
10539	1	steps	7669.00	count	fitbit_backfill	2025-02-11 00:00:00+00
10540	1	steps	13917.00	count	fitbit_backfill	2025-02-12 00:00:00+00
10541	1	steps	9819.00	count	fitbit_backfill	2025-02-13 00:00:00+00
10542	1	sleep_hrs	3.22	hours	fitbit_backfill	2025-02-14 00:00:00+00
10543	1	resting_hr	56.00	bpm	fitbit_backfill	2025-02-14 00:00:00+00
10544	1	steps	12928.00	count	fitbit_backfill	2025-02-14 00:00:00+00
10545	1	sleep_hrs	5.72	hours	fitbit_backfill	2025-02-15 00:00:00+00
10546	1	resting_hr	56.00	bpm	fitbit_backfill	2025-02-15 00:00:00+00
10547	1	steps	9955.00	count	fitbit_backfill	2025-02-15 00:00:00+00
10548	1	resting_hr	57.00	bpm	fitbit_backfill	2025-02-16 00:00:00+00
10549	1	steps	5260.00	count	fitbit_backfill	2025-02-16 00:00:00+00
10550	1	sleep_hrs	4.13	hours	fitbit_backfill	2025-02-17 00:00:00+00
10551	1	resting_hr	58.00	bpm	fitbit_backfill	2025-02-17 00:00:00+00
10552	1	steps	13553.00	count	fitbit_backfill	2025-02-17 00:00:00+00
10553	1	sleep_hrs	1.20	hours	fitbit_backfill	2025-02-18 00:00:00+00
10554	1	resting_hr	56.00	bpm	fitbit_backfill	2025-02-18 00:00:00+00
10555	1	steps	13204.00	count	fitbit_backfill	2025-02-18 00:00:00+00
10556	1	sleep_hrs	5.45	hours	fitbit_backfill	2025-02-19 00:00:00+00
10557	1	resting_hr	54.00	bpm	fitbit_backfill	2025-02-19 00:00:00+00
10558	1	steps	9246.00	count	fitbit_backfill	2025-02-19 00:00:00+00
10559	1	sleep_hrs	3.82	hours	fitbit_backfill	2025-02-20 00:00:00+00
10560	1	resting_hr	53.00	bpm	fitbit_backfill	2025-02-20 00:00:00+00
10561	1	steps	12043.00	count	fitbit_backfill	2025-02-20 00:00:00+00
10562	1	sleep_hrs	3.53	hours	fitbit_backfill	2025-02-21 00:00:00+00
10563	1	resting_hr	50.00	bpm	fitbit_backfill	2025-02-21 00:00:00+00
10564	1	steps	11772.00	count	fitbit_backfill	2025-02-21 00:00:00+00
10565	1	sleep_hrs	5.70	hours	fitbit_backfill	2025-02-22 00:00:00+00
10566	1	resting_hr	48.00	bpm	fitbit_backfill	2025-02-22 00:00:00+00
10567	1	steps	2097.00	count	fitbit_backfill	2025-02-22 00:00:00+00
10568	1	sleep_hrs	4.08	hours	fitbit_backfill	2025-02-23 00:00:00+00
10569	1	steps	3412.00	count	fitbit_backfill	2025-02-23 00:00:00+00
10570	1	sleep_hrs	3.23	hours	fitbit_backfill	2025-02-24 00:00:00+00
10571	1	resting_hr	49.00	bpm	fitbit_backfill	2025-02-24 00:00:00+00
10572	1	steps	11089.00	count	fitbit_backfill	2025-02-24 00:00:00+00
10573	1	resting_hr	49.00	bpm	fitbit_backfill	2025-02-25 00:00:00+00
10574	1	steps	7143.00	count	fitbit_backfill	2025-02-25 00:00:00+00
10575	1	sleep_hrs	4.17	hours	fitbit_backfill	2025-02-26 00:00:00+00
10576	1	resting_hr	47.00	bpm	fitbit_backfill	2025-02-26 00:00:00+00
10577	1	steps	9534.00	count	fitbit_backfill	2025-02-26 00:00:00+00
10578	1	steps	14967.00	count	fitbit_backfill	2025-02-27 00:00:00+00
10579	1	steps	12280.00	count	fitbit_backfill	2025-02-28 00:00:00+00
10580	1	sleep_hrs	6.42	hours	fitbit_backfill	2025-03-01 00:00:00+00
10581	1	resting_hr	50.00	bpm	fitbit_backfill	2025-03-01 00:00:00+00
10582	1	steps	4986.00	count	fitbit_backfill	2025-03-01 00:00:00+00
10583	1	sleep_hrs	4.70	hours	fitbit_backfill	2025-03-02 00:00:00+00
10584	1	resting_hr	51.00	bpm	fitbit_backfill	2025-03-02 00:00:00+00
10585	1	steps	5148.00	count	fitbit_backfill	2025-03-02 00:00:00+00
10586	1	sleep_hrs	3.17	hours	fitbit_backfill	2025-03-03 00:00:00+00
10587	1	resting_hr	52.00	bpm	fitbit_backfill	2025-03-03 00:00:00+00
10588	1	steps	14877.00	count	fitbit_backfill	2025-03-03 00:00:00+00
10589	1	sleep_hrs	2.33	hours	fitbit_backfill	2025-03-04 00:00:00+00
10590	1	resting_hr	51.00	bpm	fitbit_backfill	2025-03-04 00:00:00+00
10591	1	steps	11722.00	count	fitbit_backfill	2025-03-04 00:00:00+00
10592	1	sleep_hrs	2.78	hours	fitbit_backfill	2025-03-05 00:00:00+00
10593	1	resting_hr	50.00	bpm	fitbit_backfill	2025-03-05 00:00:00+00
10594	1	steps	12963.00	count	fitbit_backfill	2025-03-05 00:00:00+00
10595	1	sleep_hrs	3.67	hours	fitbit_backfill	2025-03-06 00:00:00+00
10596	1	resting_hr	52.00	bpm	fitbit_backfill	2025-03-06 00:00:00+00
10597	1	steps	11564.00	count	fitbit_backfill	2025-03-06 00:00:00+00
10598	1	sleep_hrs	5.22	hours	fitbit_backfill	2025-03-07 00:00:00+00
10599	1	resting_hr	53.00	bpm	fitbit_backfill	2025-03-07 00:00:00+00
10600	1	steps	9677.00	count	fitbit_backfill	2025-03-07 00:00:00+00
10601	1	sleep_hrs	6.23	hours	fitbit_backfill	2025-03-08 00:00:00+00
10602	1	resting_hr	52.00	bpm	fitbit_backfill	2025-03-08 00:00:00+00
10603	1	steps	2515.00	count	fitbit_backfill	2025-03-08 00:00:00+00
10604	1	sleep_hrs	1.02	hours	fitbit_backfill	2025-03-09 00:00:00+00
10605	1	resting_hr	54.00	bpm	fitbit_backfill	2025-03-09 00:00:00+00
10606	1	steps	2576.00	count	fitbit_backfill	2025-03-09 00:00:00+00
10607	1	sleep_hrs	3.02	hours	fitbit_backfill	2025-03-10 00:00:00+00
10608	1	resting_hr	52.00	bpm	fitbit_backfill	2025-03-10 00:00:00+00
10609	1	steps	10722.00	count	fitbit_backfill	2025-03-10 00:00:00+00
10610	1	resting_hr	53.00	bpm	fitbit_backfill	2025-03-11 00:00:00+00
10611	1	steps	11655.00	count	fitbit_backfill	2025-03-11 00:00:00+00
10612	1	sleep_hrs	3.97	hours	fitbit_backfill	2025-03-12 00:00:00+00
10613	1	resting_hr	50.00	bpm	fitbit_backfill	2025-03-12 00:00:00+00
10614	1	steps	13587.00	count	fitbit_backfill	2025-03-12 00:00:00+00
10615	1	sleep_hrs	1.12	hours	fitbit_backfill	2025-03-13 00:00:00+00
10616	1	resting_hr	51.00	bpm	fitbit_backfill	2025-03-13 00:00:00+00
10617	1	steps	3556.00	count	fitbit_backfill	2025-03-13 00:00:00+00
10618	1	sleep_hrs	4.25	hours	fitbit_backfill	2025-03-14 00:00:00+00
10619	1	resting_hr	50.00	bpm	fitbit_backfill	2025-03-14 00:00:00+00
10620	1	steps	11357.00	count	fitbit_backfill	2025-03-14 00:00:00+00
10621	1	sleep_hrs	5.28	hours	fitbit_backfill	2025-03-15 00:00:00+00
10622	1	resting_hr	51.00	bpm	fitbit_backfill	2025-03-15 00:00:00+00
10623	1	steps	4593.00	count	fitbit_backfill	2025-03-15 00:00:00+00
10624	1	sleep_hrs	6.62	hours	fitbit_backfill	2025-03-16 00:00:00+00
10625	1	resting_hr	51.00	bpm	fitbit_backfill	2025-03-16 00:00:00+00
10626	1	steps	4658.00	count	fitbit_backfill	2025-03-16 00:00:00+00
10627	1	sleep_hrs	3.70	hours	fitbit_backfill	2025-03-17 00:00:00+00
10628	1	resting_hr	53.00	bpm	fitbit_backfill	2025-03-17 00:00:00+00
10629	1	steps	5878.00	count	fitbit_backfill	2025-03-17 00:00:00+00
10630	1	resting_hr	54.00	bpm	fitbit_backfill	2025-03-18 00:00:00+00
10631	1	steps	7466.00	count	fitbit_backfill	2025-03-18 00:00:00+00
10632	1	sleep_hrs	3.87	hours	fitbit_backfill	2025-03-19 00:00:00+00
10633	1	resting_hr	52.00	bpm	fitbit_backfill	2025-03-19 00:00:00+00
10634	1	steps	7456.00	count	fitbit_backfill	2025-03-19 00:00:00+00
10635	1	sleep_hrs	3.22	hours	fitbit_backfill	2025-03-20 00:00:00+00
10636	1	resting_hr	52.00	bpm	fitbit_backfill	2025-03-20 00:00:00+00
10637	1	steps	9778.00	count	fitbit_backfill	2025-03-20 00:00:00+00
10638	1	resting_hr	53.00	bpm	fitbit_backfill	2025-03-21 00:00:00+00
10639	1	steps	6327.00	count	fitbit_backfill	2025-03-21 00:00:00+00
10640	1	sleep_hrs	5.78	hours	fitbit_backfill	2025-03-22 00:00:00+00
10641	1	resting_hr	53.00	bpm	fitbit_backfill	2025-03-22 00:00:00+00
10642	1	steps	3792.00	count	fitbit_backfill	2025-03-22 00:00:00+00
10643	1	sleep_hrs	3.55	hours	fitbit_backfill	2025-03-23 00:00:00+00
10644	1	resting_hr	54.00	bpm	fitbit_backfill	2025-03-23 00:00:00+00
10645	1	steps	1488.00	count	fitbit_backfill	2025-03-23 00:00:00+00
10646	1	sleep_hrs	2.43	hours	fitbit_backfill	2025-03-24 00:00:00+00
10647	1	resting_hr	56.00	bpm	fitbit_backfill	2025-03-24 00:00:00+00
10648	1	steps	6648.00	count	fitbit_backfill	2025-03-24 00:00:00+00
10649	1	sleep_hrs	4.08	hours	fitbit_backfill	2025-03-25 00:00:00+00
10650	1	resting_hr	57.00	bpm	fitbit_backfill	2025-03-25 00:00:00+00
10651	1	steps	10397.00	count	fitbit_backfill	2025-03-25 00:00:00+00
10652	1	resting_hr	58.00	bpm	fitbit_backfill	2025-03-26 00:00:00+00
10653	1	steps	8141.00	count	fitbit_backfill	2025-03-26 00:00:00+00
10654	1	sleep_hrs	4.62	hours	fitbit_backfill	2025-03-27 00:00:00+00
10655	1	resting_hr	58.00	bpm	fitbit_backfill	2025-03-27 00:00:00+00
10656	1	steps	11522.00	count	fitbit_backfill	2025-03-27 00:00:00+00
10657	1	sleep_hrs	3.85	hours	fitbit_backfill	2025-03-28 00:00:00+00
10658	1	resting_hr	58.00	bpm	fitbit_backfill	2025-03-28 00:00:00+00
10659	1	steps	5871.00	count	fitbit_backfill	2025-03-28 00:00:00+00
10660	1	sleep_hrs	4.88	hours	fitbit_backfill	2025-03-29 00:00:00+00
10661	1	resting_hr	56.00	bpm	fitbit_backfill	2025-03-29 00:00:00+00
10662	1	steps	8643.00	count	fitbit_backfill	2025-03-29 00:00:00+00
10663	1	sleep_hrs	5.10	hours	fitbit_backfill	2025-03-30 00:00:00+00
10664	1	resting_hr	56.00	bpm	fitbit_backfill	2025-03-30 00:00:00+00
10665	1	steps	5256.00	count	fitbit_backfill	2025-03-30 00:00:00+00
10666	1	sleep_hrs	3.62	hours	fitbit_backfill	2025-03-31 00:00:00+00
10667	1	resting_hr	53.00	bpm	fitbit_backfill	2025-03-31 00:00:00+00
10668	1	steps	10540.00	count	fitbit_backfill	2025-03-31 00:00:00+00
10669	1	sleep_hrs	3.93	hours	fitbit_backfill	2025-04-01 00:00:00+00
10670	1	resting_hr	53.00	bpm	fitbit_backfill	2025-04-01 00:00:00+00
10671	1	steps	5960.00	count	fitbit_backfill	2025-04-01 00:00:00+00
10672	1	sleep_hrs	3.53	hours	fitbit_backfill	2025-04-02 00:00:00+00
10673	1	resting_hr	51.00	bpm	fitbit_backfill	2025-04-02 00:00:00+00
10674	1	steps	7933.00	count	fitbit_backfill	2025-04-02 00:00:00+00
10675	1	sleep_hrs	4.65	hours	fitbit_backfill	2025-04-03 00:00:00+00
10676	1	resting_hr	53.00	bpm	fitbit_backfill	2025-04-03 00:00:00+00
10677	1	steps	3320.00	count	fitbit_backfill	2025-04-03 00:00:00+00
10678	1	sleep_hrs	4.05	hours	fitbit_backfill	2025-04-04 00:00:00+00
10679	1	resting_hr	53.00	bpm	fitbit_backfill	2025-04-04 00:00:00+00
10680	1	steps	13138.00	count	fitbit_backfill	2025-04-04 00:00:00+00
10681	1	sleep_hrs	0.63	hours	fitbit_backfill	2025-04-05 00:00:00+00
10682	1	resting_hr	55.00	bpm	fitbit_backfill	2025-04-05 00:00:00+00
10683	1	steps	14210.00	count	fitbit_backfill	2025-04-05 00:00:00+00
10684	1	sleep_hrs	6.08	hours	fitbit_backfill	2025-04-06 00:00:00+00
10685	1	resting_hr	52.00	bpm	fitbit_backfill	2025-04-06 00:00:00+00
10686	1	steps	12179.00	count	fitbit_backfill	2025-04-06 00:00:00+00
10687	1	sleep_hrs	2.35	hours	fitbit_backfill	2025-04-07 00:00:00+00
10688	1	resting_hr	52.00	bpm	fitbit_backfill	2025-04-07 00:00:00+00
10689	1	steps	12956.00	count	fitbit_backfill	2025-04-07 00:00:00+00
10690	1	steps	0.00	steps	fitbit-auto	2026-05-04 03:00:00.572067+00
10691	1	sleep_hrs	4.55	hours	fitbit_backfill	2025-04-08 00:00:00+00
10692	1	resting_hr	52.00	bpm	fitbit_backfill	2025-04-08 00:00:00+00
10693	1	steps	3865.00	count	fitbit_backfill	2025-04-08 00:00:00+00
10694	1	sleep_hrs	3.92	hours	fitbit_backfill	2025-04-09 00:00:00+00
10695	1	resting_hr	52.00	bpm	fitbit_backfill	2025-04-09 00:00:00+00
10696	1	steps	8610.00	count	fitbit_backfill	2025-04-09 00:00:00+00
10697	1	resting_hr	52.00	bpm	fitbit_backfill	2025-04-10 00:00:00+00
10698	1	steps	4860.00	count	fitbit_backfill	2025-04-10 00:00:00+00
10699	1	sleep_hrs	4.73	hours	fitbit_backfill	2025-04-11 00:00:00+00
10700	1	resting_hr	52.00	bpm	fitbit_backfill	2025-04-11 00:00:00+00
10701	1	steps	8300.00	count	fitbit_backfill	2025-04-11 00:00:00+00
10702	1	sleep_hrs	3.95	hours	fitbit_backfill	2025-04-12 00:00:00+00
10703	1	resting_hr	52.00	bpm	fitbit_backfill	2025-04-12 00:00:00+00
10704	1	steps	6674.00	count	fitbit_backfill	2025-04-12 00:00:00+00
10705	1	sleep_hrs	4.48	hours	fitbit_backfill	2025-04-13 00:00:00+00
10706	1	resting_hr	53.00	bpm	fitbit_backfill	2025-04-13 00:00:00+00
10707	1	steps	5449.00	count	fitbit_backfill	2025-04-13 00:00:00+00
10708	1	resting_hr	54.00	bpm	fitbit_backfill	2025-04-14 00:00:00+00
10709	1	steps	8005.00	count	fitbit_backfill	2025-04-14 00:00:00+00
10710	1	sleep_hrs	3.52	hours	fitbit_backfill	2025-04-15 00:00:00+00
10711	1	resting_hr	53.00	bpm	fitbit_backfill	2025-04-15 00:00:00+00
10712	1	steps	15382.00	count	fitbit_backfill	2025-04-15 00:00:00+00
10713	1	sleep_hrs	2.88	hours	fitbit_backfill	2025-04-16 00:00:00+00
10714	1	resting_hr	54.00	bpm	fitbit_backfill	2025-04-16 00:00:00+00
10715	1	steps	13386.00	count	fitbit_backfill	2025-04-16 00:00:00+00
10716	1	sleep_hrs	3.57	hours	fitbit_backfill	2025-04-17 00:00:00+00
10717	1	resting_hr	52.00	bpm	fitbit_backfill	2025-04-17 00:00:00+00
10718	1	steps	9818.00	count	fitbit_backfill	2025-04-17 00:00:00+00
10719	1	sleep_hrs	5.73	hours	fitbit_backfill	2025-04-18 00:00:00+00
10720	1	resting_hr	52.00	bpm	fitbit_backfill	2025-04-18 00:00:00+00
10721	1	steps	1437.00	count	fitbit_backfill	2025-04-18 00:00:00+00
10722	1	sleep_hrs	4.48	hours	fitbit_backfill	2025-04-19 00:00:00+00
10723	1	resting_hr	53.00	bpm	fitbit_backfill	2025-04-19 00:00:00+00
10724	1	steps	6613.00	count	fitbit_backfill	2025-04-19 00:00:00+00
10725	1	sleep_hrs	3.48	hours	fitbit_backfill	2025-04-20 00:00:00+00
10726	1	resting_hr	53.00	bpm	fitbit_backfill	2025-04-20 00:00:00+00
10727	1	steps	7537.00	count	fitbit_backfill	2025-04-20 00:00:00+00
10728	1	sleep_hrs	5.50	hours	fitbit_backfill	2025-04-21 00:00:00+00
10729	1	resting_hr	52.00	bpm	fitbit_backfill	2025-04-21 00:00:00+00
10730	1	steps	6261.00	count	fitbit_backfill	2025-04-21 00:00:00+00
10731	1	sleep_hrs	2.85	hours	fitbit_backfill	2025-04-22 00:00:00+00
10732	1	resting_hr	50.00	bpm	fitbit_backfill	2025-04-22 00:00:00+00
10733	1	steps	6518.00	count	fitbit_backfill	2025-04-22 00:00:00+00
10734	1	sleep_hrs	3.55	hours	fitbit_backfill	2025-04-23 00:00:00+00
10735	1	resting_hr	51.00	bpm	fitbit_backfill	2025-04-23 00:00:00+00
10736	1	steps	14583.00	count	fitbit_backfill	2025-04-23 00:00:00+00
10737	1	resting_hr	52.00	bpm	fitbit_backfill	2025-04-24 00:00:00+00
10738	1	steps	14840.00	count	fitbit_backfill	2025-04-24 00:00:00+00
10739	1	sleep_hrs	3.93	hours	fitbit_backfill	2025-04-25 00:00:00+00
10740	1	resting_hr	52.00	bpm	fitbit_backfill	2025-04-25 00:00:00+00
10741	1	steps	9773.00	count	fitbit_backfill	2025-04-25 00:00:00+00
10742	1	sleep_hrs	5.62	hours	fitbit_backfill	2025-04-26 00:00:00+00
10743	1	resting_hr	52.00	bpm	fitbit_backfill	2025-04-26 00:00:00+00
10744	1	steps	5877.00	count	fitbit_backfill	2025-04-26 00:00:00+00
10745	1	sleep_hrs	6.80	hours	fitbit_backfill	2025-04-27 00:00:00+00
10746	1	resting_hr	58.00	bpm	fitbit_backfill	2025-04-27 00:00:00+00
10747	1	steps	4137.00	count	fitbit_backfill	2025-04-27 00:00:00+00
10748	1	resting_hr	58.00	bpm	fitbit_backfill	2025-04-28 00:00:00+00
10749	1	steps	9603.00	count	fitbit_backfill	2025-04-28 00:00:00+00
10750	1	sleep_hrs	2.85	hours	fitbit_backfill	2025-04-29 00:00:00+00
10751	1	resting_hr	55.00	bpm	fitbit_backfill	2025-04-29 00:00:00+00
10752	1	steps	6358.00	count	fitbit_backfill	2025-04-29 00:00:00+00
10753	1	sleep_hrs	2.45	hours	fitbit_backfill	2025-04-30 00:00:00+00
10754	1	resting_hr	54.00	bpm	fitbit_backfill	2025-04-30 00:00:00+00
10755	1	steps	9917.00	count	fitbit_backfill	2025-04-30 00:00:00+00
10756	1	sleep_hrs	3.13	hours	fitbit_backfill	2025-05-01 00:00:00+00
10757	1	resting_hr	53.00	bpm	fitbit_backfill	2025-05-01 00:00:00+00
10758	1	steps	7660.00	count	fitbit_backfill	2025-05-01 00:00:00+00
10759	1	sleep_hrs	3.12	hours	fitbit_backfill	2025-05-02 00:00:00+00
10760	1	resting_hr	53.00	bpm	fitbit_backfill	2025-05-02 00:00:00+00
10761	1	steps	5760.00	count	fitbit_backfill	2025-05-02 00:00:00+00
10762	1	sleep_hrs	3.78	hours	fitbit_backfill	2025-05-03 00:00:00+00
10763	1	resting_hr	52.00	bpm	fitbit_backfill	2025-05-03 00:00:00+00
10764	1	steps	9437.00	count	fitbit_backfill	2025-05-03 00:00:00+00
10765	1	steps	6372.00	count	fitbit_backfill	2025-05-04 00:00:00+00
10766	1	steps	9866.00	count	fitbit_backfill	2025-05-05 00:00:00+00
10767	1	sleep_hrs	3.53	hours	fitbit_backfill	2025-05-06 00:00:00+00
10768	1	resting_hr	51.00	bpm	fitbit_backfill	2025-05-06 00:00:00+00
10769	1	steps	7484.00	count	fitbit_backfill	2025-05-06 00:00:00+00
10770	1	sleep_hrs	3.53	hours	fitbit_backfill	2025-05-07 00:00:00+00
10771	1	resting_hr	52.00	bpm	fitbit_backfill	2025-05-07 00:00:00+00
10772	1	steps	9501.00	count	fitbit_backfill	2025-05-07 00:00:00+00
10773	1	steps	4108.00	count	fitbit_backfill	2025-05-08 00:00:00+00
10774	1	steps	12409.00	count	fitbit_backfill	2025-05-09 00:00:00+00
10775	1	sleep_hrs	5.73	hours	fitbit_backfill	2025-05-10 00:00:00+00
10776	1	resting_hr	51.00	bpm	fitbit_backfill	2025-05-10 00:00:00+00
10777	1	steps	5864.00	count	fitbit_backfill	2025-05-10 00:00:00+00
10778	1	steps	607.00	count	fitbit_backfill	2025-05-11 00:00:00+00
10779	1	steps	9652.00	count	fitbit_backfill	2025-05-12 00:00:00+00
10780	1	sleep_hrs	0.87	hours	fitbit_backfill	2025-05-13 00:00:00+00
10781	1	resting_hr	54.00	bpm	fitbit_backfill	2025-05-13 00:00:00+00
10782	1	steps	8240.00	count	fitbit_backfill	2025-05-13 00:00:00+00
10783	1	sleep_hrs	3.13	hours	fitbit_backfill	2025-05-14 00:00:00+00
10784	1	resting_hr	52.00	bpm	fitbit_backfill	2025-05-14 00:00:00+00
10785	1	steps	8316.00	count	fitbit_backfill	2025-05-14 00:00:00+00
10786	1	sleep_hrs	3.63	hours	fitbit_backfill	2025-05-15 00:00:00+00
10787	1	resting_hr	51.00	bpm	fitbit_backfill	2025-05-15 00:00:00+00
10788	1	steps	6051.00	count	fitbit_backfill	2025-05-15 00:00:00+00
10789	1	steps	8206.00	count	fitbit_backfill	2025-05-16 00:00:00+00
10790	1	steps	9934.00	count	fitbit_backfill	2025-05-17 00:00:00+00
10791	1	sleep_hrs	4.35	hours	fitbit_backfill	2025-05-18 00:00:00+00
10792	1	resting_hr	54.00	bpm	fitbit_backfill	2025-05-18 00:00:00+00
10793	1	steps	5880.00	count	fitbit_backfill	2025-05-18 00:00:00+00
10794	1	sleep_hrs	4.67	hours	fitbit_backfill	2025-05-19 00:00:00+00
10795	1	resting_hr	52.00	bpm	fitbit_backfill	2025-05-19 00:00:00+00
10796	1	steps	7589.00	count	fitbit_backfill	2025-05-19 00:00:00+00
10797	1	sleep_hrs	5.07	hours	fitbit_backfill	2025-05-20 00:00:00+00
10798	1	resting_hr	52.00	bpm	fitbit_backfill	2025-05-20 00:00:00+00
10799	1	steps	9301.00	count	fitbit_backfill	2025-05-20 00:00:00+00
10800	1	resting_hr	52.00	bpm	fitbit_backfill	2025-05-21 00:00:00+00
10801	1	steps	8657.00	count	fitbit_backfill	2025-05-21 00:00:00+00
10802	1	sleep_hrs	5.52	hours	fitbit_backfill	2025-05-22 00:00:00+00
10803	1	resting_hr	53.00	bpm	fitbit_backfill	2025-05-22 00:00:00+00
10804	1	steps	6593.00	count	fitbit_backfill	2025-05-22 00:00:00+00
10805	1	sleep_hrs	3.87	hours	fitbit_backfill	2025-05-23 00:00:00+00
10806	1	resting_hr	53.00	bpm	fitbit_backfill	2025-05-23 00:00:00+00
10807	1	steps	6082.00	count	fitbit_backfill	2025-05-23 00:00:00+00
10808	1	sleep_hrs	5.82	hours	fitbit_backfill	2025-05-24 00:00:00+00
10809	1	resting_hr	54.00	bpm	fitbit_backfill	2025-05-24 00:00:00+00
10810	1	steps	9845.00	count	fitbit_backfill	2025-05-24 00:00:00+00
10811	1	sleep_hrs	4.33	hours	fitbit_backfill	2025-05-25 00:00:00+00
10812	1	steps	4578.00	count	fitbit_backfill	2025-05-25 00:00:00+00
10813	1	sleep_hrs	4.38	hours	fitbit_backfill	2025-05-26 00:00:00+00
10814	1	resting_hr	53.00	bpm	fitbit_backfill	2025-05-26 00:00:00+00
10815	1	steps	5927.00	count	fitbit_backfill	2025-05-26 00:00:00+00
10816	1	resting_hr	54.00	bpm	fitbit_backfill	2025-05-27 00:00:00+00
10817	1	steps	7312.00	count	fitbit_backfill	2025-05-27 00:00:00+00
10818	1	resting_hr	55.00	bpm	fitbit_backfill	2025-05-28 00:00:00+00
10819	1	steps	7723.00	count	fitbit_backfill	2025-05-28 00:00:00+00
10820	1	sleep_hrs	3.45	hours	fitbit_backfill	2025-05-29 00:00:00+00
10821	1	resting_hr	54.00	bpm	fitbit_backfill	2025-05-29 00:00:00+00
10822	1	steps	8362.00	count	fitbit_backfill	2025-05-29 00:00:00+00
10823	1	sleep_hrs	4.17	hours	fitbit_backfill	2025-05-30 00:00:00+00
10824	1	resting_hr	54.00	bpm	fitbit_backfill	2025-05-30 00:00:00+00
10825	1	steps	10188.00	count	fitbit_backfill	2025-05-30 00:00:00+00
10826	1	sleep_hrs	4.32	hours	fitbit_backfill	2025-05-31 00:00:00+00
10827	1	resting_hr	54.00	bpm	fitbit_backfill	2025-05-31 00:00:00+00
10828	1	steps	4475.00	count	fitbit_backfill	2025-05-31 00:00:00+00
10829	1	sleep_hrs	5.08	hours	fitbit_backfill	2025-06-01 00:00:00+00
10830	1	resting_hr	55.00	bpm	fitbit_backfill	2025-06-01 00:00:00+00
10831	1	steps	1278.00	count	fitbit_backfill	2025-06-01 00:00:00+00
10832	1	sleep_hrs	4.03	hours	fitbit_backfill	2025-06-02 00:00:00+00
10833	1	resting_hr	56.00	bpm	fitbit_backfill	2025-06-02 00:00:00+00
10834	1	steps	6836.00	count	fitbit_backfill	2025-06-02 00:00:00+00
10835	1	sleep_hrs	3.78	hours	fitbit_backfill	2025-06-03 00:00:00+00
10836	1	resting_hr	56.00	bpm	fitbit_backfill	2025-06-03 00:00:00+00
10837	1	steps	4606.00	count	fitbit_backfill	2025-06-03 00:00:00+00
10838	1	sleep_hrs	3.45	hours	fitbit_backfill	2025-06-04 00:00:00+00
10839	1	resting_hr	54.00	bpm	fitbit_backfill	2025-06-04 00:00:00+00
10840	1	steps	9366.00	count	fitbit_backfill	2025-06-04 00:00:00+00
10841	1	sleep_hrs	3.83	hours	fitbit_backfill	2025-06-05 00:00:00+00
10842	1	resting_hr	55.00	bpm	fitbit_backfill	2025-06-05 00:00:00+00
10843	1	steps	1096.00	count	fitbit_backfill	2025-06-05 00:00:00+00
10844	1	sleep_hrs	3.23	hours	fitbit_backfill	2025-06-06 00:00:00+00
10845	1	resting_hr	55.00	bpm	fitbit_backfill	2025-06-06 00:00:00+00
10846	1	steps	4889.00	count	fitbit_backfill	2025-06-06 00:00:00+00
10847	1	sleep_hrs	4.93	hours	fitbit_backfill	2025-06-07 00:00:00+00
10848	1	resting_hr	54.00	bpm	fitbit_backfill	2025-06-07 00:00:00+00
10849	1	steps	8325.00	count	fitbit_backfill	2025-06-07 00:00:00+00
10850	1	sleep_hrs	5.72	hours	fitbit_backfill	2025-06-08 00:00:00+00
10851	1	resting_hr	55.00	bpm	fitbit_backfill	2025-06-08 00:00:00+00
10852	1	steps	3122.00	count	fitbit_backfill	2025-06-08 00:00:00+00
10853	1	sleep_hrs	2.50	hours	fitbit_backfill	2025-06-09 00:00:00+00
10854	1	resting_hr	55.00	bpm	fitbit_backfill	2025-06-09 00:00:00+00
10855	1	steps	10754.00	count	fitbit_backfill	2025-06-09 00:00:00+00
10856	1	sleep_hrs	4.12	hours	fitbit_backfill	2025-06-10 00:00:00+00
10857	1	resting_hr	57.00	bpm	fitbit_backfill	2025-06-10 00:00:00+00
10858	1	steps	9446.00	count	fitbit_backfill	2025-06-10 00:00:00+00
10859	1	sleep_hrs	3.42	hours	fitbit_backfill	2025-06-11 00:00:00+00
10860	1	resting_hr	57.00	bpm	fitbit_backfill	2025-06-11 00:00:00+00
10861	1	steps	8622.00	count	fitbit_backfill	2025-06-11 00:00:00+00
10862	1	sleep_hrs	4.15	hours	fitbit_backfill	2025-06-12 00:00:00+00
10863	1	resting_hr	57.00	bpm	fitbit_backfill	2025-06-12 00:00:00+00
10864	1	steps	8088.00	count	fitbit_backfill	2025-06-12 00:00:00+00
10865	1	sleep_hrs	4.00	hours	fitbit_backfill	2025-06-13 00:00:00+00
10866	1	resting_hr	56.00	bpm	fitbit_backfill	2025-06-13 00:00:00+00
10867	1	steps	6265.00	count	fitbit_backfill	2025-06-13 00:00:00+00
10868	1	sleep_hrs	4.52	hours	fitbit_backfill	2025-06-14 00:00:00+00
10869	1	resting_hr	56.00	bpm	fitbit_backfill	2025-06-14 00:00:00+00
10870	1	steps	3203.00	count	fitbit_backfill	2025-06-14 00:00:00+00
10871	1	sleep_hrs	3.07	hours	fitbit_backfill	2025-06-15 00:00:00+00
10872	1	resting_hr	57.00	bpm	fitbit_backfill	2025-06-15 00:00:00+00
10873	1	steps	3871.00	count	fitbit_backfill	2025-06-15 00:00:00+00
10874	1	sleep_hrs	2.40	hours	fitbit_backfill	2025-06-16 00:00:00+00
10875	1	resting_hr	58.00	bpm	fitbit_backfill	2025-06-16 00:00:00+00
10876	1	steps	5706.00	count	fitbit_backfill	2025-06-16 00:00:00+00
10877	1	sleep_hrs	4.42	hours	fitbit_backfill	2025-06-17 00:00:00+00
10878	1	resting_hr	56.00	bpm	fitbit_backfill	2025-06-17 00:00:00+00
10879	1	steps	8774.00	count	fitbit_backfill	2025-06-17 00:00:00+00
10880	1	sleep_hrs	3.63	hours	fitbit_backfill	2025-06-18 00:00:00+00
10881	1	resting_hr	55.00	bpm	fitbit_backfill	2025-06-18 00:00:00+00
10882	1	steps	3162.00	count	fitbit_backfill	2025-06-18 00:00:00+00
10883	1	sleep_hrs	7.35	hours	fitbit_backfill	2025-06-19 00:00:00+00
10884	1	resting_hr	54.00	bpm	fitbit_backfill	2025-06-19 00:00:00+00
10885	1	steps	2695.00	count	fitbit_backfill	2025-06-19 00:00:00+00
10886	1	resting_hr	56.00	bpm	fitbit_backfill	2025-06-20 00:00:00+00
10887	1	steps	7179.00	count	fitbit_backfill	2025-06-20 00:00:00+00
10888	1	sleep_hrs	4.32	hours	fitbit_backfill	2025-06-21 00:00:00+00
10889	1	resting_hr	57.00	bpm	fitbit_backfill	2025-06-21 00:00:00+00
10890	1	steps	1170.00	count	fitbit_backfill	2025-06-21 00:00:00+00
10891	1	sleep_hrs	4.20	hours	fitbit_backfill	2025-06-22 00:00:00+00
10892	1	resting_hr	55.00	bpm	fitbit_backfill	2025-06-22 00:00:00+00
10893	1	steps	1681.00	count	fitbit_backfill	2025-06-22 00:00:00+00
10894	1	sleep_hrs	3.33	hours	fitbit_backfill	2025-06-23 00:00:00+00
10895	1	resting_hr	56.00	bpm	fitbit_backfill	2025-06-23 00:00:00+00
10896	1	steps	6380.00	count	fitbit_backfill	2025-06-23 00:00:00+00
10897	1	resting_hr	57.00	bpm	fitbit_backfill	2025-06-24 00:00:00+00
10898	1	steps	5894.00	count	fitbit_backfill	2025-06-24 00:00:00+00
10899	1	sleep_hrs	3.87	hours	fitbit_backfill	2025-06-25 00:00:00+00
10900	1	resting_hr	55.00	bpm	fitbit_backfill	2025-06-25 00:00:00+00
10901	1	steps	6457.00	count	fitbit_backfill	2025-06-25 00:00:00+00
10902	1	sleep_hrs	4.08	hours	fitbit_backfill	2025-06-26 00:00:00+00
10903	1	resting_hr	56.00	bpm	fitbit_backfill	2025-06-26 00:00:00+00
10904	1	steps	5114.00	count	fitbit_backfill	2025-06-26 00:00:00+00
10905	1	sleep_hrs	4.17	hours	fitbit_backfill	2025-06-27 00:00:00+00
10906	1	resting_hr	57.00	bpm	fitbit_backfill	2025-06-27 00:00:00+00
10907	1	steps	7707.00	count	fitbit_backfill	2025-06-27 00:00:00+00
10908	1	resting_hr	58.00	bpm	fitbit_backfill	2025-06-28 00:00:00+00
10909	1	steps	1363.00	count	fitbit_backfill	2025-06-28 00:00:00+00
10910	1	sleep_hrs	4.47	hours	fitbit_backfill	2025-06-29 00:00:00+00
10911	1	resting_hr	56.00	bpm	fitbit_backfill	2025-06-29 00:00:00+00
10912	1	steps	864.00	count	fitbit_backfill	2025-06-29 00:00:00+00
10913	1	sleep_hrs	3.87	hours	fitbit_backfill	2025-06-30 00:00:00+00
10914	1	resting_hr	54.00	bpm	fitbit_backfill	2025-06-30 00:00:00+00
10915	1	steps	7887.00	count	fitbit_backfill	2025-06-30 00:00:00+00
10916	1	sleep_hrs	3.93	hours	fitbit_backfill	2025-07-01 00:00:00+00
10917	1	resting_hr	56.00	bpm	fitbit_backfill	2025-07-01 00:00:00+00
10918	1	steps	3000.00	count	fitbit_backfill	2025-07-01 00:00:00+00
10919	1	sleep_hrs	3.60	hours	fitbit_backfill	2025-07-02 00:00:00+00
10920	1	resting_hr	55.00	bpm	fitbit_backfill	2025-07-02 00:00:00+00
10921	1	steps	1064.00	count	fitbit_backfill	2025-07-02 00:00:00+00
10922	1	sleep_hrs	4.42	hours	fitbit_backfill	2025-07-03 00:00:00+00
10923	1	resting_hr	56.00	bpm	fitbit_backfill	2025-07-03 00:00:00+00
10924	1	steps	2815.00	count	fitbit_backfill	2025-07-03 00:00:00+00
10925	1	sleep_hrs	4.92	hours	fitbit_backfill	2025-07-04 00:00:00+00
10926	1	resting_hr	56.00	bpm	fitbit_backfill	2025-07-04 00:00:00+00
10927	1	steps	3806.00	count	fitbit_backfill	2025-07-04 00:00:00+00
10928	1	sleep_hrs	4.10	hours	fitbit_backfill	2025-07-05 00:00:00+00
10929	1	resting_hr	56.00	bpm	fitbit_backfill	2025-07-05 00:00:00+00
10930	1	steps	1895.00	count	fitbit_backfill	2025-07-05 00:00:00+00
10931	1	sleep_hrs	5.62	hours	fitbit_backfill	2025-07-06 00:00:00+00
10932	1	resting_hr	58.00	bpm	fitbit_backfill	2025-07-06 00:00:00+00
10933	1	steps	3453.00	count	fitbit_backfill	2025-07-06 00:00:00+00
10934	1	sleep_hrs	2.78	hours	fitbit_backfill	2025-07-07 00:00:00+00
10935	1	resting_hr	57.00	bpm	fitbit_backfill	2025-07-07 00:00:00+00
10936	1	steps	5567.00	count	fitbit_backfill	2025-07-07 00:00:00+00
10937	1	sleep_hrs	3.93	hours	fitbit_backfill	2025-07-08 00:00:00+00
10938	1	resting_hr	56.00	bpm	fitbit_backfill	2025-07-08 00:00:00+00
10939	1	steps	7451.00	count	fitbit_backfill	2025-07-08 00:00:00+00
10940	1	sleep_hrs	2.27	hours	fitbit_backfill	2025-07-09 00:00:00+00
10941	1	resting_hr	54.00	bpm	fitbit_backfill	2025-07-09 00:00:00+00
10942	1	steps	2697.00	count	fitbit_backfill	2025-07-09 00:00:00+00
10943	1	sleep_hrs	4.57	hours	fitbit_backfill	2025-07-10 00:00:00+00
10944	1	resting_hr	54.00	bpm	fitbit_backfill	2025-07-10 00:00:00+00
10945	1	steps	6671.00	count	fitbit_backfill	2025-07-10 00:00:00+00
10946	1	sleep_hrs	2.90	hours	fitbit_backfill	2025-07-11 00:00:00+00
10947	1	resting_hr	53.00	bpm	fitbit_backfill	2025-07-11 00:00:00+00
10948	1	steps	4097.00	count	fitbit_backfill	2025-07-11 00:00:00+00
10949	1	sleep_hrs	4.07	hours	fitbit_backfill	2025-07-12 00:00:00+00
10950	1	resting_hr	54.00	bpm	fitbit_backfill	2025-07-12 00:00:00+00
10951	1	steps	1991.00	count	fitbit_backfill	2025-07-12 00:00:00+00
10952	1	sleep_hrs	4.07	hours	fitbit_backfill	2025-07-13 00:00:00+00
10953	1	resting_hr	55.00	bpm	fitbit_backfill	2025-07-13 00:00:00+00
10954	1	steps	1712.00	count	fitbit_backfill	2025-07-13 00:00:00+00
10955	1	sleep_hrs	3.18	hours	fitbit_backfill	2025-07-14 00:00:00+00
10956	1	resting_hr	55.00	bpm	fitbit_backfill	2025-07-14 00:00:00+00
10957	1	steps	5515.00	count	fitbit_backfill	2025-07-14 00:00:00+00
10958	1	sleep_hrs	3.62	hours	fitbit_backfill	2025-07-15 00:00:00+00
10959	1	resting_hr	54.00	bpm	fitbit_backfill	2025-07-15 00:00:00+00
10960	1	steps	6690.00	count	fitbit_backfill	2025-07-15 00:00:00+00
10961	1	resting_hr	55.00	bpm	fitbit_backfill	2025-07-16 00:00:00+00
10962	1	steps	5238.00	count	fitbit_backfill	2025-07-16 00:00:00+00
10963	1	sleep_hrs	3.00	hours	fitbit_backfill	2025-07-17 00:00:00+00
10964	1	resting_hr	54.00	bpm	fitbit_backfill	2025-07-17 00:00:00+00
10965	1	steps	6323.00	count	fitbit_backfill	2025-07-17 00:00:00+00
10966	1	sleep_hrs	3.65	hours	fitbit_backfill	2025-07-18 00:00:00+00
10967	1	resting_hr	53.00	bpm	fitbit_backfill	2025-07-18 00:00:00+00
10968	1	steps	8083.00	count	fitbit_backfill	2025-07-18 00:00:00+00
10969	1	sleep_hrs	4.43	hours	fitbit_backfill	2025-07-19 00:00:00+00
10970	1	resting_hr	53.00	bpm	fitbit_backfill	2025-07-19 00:00:00+00
10971	1	steps	1199.00	count	fitbit_backfill	2025-07-19 00:00:00+00
10972	1	sleep_hrs	5.73	hours	fitbit_backfill	2025-07-20 00:00:00+00
10973	1	resting_hr	52.00	bpm	fitbit_backfill	2025-07-20 00:00:00+00
10974	1	steps	3489.00	count	fitbit_backfill	2025-07-20 00:00:00+00
10981	1	sleep_hrs	3.95	hours	fitbit_backfill	2025-07-23 00:00:00+00
10982	1	resting_hr	52.00	bpm	fitbit_backfill	2025-07-23 00:00:00+00
10983	1	steps	7676.00	count	fitbit_backfill	2025-07-23 00:00:00+00
10984	1	sleep_hrs	5.32	hours	fitbit_backfill	2025-07-24 00:00:00+00
10985	1	resting_hr	51.00	bpm	fitbit_backfill	2025-07-24 00:00:00+00
10986	1	steps	7337.00	count	fitbit_backfill	2025-07-24 00:00:00+00
10987	1	sleep_hrs	3.17	hours	fitbit_backfill	2025-07-25 00:00:00+00
10988	1	resting_hr	52.00	bpm	fitbit_backfill	2025-07-25 00:00:00+00
10989	1	steps	7184.00	count	fitbit_backfill	2025-07-25 00:00:00+00
10990	1	resting_hr	52.00	bpm	fitbit_backfill	2025-07-26 00:00:00+00
10991	1	steps	4249.00	count	fitbit_backfill	2025-07-26 00:00:00+00
10992	1	sleep_hrs	0.17	hours	fitbit_backfill	2025-07-27 00:00:00+00
10993	1	resting_hr	53.00	bpm	fitbit_backfill	2025-07-27 00:00:00+00
10994	1	steps	2539.00	count	fitbit_backfill	2025-07-27 00:00:00+00
10995	1	sleep_hrs	3.43	hours	fitbit_backfill	2025-07-28 00:00:00+00
10996	1	resting_hr	52.00	bpm	fitbit_backfill	2025-07-28 00:00:00+00
10997	1	steps	7514.00	count	fitbit_backfill	2025-07-28 00:00:00+00
10998	1	sleep_hrs	4.77	hours	fitbit_backfill	2025-07-29 00:00:00+00
10999	1	resting_hr	52.00	bpm	fitbit_backfill	2025-07-29 00:00:00+00
11000	1	steps	4841.00	count	fitbit_backfill	2025-07-29 00:00:00+00
11001	1	sleep_hrs	4.60	hours	fitbit_backfill	2025-07-30 00:00:00+00
11002	1	resting_hr	53.00	bpm	fitbit_backfill	2025-07-30 00:00:00+00
11003	1	steps	6134.00	count	fitbit_backfill	2025-07-30 00:00:00+00
11004	1	sleep_hrs	4.70	hours	fitbit_backfill	2025-07-31 00:00:00+00
11005	1	resting_hr	51.00	bpm	fitbit_backfill	2025-07-31 00:00:00+00
11006	1	steps	8948.00	count	fitbit_backfill	2025-07-31 00:00:00+00
11007	1	sleep_hrs	4.12	hours	fitbit_backfill	2025-08-01 00:00:00+00
11008	1	resting_hr	51.00	bpm	fitbit_backfill	2025-08-01 00:00:00+00
11009	1	steps	5287.00	count	fitbit_backfill	2025-08-01 00:00:00+00
11010	1	sleep_hrs	4.38	hours	fitbit_backfill	2025-08-02 00:00:00+00
11011	1	resting_hr	51.00	bpm	fitbit_backfill	2025-08-02 00:00:00+00
11012	1	steps	4516.00	count	fitbit_backfill	2025-08-02 00:00:00+00
11013	1	sleep_hrs	4.43	hours	fitbit_backfill	2025-08-03 00:00:00+00
11014	1	resting_hr	52.00	bpm	fitbit_backfill	2025-08-03 00:00:00+00
11015	1	steps	1467.00	count	fitbit_backfill	2025-08-03 00:00:00+00
11016	1	sleep_hrs	3.33	hours	fitbit_backfill	2025-08-04 00:00:00+00
11017	1	resting_hr	52.00	bpm	fitbit_backfill	2025-08-04 00:00:00+00
11018	1	steps	10999.00	count	fitbit_backfill	2025-08-04 00:00:00+00
11019	1	sleep_hrs	3.98	hours	fitbit_backfill	2025-08-05 00:00:00+00
11020	1	resting_hr	53.00	bpm	fitbit_backfill	2025-08-05 00:00:00+00
11021	1	steps	7385.00	count	fitbit_backfill	2025-08-05 00:00:00+00
11022	1	sleep_hrs	3.87	hours	fitbit_backfill	2025-08-06 00:00:00+00
11023	1	resting_hr	54.00	bpm	fitbit_backfill	2025-08-06 00:00:00+00
11024	1	steps	3629.00	count	fitbit_backfill	2025-08-06 00:00:00+00
11025	1	sleep_hrs	3.87	hours	fitbit_backfill	2025-08-07 00:00:00+00
11026	1	resting_hr	54.00	bpm	fitbit_backfill	2025-08-07 00:00:00+00
11027	1	steps	3087.00	count	fitbit_backfill	2025-08-07 00:00:00+00
11028	1	sleep_hrs	7.43	hours	fitbit_backfill	2025-08-08 00:00:00+00
11029	1	resting_hr	54.00	bpm	fitbit_backfill	2025-08-08 00:00:00+00
11030	1	steps	4739.00	count	fitbit_backfill	2025-08-08 00:00:00+00
11031	1	sleep_hrs	4.88	hours	fitbit_backfill	2025-08-09 00:00:00+00
11032	1	resting_hr	55.00	bpm	fitbit_backfill	2025-08-09 00:00:00+00
11033	1	steps	1012.00	count	fitbit_backfill	2025-08-09 00:00:00+00
11034	1	sleep_hrs	10.90	hours	fitbit_backfill	2025-08-10 00:00:00+00
11035	1	resting_hr	55.00	bpm	fitbit_backfill	2025-08-10 00:00:00+00
11036	1	steps	1294.00	count	fitbit_backfill	2025-08-10 00:00:00+00
11037	1	sleep_hrs	8.18	hours	fitbit_backfill	2025-08-11 00:00:00+00
11038	1	resting_hr	53.00	bpm	fitbit_backfill	2025-08-11 00:00:00+00
11039	1	steps	4639.00	count	fitbit_backfill	2025-08-11 00:00:00+00
11040	1	sleep_hrs	8.63	hours	fitbit_backfill	2025-08-12 00:00:00+00
11041	1	resting_hr	52.00	bpm	fitbit_backfill	2025-08-12 00:00:00+00
11042	1	steps	4410.00	count	fitbit_backfill	2025-08-12 00:00:00+00
11043	1	sleep_hrs	9.57	hours	fitbit_backfill	2025-08-13 00:00:00+00
11044	1	resting_hr	52.00	bpm	fitbit_backfill	2025-08-13 00:00:00+00
11045	1	steps	9860.00	count	fitbit_backfill	2025-08-13 00:00:00+00
11046	1	sleep_hrs	10.27	hours	fitbit_backfill	2025-08-14 00:00:00+00
11047	1	resting_hr	52.00	bpm	fitbit_backfill	2025-08-14 00:00:00+00
11048	1	steps	5306.00	count	fitbit_backfill	2025-08-14 00:00:00+00
11049	1	sleep_hrs	9.72	hours	fitbit_backfill	2025-08-15 00:00:00+00
11050	1	resting_hr	53.00	bpm	fitbit_backfill	2025-08-15 00:00:00+00
11051	1	steps	3286.00	count	fitbit_backfill	2025-08-15 00:00:00+00
11052	1	sleep_hrs	12.00	hours	fitbit_backfill	2025-08-16 00:00:00+00
11053	1	resting_hr	54.00	bpm	fitbit_backfill	2025-08-16 00:00:00+00
11054	1	steps	1968.00	count	fitbit_backfill	2025-08-16 00:00:00+00
11055	1	sleep_hrs	11.70	hours	fitbit_backfill	2025-08-17 00:00:00+00
11056	1	resting_hr	54.00	bpm	fitbit_backfill	2025-08-17 00:00:00+00
11057	1	steps	1546.00	count	fitbit_backfill	2025-08-17 00:00:00+00
11058	1	sleep_hrs	8.17	hours	fitbit_backfill	2025-08-18 00:00:00+00
11059	1	resting_hr	55.00	bpm	fitbit_backfill	2025-08-18 00:00:00+00
11060	1	steps	6325.00	count	fitbit_backfill	2025-08-18 00:00:00+00
11061	1	sleep_hrs	11.10	hours	fitbit_backfill	2025-08-19 00:00:00+00
11062	1	resting_hr	52.00	bpm	fitbit_backfill	2025-08-19 00:00:00+00
11063	1	steps	6958.00	count	fitbit_backfill	2025-08-19 00:00:00+00
11064	1	sleep_hrs	9.07	hours	fitbit_backfill	2025-08-20 00:00:00+00
11065	1	resting_hr	52.00	bpm	fitbit_backfill	2025-08-20 00:00:00+00
11066	1	steps	6287.00	count	fitbit_backfill	2025-08-20 00:00:00+00
11067	1	sleep_hrs	9.07	hours	fitbit_backfill	2025-08-21 00:00:00+00
11068	1	resting_hr	52.00	bpm	fitbit_backfill	2025-08-21 00:00:00+00
11069	1	steps	5179.00	count	fitbit_backfill	2025-08-21 00:00:00+00
11070	1	sleep_hrs	10.38	hours	fitbit_backfill	2025-08-22 00:00:00+00
11071	1	resting_hr	52.00	bpm	fitbit_backfill	2025-08-22 00:00:00+00
11072	1	steps	5718.00	count	fitbit_backfill	2025-08-22 00:00:00+00
11073	1	sleep_hrs	10.07	hours	fitbit_backfill	2025-08-23 00:00:00+00
11074	1	resting_hr	52.00	bpm	fitbit_backfill	2025-08-23 00:00:00+00
11075	1	steps	1573.00	count	fitbit_backfill	2025-08-23 00:00:00+00
11076	1	sleep_hrs	6.87	hours	fitbit_backfill	2025-08-24 00:00:00+00
11077	1	resting_hr	52.00	bpm	fitbit_backfill	2025-08-24 00:00:00+00
11078	1	steps	465.00	count	fitbit_backfill	2025-08-24 00:00:00+00
11079	1	sleep_hrs	9.88	hours	fitbit_backfill	2025-08-25 00:00:00+00
11080	1	resting_hr	53.00	bpm	fitbit_backfill	2025-08-25 00:00:00+00
11081	1	steps	1078.00	count	fitbit_backfill	2025-08-25 00:00:00+00
11082	1	sleep_hrs	6.83	hours	fitbit_backfill	2025-08-26 00:00:00+00
11083	1	resting_hr	52.00	bpm	fitbit_backfill	2025-08-26 00:00:00+00
11084	1	steps	6939.00	count	fitbit_backfill	2025-08-26 00:00:00+00
11085	1	sleep_hrs	7.07	hours	fitbit_backfill	2025-08-27 00:00:00+00
11086	1	resting_hr	52.00	bpm	fitbit_backfill	2025-08-27 00:00:00+00
11087	1	steps	4696.00	count	fitbit_backfill	2025-08-27 00:00:00+00
11088	1	sleep_hrs	10.15	hours	fitbit_backfill	2025-08-28 00:00:00+00
11089	1	resting_hr	51.00	bpm	fitbit_backfill	2025-08-28 00:00:00+00
11090	1	steps	14945.00	count	fitbit_backfill	2025-08-28 00:00:00+00
11091	1	sleep_hrs	11.52	hours	fitbit_backfill	2025-08-29 00:00:00+00
11092	1	resting_hr	51.00	bpm	fitbit_backfill	2025-08-29 00:00:00+00
11093	1	steps	5845.00	count	fitbit_backfill	2025-08-29 00:00:00+00
11094	1	sleep_hrs	8.70	hours	fitbit_backfill	2025-08-30 00:00:00+00
11095	1	resting_hr	52.00	bpm	fitbit_backfill	2025-08-30 00:00:00+00
11096	1	steps	846.00	count	fitbit_backfill	2025-08-30 00:00:00+00
11097	1	steps	486.00	count	fitbit_backfill	2025-08-31 00:00:00+00
11098	1	steps	9638.00	count	fitbit_backfill	2025-09-01 00:00:00+00
11099	1	sleep_hrs	8.62	hours	fitbit_backfill	2025-09-02 00:00:00+00
11100	1	resting_hr	52.00	bpm	fitbit_backfill	2025-09-02 00:00:00+00
11101	1	steps	7302.00	count	fitbit_backfill	2025-09-02 00:00:00+00
11102	1	sleep_hrs	8.37	hours	fitbit_backfill	2025-09-03 00:00:00+00
11103	1	resting_hr	53.00	bpm	fitbit_backfill	2025-09-03 00:00:00+00
11104	1	steps	3594.00	count	fitbit_backfill	2025-09-03 00:00:00+00
11105	1	sleep_hrs	7.00	hours	fitbit_backfill	2025-09-04 00:00:00+00
11106	1	resting_hr	53.00	bpm	fitbit_backfill	2025-09-04 00:00:00+00
11107	1	steps	6155.00	count	fitbit_backfill	2025-09-04 00:00:00+00
11108	1	sleep_hrs	8.00	hours	fitbit_backfill	2025-09-05 00:00:00+00
11109	1	resting_hr	51.00	bpm	fitbit_backfill	2025-09-05 00:00:00+00
11110	1	steps	2665.00	count	fitbit_backfill	2025-09-05 00:00:00+00
11111	1	sleep_hrs	7.73	hours	fitbit_backfill	2025-09-06 00:00:00+00
11112	1	resting_hr	50.00	bpm	fitbit_backfill	2025-09-06 00:00:00+00
11113	1	steps	1695.00	count	fitbit_backfill	2025-09-06 00:00:00+00
11114	1	sleep_hrs	7.53	hours	fitbit_backfill	2025-09-07 00:00:00+00
11115	1	resting_hr	50.00	bpm	fitbit_backfill	2025-09-07 00:00:00+00
11116	1	steps	2966.00	count	fitbit_backfill	2025-09-07 00:00:00+00
11117	1	resting_hr	51.00	bpm	fitbit_backfill	2025-09-08 00:00:00+00
11118	1	steps	6810.00	count	fitbit_backfill	2025-09-08 00:00:00+00
11119	1	sleep_hrs	7.35	hours	fitbit_backfill	2025-09-09 00:00:00+00
11120	1	resting_hr	50.00	bpm	fitbit_backfill	2025-09-09 00:00:00+00
11121	1	steps	6517.00	count	fitbit_backfill	2025-09-09 00:00:00+00
11122	1	sleep_hrs	7.40	hours	fitbit_backfill	2025-09-10 00:00:00+00
11123	1	resting_hr	50.00	bpm	fitbit_backfill	2025-09-10 00:00:00+00
11124	1	steps	6286.00	count	fitbit_backfill	2025-09-10 00:00:00+00
11125	1	sleep_hrs	6.08	hours	fitbit_backfill	2025-09-11 00:00:00+00
11126	1	resting_hr	52.00	bpm	fitbit_backfill	2025-09-11 00:00:00+00
11127	1	steps	5305.00	count	fitbit_backfill	2025-09-11 00:00:00+00
11128	1	sleep_hrs	7.68	hours	fitbit_backfill	2025-09-12 00:00:00+00
11129	1	resting_hr	52.00	bpm	fitbit_backfill	2025-09-12 00:00:00+00
11130	1	steps	3765.00	count	fitbit_backfill	2025-09-12 00:00:00+00
11131	1	steps	3142.00	count	fitbit_backfill	2025-09-13 00:00:00+00
11132	1	steps	908.00	count	fitbit_backfill	2025-09-14 00:00:00+00
11133	1	sleep_hrs	8.38	hours	fitbit_backfill	2025-09-15 00:00:00+00
11134	1	resting_hr	50.00	bpm	fitbit_backfill	2025-09-15 00:00:00+00
11135	1	steps	8292.00	count	fitbit_backfill	2025-09-15 00:00:00+00
11136	1	sleep_hrs	7.07	hours	fitbit_backfill	2025-09-16 00:00:00+00
11137	1	resting_hr	52.00	bpm	fitbit_backfill	2025-09-16 00:00:00+00
11138	1	steps	7067.00	count	fitbit_backfill	2025-09-16 00:00:00+00
11139	1	steps	6163.00	count	fitbit_backfill	2025-09-17 00:00:00+00
11140	1	sleep_hrs	3.58	hours	fitbit_backfill	2025-09-18 00:00:00+00
11141	1	steps	7270.00	count	fitbit_backfill	2025-09-18 00:00:00+00
11142	1	sleep_hrs	7.47	hours	fitbit_backfill	2025-09-19 00:00:00+00
11143	1	resting_hr	53.00	bpm	fitbit_backfill	2025-09-19 00:00:00+00
11144	1	steps	16458.00	count	fitbit_backfill	2025-09-19 00:00:00+00
11145	1	steps	4140.00	count	fitbit_backfill	2025-09-20 00:00:00+00
11146	1	steps	182.00	count	fitbit_backfill	2025-09-21 00:00:00+00
11147	1	steps	13520.00	count	fitbit_backfill	2025-09-22 00:00:00+00
11148	1	steps	16922.00	count	fitbit_backfill	2025-09-23 00:00:00+00
11149	1	sleep_hrs	8.17	hours	fitbit_backfill	2025-09-24 00:00:00+00
11150	1	resting_hr	56.00	bpm	fitbit_backfill	2025-09-24 00:00:00+00
11151	1	steps	19054.00	count	fitbit_backfill	2025-09-24 00:00:00+00
11152	1	sleep_hrs	12.12	hours	fitbit_backfill	2025-09-25 00:00:00+00
11153	1	resting_hr	55.00	bpm	fitbit_backfill	2025-09-25 00:00:00+00
11154	1	steps	2180.00	count	fitbit_backfill	2025-09-25 00:00:00+00
11155	1	sleep_hrs	6.82	hours	fitbit_backfill	2025-09-26 00:00:00+00
11156	1	resting_hr	54.00	bpm	fitbit_backfill	2025-09-26 00:00:00+00
11157	1	steps	5519.00	count	fitbit_backfill	2025-09-26 00:00:00+00
11158	1	steps	3163.00	count	fitbit_backfill	2025-09-27 00:00:00+00
11159	1	steps	445.00	count	fitbit_backfill	2025-09-28 00:00:00+00
11160	1	steps	5670.00	count	fitbit_backfill	2025-09-29 00:00:00+00
11161	1	steps	6054.00	count	fitbit_backfill	2025-09-30 00:00:00+00
11162	1	steps	5676.00	count	fitbit_backfill	2025-10-01 00:00:00+00
11163	1	resting_hr	55.00	bpm	fitbit_backfill	2025-10-02 00:00:00+00
11164	1	steps	8748.00	count	fitbit_backfill	2025-10-02 00:00:00+00
11165	1	sleep_hrs	9.12	hours	fitbit_backfill	2025-10-03 00:00:00+00
11166	1	resting_hr	56.00	bpm	fitbit_backfill	2025-10-03 00:00:00+00
11167	1	steps	5678.00	count	fitbit_backfill	2025-10-03 00:00:00+00
11168	1	resting_hr	57.00	bpm	fitbit_backfill	2025-10-04 00:00:00+00
11169	1	steps	1182.00	count	fitbit_backfill	2025-10-04 00:00:00+00
11170	1	sleep_hrs	9.47	hours	fitbit_backfill	2025-10-05 00:00:00+00
11171	1	resting_hr	55.00	bpm	fitbit_backfill	2025-10-05 00:00:00+00
11172	1	steps	919.00	count	fitbit_backfill	2025-10-05 00:00:00+00
11173	1	steps	5210.00	count	fitbit_backfill	2025-10-06 00:00:00+00
11174	1	steps	7165.00	count	fitbit_backfill	2025-10-07 00:00:00+00
11175	1	sleep_hrs	11.92	hours	fitbit_backfill	2025-10-08 00:00:00+00
11176	1	resting_hr	56.00	bpm	fitbit_backfill	2025-10-08 00:00:00+00
11177	1	steps	1228.00	count	fitbit_backfill	2025-10-08 00:00:00+00
11178	1	sleep_hrs	8.77	hours	fitbit_backfill	2025-10-09 00:00:00+00
11179	1	resting_hr	53.00	bpm	fitbit_backfill	2025-10-09 00:00:00+00
11180	1	steps	8008.00	count	fitbit_backfill	2025-10-09 00:00:00+00
11181	1	steps	4946.00	count	fitbit_backfill	2025-10-10 00:00:00+00
11182	1	steps	1816.00	count	fitbit_backfill	2025-10-11 00:00:00+00
11183	1	steps	551.00	count	fitbit_backfill	2025-10-12 00:00:00+00
11184	1	steps	4108.00	count	fitbit_backfill	2025-10-13 00:00:00+00
11185	1	steps	6815.00	count	fitbit_backfill	2025-10-14 00:00:00+00
11186	1	steps	3552.00	count	fitbit_backfill	2025-10-15 00:00:00+00
11187	1	steps	5641.00	count	fitbit_backfill	2025-10-16 00:00:00+00
11188	1	resting_hr	56.00	bpm	fitbit_backfill	2025-10-17 00:00:00+00
11189	1	steps	5738.00	count	fitbit_backfill	2025-10-17 00:00:00+00
11190	1	sleep_hrs	9.07	hours	fitbit_backfill	2025-10-18 00:00:00+00
11191	1	resting_hr	57.00	bpm	fitbit_backfill	2025-10-18 00:00:00+00
11192	1	steps	7411.00	count	fitbit_backfill	2025-10-18 00:00:00+00
11193	1	sleep_hrs	12.23	hours	fitbit_backfill	2025-10-19 00:00:00+00
11194	1	resting_hr	56.00	bpm	fitbit_backfill	2025-10-19 00:00:00+00
11195	1	steps	1957.00	count	fitbit_backfill	2025-10-19 00:00:00+00
11196	1	steps	8073.00	count	fitbit_backfill	2025-10-20 00:00:00+00
11197	1	resting_hr	57.00	bpm	fitbit_backfill	2025-10-21 00:00:00+00
11198	1	steps	2642.00	count	fitbit_backfill	2025-10-21 00:00:00+00
11199	1	sleep_hrs	9.82	hours	fitbit_backfill	2025-10-22 00:00:00+00
11200	1	resting_hr	57.00	bpm	fitbit_backfill	2025-10-22 00:00:00+00
11201	1	steps	2819.00	count	fitbit_backfill	2025-10-22 00:00:00+00
11202	1	sleep_hrs	11.87	hours	fitbit_backfill	2025-10-23 00:00:00+00
11203	1	resting_hr	59.00	bpm	fitbit_backfill	2025-10-23 00:00:00+00
11204	1	steps	4374.00	count	fitbit_backfill	2025-10-23 00:00:00+00
11205	1	steps	6230.00	count	fitbit_backfill	2025-10-24 00:00:00+00
11206	1	resting_hr	59.00	bpm	fitbit_backfill	2025-10-25 00:00:00+00
11207	1	steps	6867.00	count	fitbit_backfill	2025-10-25 00:00:00+00
11208	1	sleep_hrs	7.32	hours	fitbit_backfill	2025-10-26 00:00:00+00
11209	1	resting_hr	58.00	bpm	fitbit_backfill	2025-10-26 00:00:00+00
11210	1	steps	4608.00	count	fitbit_backfill	2025-10-26 00:00:00+00
11211	1	steps	13145.00	count	fitbit_backfill	2025-10-27 00:00:00+00
11212	1	resting_hr	58.00	bpm	fitbit_backfill	2025-10-28 00:00:00+00
11213	1	steps	1280.00	count	fitbit_backfill	2025-10-28 00:00:00+00
11214	1	sleep_hrs	12.03	hours	fitbit_backfill	2025-10-29 00:00:00+00
11215	1	resting_hr	56.00	bpm	fitbit_backfill	2025-10-29 00:00:00+00
11216	1	steps	5013.00	count	fitbit_backfill	2025-10-29 00:00:00+00
11217	1	sleep_hrs	9.45	hours	fitbit_backfill	2025-10-30 00:00:00+00
11218	1	resting_hr	54.00	bpm	fitbit_backfill	2025-10-30 00:00:00+00
11219	1	steps	8326.00	count	fitbit_backfill	2025-10-30 00:00:00+00
11220	1	sleep_hrs	8.93	hours	fitbit_backfill	2025-10-31 00:00:00+00
11221	1	resting_hr	56.00	bpm	fitbit_backfill	2025-10-31 00:00:00+00
11222	1	steps	7015.00	count	fitbit_backfill	2025-10-31 00:00:00+00
11223	1	sleep_hrs	9.75	hours	fitbit_backfill	2025-11-01 00:00:00+00
11224	1	steps	2062.00	count	fitbit_backfill	2025-11-01 00:00:00+00
11225	1	steps	2469.00	count	fitbit_backfill	2025-11-02 00:00:00+00
11226	1	steps	6717.00	count	fitbit_backfill	2025-11-03 00:00:00+00
11227	1	sleep_hrs	3.78	hours	fitbit_backfill	2025-11-04 00:00:00+00
11228	1	resting_hr	58.00	bpm	fitbit_backfill	2025-11-04 00:00:00+00
11229	1	steps	5314.00	count	fitbit_backfill	2025-11-04 00:00:00+00
11230	1	sleep_hrs	7.30	hours	fitbit_backfill	2025-11-05 00:00:00+00
11231	1	resting_hr	57.00	bpm	fitbit_backfill	2025-11-05 00:00:00+00
11232	1	steps	5745.00	count	fitbit_backfill	2025-11-05 00:00:00+00
11233	1	sleep_hrs	8.10	hours	fitbit_backfill	2025-11-06 00:00:00+00
11234	1	resting_hr	59.00	bpm	fitbit_backfill	2025-11-06 00:00:00+00
11235	1	steps	6747.00	count	fitbit_backfill	2025-11-06 00:00:00+00
11236	1	resting_hr	59.00	bpm	fitbit_backfill	2025-11-07 00:00:00+00
11237	1	steps	11757.00	count	fitbit_backfill	2025-11-07 00:00:00+00
11238	1	sleep_hrs	10.40	hours	fitbit_backfill	2025-11-08 00:00:00+00
11239	1	resting_hr	56.00	bpm	fitbit_backfill	2025-11-08 00:00:00+00
11240	1	steps	4340.00	count	fitbit_backfill	2025-11-08 00:00:00+00
11241	1	sleep_hrs	11.25	hours	fitbit_backfill	2025-11-09 00:00:00+00
11242	1	resting_hr	54.00	bpm	fitbit_backfill	2025-11-09 00:00:00+00
11243	1	steps	5965.00	count	fitbit_backfill	2025-11-09 00:00:00+00
11244	1	sleep_hrs	8.50	hours	fitbit_backfill	2025-11-10 00:00:00+00
11245	1	resting_hr	54.00	bpm	fitbit_backfill	2025-11-10 00:00:00+00
11246	1	steps	7799.00	count	fitbit_backfill	2025-11-10 00:00:00+00
11247	1	sleep_hrs	8.03	hours	fitbit_backfill	2025-11-11 00:00:00+00
11248	1	resting_hr	52.00	bpm	fitbit_backfill	2025-11-11 00:00:00+00
11249	1	steps	9093.00	count	fitbit_backfill	2025-11-11 00:00:00+00
11250	1	resting_hr	53.00	bpm	fitbit_backfill	2025-11-12 00:00:00+00
11251	1	steps	6803.00	count	fitbit_backfill	2025-11-12 00:00:00+00
11252	1	sleep_hrs	9.65	hours	fitbit_backfill	2025-11-13 00:00:00+00
11253	1	resting_hr	53.00	bpm	fitbit_backfill	2025-11-13 00:00:00+00
11254	1	steps	5609.00	count	fitbit_backfill	2025-11-13 00:00:00+00
11255	1	sleep_hrs	5.12	hours	fitbit_backfill	2025-11-14 00:00:00+00
11256	1	resting_hr	55.00	bpm	fitbit_backfill	2025-11-14 00:00:00+00
11257	1	steps	6492.00	count	fitbit_backfill	2025-11-14 00:00:00+00
11258	1	sleep_hrs	11.57	hours	fitbit_backfill	2025-11-15 00:00:00+00
11259	1	resting_hr	55.00	bpm	fitbit_backfill	2025-11-15 00:00:00+00
11260	1	steps	7206.00	count	fitbit_backfill	2025-11-15 00:00:00+00
11261	1	sleep_hrs	10.85	hours	fitbit_backfill	2025-11-16 00:00:00+00
11262	1	resting_hr	54.00	bpm	fitbit_backfill	2025-11-16 00:00:00+00
11263	1	steps	7517.00	count	fitbit_backfill	2025-11-16 00:00:00+00
11264	1	sleep_hrs	10.00	hours	fitbit_backfill	2025-11-17 00:00:00+00
11265	1	resting_hr	54.00	bpm	fitbit_backfill	2025-11-17 00:00:00+00
11266	1	steps	8405.00	count	fitbit_backfill	2025-11-17 00:00:00+00
11267	1	sleep_hrs	8.53	hours	fitbit_backfill	2025-11-18 00:00:00+00
11268	1	resting_hr	54.00	bpm	fitbit_backfill	2025-11-18 00:00:00+00
11269	1	steps	5554.00	count	fitbit_backfill	2025-11-18 00:00:00+00
11270	1	sleep_hrs	9.93	hours	fitbit_backfill	2025-11-19 00:00:00+00
11271	1	resting_hr	52.00	bpm	fitbit_backfill	2025-11-19 00:00:00+00
11272	1	steps	4540.00	count	fitbit_backfill	2025-11-19 00:00:00+00
11273	1	resting_hr	53.00	bpm	fitbit_backfill	2025-11-20 00:00:00+00
11274	1	steps	8707.00	count	fitbit_backfill	2025-11-20 00:00:00+00
11275	1	sleep_hrs	7.52	hours	fitbit_backfill	2025-11-21 00:00:00+00
11276	1	resting_hr	51.00	bpm	fitbit_backfill	2025-11-21 00:00:00+00
11277	1	steps	8091.00	count	fitbit_backfill	2025-11-21 00:00:00+00
11278	1	steps	7668.00	count	fitbit_backfill	2025-11-22 00:00:00+00
11279	1	steps	4520.00	count	fitbit_backfill	2025-11-23 00:00:00+00
11280	1	steps	11028.00	count	fitbit_backfill	2025-11-24 00:00:00+00
11281	1	steps	10201.00	count	fitbit_backfill	2025-11-25 00:00:00+00
11282	1	steps	10443.00	count	fitbit_backfill	2025-11-26 00:00:00+00
11283	1	steps	8300.00	count	fitbit_backfill	2025-11-27 00:00:00+00
11284	1	steps	11178.00	count	fitbit_backfill	2025-11-28 00:00:00+00
11285	1	steps	9613.00	count	fitbit_backfill	2025-11-29 00:00:00+00
11286	1	steps	13214.00	count	fitbit_backfill	2025-11-30 00:00:00+00
11287	1	steps	11404.00	count	fitbit_backfill	2025-12-01 00:00:00+00
11288	1	steps	10286.00	count	fitbit_backfill	2025-12-02 00:00:00+00
11289	1	steps	6732.00	count	fitbit_backfill	2025-12-03 00:00:00+00
11290	1	steps	7863.00	count	fitbit_backfill	2025-12-04 00:00:00+00
11291	1	steps	11423.00	count	fitbit_backfill	2025-12-05 00:00:00+00
11292	1	steps	272.00	count	fitbit_backfill	2025-12-06 00:00:00+00
11293	1	steps	11581.00	count	fitbit_backfill	2025-12-07 00:00:00+00
11294	1	steps	8255.00	count	fitbit_backfill	2025-12-08 00:00:00+00
11295	1	steps	9426.00	count	fitbit_backfill	2025-12-09 00:00:00+00
11296	1	steps	11360.00	count	fitbit_backfill	2025-12-10 00:00:00+00
11297	1	steps	7917.00	count	fitbit_backfill	2025-12-11 00:00:00+00
11298	1	steps	13380.00	count	fitbit_backfill	2025-12-12 00:00:00+00
11299	1	steps	6970.00	count	fitbit_backfill	2025-12-13 00:00:00+00
11300	1	steps	3308.00	count	fitbit_backfill	2025-12-14 00:00:00+00
11301	1	steps	10231.00	count	fitbit_backfill	2025-12-15 00:00:00+00
11302	1	steps	6981.00	count	fitbit_backfill	2025-12-16 00:00:00+00
11303	1	resting_hr	53.00	bpm	fitbit_backfill	2025-12-17 00:00:00+00
11304	1	steps	11702.00	count	fitbit_backfill	2025-12-17 00:00:00+00
11305	1	sleep_hrs	8.00	hours	fitbit_backfill	2025-12-18 00:00:00+00
11306	1	resting_hr	53.00	bpm	fitbit_backfill	2025-12-18 00:00:00+00
11307	1	steps	8806.00	count	fitbit_backfill	2025-12-18 00:00:00+00
11308	1	steps	7013.00	count	fitbit_backfill	2025-12-19 00:00:00+00
11309	1	resting_hr	55.00	bpm	fitbit_backfill	2025-12-20 00:00:00+00
11310	1	steps	5602.00	count	fitbit_backfill	2025-12-20 00:00:00+00
11311	1	sleep_hrs	9.92	hours	fitbit_backfill	2025-12-21 00:00:00+00
11312	1	resting_hr	56.00	bpm	fitbit_backfill	2025-12-21 00:00:00+00
11313	1	steps	5457.00	count	fitbit_backfill	2025-12-21 00:00:00+00
11314	1	sleep_hrs	9.22	hours	fitbit_backfill	2025-12-22 00:00:00+00
11315	1	resting_hr	55.00	bpm	fitbit_backfill	2025-12-22 00:00:00+00
11316	1	steps	14362.00	count	fitbit_backfill	2025-12-22 00:00:00+00
11317	1	sleep_hrs	7.18	hours	fitbit_backfill	2025-12-23 00:00:00+00
11318	1	resting_hr	54.00	bpm	fitbit_backfill	2025-12-23 00:00:00+00
11319	1	steps	16052.00	count	fitbit_backfill	2025-12-23 00:00:00+00
11320	1	steps	10634.00	count	fitbit_backfill	2025-12-24 00:00:00+00
11321	1	steps	1335.00	count	fitbit_backfill	2025-12-25 00:00:00+00
11322	1	steps	511.00	count	fitbit_backfill	2025-12-26 00:00:00+00
11323	1	steps	4269.00	count	fitbit_backfill	2025-12-27 00:00:00+00
11324	1	sleep_hrs	14.15	hours	fitbit_backfill	2025-12-28 00:00:00+00
11325	1	resting_hr	54.00	bpm	fitbit_backfill	2025-12-28 00:00:00+00
11326	1	steps	1589.00	count	fitbit_backfill	2025-12-28 00:00:00+00
11327	1	sleep_hrs	9.62	hours	fitbit_backfill	2025-12-29 00:00:00+00
11328	1	resting_hr	54.00	bpm	fitbit_backfill	2025-12-29 00:00:00+00
11329	1	steps	4353.00	count	fitbit_backfill	2025-12-29 00:00:00+00
11330	1	steps	4722.00	count	fitbit_backfill	2025-12-30 00:00:00+00
11331	1	steps	9160.00	count	fitbit_backfill	2025-12-31 00:00:00+00
11332	1	steps	1855.00	count	fitbit_backfill	2026-01-01 00:00:00+00
11333	1	resting_hr	55.00	bpm	fitbit_backfill	2026-01-02 00:00:00+00
11334	1	steps	11137.00	count	fitbit_backfill	2026-01-02 00:00:00+00
11335	1	sleep_hrs	9.27	hours	fitbit_backfill	2026-01-03 00:00:00+00
11336	1	resting_hr	56.00	bpm	fitbit_backfill	2026-01-03 00:00:00+00
11337	1	steps	6455.00	count	fitbit_backfill	2026-01-03 00:00:00+00
11338	1	sleep_hrs	8.67	hours	fitbit_backfill	2026-01-04 00:00:00+00
11339	1	steps	5200.00	count	fitbit_backfill	2026-01-04 00:00:00+00
11340	1	sleep_hrs	6.68	hours	fitbit_backfill	2026-01-05 00:00:00+00
11341	1	resting_hr	58.00	bpm	fitbit_backfill	2026-01-05 00:00:00+00
11342	1	steps	6243.00	count	fitbit_backfill	2026-01-05 00:00:00+00
11343	1	sleep_hrs	8.88	hours	fitbit_backfill	2026-01-06 00:00:00+00
11344	1	resting_hr	58.00	bpm	fitbit_backfill	2026-01-06 00:00:00+00
11345	1	steps	5735.00	count	fitbit_backfill	2026-01-06 00:00:00+00
11346	1	sleep_hrs	5.73	hours	fitbit_backfill	2026-01-07 00:00:00+00
11347	1	resting_hr	58.00	bpm	fitbit_backfill	2026-01-07 00:00:00+00
11348	1	steps	7602.00	count	fitbit_backfill	2026-01-07 00:00:00+00
11349	1	sleep_hrs	6.03	hours	fitbit_backfill	2026-01-08 00:00:00+00
11350	1	resting_hr	57.00	bpm	fitbit_backfill	2026-01-08 00:00:00+00
11351	1	steps	14384.00	count	fitbit_backfill	2026-01-08 00:00:00+00
11352	1	sleep_hrs	7.73	hours	fitbit_backfill	2026-01-09 00:00:00+00
11353	1	resting_hr	58.00	bpm	fitbit_backfill	2026-01-09 00:00:00+00
11354	1	steps	7213.00	count	fitbit_backfill	2026-01-09 00:00:00+00
11355	1	sleep_hrs	3.55	hours	fitbit_backfill	2026-01-10 00:00:00+00
11356	1	resting_hr	61.00	bpm	fitbit_backfill	2026-01-10 00:00:00+00
11357	1	steps	2110.00	count	fitbit_backfill	2026-01-10 00:00:00+00
11358	1	sleep_hrs	10.63	hours	fitbit_backfill	2026-01-11 00:00:00+00
11359	1	resting_hr	60.00	bpm	fitbit_backfill	2026-01-11 00:00:00+00
11360	1	steps	1243.00	count	fitbit_backfill	2026-01-11 00:00:00+00
11361	1	sleep_hrs	2.22	hours	fitbit_backfill	2026-01-12 00:00:00+00
11362	1	resting_hr	60.00	bpm	fitbit_backfill	2026-01-12 00:00:00+00
11363	1	steps	5293.00	count	fitbit_backfill	2026-01-12 00:00:00+00
11364	1	sleep_hrs	8.07	hours	fitbit_backfill	2026-01-13 00:00:00+00
11365	1	resting_hr	59.00	bpm	fitbit_backfill	2026-01-13 00:00:00+00
11366	1	steps	5164.00	count	fitbit_backfill	2026-01-13 00:00:00+00
11367	1	sleep_hrs	9.22	hours	fitbit_backfill	2026-01-14 00:00:00+00
11368	1	resting_hr	57.00	bpm	fitbit_backfill	2026-01-14 00:00:00+00
11369	1	steps	8151.00	count	fitbit_backfill	2026-01-14 00:00:00+00
11370	1	sleep_hrs	9.22	hours	fitbit_backfill	2026-01-15 00:00:00+00
11371	1	resting_hr	58.00	bpm	fitbit_backfill	2026-01-15 00:00:00+00
11372	1	steps	8346.00	count	fitbit_backfill	2026-01-15 00:00:00+00
11373	1	sleep_hrs	7.77	hours	fitbit_backfill	2026-01-16 00:00:00+00
11374	1	resting_hr	57.00	bpm	fitbit_backfill	2026-01-16 00:00:00+00
11375	1	steps	3234.00	count	fitbit_backfill	2026-01-16 00:00:00+00
11376	1	sleep_hrs	12.57	hours	fitbit_backfill	2026-01-17 00:00:00+00
11377	1	resting_hr	56.00	bpm	fitbit_backfill	2026-01-17 00:00:00+00
11378	1	steps	939.00	count	fitbit_backfill	2026-01-17 00:00:00+00
11379	1	sleep_hrs	10.03	hours	fitbit_backfill	2026-01-18 00:00:00+00
11380	1	resting_hr	56.00	bpm	fitbit_backfill	2026-01-18 00:00:00+00
11381	1	steps	1760.00	count	fitbit_backfill	2026-01-18 00:00:00+00
11382	1	sleep_hrs	7.05	hours	fitbit_backfill	2026-01-19 00:00:00+00
11383	1	resting_hr	56.00	bpm	fitbit_backfill	2026-01-19 00:00:00+00
11384	1	steps	2625.00	count	fitbit_backfill	2026-01-19 00:00:00+00
11385	1	resting_hr	57.00	bpm	fitbit_backfill	2026-01-20 00:00:00+00
11386	1	steps	5648.00	count	fitbit_backfill	2026-01-20 00:00:00+00
11387	1	sleep_hrs	8.53	hours	fitbit_backfill	2026-01-21 00:00:00+00
11388	1	resting_hr	57.00	bpm	fitbit_backfill	2026-01-21 00:00:00+00
11389	1	steps	1848.00	count	fitbit_backfill	2026-01-21 00:00:00+00
11390	1	sleep_hrs	7.82	hours	fitbit_backfill	2026-01-22 00:00:00+00
11391	1	resting_hr	56.00	bpm	fitbit_backfill	2026-01-22 00:00:00+00
11392	1	steps	2726.00	count	fitbit_backfill	2026-01-22 00:00:00+00
11393	1	sleep_hrs	7.67	hours	fitbit_backfill	2026-01-23 00:00:00+00
11394	1	resting_hr	56.00	bpm	fitbit_backfill	2026-01-23 00:00:00+00
11395	1	steps	1680.00	count	fitbit_backfill	2026-01-23 00:00:00+00
11396	1	sleep_hrs	12.98	hours	fitbit_backfill	2026-01-24 00:00:00+00
11397	1	resting_hr	56.00	bpm	fitbit_backfill	2026-01-24 00:00:00+00
11398	1	steps	730.00	count	fitbit_backfill	2026-01-24 00:00:00+00
11399	1	sleep_hrs	9.28	hours	fitbit_backfill	2026-01-25 00:00:00+00
11400	1	resting_hr	56.00	bpm	fitbit_backfill	2026-01-25 00:00:00+00
11401	1	steps	1603.00	count	fitbit_backfill	2026-01-25 00:00:00+00
11402	1	sleep_hrs	7.23	hours	fitbit_backfill	2026-01-26 00:00:00+00
11403	1	resting_hr	56.00	bpm	fitbit_backfill	2026-01-26 00:00:00+00
11404	1	steps	6433.00	count	fitbit_backfill	2026-01-26 00:00:00+00
11405	1	sleep_hrs	8.03	hours	fitbit_backfill	2026-01-27 00:00:00+00
11406	1	resting_hr	56.00	bpm	fitbit_backfill	2026-01-27 00:00:00+00
11407	1	steps	11276.00	count	fitbit_backfill	2026-01-27 00:00:00+00
11408	1	resting_hr	56.00	bpm	fitbit_backfill	2026-01-28 00:00:00+00
11409	1	steps	6582.00	count	fitbit_backfill	2026-01-28 00:00:00+00
11410	1	sleep_hrs	9.52	hours	fitbit_backfill	2026-01-29 00:00:00+00
11411	1	resting_hr	57.00	bpm	fitbit_backfill	2026-01-29 00:00:00+00
11412	1	steps	8346.00	count	fitbit_backfill	2026-01-29 00:00:00+00
11413	1	sleep_hrs	8.90	hours	fitbit_backfill	2026-01-30 00:00:00+00
11414	1	resting_hr	56.00	bpm	fitbit_backfill	2026-01-30 00:00:00+00
11415	1	steps	8651.00	count	fitbit_backfill	2026-01-30 00:00:00+00
11416	1	steps	2411.00	count	fitbit_backfill	2026-01-31 00:00:00+00
11417	1	sleep_hrs	0.85	hours	fitbit_backfill	2026-02-01 00:00:00+00
11418	1	resting_hr	56.00	bpm	fitbit_backfill	2026-02-01 00:00:00+00
11419	1	steps	4017.00	count	fitbit_backfill	2026-02-01 00:00:00+00
11420	1	sleep_hrs	7.75	hours	fitbit_backfill	2026-02-02 00:00:00+00
11421	1	resting_hr	56.00	bpm	fitbit_backfill	2026-02-02 00:00:00+00
11422	1	steps	3033.00	count	fitbit_backfill	2026-02-02 00:00:00+00
11423	1	sleep_hrs	9.77	hours	fitbit_backfill	2026-02-03 00:00:00+00
11424	1	resting_hr	56.00	bpm	fitbit_backfill	2026-02-03 00:00:00+00
11425	1	steps	4086.00	count	fitbit_backfill	2026-02-03 00:00:00+00
11426	1	sleep_hrs	9.20	hours	fitbit_backfill	2026-02-04 00:00:00+00
11427	1	resting_hr	56.00	bpm	fitbit_backfill	2026-02-04 00:00:00+00
11428	1	steps	3172.00	count	fitbit_backfill	2026-02-04 00:00:00+00
11429	1	sleep_hrs	6.65	hours	fitbit_backfill	2026-02-05 00:00:00+00
11430	1	resting_hr	56.00	bpm	fitbit_backfill	2026-02-05 00:00:00+00
11431	1	steps	3271.00	count	fitbit_backfill	2026-02-05 00:00:00+00
11432	1	sleep_hrs	6.23	hours	fitbit_backfill	2026-02-06 00:00:00+00
11433	1	resting_hr	57.00	bpm	fitbit_backfill	2026-02-06 00:00:00+00
11434	1	steps	4694.00	count	fitbit_backfill	2026-02-06 00:00:00+00
11435	1	resting_hr	57.00	bpm	fitbit_backfill	2026-02-07 00:00:00+00
11436	1	steps	4099.00	count	fitbit_backfill	2026-02-07 00:00:00+00
11437	1	sleep_hrs	10.10	hours	fitbit_backfill	2026-02-08 00:00:00+00
11438	1	resting_hr	55.00	bpm	fitbit_backfill	2026-02-08 00:00:00+00
11439	1	steps	5251.00	count	fitbit_backfill	2026-02-08 00:00:00+00
11440	1	sleep_hrs	7.28	hours	fitbit_backfill	2026-02-09 00:00:00+00
11441	1	resting_hr	57.00	bpm	fitbit_backfill	2026-02-09 00:00:00+00
11442	1	steps	3590.00	count	fitbit_backfill	2026-02-09 00:00:00+00
11443	1	sleep_hrs	9.82	hours	fitbit_backfill	2026-02-10 00:00:00+00
11444	1	resting_hr	58.00	bpm	fitbit_backfill	2026-02-10 00:00:00+00
11445	1	steps	1738.00	count	fitbit_backfill	2026-02-10 00:00:00+00
11446	1	steps	2952.00	count	fitbit_backfill	2026-02-11 00:00:00+00
11447	1	resting_hr	58.00	bpm	fitbit_backfill	2026-02-12 00:00:00+00
11448	1	steps	4346.00	count	fitbit_backfill	2026-02-12 00:00:00+00
11449	1	sleep_hrs	10.78	hours	fitbit_backfill	2026-02-13 00:00:00+00
11450	1	resting_hr	55.00	bpm	fitbit_backfill	2026-02-13 00:00:00+00
11451	1	steps	8616.00	count	fitbit_backfill	2026-02-13 00:00:00+00
11452	1	sleep_hrs	12.43	hours	fitbit_backfill	2026-02-14 00:00:00+00
11453	1	resting_hr	54.00	bpm	fitbit_backfill	2026-02-14 00:00:00+00
11454	1	steps	3831.00	count	fitbit_backfill	2026-02-14 00:00:00+00
11455	1	steps	318.00	count	fitbit_backfill	2026-02-15 00:00:00+00
11456	1	resting_hr	56.00	bpm	fitbit_backfill	2026-02-16 00:00:00+00
11457	1	steps	3943.00	count	fitbit_backfill	2026-02-16 00:00:00+00
11458	1	sleep_hrs	13.48	hours	fitbit_backfill	2026-02-17 00:00:00+00
11459	1	resting_hr	53.00	bpm	fitbit_backfill	2026-02-17 00:00:00+00
11460	1	steps	3661.00	count	fitbit_backfill	2026-02-17 00:00:00+00
11461	1	sleep_hrs	7.00	hours	fitbit_backfill	2026-02-18 00:00:00+00
11462	1	resting_hr	55.00	bpm	fitbit_backfill	2026-02-18 00:00:00+00
11463	1	steps	2047.00	count	fitbit_backfill	2026-02-18 00:00:00+00
11464	1	resting_hr	57.00	bpm	fitbit_backfill	2026-02-19 00:00:00+00
11465	1	steps	2543.00	count	fitbit_backfill	2026-02-19 00:00:00+00
11466	1	sleep_hrs	13.97	hours	fitbit_backfill	2026-02-20 00:00:00+00
11467	1	resting_hr	55.00	bpm	fitbit_backfill	2026-02-20 00:00:00+00
11468	1	steps	2305.00	count	fitbit_backfill	2026-02-20 00:00:00+00
11469	1	sleep_hrs	10.82	hours	fitbit_backfill	2026-02-21 00:00:00+00
11470	1	resting_hr	56.00	bpm	fitbit_backfill	2026-02-21 00:00:00+00
11471	1	steps	1707.00	count	fitbit_backfill	2026-02-21 00:00:00+00
11472	1	sleep_hrs	15.92	hours	fitbit_backfill	2026-02-22 00:00:00+00
11473	1	resting_hr	53.00	bpm	fitbit_backfill	2026-02-22 00:00:00+00
11474	1	steps	1562.00	count	fitbit_backfill	2026-02-22 00:00:00+00
11475	1	sleep_hrs	11.02	hours	fitbit_backfill	2026-02-23 00:00:00+00
11476	1	resting_hr	53.00	bpm	fitbit_backfill	2026-02-23 00:00:00+00
11477	1	steps	6215.00	count	fitbit_backfill	2026-02-23 00:00:00+00
11478	1	sleep_hrs	10.83	hours	fitbit_backfill	2026-02-24 00:00:00+00
11479	1	resting_hr	53.00	bpm	fitbit_backfill	2026-02-24 00:00:00+00
11480	1	steps	4664.00	count	fitbit_backfill	2026-02-24 00:00:00+00
11481	1	sleep_hrs	10.47	hours	fitbit_backfill	2026-02-25 00:00:00+00
11482	1	resting_hr	52.00	bpm	fitbit_backfill	2026-02-25 00:00:00+00
11483	1	steps	7938.00	count	fitbit_backfill	2026-02-25 00:00:00+00
11484	1	steps	7508.00	count	fitbit_backfill	2026-02-26 00:00:00+00
11485	1	steps	4645.00	count	fitbit_backfill	2026-02-27 00:00:00+00
11486	1	sleep_hrs	16.15	hours	fitbit_backfill	2026-02-28 00:00:00+00
11487	1	resting_hr	53.00	bpm	fitbit_backfill	2026-02-28 00:00:00+00
11488	1	steps	2994.00	count	fitbit_backfill	2026-02-28 00:00:00+00
11489	1	sleep_hrs	9.55	hours	fitbit_backfill	2026-03-01 00:00:00+00
11490	1	steps	361.00	count	fitbit_backfill	2026-03-01 00:00:00+00
11491	1	sleep_hrs	9.25	hours	fitbit_backfill	2026-03-02 00:00:00+00
11492	1	resting_hr	51.00	bpm	fitbit_backfill	2026-03-02 00:00:00+00
11493	1	steps	3250.00	count	fitbit_backfill	2026-03-02 00:00:00+00
11494	1	sleep_hrs	9.63	hours	fitbit_backfill	2026-03-03 00:00:00+00
11495	1	resting_hr	50.00	bpm	fitbit_backfill	2026-03-03 00:00:00+00
11496	1	steps	4110.00	count	fitbit_backfill	2026-03-03 00:00:00+00
11497	1	resting_hr	51.00	bpm	fitbit_backfill	2026-03-04 00:00:00+00
11498	1	steps	4687.00	count	fitbit_backfill	2026-03-04 00:00:00+00
11499	1	sleep_hrs	11.87	hours	fitbit_backfill	2026-03-05 00:00:00+00
11500	1	resting_hr	51.00	bpm	fitbit_backfill	2026-03-05 00:00:00+00
11501	1	steps	2971.00	count	fitbit_backfill	2026-03-05 00:00:00+00
11502	1	sleep_hrs	5.93	hours	fitbit_backfill	2026-03-06 00:00:00+00
11503	1	resting_hr	51.00	bpm	fitbit_backfill	2026-03-06 00:00:00+00
11504	1	steps	4792.00	count	fitbit_backfill	2026-03-06 00:00:00+00
11505	1	sleep_hrs	1.80	hours	fitbit_backfill	2026-03-07 00:00:00+00
11506	1	resting_hr	51.00	bpm	fitbit_backfill	2026-03-07 00:00:00+00
11507	1	steps	3245.00	count	fitbit_backfill	2026-03-07 00:00:00+00
11508	1	sleep_hrs	11.72	hours	fitbit_backfill	2026-03-08 00:00:00+00
11509	1	resting_hr	51.00	bpm	fitbit_backfill	2026-03-08 00:00:00+00
11510	1	steps	3204.00	count	fitbit_backfill	2026-03-08 00:00:00+00
11511	1	sleep_hrs	8.42	hours	fitbit_backfill	2026-03-09 00:00:00+00
11512	1	resting_hr	50.00	bpm	fitbit_backfill	2026-03-09 00:00:00+00
11513	1	steps	3260.00	count	fitbit_backfill	2026-03-09 00:00:00+00
11514	1	sleep_hrs	8.67	hours	fitbit_backfill	2026-03-10 00:00:00+00
11515	1	resting_hr	51.00	bpm	fitbit_backfill	2026-03-10 00:00:00+00
11516	1	steps	8285.00	count	fitbit_backfill	2026-03-10 00:00:00+00
11517	1	sleep_hrs	8.02	hours	fitbit_backfill	2026-03-11 00:00:00+00
11518	1	resting_hr	52.00	bpm	fitbit_backfill	2026-03-11 00:00:00+00
11519	1	steps	5673.00	count	fitbit_backfill	2026-03-11 00:00:00+00
11520	1	resting_hr	53.00	bpm	fitbit_backfill	2026-03-12 00:00:00+00
11521	1	steps	6328.00	count	fitbit_backfill	2026-03-12 00:00:00+00
11522	1	sleep_hrs	10.53	hours	fitbit_backfill	2026-03-13 00:00:00+00
11523	1	resting_hr	53.00	bpm	fitbit_backfill	2026-03-13 00:00:00+00
11524	1	steps	3112.00	count	fitbit_backfill	2026-03-13 00:00:00+00
11525	1	resting_hr	54.00	bpm	fitbit_backfill	2026-03-14 00:00:00+00
11526	1	steps	2251.00	count	fitbit_backfill	2026-03-14 00:00:00+00
11527	1	sleep_hrs	9.00	hours	fitbit_backfill	2026-03-15 00:00:00+00
11528	1	resting_hr	53.00	bpm	fitbit_backfill	2026-03-15 00:00:00+00
11529	1	steps	4039.00	count	fitbit_backfill	2026-03-15 00:00:00+00
11530	1	sleep_hrs	5.50	hours	fitbit_backfill	2026-03-16 00:00:00+00
11531	1	resting_hr	52.00	bpm	fitbit_backfill	2026-03-16 00:00:00+00
11532	1	steps	6175.00	count	fitbit_backfill	2026-03-16 00:00:00+00
11533	1	resting_hr	53.00	bpm	fitbit_backfill	2026-03-17 00:00:00+00
11534	1	steps	9583.00	count	fitbit_backfill	2026-03-17 00:00:00+00
11535	1	sleep_hrs	7.50	hours	fitbit_backfill	2026-03-18 00:00:00+00
11536	1	resting_hr	52.00	bpm	fitbit_backfill	2026-03-18 00:00:00+00
11537	1	steps	9062.00	count	fitbit_backfill	2026-03-18 00:00:00+00
11538	1	steps	4676.00	count	fitbit_backfill	2026-03-19 00:00:00+00
11539	1	steps	5339.00	count	fitbit_backfill	2026-03-20 00:00:00+00
11540	1	steps	2101.00	count	fitbit_backfill	2026-03-21 00:00:00+00
11541	1	steps	1692.00	count	fitbit_backfill	2026-03-22 00:00:00+00
11542	1	resting_hr	52.00	bpm	fitbit_backfill	2026-03-23 00:00:00+00
11543	1	steps	3200.00	count	fitbit_backfill	2026-03-23 00:00:00+00
11544	1	sleep_hrs	9.50	hours	fitbit_backfill	2026-03-24 00:00:00+00
11545	1	resting_hr	50.00	bpm	fitbit_backfill	2026-03-24 00:00:00+00
11546	1	steps	3549.00	count	fitbit_backfill	2026-03-24 00:00:00+00
11547	1	sleep_hrs	9.63	hours	fitbit_backfill	2026-03-25 00:00:00+00
11548	1	resting_hr	48.00	bpm	fitbit_backfill	2026-03-25 00:00:00+00
11549	1	steps	2337.00	count	fitbit_backfill	2026-03-25 00:00:00+00
11550	1	steps	3794.00	count	fitbit_backfill	2026-03-26 00:00:00+00
11551	1	resting_hr	50.00	bpm	fitbit_backfill	2026-03-27 00:00:00+00
11552	1	steps	5267.00	count	fitbit_backfill	2026-03-27 00:00:00+00
11553	1	sleep_hrs	12.27	hours	fitbit_backfill	2026-03-28 00:00:00+00
11554	1	resting_hr	52.00	bpm	fitbit_backfill	2026-03-28 00:00:00+00
11555	1	steps	2559.00	count	fitbit_backfill	2026-03-28 00:00:00+00
11556	1	steps	627.00	count	fitbit_backfill	2026-03-29 00:00:00+00
11557	1	steps	3925.00	count	fitbit_backfill	2026-03-30 00:00:00+00
11558	1	steps	6650.00	count	fitbit_backfill	2026-03-31 00:00:00+00
11559	1	steps	3383.00	count	fitbit_backfill	2026-04-01 00:00:00+00
11560	1	steps	7113.00	count	fitbit_backfill	2026-04-02 00:00:00+00
11561	1	steps	1740.00	count	fitbit_backfill	2026-04-03 00:00:00+00
11562	1	steps	5667.00	steps	fitbit-auto	2026-05-04 18:14:02.730484+00
11563	1	steps	0.00	steps	fitbit-auto	2026-05-05 03:00:03.439358+00
11564	1	steps	0.00	steps	fitbit-auto	2026-05-06 03:00:01.18841+00
11565	1	steps	0.00	steps	fitbit-auto	2026-05-07 03:00:02.601693+00
11566	1	steps	0.00	steps	fitbit-auto	2026-05-08 03:00:01.19591+00
11567	1	steps	7.00	steps	fitbit-auto	2026-05-09 03:00:02.072851+00
11568	1	steps	0.00	steps	fitbit-auto	2026-05-10 03:00:01.025709+00
11569	1	steps	35.00	steps	fitbit-auto	2026-05-11 03:00:01.743892+00
11570	1	steps	0.00	steps	fitbit-auto	2026-05-12 03:00:01.509526+00
11571	1	steps	10.00	steps	fitbit-auto	2026-05-13 03:00:01.110893+00
11572	1	steps	0.00	steps	fitbit-auto	2026-05-14 03:00:01.27913+00
11573	1	steps	0.00	steps	fitbit-auto	2026-05-15 03:00:05.972185+00
11574	1	steps	0.00	steps	fitbit-auto	2026-05-16 03:00:01.134647+00
11575	1	steps	0.00	steps	fitbit-auto	2026-05-18 03:00:01.223367+00
11576	1	steps	0.00	steps	fitbit-auto	2026-05-19 03:00:01.818352+00
11577	1	steps	0.00	steps	fitbit-auto	2026-05-20 03:00:02.466727+00
11578	1	steps	0.00	steps	fitbit-auto	2026-05-21 03:00:01.239909+00
11579	1	steps	0.00	steps	fitbit-auto	2026-05-22 03:00:01.262575+00
11580	1	steps	0.00	steps	fitbit-auto	2026-05-23 03:00:01.131419+00
11581	1	steps	0.00	steps	fitbit-auto	2026-05-24 03:00:00.883454+00
\.


--
-- Data for Name: oauth_tokens; Type: TABLE DATA; Schema: health; Owner: -
--

COPY health.oauth_tokens (id, user_id, provider, access_token, refresh_token, expires_at, scope, updated_at) FROM stdin;
1	1	fitbit	eyJhbGciOiJIUzI1NiJ9.eyJhdWQiOiIyM1FRS0wiLCJzdWIiOiJDM0JSVlYiLCJpc3MiOiJGaXRiaXQiLCJ0eXAiOiJhY2Nlc3NfdG9rZW4iLCJzY29wZXMiOiJ3aHIgd3BybyB3c2xlIHdhY3QiLCJleHAiOjE3Nzk2MjA0MDAsImlhdCI6MTc3OTU5MTYwMH0.I64Ucg-wJ7JwoLrNv4pquOWMHGBdTZ8C2EA6-HNc-50	4c6d080ac9f56b39a06422ad5ffb20b8409116a31541e8e961cd0f11cfddc95a	2026-05-24 11:00:00.380891+00	heartrate activity profile sleep	2026-05-24 03:00:00.01362+00
\.


--
-- Data for Name: progress_photos; Type: TABLE DATA; Schema: health; Owner: -
--

COPY health.progress_photos (id, user_id, date, filepath, weight_kg, notes, created_at) FROM stdin;
\.


--
-- Data for Name: recipe_ingredients; Type: TABLE DATA; Schema: health; Owner: -
--

COPY health.recipe_ingredients (id, recipe_id, ingredient_id, quantity_g) FROM stdin;
1	1	1	80.00
2	2	3	200.00
3	2	4	100.00
4	2	5	150.00
5	2	9	15.00
6	3	7	80.00
7	3	8	30.00
8	4	6	150.00
9	4	10	100.00
10	5	11	200.00
11	5	12	100.00
12	5	13	150.00
13	5	17	15.00
14	6	15	80.00
15	6	16	30.00
16	7	14	150.00
17	7	18	100.00
\.


--
-- Data for Name: recipes; Type: TABLE DATA; Schema: health; Owner: -
--

COPY health.recipes (id, user_id, name, notes, created_at) FROM stdin;
1	1	Morning oats	\N	2026-05-03 13:50:00.144748+00
2	1	Classic Chicken & Rice	Standard bodybuilding meal.	2026-05-03 20:06:53.181139+00
3	1	Protein Oatmeal	Breakfast of champions.	2026-05-03 20:06:53.181139+00
4	1	Avocado & Eggs	Healthy fats and protein.	2026-05-03 20:06:53.181139+00
5	1	Classic Chicken & Rice	Standard bodybuilding meal.	2026-05-03 20:13:22.973771+00
6	1	Protein Oatmeal	Breakfast of champions.	2026-05-03 20:13:22.973771+00
7	1	Avocado & Eggs	Healthy fats and protein.	2026-05-03 20:13:22.973771+00
8	1	preworkout shake		2026-05-03 20:26:49.074846+00
\.


--
-- Data for Name: routine_logs; Type: TABLE DATA; Schema: health; Owner: -
--

COPY health.routine_logs (id, routine_id, completed_at, notes) FROM stdin;
\.


--
-- Data for Name: routines; Type: TABLE DATA; Schema: health; Owner: -
--

COPY health.routines (id, user_id, title, category, frequency, interval_days, days_of_week, notes, active, created_at) FROM stdin;
1	1	Brush & Floss Teeth	hygiene	daily	1	\N	Morning and evening oral hygiene.	t	2026-05-24 11:16:50.776097+00
2	1	Make the Bed	chore	daily	1	\N	Keep the bedroom neat.	t	2026-05-24 11:16:50.776097+00
3	1	Take Daily Multivitamin & Vitamin D	health	daily	1	\N	Support baseline micronutrient health.	t	2026-05-24 11:16:50.776097+00
4	1	Vacuum Apartment	chore	weekly	7	\N	Vacuum floors and dust surfaces.	t	2026-05-24 11:16:50.776097+00
5	1	Perform Full-Body Stretch / Mobility	habit	days_of_week	1	{0,2,4}	Mon/Wed/Fri stretching routine.	t	2026-05-24 11:16:50.776097+00
6	1	Water Plants	chore	custom	3	\N	Water indoor plants every 3 days.	t	2026-05-24 11:16:50.776097+00
7	1	Clean Kitchen Countertops & Wash Dishes	chore	daily	1	\N	Maintain clean kitchen space daily.	t	2026-05-24 11:16:50.776097+00
\.


--
-- Data for Name: template_exercises; Type: TABLE DATA; Schema: health; Owner: -
--

COPY health.template_exercises (id, template_id, exercise_id, order_index, target_sets, target_reps, target_weight) FROM stdin;
1	1	3	0	4	8-10	\N
2	1	6	1	3	10-12	\N
3	2	4	0	3	5-8	\N
4	2	5	1	4	Failure	\N
5	2	7	2	3	12-15	\N
6	3	2	0	4	8-10	\N
7	4	11	0	4	8-10	\N
8	4	14	1	3	10-12	\N
9	5	12	0	3	5-8	\N
10	5	13	1	4	Failure	\N
11	5	15	2	3	12-15	\N
12	6	10	0	4	8-10	\N
\.


--
-- Data for Name: user_targets; Type: TABLE DATA; Schema: health; Owner: -
--

COPY health.user_targets (id, user_id, kcal, protein_g, carbs_g, fat_g, water_ml, effective_from, created_at) FROM stdin;
1	1	3500	150.00	350.00	80.00	2500	2026-05-03	2026-05-03 15:34:44.907747+00
\.


--
-- Data for Name: workout_logs; Type: TABLE DATA; Schema: health; Owner: -
--

COPY health.workout_logs (id, user_id, template_id, name, started_at, finished_at, notes) FROM stdin;
1	1	\N	Push Day	2026-05-03 13:52:02.76534+00	2026-05-03 13:52:02.796657+00	\N
2	1	\N	Ad-hoc Session	2026-05-03 20:18:04.81419+00	\N	\N
\.


--
-- Data for Name: workout_plan_slots; Type: TABLE DATA; Schema: health; Owner: -
--

COPY health.workout_plan_slots (id, user_id, week_start, day_of_week, template_id, label, created_at) FROM stdin;
\.


--
-- Data for Name: workout_sets; Type: TABLE DATA; Schema: health; Owner: -
--

COPY health.workout_sets (id, log_id, exercise_id, set_number, weight, reps, rir, logged_at) FROM stdin;
1	1	1	1	80.00	8	2	2026-05-03 13:52:02.775563+00
\.


--
-- Data for Name: workout_templates; Type: TABLE DATA; Schema: health; Owner: -
--

COPY health.workout_templates (id, user_id, name, notes, created_at) FROM stdin;
1	1	Push Day	Chest, Shoulders, Triceps	2026-05-03 20:06:53.181139+00
2	1	Pull Day	Back, Biceps	2026-05-03 20:06:53.181139+00
3	1	Leg Day	Quads, Hamstrings, Calves	2026-05-03 20:06:53.181139+00
4	1	Push Day	Chest, Shoulders, Triceps	2026-05-03 20:13:22.973771+00
5	1	Pull Day	Back, Biceps	2026-05-03 20:13:22.973771+00
6	1	Leg Day	Quads, Hamstrings, Calves	2026-05-03 20:13:22.973771+00
\.


--
-- Data for Name: workouts; Type: TABLE DATA; Schema: health; Owner: -
--

COPY health.workouts (id, user_id, date, workout_type, duration_mins, distance_km, calories, heart_rate_avg, notes, source, created_at) FROM stdin;
1	1	2024-01-07	Outdoor Walk	1327	1.79	\N	102	\N	apple_health	2024-01-07 18:54:51+00
2	1	2024-01-06	Outdoor Cycling	367	1.65	\N	139	\N	apple_health	2024-01-06 09:12:33+00
3	1	2024-01-05	Outdoor Cycling	727	4.02	\N	108	\N	apple_health	2024-01-05 09:07:05+00
4	1	2024-01-02	Outdoor Walk	972	1.41	\N	72	\N	apple_health	2024-01-02 14:47:58+00
5	1	2023-12-30	Outdoor Walk	789	1.35	\N	116	\N	apple_health	2023-12-30 14:43:39+00
6	1	2023-12-29	Outdoor Walk	798	1.30	\N	114	\N	apple_health	2023-12-29 05:45:51+00
7	1	2023-12-28	Outdoor Walk	787	0.90	\N	106	\N	apple_health	2023-12-28 19:57:59+00
8	1	2023-12-27	Outdoor Walk	791	0.88	\N	106	\N	apple_health	2023-12-27 19:34:48+00
9	1	2023-12-27	Outdoor Cycling	368	1.08	\N	119	\N	apple_health	2023-12-27 18:28:55+00
10	1	2023-12-27	Indoor Cycling	521	\N	\N	137	\N	apple_health	2023-12-27 17:56:20+00
11	1	2023-12-27	Functional Strength Training	3705	\N	\N	129	\N	apple_health	2023-12-27 16:52:39+00
12	1	2023-12-27	Indoor Run	527	0.80	\N	170	\N	apple_health	2023-12-27 16:35:48+00
13	1	2023-12-26	Outdoor Walk	1519	1.85	\N	107	\N	apple_health	2023-12-26 15:07:09+00
14	1	2023-12-26	Outdoor Cycling	2546	14.06	\N	149	\N	apple_health	2023-12-26 10:29:29+00
15	1	2023-12-25	Outdoor Cycling	5056	30.84	\N	141	\N	apple_health	2023-12-25 06:57:20+00
16	1	2023-12-22	Outdoor Cycling	915	6.11	\N	95	\N	apple_health	2023-12-22 05:49:46+00
17	1	2023-12-21	Outdoor Walk	974	1.39	\N	81	\N	apple_health	2023-12-21 14:53:57+00
18	1	2023-12-18	Outdoor Cycling	536	1.31	\N	121	\N	apple_health	2023-12-18 15:05:53+00
19	1	2023-12-18	Indoor Run	3639	2.52	\N	108	\N	apple_health	2023-12-18 12:37:00+00
20	1	2023-12-11	Outdoor Walk	1413	1.40	\N	110	\N	apple_health	2023-12-11 18:15:43+00
21	1	2023-12-08	Outdoor Walk	609	0.91	\N	124	\N	apple_health	2023-12-08 13:44:21+00
22	1	2023-12-07	Outdoor Walk	611	0.92	\N	113	\N	apple_health	2023-12-07 23:20:43+00
23	1	2023-12-04	Outdoor Cycling	1315	7.30	\N	119	\N	apple_health	2023-12-04 02:24:47+00
24	1	2023-10-22	Outdoor Walk	1594	1.02	\N	80	\N	apple_health	2023-10-22 20:29:02+00
25	1	2023-10-18	Outdoor Cycling	369	1.95	\N	126	\N	apple_health	2023-10-18 06:46:04+00
26	1	2023-10-16	Outdoor Cycling	656	0.87	\N	98	\N	apple_health	2023-10-16 05:17:01+00
27	1	2023-10-12	Outdoor Cycling	549	1.31	\N	127	\N	apple_health	2023-10-12 09:40:43+00
28	1	2023-10-09	Outdoor Walk	7268	7.17	\N	120	\N	apple_health	2023-10-09 17:43:16+00
29	1	2023-10-03	Run	3600	10.00	\N	58	\N	apple_health	2023-10-03 04:18:00+00
30	1	2023-09-25	Outdoor Cycling	548	0.97	\N	102	\N	apple_health	2023-09-25 20:47:10+00
31	1	2023-09-23	Outdoor Walk	972	0.85	\N	83	\N	apple_health	2023-09-23 19:01:48+00
32	1	2023-09-21	Outdoor Cycling	1074	2.09	\N	112	\N	apple_health	2023-09-21 18:44:09+00
33	1	2023-09-20	Outdoor Cycling	1078	4.01	\N	129	\N	apple_health	2023-09-20 12:53:17+00
34	1	2023-09-18	Outdoor Cycling	1983	6.78	\N	131	\N	apple_health	2023-09-18 17:13:05+00
35	1	2023-09-13	Outdoor Cycling	188	0.86	\N	116	\N	apple_health	2023-09-13 21:29:13+00
36	1	2023-09-12	Outdoor Cycling	215	0.83	\N	94	\N	apple_health	2023-09-12 04:44:09+00
37	1	2023-09-11	Outdoor Cycling	422	1.46	\N	128	\N	apple_health	2023-09-11 04:44:31+00
38	1	2023-09-08	Outdoor Cycling	500	1.34	\N	136	\N	apple_health	2023-09-08 10:17:29+00
39	1	2023-09-07	Outdoor Cycling	417	1.40	\N	107	\N	apple_health	2023-09-07 21:01:39+00
40	1	2023-09-06	Outdoor Cycling	9386	8.14	\N	101	\N	apple_health	2023-09-06 09:47:47+00
41	1	2023-09-04	Outdoor Cycling	192	0.80	\N	134	\N	apple_health	2023-09-04 14:02:26+00
42	1	2023-09-02	Outdoor Cycling	729	2.39	\N	89	\N	apple_health	2023-09-02 17:14:00+00
43	1	2023-08-31	Outdoor Cycling	604	2.15	\N	114	\N	apple_health	2023-08-31 13:07:54+00
44	1	2023-08-30	Outdoor Cycling	368	1.23	\N	112	\N	apple_health	2023-08-30 21:05:45+00
45	1	2023-08-29	Outdoor Cycling	326	0.86	\N	119	\N	apple_health	2023-08-29 15:36:41+00
46	1	2023-08-25	Outdoor Cycling	439	1.56	\N	123	\N	apple_health	2023-08-25 04:54:03+00
47	1	2023-08-24	Outdoor Cycling	369	0.87	\N	91	\N	apple_health	2023-08-24 21:13:44+00
48	1	2023-08-23	Outdoor Cycling	244	1.22	\N	112	\N	apple_health	2023-08-23 08:37:37+00
49	1	2023-08-21	Outdoor Cycling	528	0.00	\N	121	\N	apple_health	2023-08-21 13:24:28+00
50	1	2023-08-17	Outdoor Cycling	754	0.00	\N	91	\N	apple_health	2023-08-17 21:12:01+00
51	1	2023-08-16	Outdoor Cycling	800	\N	\N	98	\N	apple_health	2023-08-16 21:14:06+00
52	1	2023-08-10	Outdoor Cycling	420	1.12	\N	116	\N	apple_health	2023-08-10 05:21:04+00
53	1	2023-08-09	Outdoor Cycling	499	1.30	\N	124	\N	apple_health	2023-08-09 21:39:56+00
54	1	2023-08-08	Outdoor Cycling	238	1.17	\N	142	\N	apple_health	2023-08-08 20:53:09+00
55	1	2023-08-02	Outdoor Cycling	1380	4.31	\N	127	\N	apple_health	2023-08-02 13:52:57+00
56	1	2023-07-28	Outdoor Cycling	371	1.33	\N	151	\N	apple_health	2023-07-28 12:48:51+00
57	1	2023-07-19	Indoor Walk	5378	2.26	\N	91	\N	apple_health	2023-07-19 05:17:16+00
58	1	2023-07-18	Outdoor Walk	1614	1.99	\N	114	\N	apple_health	2023-07-18 22:30:24+00
59	1	2023-06-29	Outdoor Cycling	385	1.24	\N	105	\N	apple_health	2023-06-29 05:29:36+00
60	1	2023-06-28	Outdoor Cycling	1185	1.30	\N	110	\N	apple_health	2023-06-28 20:58:05+00
61	1	2023-06-27	Outdoor Cycling	368	1.61	\N	126	\N	apple_health	2023-06-27 20:52:12+00
62	1	2023-06-26	Outdoor Cycling	252	1.16	\N	116	\N	apple_health	2023-06-26 20:51:16+00
63	1	2023-06-22	Outdoor Cycling	297	1.85	\N	133	\N	apple_health	2023-06-22 14:57:30+00
64	1	2023-06-21	Outdoor Cycling	368	0.52	\N	103	\N	apple_health	2023-06-21 16:33:18+00
65	1	2023-06-20	Outdoor Cycling	909	3.96	\N	133	\N	apple_health	2023-06-20 14:07:03+00
66	1	2023-06-17	Outdoor Cycling	437	1.04	\N	122	\N	apple_health	2023-06-17 18:06:14+00
67	1	2023-06-16	Outdoor Cycling	816	1.62	\N	89	\N	apple_health	2023-06-16 21:04:20+00
68	1	2023-06-13	Outdoor Cycling	192	1.07	\N	142	\N	apple_health	2023-06-13 12:47:03+00
69	1	2023-06-12	Outdoor Cycling	368	1.21	\N	102	\N	apple_health	2023-06-12 21:13:12+00
70	1	2023-06-10	Outdoor Cycling	410	\N	\N	142	\N	apple_health	2023-06-10 05:03:23+00
71	1	2023-06-09	Outdoor Cycling	266	1.21	\N	132	\N	apple_health	2023-06-09 20:52:54+00
72	1	2023-06-08	Outdoor Cycling	502	1.65	\N	117	\N	apple_health	2023-06-08 20:44:41+00
73	1	2023-06-07	Outdoor Cycling	282	1.46	\N	117	\N	apple_health	2023-06-07 20:48:19+00
74	1	2023-06-06	Outdoor Cycling	378	0.00	\N	148	\N	apple_health	2023-06-06 20:47:28+00
75	1	2023-06-05	Outdoor Cycling	338	1.29	\N	101	\N	apple_health	2023-06-05 20:50:26+00
76	1	2023-04-05	Outdoor Walk	852	1.26	\N	129	\N	apple_health	2023-04-05 20:27:26+00
77	1	2023-03-29	Outdoor Walk	609	0.99	\N	117	\N	apple_health	2023-03-29 20:36:38+00
78	1	2023-03-28	Outdoor Walk	845	1.47	\N	124	\N	apple_health	2023-03-28 10:34:49+00
79	1	2023-03-22	Outdoor Walk	1083	1.51	\N	114	\N	apple_health	2023-03-22 21:35:26+00
80	1	2023-03-21	Outdoor Walk	968	1.29	\N	102	\N	apple_health	2023-03-21 21:40:01+00
81	1	2023-03-20	Outdoor Walk	1087	1.35	\N	111	\N	apple_health	2023-03-20 21:38:32+00
82	1	2023-03-12	Outdoor Walk	2063	2.02	\N	107	\N	apple_health	2023-03-12 17:23:36+00
83	1	2023-03-10	Outdoor Walk	739	1.28	\N	130	\N	apple_health	2023-03-10 17:42:48+00
84	1	2023-03-09	Outdoor Walk	660	1.19	\N	126	\N	apple_health	2023-03-09 21:43:04+00
85	1	2023-03-08	Outdoor Walk	1005	1.45	\N	102	\N	apple_health	2023-03-08 21:27:07+00
86	1	2023-03-06	Outdoor Walk	3701	3.38	\N	119	\N	apple_health	2023-03-06 09:25:10+00
87	1	2023-02-27	Functional Strength Training	57	\N	\N	\N	\N	apple_health	2023-02-27 05:31:16+00
88	1	2023-02-23	Outdoor Walk	796	1.36	\N	116	\N	apple_health	2023-02-23 21:41:43+00
89	1	2023-02-14	Outdoor Run	1218	3.92	\N	156	\N	apple_health	2023-02-14 06:46:50+00
90	1	2023-02-09	Outdoor Walk	610	1.01	\N	128	\N	apple_health	2023-02-09 19:31:49+00
91	1	2023-02-03	Outdoor Walk	1279	1.59	\N	110	\N	apple_health	2023-02-03 05:29:58+00
92	1	2023-02-01	Outdoor Walk	981	1.37	\N	117	\N	apple_health	2023-02-01 09:37:29+00
93	1	2023-01-21	Indoor Walk	1511	1.64	\N	108	\N	apple_health	2023-01-21 14:08:05+00
94	1	2023-01-21	Outdoor Walk	3034	2.29	\N	116	\N	apple_health	2023-01-21 05:41:22+00
95	1	2023-01-20	Indoor Walk	606	1.02	\N	116	\N	apple_health	2023-01-20 05:42:02+00
96	1	2023-01-19	Outdoor Walk	1511	1.73	\N	106	\N	apple_health	2023-01-19 14:24:16+00
97	1	2023-01-11	Outdoor Walk	2755	1.63	\N	126	\N	apple_health	2023-01-11 13:40:58+00
98	1	2023-01-09	Outdoor Walk	610	1.05	\N	136	\N	apple_health	2023-01-09 13:45:53+00
99	1	2023-01-03	Outdoor Walk	970	1.40	\N	122	\N	apple_health	2023-01-03 05:34:55+00
100	1	2022-12-12	Outdoor Walk	619	1.12	\N	130	\N	apple_health	2022-12-12 20:15:50+00
101	1	2022-12-09	Outdoor Walk	1151	1.51	\N	113	\N	apple_health	2022-12-09 05:35:39+00
102	1	2022-12-02	Outdoor Walk	1335	1.68	\N	102	\N	apple_health	2022-12-02 00:05:08+00
103	1	2022-12-01	Outdoor Walk	1044	1.56	\N	125	\N	apple_health	2022-12-01 10:40:54+00
104	1	2022-11-30	Outdoor Walk	970	1.40	\N	120	\N	apple_health	2022-11-30 13:34:10+00
105	1	2022-11-28	Outdoor Walk	784	1.09	\N	134	\N	apple_health	2022-11-28 13:41:08+00
106	1	2022-11-26	Outdoor Walk	1358	1.80	\N	114	\N	apple_health	2022-11-26 13:37:01+00
107	1	2022-11-16	Outdoor Walk	1769	1.52	\N	113	\N	apple_health	2022-11-16 15:36:44+00
108	1	2022-11-14	Outdoor Walk	951	1.18	\N	122	\N	apple_health	2022-11-14 15:42:01+00
109	1	2022-11-07	Indoor Walk	1572	1.58	\N	119	\N	apple_health	2022-11-07 05:37:06+00
110	1	2022-10-19	Outdoor Walk	974	1.38	\N	114	\N	apple_health	2022-10-19 14:36:17+00
111	1	2022-10-15	Outdoor Walk	973	1.36	\N	117	\N	apple_health	2022-10-15 04:39:27+00
112	1	2022-10-14	Indoor Walk	4423	2.91	\N	105	\N	apple_health	2022-10-14 04:33:54+00
113	1	2022-10-11	Outdoor Walk	789	1.20	\N	110	\N	apple_health	2022-10-11 04:34:40+00
114	1	2022-10-07	Outdoor Walk	999	1.39	\N	104	\N	apple_health	2022-10-07 12:33:00+00
115	1	2022-10-06	Outdoor Walk	609	1.10	\N	121	\N	apple_health	2022-10-06 14:41:44+00
116	1	2022-10-04	Outdoor Walk	2137	1.42	\N	88	\N	apple_health	2022-10-04 01:09:01+00
117	1	2022-10-03	Indoor Walk	607	0.87	\N	\N	\N	apple_health	2022-10-03 14:42:08+00
118	1	2022-09-30	Outdoor Walk	971	1.45	\N	127	\N	apple_health	2022-09-30 13:22:45+00
119	1	2022-09-29	Outdoor Walk	877	1.33	\N	109	\N	apple_health	2022-09-29 04:36:22+00
120	1	2022-09-27	Outdoor Walk	832	1.26	\N	114	\N	apple_health	2022-09-27 04:35:18+00
121	1	2022-09-23	Outdoor Walk	1444	1.72	\N	118	\N	apple_health	2022-09-23 12:36:31+00
122	1	2022-09-22	Outdoor Cycling	550	0.89	\N	124	\N	apple_health	2022-09-22 22:39:34+00
123	1	2022-09-22	Outdoor Walk	1863	1.66	\N	123	\N	apple_health	2022-09-22 12:37:40+00
124	1	2022-09-21	Indoor Walk	816	1.21	\N	107	\N	apple_health	2022-09-20 23:05:57+00
125	1	2022-09-20	Outdoor Walk	609	1.04	\N	128	\N	apple_health	2022-09-20 12:44:01+00
126	1	2022-09-18	Outdoor Walk	1359	1.76	\N	107	\N	apple_health	2022-09-18 11:02:10+00
127	1	2022-09-14	Outdoor Walk	712	1.02	\N	104	\N	apple_health	2022-09-14 04:45:50+00
128	1	2022-09-13	Outdoor Walk	1163	1.43	\N	107	\N	apple_health	2022-09-13 16:53:36+00
129	1	2022-09-12	Outdoor Walk	1910	1.72	\N	101	\N	apple_health	2022-09-12 04:39:15+00
130	1	2022-09-06	Outdoor Walk	1410	1.49	\N	103	\N	apple_health	2022-09-06 09:28:43+00
131	1	2022-08-31	Outdoor Cycling	256	1.14	\N	147	\N	apple_health	2022-08-31 04:54:29+00
132	1	2022-08-16	Outdoor Cycling	370	1.25	\N	125	\N	apple_health	2022-08-16 04:49:39+00
133	1	2022-08-15	Outdoor Cycling	204	1.05	\N	164	\N	apple_health	2022-08-15 04:51:18+00
134	1	2022-08-12	Outdoor Cycling	453	0.00	\N	114	\N	apple_health	2022-08-12 17:08:57+00
135	1	2022-08-06	Outdoor Cycling	1630	4.37	\N	126	\N	apple_health	2022-08-06 20:27:45+00
136	1	2022-08-02	Outdoor Cycling	367	1.27	\N	143	\N	apple_health	2022-08-02 22:46:05+00
137	1	2022-08-02	Outdoor Walk	795	1.04	\N	120	\N	apple_health	2022-08-02 15:23:14+00
138	1	2022-08-01	Outdoor Cycling	960	0.26	\N	79	\N	apple_health	2022-08-01 13:23:23+00
139	1	2022-07-31	Outdoor Cycling	1299	5.10	\N	142	\N	apple_health	2022-07-31 20:57:12+00
140	1	2022-07-29	Outdoor Cycling	371	1.20	\N	127	\N	apple_health	2022-07-29 21:19:53+00
141	1	2022-07-26	Outdoor Cycling	382	1.39	\N	83	\N	apple_health	2022-07-26 12:53:40+00
\.


--
-- Name: biomarker_dictionary_id_seq; Type: SEQUENCE SET; Schema: health; Owner: -
--

SELECT pg_catalog.setval('health.biomarker_dictionary_id_seq', 286, true);


--
-- Name: biomarker_results_id_seq; Type: SEQUENCE SET; Schema: health; Owner: -
--

SELECT pg_catalog.setval('health.biomarker_results_id_seq', 1, false);


--
-- Name: blood_test_events_id_seq; Type: SEQUENCE SET; Schema: health; Owner: -
--

SELECT pg_catalog.setval('health.blood_test_events_id_seq', 1, false);


--
-- Name: checkins_id_seq; Type: SEQUENCE SET; Schema: health; Owner: -
--

SELECT pg_catalog.setval('health.checkins_id_seq', 1, false);


--
-- Name: exercises_id_seq; Type: SEQUENCE SET; Schema: health; Owner: -
--

SELECT pg_catalog.setval('health.exercises_id_seq', 17, true);


--
-- Name: goals_id_seq; Type: SEQUENCE SET; Schema: health; Owner: -
--

SELECT pg_catalog.setval('health.goals_id_seq', 1, false);


--
-- Name: ingredients_id_seq; Type: SEQUENCE SET; Schema: health; Owner: -
--

SELECT pg_catalog.setval('health.ingredients_id_seq', 18, true);


--
-- Name: meal_logs_id_seq; Type: SEQUENCE SET; Schema: health; Owner: -
--

SELECT pg_catalog.setval('health.meal_logs_id_seq', 1, true);


--
-- Name: meal_plan_entries_id_seq; Type: SEQUENCE SET; Schema: health; Owner: -
--

SELECT pg_catalog.setval('health.meal_plan_entries_id_seq', 8, true);


--
-- Name: meal_plans_id_seq; Type: SEQUENCE SET; Schema: health; Owner: -
--

SELECT pg_catalog.setval('health.meal_plans_id_seq', 13, true);


--
-- Name: mesocycles_id_seq; Type: SEQUENCE SET; Schema: health; Owner: -
--

SELECT pg_catalog.setval('health.mesocycles_id_seq', 1, false);


--
-- Name: metrics_id_seq; Type: SEQUENCE SET; Schema: health; Owner: -
--

SELECT pg_catalog.setval('health.metrics_id_seq', 11581, true);


--
-- Name: oauth_tokens_id_seq; Type: SEQUENCE SET; Schema: health; Owner: -
--

SELECT pg_catalog.setval('health.oauth_tokens_id_seq', 22, true);


--
-- Name: progress_photos_id_seq; Type: SEQUENCE SET; Schema: health; Owner: -
--

SELECT pg_catalog.setval('health.progress_photos_id_seq', 1, false);


--
-- Name: recipe_ingredients_id_seq; Type: SEQUENCE SET; Schema: health; Owner: -
--

SELECT pg_catalog.setval('health.recipe_ingredients_id_seq', 17, true);


--
-- Name: recipes_id_seq; Type: SEQUENCE SET; Schema: health; Owner: -
--

SELECT pg_catalog.setval('health.recipes_id_seq', 8, true);


--
-- Name: routine_logs_id_seq; Type: SEQUENCE SET; Schema: health; Owner: -
--

SELECT pg_catalog.setval('health.routine_logs_id_seq', 1, false);


--
-- Name: routines_id_seq; Type: SEQUENCE SET; Schema: health; Owner: -
--

SELECT pg_catalog.setval('health.routines_id_seq', 7, true);


--
-- Name: template_exercises_id_seq; Type: SEQUENCE SET; Schema: health; Owner: -
--

SELECT pg_catalog.setval('health.template_exercises_id_seq', 12, true);


--
-- Name: user_targets_id_seq; Type: SEQUENCE SET; Schema: health; Owner: -
--

SELECT pg_catalog.setval('health.user_targets_id_seq', 1, true);


--
-- Name: workout_logs_id_seq; Type: SEQUENCE SET; Schema: health; Owner: -
--

SELECT pg_catalog.setval('health.workout_logs_id_seq', 2, true);


--
-- Name: workout_plan_slots_id_seq; Type: SEQUENCE SET; Schema: health; Owner: -
--

SELECT pg_catalog.setval('health.workout_plan_slots_id_seq', 1, false);


--
-- Name: workout_sets_id_seq; Type: SEQUENCE SET; Schema: health; Owner: -
--

SELECT pg_catalog.setval('health.workout_sets_id_seq', 1, true);


--
-- Name: workout_templates_id_seq; Type: SEQUENCE SET; Schema: health; Owner: -
--

SELECT pg_catalog.setval('health.workout_templates_id_seq', 6, true);


--
-- Name: workouts_id_seq; Type: SEQUENCE SET; Schema: health; Owner: -
--

SELECT pg_catalog.setval('health.workouts_id_seq', 141, true);


--
-- Name: biomarker_dictionary biomarker_dictionary_name_key; Type: CONSTRAINT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.biomarker_dictionary
    ADD CONSTRAINT biomarker_dictionary_name_key UNIQUE (name);


--
-- Name: biomarker_dictionary biomarker_dictionary_pkey; Type: CONSTRAINT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.biomarker_dictionary
    ADD CONSTRAINT biomarker_dictionary_pkey PRIMARY KEY (id);


--
-- Name: biomarker_results biomarker_results_pkey; Type: CONSTRAINT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.biomarker_results
    ADD CONSTRAINT biomarker_results_pkey PRIMARY KEY (id);


--
-- Name: blood_test_events blood_test_events_pkey; Type: CONSTRAINT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.blood_test_events
    ADD CONSTRAINT blood_test_events_pkey PRIMARY KEY (id);


--
-- Name: checkins checkins_pkey; Type: CONSTRAINT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.checkins
    ADD CONSTRAINT checkins_pkey PRIMARY KEY (id);


--
-- Name: checkins checkins_user_id_date_key; Type: CONSTRAINT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.checkins
    ADD CONSTRAINT checkins_user_id_date_key UNIQUE (user_id, date);


--
-- Name: exercises exercises_pkey; Type: CONSTRAINT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.exercises
    ADD CONSTRAINT exercises_pkey PRIMARY KEY (id);


--
-- Name: goals goals_pkey; Type: CONSTRAINT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.goals
    ADD CONSTRAINT goals_pkey PRIMARY KEY (id);


--
-- Name: ingredients ingredients_pkey; Type: CONSTRAINT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.ingredients
    ADD CONSTRAINT ingredients_pkey PRIMARY KEY (id);


--
-- Name: meal_logs meal_logs_pkey; Type: CONSTRAINT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.meal_logs
    ADD CONSTRAINT meal_logs_pkey PRIMARY KEY (id);


--
-- Name: meal_plan_entries meal_plan_entries_pkey; Type: CONSTRAINT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.meal_plan_entries
    ADD CONSTRAINT meal_plan_entries_pkey PRIMARY KEY (id);


--
-- Name: meal_plans meal_plans_pkey; Type: CONSTRAINT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.meal_plans
    ADD CONSTRAINT meal_plans_pkey PRIMARY KEY (id);


--
-- Name: meal_plans meal_plans_user_id_week_start_key; Type: CONSTRAINT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.meal_plans
    ADD CONSTRAINT meal_plans_user_id_week_start_key UNIQUE (user_id, week_start);


--
-- Name: mesocycles mesocycles_pkey; Type: CONSTRAINT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.mesocycles
    ADD CONSTRAINT mesocycles_pkey PRIMARY KEY (id);


--
-- Name: metrics metrics_pkey; Type: CONSTRAINT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.metrics
    ADD CONSTRAINT metrics_pkey PRIMARY KEY (id);


--
-- Name: oauth_tokens oauth_tokens_pkey; Type: CONSTRAINT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.oauth_tokens
    ADD CONSTRAINT oauth_tokens_pkey PRIMARY KEY (id);


--
-- Name: oauth_tokens oauth_tokens_user_id_provider_key; Type: CONSTRAINT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.oauth_tokens
    ADD CONSTRAINT oauth_tokens_user_id_provider_key UNIQUE (user_id, provider);


--
-- Name: progress_photos progress_photos_pkey; Type: CONSTRAINT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.progress_photos
    ADD CONSTRAINT progress_photos_pkey PRIMARY KEY (id);


--
-- Name: recipe_ingredients recipe_ingredients_pkey; Type: CONSTRAINT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.recipe_ingredients
    ADD CONSTRAINT recipe_ingredients_pkey PRIMARY KEY (id);


--
-- Name: recipes recipes_pkey; Type: CONSTRAINT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.recipes
    ADD CONSTRAINT recipes_pkey PRIMARY KEY (id);


--
-- Name: routine_logs routine_logs_pkey; Type: CONSTRAINT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.routine_logs
    ADD CONSTRAINT routine_logs_pkey PRIMARY KEY (id);


--
-- Name: routines routines_pkey; Type: CONSTRAINT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.routines
    ADD CONSTRAINT routines_pkey PRIMARY KEY (id);


--
-- Name: template_exercises template_exercises_pkey; Type: CONSTRAINT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.template_exercises
    ADD CONSTRAINT template_exercises_pkey PRIMARY KEY (id);


--
-- Name: user_targets user_targets_pkey; Type: CONSTRAINT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.user_targets
    ADD CONSTRAINT user_targets_pkey PRIMARY KEY (id);


--
-- Name: workout_logs workout_logs_pkey; Type: CONSTRAINT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.workout_logs
    ADD CONSTRAINT workout_logs_pkey PRIMARY KEY (id);


--
-- Name: workout_plan_slots workout_plan_slots_pkey; Type: CONSTRAINT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.workout_plan_slots
    ADD CONSTRAINT workout_plan_slots_pkey PRIMARY KEY (id);


--
-- Name: workout_plan_slots workout_plan_slots_user_id_week_start_day_of_week_key; Type: CONSTRAINT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.workout_plan_slots
    ADD CONSTRAINT workout_plan_slots_user_id_week_start_day_of_week_key UNIQUE (user_id, week_start, day_of_week);


--
-- Name: workout_sets workout_sets_pkey; Type: CONSTRAINT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.workout_sets
    ADD CONSTRAINT workout_sets_pkey PRIMARY KEY (id);


--
-- Name: workout_templates workout_templates_pkey; Type: CONSTRAINT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.workout_templates
    ADD CONSTRAINT workout_templates_pkey PRIMARY KEY (id);


--
-- Name: workouts workouts_pkey; Type: CONSTRAINT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.workouts
    ADD CONSTRAINT workouts_pkey PRIMARY KEY (id);


--
-- Name: idx_health_metrics_type_time; Type: INDEX; Schema: health; Owner: -
--

CREATE INDEX idx_health_metrics_type_time ON health.metrics USING btree (metric_type, created_at DESC);


--
-- Name: idx_ingredients_barcode; Type: INDEX; Schema: health; Owner: -
--

CREATE UNIQUE INDEX idx_ingredients_barcode ON health.ingredients USING btree (barcode) WHERE (barcode IS NOT NULL);


--
-- Name: idx_meal_logs_user_day; Type: INDEX; Schema: health; Owner: -
--

CREATE INDEX idx_meal_logs_user_day ON health.meal_logs USING btree (user_id, consumed_at DESC);


--
-- Name: idx_routine_logs_routine; Type: INDEX; Schema: health; Owner: -
--

CREATE INDEX idx_routine_logs_routine ON health.routine_logs USING btree (routine_id);


--
-- Name: idx_routine_logs_time; Type: INDEX; Schema: health; Owner: -
--

CREATE INDEX idx_routine_logs_time ON health.routine_logs USING btree (completed_at DESC);


--
-- Name: idx_workout_sets_exercise; Type: INDEX; Schema: health; Owner: -
--

CREATE INDEX idx_workout_sets_exercise ON health.workout_sets USING btree (exercise_id, logged_at DESC);


--
-- Name: biomarker_results biomarker_results_biomarker_id_fkey; Type: FK CONSTRAINT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.biomarker_results
    ADD CONSTRAINT biomarker_results_biomarker_id_fkey FOREIGN KEY (biomarker_id) REFERENCES health.biomarker_dictionary(id);


--
-- Name: biomarker_results biomarker_results_event_id_fkey; Type: FK CONSTRAINT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.biomarker_results
    ADD CONSTRAINT biomarker_results_event_id_fkey FOREIGN KEY (event_id) REFERENCES health.blood_test_events(id) ON DELETE CASCADE;


--
-- Name: meal_logs meal_logs_recipe_id_fkey; Type: FK CONSTRAINT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.meal_logs
    ADD CONSTRAINT meal_logs_recipe_id_fkey FOREIGN KEY (recipe_id) REFERENCES health.recipes(id) ON DELETE SET NULL;


--
-- Name: meal_plan_entries meal_plan_entries_plan_id_fkey; Type: FK CONSTRAINT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.meal_plan_entries
    ADD CONSTRAINT meal_plan_entries_plan_id_fkey FOREIGN KEY (plan_id) REFERENCES health.meal_plans(id) ON DELETE CASCADE;


--
-- Name: meal_plan_entries meal_plan_entries_recipe_id_fkey; Type: FK CONSTRAINT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.meal_plan_entries
    ADD CONSTRAINT meal_plan_entries_recipe_id_fkey FOREIGN KEY (recipe_id) REFERENCES health.recipes(id) ON DELETE SET NULL;


--
-- Name: recipe_ingredients recipe_ingredients_ingredient_id_fkey; Type: FK CONSTRAINT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.recipe_ingredients
    ADD CONSTRAINT recipe_ingredients_ingredient_id_fkey FOREIGN KEY (ingredient_id) REFERENCES health.ingredients(id);


--
-- Name: recipe_ingredients recipe_ingredients_recipe_id_fkey; Type: FK CONSTRAINT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.recipe_ingredients
    ADD CONSTRAINT recipe_ingredients_recipe_id_fkey FOREIGN KEY (recipe_id) REFERENCES health.recipes(id) ON DELETE CASCADE;


--
-- Name: routine_logs routine_logs_routine_id_fkey; Type: FK CONSTRAINT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.routine_logs
    ADD CONSTRAINT routine_logs_routine_id_fkey FOREIGN KEY (routine_id) REFERENCES health.routines(id) ON DELETE CASCADE;


--
-- Name: template_exercises template_exercises_exercise_id_fkey; Type: FK CONSTRAINT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.template_exercises
    ADD CONSTRAINT template_exercises_exercise_id_fkey FOREIGN KEY (exercise_id) REFERENCES health.exercises(id);


--
-- Name: template_exercises template_exercises_template_id_fkey; Type: FK CONSTRAINT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.template_exercises
    ADD CONSTRAINT template_exercises_template_id_fkey FOREIGN KEY (template_id) REFERENCES health.workout_templates(id) ON DELETE CASCADE;


--
-- Name: workout_logs workout_logs_template_id_fkey; Type: FK CONSTRAINT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.workout_logs
    ADD CONSTRAINT workout_logs_template_id_fkey FOREIGN KEY (template_id) REFERENCES health.workout_templates(id);


--
-- Name: workout_plan_slots workout_plan_slots_template_id_fkey; Type: FK CONSTRAINT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.workout_plan_slots
    ADD CONSTRAINT workout_plan_slots_template_id_fkey FOREIGN KEY (template_id) REFERENCES health.workout_templates(id) ON DELETE SET NULL;


--
-- Name: workout_sets workout_sets_exercise_id_fkey; Type: FK CONSTRAINT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.workout_sets
    ADD CONSTRAINT workout_sets_exercise_id_fkey FOREIGN KEY (exercise_id) REFERENCES health.exercises(id);


--
-- Name: workout_sets workout_sets_log_id_fkey; Type: FK CONSTRAINT; Schema: health; Owner: -
--

ALTER TABLE ONLY health.workout_sets
    ADD CONSTRAINT workout_sets_log_id_fkey FOREIGN KEY (log_id) REFERENCES health.workout_logs(id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict GWvfklslrYkvp1r24d4v4IhiF983JMi25qdF7ViKS1JWnl4j6kd9a4asZ37vetS

