"""
RAGFlow MCP — query documents indexed in RAGFlow (http://localhost:8088).

RAGFlow handles document ingestion (PDFs, spreadsheets, web pages) and returns
cited answers. Use this when agents need to query uploaded documents.

For agent conversation memory, use systemOS.mcp.mem0 instead.

Import from any project:
    from systemOS.mcp.rag import query_docs, list_datasets, upload_document

Setup (.env):
    RAGFLOW_URL=http://localhost:8088
    RAGFLOW_API_KEY=your-api-key   # from RAGFlow UI → Settings → API

RAGFlow UI: http://localhost:8088
  1. Create a dataset (e.g. "NNL Supplier Docs", "Bakery Recipes")
  2. Upload documents (PDF, DOCX, XLSX, TXT, HTML, images)
  3. RAGFlow chunks, embeds, and indexes them automatically
  4. Agents query via this wrapper

Usage:
    # Query a dataset with a natural language question
    result = await query_docs(
        question="What is Carvansons' minimum order for bergamot oil?",
        dataset_name="NNL Supplier Docs",
    )
    print(result["answer"])     # LLM-generated answer
    print(result["citations"])  # source document chunks

    # List available datasets
    datasets = await list_datasets()
    for ds in datasets:
        print(ds["name"], ds["doc_count"])

    # Upload a document programmatically
    ok = await upload_document(
        dataset_name="NNL Supplier Docs",
        file_path="/path/to/carvansons_catalogue.pdf",
    )
"""

import asyncio
import logging
import os
from pathlib import Path

import httpx

logger = logging.getLogger(__name__)

RAGFLOW_URL     = os.getenv("RAGFLOW_URL", "http://localhost:8088")
RAGFLOW_API_KEY = os.getenv("RAGFLOW_API_KEY", "")

# RAGFlow v0.18 API base path
_API = f"{RAGFLOW_URL}/api/v1"


def _headers() -> dict:
    if not RAGFLOW_API_KEY:
        logger.warning("[RAG] RAGFLOW_API_KEY not set — requests will likely fail")
    return {
        "Authorization": f"Bearer {RAGFLOW_API_KEY}",
        "Content-Type": "application/json",
    }


async def list_datasets() -> list[dict]:
    """
    List all datasets in RAGFlow.
    Returns: [{"id": "...", "name": "...", "doc_count": 12, "created_at": "..."}, ...]
    """
    try:
        async with httpx.AsyncClient(timeout=15.0) as client:
            resp = await client.get(f"{_API}/datasets", headers=_headers())
            resp.raise_for_status()
            data = resp.json()
            datasets = data.get("data", data) if isinstance(data, dict) else data
            logger.debug("[RAG] found %d datasets", len(datasets))
            return datasets
    except Exception as e:
        logger.error("[RAG] list_datasets() failed: %s", e)
        return []


async def _get_dataset_id(dataset_name: str) -> str | None:
    """Resolve a dataset name to its ID."""
    datasets = await list_datasets()
    for ds in datasets:
        if ds.get("name", "").lower() == dataset_name.lower():
            return ds.get("id")
    logger.warning("[RAG] dataset '%s' not found", dataset_name)
    return None


async def query_docs(
    question: str,
    dataset_name: str | None = None,
    dataset_id: str | None = None,
    top_k: int = 6,
    similarity_threshold: float = 0.2,
    stream: bool = False,
) -> dict:
    """
    Ask RAGFlow a question against a specific dataset.

    Args:
        question:   Natural language question
        dataset_name: Name of the dataset to query (e.g. "NNL Supplier Docs")
        dataset_id:   Alternatively, the dataset UUID directly
        top_k:      Number of document chunks to retrieve
        similarity_threshold: Minimum relevance score (0.0–1.0)

    Returns:
        {
            "answer":    "The minimum order for bergamot oil is 1L...",
            "citations": [{"text": "...", "doc_name": "carvansons.pdf", "page": 4}, ...],
            "tokens":    {"prompt": 320, "completion": 180},
        }
    """
    if not dataset_id and dataset_name:
        dataset_id = await _get_dataset_id(dataset_name)

    if not dataset_id:
        return {"answer": "Dataset not found.", "citations": [], "tokens": {}}

    payload = {
        "question":            question,
        "dataset_ids":         [dataset_id],
        "top_k":               top_k,
        "similarity_threshold": similarity_threshold,
        "stream":              stream,
    }

    try:
        async with httpx.AsyncClient(timeout=120.0) as client:
            resp = await client.post(
                f"{_API}/retrieval",
                headers=_headers(),
                json=payload,
            )
            resp.raise_for_status()
            raw = resp.json()

        # Normalise response format
        answer    = raw.get("answer", raw.get("data", {}).get("answer", ""))
        chunks    = raw.get("chunks", raw.get("data", {}).get("chunks", []))
        citations = [
            {
                "text":     c.get("content", c.get("content_with_weight", "")),
                "doc_name": c.get("document_keyword", c.get("doc_name", "")),
                "score":    c.get("similarity", c.get("score", 0.0)),
            }
            for c in chunks
        ]
        usage = raw.get("usage", {})

        logger.info(
            "[RAG] query '%s...' → %d citations from dataset=%s",
            question[:40], len(citations), dataset_name or dataset_id,
        )
        return {"answer": answer, "citations": citations, "tokens": usage}

    except Exception as e:
        logger.error("[RAG] query_docs() failed: %s", e)
        return {"answer": f"RAG query failed: {e}", "citations": [], "tokens": {}}


