import pytest
import uuid
import os
import json
from unittest.mock import patch, AsyncMock
from pydantic import ValidationError

from systemOS.services.brand_guidelines.models import BrandBrief, BrandKit, ColorToken, TypographySpec, VoiceRule
from systemOS.services.brand_guidelines.store import BrandStore
from systemOS.services.brand_guidelines.pipeline import BrandPipeline
from systemOS.services.brand_guidelines.exporter import BrandExporter

# ── 1. BrandBrief Validation Tests ──────────────────────────────────────────

def test_brandbrief_validation():
    # Valid brief
    brief = BrandBrief(
        name="Acme",
        industry="Tech",
        values=["Quality", "Speed"],
        tone="Friendly",
        target_audience="Developers"
    )
    assert brief.name == "Acme"
    
    # Missing required field
    with pytest.raises(ValidationError):
        BrandBrief(
            industry="Tech",
            values=["Quality"],
            tone="Friendly",
            target_audience="Developers"
        )
        
    # Empty values list
    with pytest.raises(ValidationError):
        BrandBrief(
            name="Acme",
            industry="Tech",
            values=[],
            tone="Friendly",
            target_audience="Developers"
        )

    # Empty string in values
    with pytest.raises(ValidationError):
        BrandBrief(
            name="Acme",
            industry="Tech",
            values=["Quality", " "],
            tone="Friendly",
            target_audience="Developers"
        )


# ── 2. ColorToken Hex Format Tests ───────────────────────────────────────────

def test_colortoken_hex_format():
    # Valid hex #RRGGBB
    c1 = ColorToken(name="Primary", hex="#FF5733", usage_rule="Main brand color")
    assert c1.hex == "#FF5733"
    
    # Valid hex #RGB
    c2 = ColorToken(name="Secondary", hex="#FFF", usage_rule="White color")
    assert c2.hex == "#FFF"
    
    # Hex with surrounding whitespace (sanitized)
    c3 = ColorToken(name="PrimaryWhitespace", hex="  #FF5733  ", usage_rule="Whitespace test")
    assert c3.hex == "#FF5733"

    # Hex without leading hash (sanitized)
    c4 = ColorToken(name="NoHash", hex="FF5733", usage_rule="No hash test")
    assert c4.hex == "#FF5733"
        
    # Invalid hex character
    with pytest.raises(ValidationError):
        ColorToken(name="Error", hex="#GG1234", usage_rule="Invalid")

    # Invalid hex length
    with pytest.raises(ValidationError):
        ColorToken(name="Error", hex="#FF57333", usage_rule="Invalid")


# ── 3. BrandKit Roundtrip Tests ──────────────────────────────────────────────

def test_brandkit_roundtrip():
    brief = BrandBrief(
        name="Acme", industry="Tech", values=["Quality"], tone="Friendly", target_audience="Developers"
    )
    colors = [ColorToken(name=f"Color {i}", hex="#FFAA00", usage_rule="Rule") for i in range(5)]
    typos = [TypographySpec(role=f"Role {i}", family="Inter", fallbacks=["Arial"], usage_note="Note") for i in range(3)]
    voice = [VoiceRule(do="Do", dont="Dont", example="Ex") for i in range(6)]
    taglines = [f"Tagline {i}" for i in range(5)]
    concepts = [f"Concept {i}" for i in range(3)]
    
    kit = BrandKit(
        brand_id=uuid.uuid4(),
        name=brief.name,
        brief=brief,
        colors=colors,
        typography=typos,
        voice=voice,
        taglines=taglines,
        logo_concepts=concepts
    )
    
    # Serialize to JSON
    json_data = kit.model_dump_json()
    
    # Deserialize back
    kit_loaded = BrandKit.model_validate_json(json_data)
    
    # Verify integrity
    assert kit_loaded.brand_id == kit.brand_id
    assert kit_loaded.name == kit.name
    assert len(kit_loaded.colors) == 5
    assert kit_loaded.colors[0].hex == "#FFAA00"
    assert len(kit_loaded.typography) == 3
    assert len(kit_loaded.voice) == 6


# ── 4 & 5. Store Operations Tests ────────────────────────────────────────────

@pytest.mark.asyncio
async def test_store_save_and_load(tmp_path):
    db_file = tmp_path / "test_store.db"
    store = BrandStore(str(db_file))
    await store.initialize()
    
    brief = BrandBrief(
        name="Acme", industry="Tech", values=["Quality"], tone="Friendly", target_audience="Developers"
    )
    colors = [ColorToken(name=f"Color {i}", hex="#FFAA00", usage_rule="Rule") for i in range(5)]
    typos = [TypographySpec(role=f"Role {i}", family="Inter", fallbacks=["Arial"], usage_note="Note") for i in range(3)]
    voice = [VoiceRule(do="Do", dont="Dont", example="Ex") for i in range(6)]
    taglines = [f"Tagline {i}" for i in range(5)]
    concepts = [f"Concept {i}" for i in range(3)]
    
    kit = BrandKit(
        brand_id=uuid.uuid4(),
        name=brief.name,
        brief=brief,
        colors=colors,
        typography=typos,
        voice=voice,
        taglines=taglines,
        logo_concepts=concepts
    )
    
    # Save
    await store.save_kit(kit)
    
    # Load
    loaded = await store.load_kit(str(kit.brand_id))
    assert loaded is not None
    assert loaded.brand_id == kit.brand_id
    assert loaded.name == kit.name
    assert loaded.colors[0].name == "Color 0"

