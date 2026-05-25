import aiosqlite
from .models import BrandKit

class BrandStore:
    def __init__(self, db_path: str = "brand_kits.db"):
        self.db_path = db_path

    async def initialize(self) -> None:
        """Initialize the SQLite database and create the table if it does not exist."""
        async with aiosqlite.connect(self.db_path) as db:
            await db.execute(
                """
                CREATE TABLE IF NOT EXISTS brand_kits (
                    brand_id TEXT PRIMARY KEY,
                    data JSON,
                    created_at TEXT
                )
                """
            )
            await db.commit()

    async def save_kit(self, kit: BrandKit) -> None:
        """Save a generated BrandKit into the SQLite database."""
        async with aiosqlite.connect(self.db_path) as db:
            await db.execute(
                "INSERT OR REPLACE INTO brand_kits (brand_id, data, created_at) VALUES (?, ?, ?)",
                (str(kit.brand_id), kit.model_dump_json(), kit.created_at.isoformat()),
            )
            await db.commit()

    async def load_kit(self, brand_id: str) -> BrandKit | None:
        """Load a BrandKit from the SQLite database by its UUID string."""
        async with aiosqlite.connect(self.db_path) as db:
            async with db.execute(
                "SELECT data FROM brand_kits WHERE brand_id = ?",
                (brand_id,),
            ) as cursor:
                row = await cursor.fetchone()
                if row is None:
                    return None
                return BrandKit.model_validate_json(row[0])