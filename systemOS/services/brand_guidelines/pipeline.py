import json
import logging
import uuid
import re
from typing import List, Dict, Any, Type, TypeVar
from pydantic import BaseModel
from systemOS.llm import complete_ex
from .models import BrandBrief, BrandKit, ColorToken, TypographySpec, VoiceRule

logger = logging.getLogger(__name__)

T = TypeVar("T", bound=BaseModel)

class BrandPipeline:
    def __init__(self, max_retries: int = 3):
        self.max_retries = max_retries

    async def _call_llm_json(self, prompt: str, key: str) -> Any:
        """Call the LLM with a JSON response format and retry on failures."""
        messages = [{"role": "user", "content": prompt}]
        
        for attempt in range(self.max_retries):
            try:
                result = await complete_ex(
                    messages=messages,
                    response_format={"type": "json_object"},
                    max_tokens=4000
                )
                text = result["text"].strip()
                
                # Strip markdown code blocks if the LLM wrapped it anyway
                if text.startswith("```"):
                    # Remove open tag (e.g. ```json or ```)
                    text = re.sub(r"^```[a-zA-Z]*\n", "", text)
                    # Remove close tag
                    text = re.sub(r"\n```$", "", text)
                    text = text.strip()
                
                data = json.loads(text)
                if key in data:
                    return data[key]
                elif isinstance(data, dict):
                    # If it's a dict but has a slightly different casing/key, or is the object itself
                    return data
                else:
                    raise ValueError(f"Key '{key}' not found in LLM JSON response")
            except Exception as e:
                logger.warning(
                    f"LLM call attempt {attempt + 1} failed to generate/parse JSON for key '{key}': {e}. Text: {result['text'] if 'result' in locals() else 'N/A'}"
                )
                if attempt == self.max_retries - 1:
                    raise ValueError(f"Failed to generate valid JSON from LLM after {self.max_retries} attempts: {e}")

    async def generate_brand_kit(self, brief: BrandBrief) -> BrandKit:
        """Orchestrate the 4 sequential LLM calls to construct a complete BrandKit."""
        
        # Context block about the brand to prepended to each prompt
        context = (
            f"Brand Name: {brief.name}\n"
            f"Industry: {brief.industry}\n"
            f"Core Values: {', '.join(brief.values)}\n"
            f"Brand Tone: {brief.tone}\n"
            f"Target Audience: {brief.target_audience}\n"
        )

        # 1. Colors generation (exactly 5 tokens)
        colors_prompt = (
            f"{context}\n"
            "Task: Generate a premium color palette for this brand containing exactly 5 colors.\n"
            "Respond ONLY with a JSON object in this format:\n"
            "{\n"
            "  \"colors\": [\n"
            "    {\n"
            "      \"name\": \"Color Name\",\n"
            "      \"hex\": \"#RRGGBB\",\n"
            "      \"usage_rule\": \"Detailed description of how/where to use this color\"\n"
            "    }\n"
            "  ]\n"
            "}\n"
            "Ensure hex codes are in valid #RRGGBB format and you provide exactly 5 colors."
        )
        colors_data = await self._call_llm_json(colors_prompt, "colors")
        if not isinstance(colors_data, list):
            # Fallback if the whole object was returned instead of list
            if isinstance(colors_data, dict) and "colors" in colors_data:
                colors_data = colors_data["colors"]
            else:
                raise ValueError("LLM did not return a list of colors")
        
        colors = [ColorToken(**item) for item in colors_data[:5]]
        # Pad if less than 5
        while len(colors) < 5:
            colors.append(ColorToken(name=f"Color {len(colors)+1}", hex="#000000", usage_rule="Fallback color"))

        # 2. Typography generation (exactly 3 specs)
        typography_prompt = (
            f"{context}\n"
            "Task: Generate a typography stack for this brand containing exactly 3 typeface specifications "
            "(e.g., Primary/Heading, Secondary/Body, Accent/Code).\n"
            "Respond ONLY with a JSON object in this format:\n"
            "{\n"
            "  \"typography\": [\n"
            "    {\n"
            "      \"role\": \"Role (e.g. Heading Font)\",\n"
            "      \"family\": \"Font Family Name\",\n"
            "      \"fallbacks\": [\"Fallback Font 1\", \"Fallback Font 2\"],\n"
            "      \"usage_note\": \"When and how to use this font specification\"\n"
            "    }\n"
            "  ]\n"
            "}\n"
            "Provide exactly 3 typography specifications."
        )
        typography_data = await self._call_llm_json(typography_prompt, "typography")
        if not isinstance(typography_data, list):
            if isinstance(typography_data, dict) and "typography" in typography_data:
                typography_data = typography_data["typography"]
            else:
                raise ValueError("LLM did not return a list of typography specifications")
        
        typography = [TypographySpec(**item) for item in typography_data[:3]]
        while len(typography) < 3:
            typography.append(TypographySpec(role="Heading", family="Arial", fallbacks=["sans-serif"], usage_note="Fallback"))

        # 3. Voice generation (exactly 6 rules)
        voice_prompt = (
            f"{context}\n"
            "Task: Generate exactly 6 voice and tone rules for the brand.\n"
            "Respond ONLY with a JSON object in this format:\n"
            "{\n"
            "  \"voice\": [\n"
            "    {\n"
            "      \"do\": \"Detailed guideline of what we SHOULD do in our writing\",\n"
            "      \"dont\": \"Detailed guideline of what we SHOULD NOT do in our writing\",\n"
            "      \"example\": \"A concrete example sentence showing this guideline in action\"\n"
            "    }\n"
            "  ]\n"
            "}\n"
            "Provide exactly 6 voice rules."
        )
        voice_data = await self._call_llm_json(voice_prompt, "voice")
        if not isinstance(voice_data, list):
            if isinstance(voice_data, dict) and "voice" in voice_data:
                voice_data = voice_data["voice"]
            else:
                raise ValueError("LLM did not return a list of voice rules")
                
        voice = [VoiceRule(**item) for item in voice_data[:6]]
        while len(voice) < 6:
            voice.append(VoiceRule(do="Write clearly", dont="Don't use jargon", example="This is simple."))

        # 4. Taglines & Logo Concepts generation (5 taglines, 3 logo concepts)
        taglines_logo_prompt = (
            f"{context}\n"
            "Task: Generate exactly 5 premium taglines and exactly 3 logo design concepts for the brand.\n"
            "Respond ONLY with a JSON object in this format:\n"
            "{\n"
            "  \"taglines\": [\n"
            "    \"Tagline Option 1\",\n"
            "    \"Tagline Option 2\",\n"
            "    \"Tagline Option 3\",\n"
            "    \"Tagline Option 4\",\n"
            "    \"Tagline Option 5\"\n"
            "  ],\n"
            "  \"logo_concepts\": [\n"
            "    \"Logo concept description 1\",\n"
            "    \"Logo concept description 2\",\n"
            "    \"Logo concept description 3\"\n"
            "  ]\n"
            "}"
        )
        
        # We need both keys from this response
        messages = [{"role": "user", "content": taglines_logo_prompt}]
        taglines = []
        logo_concepts = []
        for attempt in range(self.max_retries):
            try:
                result = await complete_ex(
                    messages=messages,
                    response_format={"type": "json_object"},
                    max_tokens=4000
                )
                text = result["text"].strip()
                data = json.loads(text)
                
                t_list = data.get("taglines", [])
                l_list = data.get("logo_concepts", [])
                
                if isinstance(t_list, list) and isinstance(l_list, list):
                    taglines = [str(x) for x in t_list[:5]]
                    logo_concepts = [str(x) for x in l_list[:3]]
                    break
                else:
                    raise ValueError("Taglines or logo concepts not returned as lists")
            except Exception as e:
                logger.warning(f"LLM call attempt {attempt + 1} failed for taglines/logos: {e}")
                if attempt == self.max_retries - 1:
                    raise ValueError(f"Failed to generate taglines and logo concepts: {e}")

        # Pad taglines and logo concepts to ensure they meet constraints
        while len(taglines) < 5:
            taglines.append(f"Tagline fallback {len(taglines)+1}")
        while len(logo_concepts) < 3:
            logo_concepts.append(f"Logo concept fallback {len(logo_concepts)+1}")

        return BrandKit(
            brand_id=uuid.uuid4(),
            name=brief.name,
            brief=brief,
            colors=colors,
            typography=typography,
            voice=voice,
            taglines=taglines,
            logo_concepts=logo_concepts
        )