@pytest.mark.asyncio
async def test_store_missing_id(tmp_path):
    db_file = tmp_path / "test_store.db"
    store = BrandStore(str(db_file))
    await store.initialize()
    
    random_id = str(uuid.uuid4())
    loaded = await store.load_kit(random_id)
    assert loaded is None


# ── 6, 7, 8, 9. Pipeline Orchestration & Retry Tests ─────────────────────────

@pytest.mark.asyncio
@patch("systemOS.services.brand_guidelines.pipeline.complete_ex")
async def test_pipeline_colors(mock_complete_ex):
    # Mock LLM returns for colors, typography, voice, taglines+logos
    colors_res = {"colors": [{"name": f"Color {i}", "hex": "#123456", "usage_rule": f"Rule {i}"} for i in range(5)]}
    typo_res = {"typography": [{"role": f"Role {i}", "family": "Inter", "fallbacks": ["sans"], "usage_note": "Use"} for i in range(3)]}
    voice_res = {"voice": [{"do": f"Do {i}", "dont": f"Dont {i}", "example": f"Ex {i}"} for i in range(6)]}
    tag_logos_res = {"taglines": [f"Tagline {i}" for i in range(5)], "logo_concepts": [f"Concept {i}" for i in range(3)]}

    mock_complete_ex.side_effect = [
        {"text": json.dumps(colors_res)},
        {"text": json.dumps(typo_res)},
        {"text": json.dumps(voice_res)},
        {"text": json.dumps(tag_logos_res)}
    ]
    
    brief = BrandBrief(
        name="Acme", industry="Tech", values=["Quality"], tone="Friendly", target_audience="Developers"
    )
    pipeline = BrandPipeline()
    kit = await pipeline.generate_brand_kit(brief)
    
    assert kit.name == "Acme"
    assert len(kit.colors) == 5
    assert kit.colors[0].hex == "#123456"
    assert len(kit.typography) == 3
    assert len(kit.voice) == 6
    assert len(kit.taglines) == 5
    assert len(kit.logo_concepts) == 3

@pytest.mark.asyncio
@patch("systemOS.services.brand_guidelines.pipeline.complete_ex")
async def test_pipeline_typography(mock_complete_ex):
    colors_res = {"colors": [{"name": f"Color {i}", "hex": "#123456", "usage_rule": f"Rule {i}"} for i in range(5)]}
    typo_res = {"typography": [{"role": f"Role {i}", "family": "Inter", "fallbacks": ["sans"], "usage_note": "Use"} for i in range(3)]}
    voice_res = {"voice": [{"do": f"Do {i}", "dont": f"Dont {i}", "example": f"Ex {i}"} for i in range(6)]}
    tag_logos_res = {"taglines": [f"Tagline {i}" for i in range(5)], "logo_concepts": [f"Concept {i}" for i in range(3)]}

    mock_complete_ex.side_effect = [
        {"text": json.dumps(colors_res)},
        {"text": json.dumps(typo_res)},
        {"text": json.dumps(voice_res)},
        {"text": json.dumps(tag_logos_res)}
    ]
    
    brief = BrandBrief(
        name="Acme", industry="Tech", values=["Quality"], tone="Friendly", target_audience="Developers"
    )
    pipeline = BrandPipeline()
    kit = await pipeline.generate_brand_kit(brief)
    
    assert kit.typography[0].family == "Inter"
    assert kit.typography[0].role == "Role 0"

@pytest.mark.asyncio
@patch("systemOS.services.brand_guidelines.pipeline.complete_ex")
async def test_pipeline_voice(mock_complete_ex):
    colors_res = {"colors": [{"name": f"Color {i}", "hex": "#123456", "usage_rule": f"Rule {i}"} for i in range(5)]}
    typo_res = {"typography": [{"role": f"Role {i}", "family": "Inter", "fallbacks": ["sans"], "usage_note": "Use"} for i in range(3)]}
    voice_res = {"voice": [{"do": f"Do {i}", "dont": f"Dont {i}", "example": f"Ex {i}"} for i in range(6)]}
    tag_logos_res = {"taglines": [f"Tagline {i}" for i in range(5)], "logo_concepts": [f"Concept {i}" for i in range(3)]}

    mock_complete_ex.side_effect = [
        {"text": json.dumps(colors_res)},
        {"text": json.dumps(typo_res)},
        {"text": json.dumps(voice_res)},
        {"text": json.dumps(tag_logos_res)}
    ]
    
    brief = BrandBrief(
        name="Acme", industry="Tech", values=["Quality"], tone="Friendly", target_audience="Developers"
    )
    pipeline = BrandPipeline()
    kit = await pipeline.generate_brand_kit(brief)
    
    assert len(kit.voice) == 6
    assert kit.voice[0].do == "Do 0"
    assert kit.voice[0].dont == "Dont 0"

