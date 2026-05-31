from fastapi import APIRouter, HTTPException
from fastapi.responses import HTMLResponse
import uuid
import logging
from .models import BrandBrief, BrandKit
from .pipeline import BrandPipeline
from .store import BrandStore
from .exporter import BrandExporter

logger = logging.getLogger(__name__)

def create_brand_guidelines_router(store: BrandStore) -> APIRouter:
    router = APIRouter(prefix="/brand", tags=["Brand Guidelines"])

    @router.post("/generate", response_model=BrandKit, status_code=201)
    async def generate_brand(brief: BrandBrief):
        """Generates a complete BrandKit from a BrandBrief using the LLM pipeline and saves it to the store."""
        try:
            pipeline = BrandPipeline()
            kit = await pipeline.generate_brand_kit(brief)
            await store.save_kit(kit)
            return kit
        except Exception:
            logger.exception("Failed to generate brand kit")
            raise HTTPException(status_code=500, detail="Failed to generate brand kit due to an internal server error")

    @router.get("/{brand_id}", response_model=BrandKit)
    async def get_brand(brand_id: uuid.UUID):
        """Retrieves a previously generated BrandKit by its UUID."""
        kit = await store.load_kit(str(brand_id))
        if kit is None:
            raise HTTPException(status_code=404, detail="Brand kit not found")
        return kit

    @router.post("/{brand_id}/export", response_class=HTMLResponse)
    async def export_brand(brand_id: uuid.UUID):
        """Renders the full BrandKit as a self-contained premium dark-mode HTML guidelines page."""
        kit = await store.load_kit(str(brand_id))
        if kit is None:
            raise HTTPException(status_code=404, detail="Brand kit not found")
            
        try:
            exporter = BrandExporter()
            html_content = exporter.export_brand_kit(kit)
            return HTMLResponse(content=html_content)
        except Exception:
            logger.exception("Failed to export brand kit for ID: %s", brand_id)
            raise HTTPException(status_code=500, detail="Failed to export brand kit due to an internal server error")

    return router