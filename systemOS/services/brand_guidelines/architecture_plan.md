# Architecture Plan: BrandOS Service

## Overview
BrandOS is a service designed to transform a simple brand brief into a comprehensive, visually representable Brand Kit using LLM-driven generation. It provides an API for generation and retrieval, an HTML exporter for premium-looking brand guidelines, and a CLI for easy usage.

## Module Boundaries

- **`models.py`**: The single source of truth for data structures. Uses Pydantic for validation and serialization.
- **`store.py`**: The persistence layer. Handles asynchronous SQLite operations using `aiosqlite` to ensure thread-safe, non-blocking storage of generated Brand Kits.
- **`pipeline.py`**: The orchestration engine. It takes a `BrandBrief`, interacts with the LLM via `systemOS.llm.complete_ex`, and assembles the `BrandKit`. It handles retries and error recovery for JSON parsing.
- **`exporter.py`**: The presentation layer. A pure, deterministic function that transforms a `BrandKit` object into a self-contained, styled HTML document using an embedded Jinja2 template.
- **`brand_guidelines_router.py`**: The interface layer. A FastAPI router that exposes endpoints for generating, retrieving, and exporting brand kits.
- **`bin/brand-gen`**: The consumer interface. A CLI tool for programmatic or manual generation of brand kits.

## Data Flow

1. **Input**: `BrandBrief` (via API or CLI).
2. **Processing**: `pipeline.py` receives `BrandBrief` $\rightarrow$ executes 4 sequential LLM calls $\n$ $\rightarrow$ constructs `BrandKit`.
3. **Persistence**: `store.py` saves the `BrandKit` (serialized as JSON) to SQLite.
4. **Output (API)**: `BrandKit` JSON returned via GET endpoint.
5. **Output (Export)**: `BrandKit` $\rightarrow$ `exporter.py` $\rightarrow$ HTML string.

## External Dependencies

- `fastapi`: API Framework.
- `pydantic`: Data validation.
- `aiosqlite`: Async SQLite driver.
- `jinja2`: HTML templating.
- `systemOS.llm`: The core LLM interface for `complete_ex`.
- `pytest`: Testing framework.

## File List

- `models.py`: Pydantic definitions for `BrandBrief`, `ColorToken`, `TypographySpec`, `VoiceRule`, and `BrandKit`.
- `store.py`: `BrandStore` class implementing `save_kit` and `load_kit` using `aiosqlite`.
- `pipeline.py`: `BrandPipeline` class managing LLM-based generation and retries.
- `exporter.py`: `BrandExporter` class containing the Jinja2 template and `export_to_html` function.
- `brand_guidelines_router.py`: FastAPI `APIRouter` with endpoints `/brand/generate`, `/brand/{brand_id}`, and `/brand/{brand_id}/export`.
- `bin/brand-gen`: Shell script/Python executable for CLI interaction.

## Test Contract

### Unit Tests
- `test_brandbrief_validation`: Ensure required fields exist and `values` is not empty.
- `test_colortoken_hex_format`: Validate hex color regex/format.
- `test_brandkit_roundtrip`: Verify JSON serialization/deserialization integrity.
- `test_store_save_and_load`: Verify SQLite persistence and retrieval.
- `test_store_missing_id`: Ensure `None` is returned for non-existent IDs.
- `test_pipeline_colors`: Mock LLM to return 5 tokens and verify output.
- `test_pipeline_typography`: Mock LLM to return 3 specs and verify output.
- `test_pipeline_voice`: Mock LLM to return 6 rules and verify output.
- `test_pipeline_retry_on_bad_json`: Verify the retry logic works on a single failure.
- `test_exporter_contains_brand_name`: Verify template injection works.
- `test_exporter_contains_hex_colors`: Verify color tokens appear in HTML.
- `test_exporter_is_valid_html`: Verify structural integrity of the HTML output.

## Decisions & Resolutions

- **Decision**: Use `aiosqlite` instead of standard `sqlite3` to prevent blocking the FastAPI event loop.
- **Decision**: Embed Jinja2 template as a string constant in `exporter.py` to keep the service single-file/self-contained for the exporter module.
- **Decision**: Use `json_object` response format for all LLM calls to ensure predictable parsing.