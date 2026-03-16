"""分析会话 API 路由"""
from fastapi import APIRouter, Depends, HTTPException, status, Path
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from typing import Optional

from app.core.db import get_db
from app.models import User, PurchaseSession, SessionAnswer, SessionStatus
from app.schemas import (
    SessionCreate, SessionResponse, AnswersSubmit, ScoreResultResponse
)
from app.services.session_service import SessionService
from app.core.deps import get_current_user, get_optional_user

router = APIRouter()


@router.post("", response_model=SessionResponse)
async def create_session(
    session_in: SessionCreate,
    current_user: User = Depends(get_optional_user),
    db: AsyncSession = Depends(get_db),
):
    """创建购买分析会话"""
    if current_user is None:
        # 匿名用户需要先创建
        from app.api.v1.auth import guest_login
        auth_result = await guest_login(db)
        current_user = await db.get(User, auth_result.user.id)

    session = PurchaseSession(
        user_id=current_user.id,
        product_name=session_in.product_name,
        category=session_in.category,
        price=session_in.price,
        status=SessionStatus.DRAFT,
    )
    db.add(session)
    await db.commit()
    await db.refresh(session)

    return SessionResponse.model_validate(session)


@router.get("", response_model=list[SessionResponse])
async def list_sessions(
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
    skip: int = 0,
    limit: int = 20,
):
    """获取用户的会话列表"""
    result = await db.execute(
        select(PurchaseSession)
        .where(PurchaseSession.user_id == current_user.id)
        .order_by(PurchaseSession.created_at.desc())
        .offset(skip)
        .limit(limit)
    )
    sessions = result.scalars().all()

    return [SessionResponse.model_validate(s) for s in sessions]


@router.get("/{session_id}", response_model=SessionResponse)
async def get_session(
    session_id: int = Path(..., description="会话 ID"),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """获取会话详情"""
    result = await db.execute(
        select(PurchaseSession)
        .where(
            PurchaseSession.id == session_id,
            PurchaseSession.user_id == current_user.id,
        )
    )
    session = result.scalar_one_or_none()

    if not session:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="会话不存在",
        )

    return SessionResponse.model_validate(session)


@router.post("/{session_id}/answers")
async def submit_answers(
    answers_in: AnswersSubmit,
    session_id: int = Path(..., description="会话 ID"),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """提交问卷答案"""
    # 验证会话归属
    session = await db.get(PurchaseSession, session_id)
    if not session or session.user_id != current_user.id:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="会话不存在",
        )

    # 删除旧答案
    await db.execute(
        select(SessionAnswer).where(SessionAnswer.session_id == session_id)
    )

    # 保存新答案
    for answer in answers_in.answers:
        session_answer = SessionAnswer(
            session_id=session_id,
            question_id=answer.question_id,
            answer_value=answer.answer_value,
            answer_text=answer.answer_text,
        )
        db.add(session_answer)

    await db.commit()

    return {"message": "答案已保存"}


@router.post("/{session_id}/submit", response_model=ScoreResultResponse)
async def submit_session(
    session_id: int = Path(..., description="会话 ID"),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """提交会话并计算评分"""
    session = await db.get(PurchaseSession, session_id)
    if not session or session.user_id != current_user.id:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="会话不存在",
        )

    # 计算评分
    service = SessionService(db)
    score_result = await service.calculate_score(session)

    # 更新会话状态
    session.status = SessionStatus.COMPLETED
    await db.commit()
    await db.refresh(session)

    return ScoreResultResponse.model_validate(score_result)


@router.get("/{session_id}/result", response_model=ScoreResultResponse)
async def get_result(
    session_id: int = Path(..., description="会话 ID"),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    """获取评分结果"""
    session = await db.get(PurchaseSession, session_id)
    if not session or session.user_id != current_user.id:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="会话不存在",
        )

    if not session.score_result:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="尚未提交评分",
        )

    return ScoreResultResponse.model_validate(session.score_result)
