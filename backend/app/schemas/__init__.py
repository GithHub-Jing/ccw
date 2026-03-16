"""Pydantic Schemas 定义"""
from datetime import datetime
from typing import Optional, List
from pydantic import BaseModel, EmailStr, Field

from .models import SessionStatus


# ===== Auth Schemas =====
class UserBase(BaseModel):
    email: Optional[EmailStr] = None


class UserRegister(UserBase):
    password: str = Field(..., min_length=6, max_length=100)


class UserLogin(UserBase):
    password: str


class UserResponse(BaseModel):
    id: int
    email: Optional[str]
    is_anonymous: bool
    created_at: datetime

    class Config:
        from_attributes = True


class TokenResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"
    user: UserResponse


# ===== Question Schemas =====
class QuestionSchema(BaseModel):
    id: str
    text: str
    type: str  # "choice", "text", "slider"
    options: Optional[List[str]] = None
    min_value: Optional[int] = 1
    max_value: Optional[int] = 100
    weight: float = 1.0
    category: str  # "mei", "need", "use", "cost", "alternative", "certainty"


class QuestionsResponse(BaseModel):
    questions: List[QuestionSchema]


class AnswerSubmit(BaseModel):
    question_id: str
    answer_value: Optional[int] = None
    answer_text: Optional[str] = None


class AnswersSubmit(BaseModel):
    answers: List[AnswerSubmit]


# ===== Session Schemas =====
class SessionCreate(BaseModel):
    product_name: str
    category: Optional[str] = None
    price: Optional[float] = None


class SessionResponse(BaseModel):
    id: int
    product_name: str
    category: Optional[str]
    price: Optional[float]
    status: SessionStatus
    created_at: datetime

    class Config:
        from_attributes = True


# ===== Score Schemas =====
class ScoreResultResponse(BaseModel):
    id: int
    session_id: int
    mei_score: int
    need_score: int
    use_score: int
    cost_score: int
    alternative_score: int
    certainty_score: int
    rationality_index: int
    recommendation: str
    created_at: datetime

    class Config:
        from_attributes = True


class SessionWithResponse(SessionResponse):
    """包含评分结果的完整会话响应"""
    score_result: Optional[ScoreResultResponse] = None


# ===== Followup Schemas =====
class FollowupCreate(BaseModel):
    did_purchase: Optional[bool] = None
    notes: Optional[str] = None


class FollowupResponse(BaseModel):
    id: int
    session_id: int
    did_purchase: Optional[bool]
    notes: Optional[str]
    created_at: datetime

    class Config:
        from_attributes = True


# ===== History Schemas =====
class HistoryResponse(BaseModel):
    sessions: List[SessionWithResponse]
    total: int
    page: int
    limit: int