@pytest.mark.asyncio
@patch("systemOS.services.brand_guidelines.pipeline.complete_ex")
async def test_pipeline_retry_on_bad_json(mock_complete_ex):
    colors_res = {"colors": [{"name": f"Color {i}", "hex": "#123456", "usage_rule": f"Rule {i}"} for i in range(5)]}
    typo_res = {"typography": [{"role": f"Role {i}", "family": "Inter", "fallbacks": ["sans"], "usage_note": "Use"} for i in range(3)]}
    voice_res = {"voice": [{"do": f"Do {i}", "dont": f"Dont {i}", "example": f"Ex {i}"} for i in range(6)]}
    tag_logos_res = {"taglines": [f"Tagline {i}" for i in range(5)], "logo_concepts": [f"Concept {i}" for i in range(3)]}

    # First colors call returns invalid JSON, second call succeeds.
    # Followed by typo, voice, and taglines/logos successes.
    mock_complete_ex.side_effect = [
        {"text": "{ invalid json ..."},
        {"text": json.dumps(colors_res)},
        {"text": json.dumps(typo_res)},
        {"text": json.dumps(voice_res)},
        {"text": json.dumps(tag_logos_res)}
    ]
    
    brief = BrandBrief(
        name="Acme", industry="Tech", values=["Quality"], tone="Friendly", target_audience="Developers"
    )
    pipeline = BrandPipeline()
    kit = await pipeline.generate_brand_kit(brief)
    
    assert kit.name == "Acme"
    assert len(kit.colors) == 5
    assert kit.colors[0].hex == "#123456"


# ── 10, 11, 12. Exporter Presentation Tests ──────────────────────────────────

def test_exporter_contains_brand_name():
    brief = BrandBrief(
        name="LinearOS", industry="Tech", values=["Quality"], tone="Friendly", target_audience="Developers"
    )
    colors = [ColorToken(name=f"Color {i}", hex="#FF1122", usage_rule="Rule") for i in range(5)]
    typos = [TypographySpec(role=f"Role {i}", family="Inter", fallbacks=["Arial"], usage_note="Note") for i in range(3)]
    voice = [VoiceRule(do="Do", dont="Dont", example="Ex") for i in range(6)]
    taglines = [f"Tagline {i}" for i in range(5)]
    concepts = [f"Concept {i}" for i in range(3)]
    
    kit = BrandKit(
        brand_id=uuid.uuid4(),
        name=brief.name,
        brief=brief,
        colors=colors,
        typography=typos,
        voice=voice,
        taglines=taglines,
        logo_concepts=concepts
    )
    
    exporter = BrandExporter()
    html = exporter.export_brand_kit(kit)
    
    # Assert contains brand name
    assert "LinearOS" in html

def test_exporter_contains_hex_colors():
    brief = BrandBrief(
        name="LinearOS", industry="Tech", values=["Quality"], tone="Friendly", target_audience="Developers"
    )
    colors = [ColorToken(name=f"Color {i}", hex="#FF1122", usage_rule="Rule") for i in range(5)]
    typos = [TypographySpec(role=f"Role {i}", family="Inter", fallbacks=["Arial"], usage_note="Note") for i in range(3)]
    voice = [VoiceRule(do="Do", dont="Dont", example="Ex") for i in range(6)]
    taglines = [f"Tagline {i}" for i in range(5)]
    concepts = [f"Concept {i}" for i in range(3)]
    
    kit = BrandKit(
        brand_id=uuid.uuid4(),
        name=brief.name,
        brief=brief,
        colors=colors,
        typography=typos,
        voice=voice,
        taglines=taglines,
        logo_concepts=concepts
    )
    
    exporter = BrandExporter()
    html = exporter.export_brand_kit(kit)
    
    # Assert contains the colors hex codes
    assert "#FF1122" in html

def test_exporter_is_valid_html():
    brief = BrandBrief(
        name="LinearOS", industry="Tech", values=["Quality"], tone="Friendly", target_audience="Developers"
    )
    colors = [ColorToken(name=f"Color {i}", hex="#FF1122", usage_rule="Rule") for i in range(5)]
    typos = [TypographySpec(role=f"Role {i}", family="Inter", fallbacks=["Arial"], usage_note="Note") for i in range(3)]
    voice = [VoiceRule(do="Do", dont="Dont", example="Ex") for i in range(6)]
    taglines = [f"Tagline {i}" for i in range(5)]
    concepts = [f"Concept {i}" for i in range(3)]
    
    kit = BrandKit(
        brand_id=uuid.uuid4(),
        name=brief.name,
        brief=brief,
        colors=colors,
        typography=typos,
        voice=voice,
        taglines=taglines,
        logo_concepts=concepts
    )
    
    exporter = BrandExporter()
    html = exporter.export_brand_kit(kit)
    
    # HTML structural checks
    html_stripped = html.strip()
    assert html_stripped.startswith("<!DOCTYPE html>") or html_stripped.startswith("<html")
    assert "</html>" in html
