from fastapi import APIRouter, HTTPException
from fastapi.responses import HTMLResponse
import uuid
from .models import BrandBrief, BrandKit
from .pipeline import BrandPipeline
from .store import BrandStore
from .exporter import BrandExporter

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
        except Exception as e:
            raise HTTPException(status_code=500, detail=f"Failed to generate brand kit: {str(e)}")

    @router.get("/{brand_id}", response_model=BrandKit)
    async def get_brand(brand_id: str):
        """Retrieves a previously generated BrandKit by its UUID string."""
        # Validate UUID format
        try:
            uuid.UUID(brand_id)
        except ValueError:
            raise HTTPException(status_code=400, detail="Invalid UUID format")
            
        kit = await store.load_kit(brand_id)
        if kit is None:
            raise HTTPException(status_code=404, detail="Brand kit not found")
        return kit

    @router.post("/{brand_id}/export", response_class=HTMLResponse)
    async def export_brand(brand_id: str):
        """Renders the full BrandKit as a self-contained premium dark-mode HTML guidelines page."""
        try:
            uuid.UUID(brand_id)
        except ValueError:
            raise HTTPException(status_code=400, detail="Invalid UUID format")
            
        kit = await store.load_kit(brand_id)
        if kit is None:
            raise HTTPException(status_code=404, detail="Brand kit not found")
            
        try:
            exporter = BrandExporter()
            html_content = exporter.export_brand_kit(kit)
            return HTMLResponse(content=html_content)
        except Exception as e:
            raise HTTPException(status_code=500, detail=f"Failed to export brand kit: {str(e)}")

    return router