async def query_docs_as_context(
    question: str,
    dataset_name: str | None = None,
    dataset_id: str | None = None,
    top_k: int = 5,
    prefix: str = "Relevant document excerpts:\n",
) -> str:
    """
    Query RAGFlow and return a formatted context block for LLM injection.
    Returns empty string on failure (safe to concatenate unconditionally).

    Example:
        doc_context = await query_docs_as_context(
            "Carvansons minimum order", dataset_name="NNL Supplier Docs"
        )
        system = f"{base_sop}\\n\\n{doc_context}"
    """
    result = await query_docs(question, dataset_name=dataset_name,
                               dataset_id=dataset_id, top_k=top_k)
    citations = result.get("citations", [])
    if not citations:
        return ""

    lines = [prefix]
    for i, c in enumerate(citations, 1):
        doc  = c.get("doc_name", "unknown")
        text = c.get("text", "").strip()[:300]
        score = c.get("score", 0.0)
        lines.append(f"  [{i}] ({doc}, relevance {score:.2f}): {text}")

    return "\n".join(lines)


async def upload_document(
    dataset_name: str,
    file_path: str | Path,
    dataset_id: str | None = None,
) -> bool:
    """
    Upload a document to a RAGFlow dataset for indexing.

    RAGFlow will automatically chunk, embed, and index the file.
    Supported formats: PDF, DOCX, XLSX, PPTX, TXT, HTML, MD, CSV, JSON, EML, MSG

    Args:
        dataset_name: Name of the target dataset
        file_path:    Local path to the file to upload
        dataset_id:   Alternatively, the dataset UUID

    Returns:
        True on success
    """
    path = Path(file_path)
    if not path.exists():
        logger.error("[RAG] File not found: %s", path)
        return False

    if not dataset_id:
        dataset_id = await _get_dataset_id(dataset_name)
    if not dataset_id:
        logger.error("[RAG] Cannot upload — dataset '%s' not found", dataset_name)
        return False

    try:
        headers = {"Authorization": f"Bearer {RAGFLOW_API_KEY}"}
        async with httpx.AsyncClient(timeout=120.0) as client:
            with path.open("rb") as f:
                resp = await client.post(
                    f"{_API}/datasets/{dataset_id}/documents",
                    headers=headers,
                    files={"file": (path.name, f, "application/octet-stream")},
                )
            resp.raise_for_status()
        logger.info("[RAG] uploaded '%s' to dataset '%s'", path.name, dataset_name)
        return True
    except Exception as e:
        logger.error("[RAG] upload_document() failed: %s", e)
        return False


async def create_dataset(name: str, description: str = "") -> str | None:
    """
    Create a new RAGFlow dataset. Returns the dataset ID on success.
    """
    try:
        async with httpx.AsyncClient(timeout=15.0) as client:
            resp = await client.post(
                f"{_API}/datasets",
                headers=_headers(),
                json={"name": name, "description": description},
            )
            resp.raise_for_status()
            data = resp.json()
            ds_id = data.get("data", {}).get("id") or data.get("id")
            logger.info("[RAG] created dataset '%s' id=%s", name, ds_id)
            return ds_id
    except Exception as e:
        logger.error("[RAG] create_dataset() failed: %s", e)
        return None
