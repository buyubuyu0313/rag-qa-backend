from fastapi import APIRouter

router = APIRouter(tags=["health"])


@router.get("/health")
def health() -> dict[str, str]:
    """探活：只证明服务能独立启动，不代表检索链路可用。"""
    return {"status": "ok", "service": "rag-qa-backend"}
