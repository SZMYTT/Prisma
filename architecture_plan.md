# Architecture Plan: BrandOS Service

## Overview
BrandOS is a service within `systemOS` that transforms a short business brief into a comprehensive, structured brand identity kit. It uses a multi-stage LLM pipeline to ensure high-quality, consistent output across colors, typography, and voice, persisting the results in SQLite and providing a high-end HTML export.

## Directory Structure
```
systemOS/services/brand_guidelines/
├── __init__.py
├── models.py          # Pydantic schemas for Brief and Kit
├── pipeline.py        # LLM generation logic and retry loops
├── store.py           # SQLite persistence via aiosqlite
├── exporter.py        # Jinja2 HTML rendering
└── brand_guidelines_router.py # FastAPI router

bin/
└── brand-gen          # CLI entrypoint

tests/systemOS/services/
└── test_brand_guidelines.py # Pytest suite
```

## 1. Data Models (`models.py`)

### Pydantic Models
- `BrandBrief`:
    - `name`: str
    - `industry`: str
    - `values`: List[str]
    - `tone`: str
    - `audience`: str
- `ColorToken`:
    - `name`: str (e.g., "Primary Brand Color")
    - `hex`: str (e.g., "#000000")
    - `usage`: str (e.g., "Main buttons and primary accents")
- `TypographySpec`:
    - `role`: str (e.g., "Heading", "Body", "Accent")
    - `font_family`: str
    - `weight`: str
    - `usage`: str
- `VoiceRule`:
    - `dimension`: str (e.g., "Professional vs. Playful")
    - `guideline`: str
    - `example`: str
- `BrandKit`:
    - `brand_id`: UUID
    - `brief`: BrandBrief
    - `colors`: List[ColorToken]
    - `typography`: List[TypographySpec]
    - `voice`: List[VoiceRule]
    - `taglines`: List[str]
    - `logo_concepts`: List[str]
    - `dos_donts`: Dict[str, List[str]] (keys: "dos", "donts")
    - `created_at`: datetime

## 2. LLM Pipeline (`pipeline.py`)

### Logic Flow
Use `systemOS/llm.py:complete_ex()` with structured JSON outputs. The pipeline will execute in the following sequence:
1. **Visual Identity (Colors & Typography)**: Generate `colors` and `typography` based on the brief.
2. **Verbal Identity (Voice & Tone)**: Generate `voice` rules and `taglines`.
3. **Creative Concepts (Logo & Rules)**: Generate `logo_concepts` and the `dos_donts` list.

### Implementation Details
- **`BrandPipeline` class**:
    - `generate_kit(brief: BrandBrief) -> BrandKit`:
        - Orchestrates the calls.
        - Implements a retry loop (up to 3 attempts) if Pydantic validation of the LLM JSON response fails.
        - Uses a system prompt that enforces a "Premium Brand Consultant" persona.
- **Prompt Strategy**: Each call will be targeted to a specific part of the `BrandKit` to avoid context dilution and ensure detail.

## 3. Storage Layer (`store.py`)

### Persistence
- Use `aiosqlite` for asynchronous SQLite access.
- **Table `brand_kits`**:
    - `brand_id`: TEXT PRIMARY KEY
    - `data`: TEXT (JSON blob of the `BrandKit` model)
    - `created_at`: TIMESTAMP

### `BrandStore` class
- `init_db()`: Async method to create the table if it doesn't exist.
- `save_kit(kit: BrandKit)`: Serializes `BrandKit` to JSON and inserts/replaces in DB.
- `get_kit(brand_id: str) -> Optional[BrandKit]`: Retrieves JSON blob and parses back into `BrandKit` model.

## 4. HTML Exporter (`exporter.py`)

### Design Specifications
- **Style**: Premium Dark Mode (inspired by Linear/Stripe).
- **UI Components**:
    - **Hero Section**: Linear gradient background with Brand Name and primary tagline.
    - **Color Palette**: A grid of swatches showing the hex code and usage rules.
    - **Typography Stack**: Visual previews of the font pairings (Heading vs Body).
    - **Voice & Tone**: Cards explaining the brand's verbal identity.
    - **Do's & Don'ts**: A two-column comparison table/grid.
    - **JSON Export**: A button that triggers a download of the raw JSON kit.

### Implementation
- Use `Jinja2` for templating.
- The template will be a multi-line string containing embedded CSS (Tailwind-like custom styles) to ensure the output is a single, portable `.html` file.

## 5. API Router (`brand_guidelines_router.py`)

### FastAPI Endpoints
- `POST /brand/generate`:
    - Input: `BrandBrief`
    - Process: `pipeline.generate_kit` -> `store.save_kit`
    - Output: `BrandKit`
- `GET /brand/{brand_id}`:
    - Process: `store.get_kit`
    - Output: `BrandKit` or 404
- `POST /brand/{brand_id}/export`:
    - Process: `store.get_kit` -> `exporter.render_html`
    - Output: `HTMLResponse` (the rendered guidelines page)

## 6. CLI Entrypoint (`bin/brand-gen`)

- **Arguments**:
    - `--name`, `--industry` (optional), `--description` (via `--description` or prompt), `--output` (file path).
- **Logic**:
    - Instantiates the pipeline, generates the kit, and saves the result to a JSON file or prints to console.

## 7. Testing Strategy
- **Unit Tests**: Test the `BrandPipeline` with mocked LLM responses to ensure the JSON parsing and model mapping work.
- **Integration Tests**: End-to-end flow from `POST /generate` to database storage and HTML export.
- **Validation**: Ensure the generated HTML is valid and the CSS is embedded for portability.