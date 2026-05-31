from pydantic import BaseModel, Field, field_validator
from typing import List
from uuid import UUID, uuid4
from datetime import datetime
import re

class BrandBrief(BaseModel):
    name: str = Field(..., min_length=1)
    industry: str = Field(..., min_length=1)
    values: List[str] = Field(..., min_items=1)
    tone: str = Field(..., min_length=1)
    target_audience: str = Field(..., min_length=1)

    @field_validator("values")
    @classmethod
    def validate_values(cls, v: List[str]) -> List[str]:
        if not v or any(not item.strip() for item in v):
            raise ValueError("Values list must contain non-empty strings")
        return v

class ColorToken(BaseModel):
    name: str = Field(..., min_length=1)
    hex: str = Field(..., min_length=4)
    usage_rule: str = Field(..., min_length=1)

    @field_validator("hex")
    @classmethod
    def validate_hex(cls, v: str) -> str:
        if not isinstance(v, str):
            raise ValueError("Hex color must be a string")
        v = v.strip()
        if v and not v.startswith("#"):
            v = "#" + v
        # Match standard hex format like #RRGGBB or #RGB
        if not re.match(r"^#[0-9a-fA-F]{3}$|^#[0-9a-fA-F]{6}$", v):
            raise ValueError("Hex color must be in format #RGB or #RRGGBB")
        return v

class TypographySpec(BaseModel):
    role: str = Field(..., min_length=1)
    family: str = Field(..., min_length=1)
    fallbacks: List[str] = Field(default_factory=list)
    usage_note: str = Field(..., min_length=1)

class VoiceRule(BaseModel):
    do: str = Field(..., min_length=1)
    dont: str = Field(..., min_length=1)
    example: str = Field(..., min_length=1)

class BrandKit(BaseModel):
    brand_id: UUID = Field(default_factory=uuid4)
    name: str = Field(..., min_length=1)
    brief: BrandBrief
    colors: List[ColorToken] = Field(..., min_items=5)
    typography: List[TypographySpec] = Field(..., min_items=3)
    voice: List[VoiceRule] = Field(..., min_items=6)
    taglines: List[str] = Field(..., min_items=5)
    logo_concepts: List[str] = Field(..., min_items=3)
    created_at: datetime = Field(default_factory=datetime.utcnow)
