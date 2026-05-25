#!/usr/bin/env python3
import sys
import os
import argparse
import asyncio

# Resolve project root and insert into sys.path
PROJECT_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..'))
sys.path.insert(0, PROJECT_ROOT)

from systemOS.services.brand_guidelines.models import BrandBrief
from systemOS.services.brand_guidelines.pipeline import BrandPipeline
from systemOS.services.brand_guidelines.exporter import BrandExporter
from systemOS.services.brand_guidelines.store import BrandStore

async def main_async():
    parser = argparse.ArgumentParser(description="BrandOS CLI Guideline Generator")
    parser.add_argument("--name", required=True, help="Name of the brand")
    parser.add_argument("--industry", required=True, help="Brand industry")
    parser.add_argument("--values", required=True, help="Comma-separated core values")
    parser.add_argument("--tone", required=True, help="Brand voice tone")
    parser.add_argument("--audience", required=True, help="Target audience")
    parser.add_argument("--out", help="Optional file path to export self-contained HTML guidelines")
    try:
        import argcomplete
        argcomplete.autocomplete(parser)
    except ImportError:
        pass
    args = parser.parse_args()

    # Parse values as a list of trimmed strings
    values_list = [v.strip() for v in args.values.split(",") if v.strip()]

    try:
        brief = BrandBrief(
            name=args.name,
            industry=args.industry,
            values=values_list,
            tone=args.tone,
            target_audience=args.audience
        )
    except Exception as e:
        print(f"Validation Error: {e}", file=sys.stderr)
        sys.exit(1)

    print(f"Initiating sequential brand kit generation for '{brief.name}'...", file=sys.stderr)

    try:
        pipeline = BrandPipeline()
        kit = await pipeline.generate_brand_kit(brief)
        
        # Persist generated kit inside the default SQLite database file
        store = BrandStore("brand_guidelines.db")
        await store.initialize()
        await store.save_kit(kit)
        
        # Print the fully generated BrandKit as pretty-printed JSON
        print(kit.model_dump_json(indent=2))
        
        # If output file path is specified, trigger premium HTML export
        if args.out:
            exporter = BrandExporter()
            html_content = exporter.export_brand_kit(kit)
            with open(args.out, "w", encoding="utf-8") as f:
                f.write(html_content)
            print(f"Premium HTML guidelines successfully written to: {args.out}", file=sys.stderr)

    except Exception as e:
        print(f"Execution Error: {e}", file=sys.stderr)
        sys.exit(1)

def main():
    asyncio.run(main_async())


if __name__ == "__main__":
    main()
