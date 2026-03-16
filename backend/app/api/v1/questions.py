"""问卷 API 路由"""
from fastapi import APIRouter
from typing import List

from app.schemas import QuestionSchema, QuestionsResponse

router = APIRouter()

# 预定义问题题库
QUESTIONS_DB = [
    # 魅值（诱惑程度）
    {
        "id": "mei_1",
        "text": "为什么想买这个商品？",
        "type": "choice",
        "options": ["解决实际问题", "看到广告/推荐", "一时冲动", "别人都有"],
        "weight": 1.0,
        "category": "mei",
    },
    {
        "id": "mei_2",
        "text": "购买欲望有多强？",
        "type": "slider",
        "min_value": 1,
        "max_value": 100,
        "weight": 1.0,
        "category": "mei",
    },

    # 需求值（问题真实程度）
    {
        "id": "need_1",
        "text": "这个问题出现的频率是？",
        "type": "choice",
        "options": ["每天都会遇到", "每周几次", "偶尔遇到", "很少遇到"],
        "weight": 1.0,
        "category": "need",
    },
    {
        "id": "need_2",
        "text": "这个问题对你影响有多大？",
        "type": "slider",
        "min_value": 1,
        "max_value": 100,
        "weight": 1.0,
        "category": "need",
    },

    # 使用值（使用频率）
    {
        "id": "use_1",
        "text": "预计使用频率是？",
        "type": "choice",
        "options": ["每天使用", "每周使用", "偶尔使用", "很少使用"],
        "weight": 1.0,
        "category": "use",
    },

    # 成本值（购买成本）
    {
        "id": "cost_1",
        "text": "价格占你月收入的比例？",
        "type": "choice",
        "options": ["< 5%", "5-10%", "10-20%", "> 20%"],
        "weight": 1.0,
        "category": "cost",
    },
    {
        "id": "cost_2",
        "text": "除了价格，还需要其他投入吗？（时间、精力、学习成本等）",
        "type": "choice",
        "options": ["不需要", "需要少量投入", "需要较多投入", "需要大量投入"],
        "weight": 0.8,
        "category": "cost",
    },

    # 替代值（替代难度）
    {
        "id": "alternative_1",
        "text": "能否用其他方式解决同样的问题？",
        "type": "choice",
        "options": ["完全不能", "很难替代", "部分可以替代", "容易替代"],
        "weight": 1.0,
        "category": "alternative",
    },

    # 确定性（效果可靠度）
    {
        "id": "certainty_1",
        "text": "这个商品的效果有多可靠？",
        "type": "slider",
        "min_value": 1,
        "max_value": 100,
        "weight": 1.0,
        "category": "certainty",
    },
]


@router.get("", response_model=QuestionsResponse)
async def get_questions(
    category: str = None,
):
    """获取问题列表"""
    questions = QUESTIONS_DB

    if category:
        questions = [q for q in questions if q["category"] == category]

    return QuestionsResponse(
        questions=[QuestionSchema(**q) for q in questions]
    )
