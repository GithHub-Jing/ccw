"""SQLAlchemy 模型定义"""
from sqlalchemy import Boolean, DateTime, ForeignKey, Integer, String, Text, Numeric, Enum as SQLEnum
from sqlalchemy.orm import Mapped, mapped_column, relationship
from datetime import datetime
import enum

from app.core.db import Base


class User(Base):
    """用户表"""
    __tablename__ = "users"

    id: Mapped[int] = mapped_column(Integer, primary_key=True, index=True)
    email: Mapped[str] = mapped_column(String(255), unique=True, index=True, nullable=True)
    password_hash: Mapped[str] = mapped_column(String(255), nullable=True)
    is_anonymous: Mapped[bool] = mapped_column(Boolean, default=False)
    created_at: Mapped[datetime] = mapped_column(DateTime, default=datetime.utcnow)

    sessions: Mapped[list["PurchaseSession"]] = relationship(
        "PurchaseSession", back_populates="user", cascade="all, delete-orphan"
    )


class SessionStatus(str, enum.Enum):
    """会话状态"""
    DRAFT = "draft"
    SUBMITTED = "submitted"
    COMPLETED = "completed"


class PurchaseSession(Base):
    """购买分析会话表"""
    __tablename__ = "purchase_sessions"

    id: Mapped[int] = mapped_column(Integer, primary_key=True, index=True)
    user_id: Mapped[int] = mapped_column(ForeignKey("users.id"), index=True)
    product_name: Mapped[str] = mapped_column(String(255), nullable=False)
    category: Mapped[str] = mapped_column(String(100), nullable=True)
    price: Mapped[float] = mapped_column(Numeric(10, 2), nullable=True)
    status: Mapped[SessionStatus] = mapped_column(
        SQLEnum(SessionStatus), default=SessionStatus.DRAFT
    )
    created_at: Mapped[datetime] = mapped_column(DateTime, default=datetime.utcnow)
    updated_at: Mapped[datetime] = mapped_column(
        DateTime, default=datetime.utcnow, onupdate=datetime.utcnow
    )

    user: Mapped["User"] = relationship("User", back_populates="sessions")
    answers: Mapped[list["SessionAnswer"]] = relationship(
        "SessionAnswer", back_populates="session", cascade="all, delete-orphan"
    )
    score_result: Mapped["ScoreResult"] = relationship(
        "ScoreResult", back_populates="session", uselist=False
    )
    followups: Mapped[list["PurchaseFollowup"]] = relationship(
        "PurchaseFollowup", back_populates="session", cascade="all, delete-orphan"
    )


class SessionAnswer(Base):
    """问卷回答表"""
    __tablename__ = "session_answers"

    id: Mapped[int] = mapped_column(Integer, primary_key=True, index=True)
    session_id: Mapped[int] = mapped_column(ForeignKey("purchase_sessions.id"), index=True)
    question_id: Mapped[str] = mapped_column(String(100), index=True)
    answer_value: Mapped[int] = mapped_column(Integer, nullable=True)
    answer_text: Mapped[str] = mapped_column(Text, nullable=True)
    created_at: Mapped[datetime] = mapped_column(DateTime, default=datetime.utcnow)

    session: Mapped["PurchaseSession"] = relationship("PurchaseSession", back_populates="answers")


class ScoreResult(Base):
    """评分结果表"""
    __tablename__ = "score_results"

    id: Mapped[int] = mapped_column(Integer, primary_key=True, index=True)
    session_id: Mapped[int] = mapped_column(ForeignKey("purchase_sessions.id"), unique=True, index=True)
    mei_score: Mapped[int] = mapped_column(Integer, default=0)       # 魅值
    need_score: Mapped[int] = mapped_column(Integer, default=0)     # 需求值
    use_score: Mapped[int] = mapped_column(Integer, default=0)      # 使用值
    cost_score: Mapped[int] = mapped_column(Integer, default=0)     # 成本值
    alternative_score: Mapped[int] = mapped_column(Integer, default=0) # 替代值
    certainty_score: Mapped[int] = mapped_column(Integer, default=0) # 确定性
    rationality_index: Mapped[int] = mapped_column(Integer, default=0) # 理性指数
    recommendation: Mapped[str] = mapped_column(String(50))  # 推荐建议
    created_at: Mapped[datetime] = mapped_column(DateTime, default=datetime.utcnow)

    session: Mapped["PurchaseSession"] = relationship("PurchaseSession", back_populates="score_result")


class PurchaseFollowup(Base):
    """购买追踪表"""
    __tablename__ = "purchase_followups"

    id: Mapped[int] = mapped_column(Integer, primary_key=True, index=True)
    session_id: Mapped[int] = mapped_column(ForeignKey("purchase_sessions.id"), index=True)
    did_purchase: Mapped[bool] = mapped_column(Boolean, nullable=True)
    notes: Mapped[str] = mapped_column(Text, nullable=True)
    created_at: Mapped[datetime] = mapped_column(DateTime, default=datetime.utcnow)

    session: Mapped["PurchaseSession"] = relationship("PurchaseSession", back_populates="followups")
