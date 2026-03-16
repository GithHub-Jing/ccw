"""历史记录 API 路由"""
from fastapi import APIRouter, Depends, HTTPException, status, Path
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select, func

from app.core.db import get_db
from app.models import User, PurchaseSession, PurchaseFollowup
from app.schemas import (
    HistoryResponse, FollowupCreate, FollowupResponse,
    SessionWithResponse, ScoreResultResponse
)
from app.core.deps import get_current_user

router = APIRouter()


@router.get("", response_model=HistoryResponse)
async def get_history(
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    page: int = 1,
    limit: int = 20,
):
    """获取历史记录"""
    offset = (page - 1) * limit

    # 查询总数
    count_result = await db.execute(
        select(func.count(PurchaseSession.id))
        .where(PurchaseSession.user_id == current_user.id)
    )
    total = count_result.scalar() or 0

    # 查询会话列表
    result = await db.execute(
        select(PurchaseSession)
        .where(PurchaseSession.user_id == current_user.id)
        .order_by(PurchaseSession.created_at.desc())
        .offset(offset)
        .limit(limit)
    )
    sessions = result.scalars().all()

    # 构建响应
    session_responses = []
    for session in sessions:
        score_result = None
        if session.score_result:
            score_result = ScoreResultResponse.model_validate(session.score_result)

        session_responses.append(
            SessionWithResponse(
                **SessionResponse.model_validate(session).model_dump(),
                score_result=score_result,
            )
        )

    return HistoryResponse(
        sessions=session_responses,
        total=total,
        page=page,
        limit=limit,
    )


@router.post("/{session_id}/followup", response_model=FollowupResponse)
async def create_followup(
    followup_in: FollowupCreate,
    session_id: int = Path(..., description="会话 ID"),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """记录购买追踪"""
    # 验证会话归属
    from app.models import PurchaseSession
    session = await db.get(PurchaseSession, session_id)
    if not session or session.user_id != current_user.id:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="会话不存在",
        )

    followup = PurchaseFollowup(
        session_id=session_id,
        did_purchase=followup_in.did_purchase,
        notes=followup_in.notes,
    )
    db.add(followup)
    await db.commit()
    await db.refresh(followup)

    return FollowupResponse.model_validate(followup)
