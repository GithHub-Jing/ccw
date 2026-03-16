"""评分算法服务"""
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from typing import Dict

from app.models import PurchaseSession, SessionAnswer, ScoreResult, SessionStatus


class SessionService:
    """会话服务"""

    # 问题到分值的映射配置
    QUESTION_SCORE_MAP = {
        "mei": {
            # 魅值：值越高冲动越强
            "mei_1_choice": {"解决实际问题": 20, "看到广告/推荐": 60, "一时冲动": 90, "别人都有": 70},
            "mei_2_slider": lambda x: x,  # 直接使用滑块值
        },
        "need": {
            # 需求值：值越高需求越真实
            "need_1_choice": {"每天都会遇到": 100, "每周几次": 70, "偶尔遇到": 40, "很少遇到": 10},
            "need_2_slider": lambda x: x,
        },
        "use": {
            # 使用值：值越高使用频率越高
            "use_1_choice": {"每天使用": 100, "每周使用": 70, "偶尔使用": 40, "很少使用": 10},
        },
        "cost": {
            # 成本值：值越高成本越高
            "cost_1_choice": {"< 5%": 20, "5-10%": 50, "10-20%": 75, "> 20%": 100},
            "cost_2_choice": {"不需要": 10, "需要少量投入": 40, "需要较多投入": 70, "需要大量投入": 100},
        },
        "alternative": {
            # 替代值：值越高越容易替代
            "alternative_1_choice": {"完全不能": 10, "很难替代": 30, "部分可以替代": 60, "容易替代": 90},
        },
        "certainty": {
            # 确定性：值越高效果越可靠
            "certainty_1_slider": lambda x: x,
        },
    }

    @staticmethod
    def _calculate_category_score(
        answers: list[SessionAnswer], category: str
    ) -> int:
        """计算类别分值"""
        total_score = 0
        total_weight = 0

        score_map = SessionService.QUESTION_SCORE_MAP.get(category, {})

        for answer in answers:
            if not answer.question_id.startswith(category):
                continue

            question_key = f"{answer.question_id}_{answer.answer_text and 'text' or 'choice' or 'slider'}"
            if answer.answer_text and "_text" in question_key:
                question_key = question_key.replace("_text", "_choice")

            weight = 1.0  # 默认权重

            if question_key in score_map:
                mapping = score_map[question_key]
                if callable(mapping):
                    score = mapping(answer.answer_value or 0)
                else:
                    score = mapping.get(answer.answer_text, 0) if answer.answer_text else 0
            elif "_slider" in question_key:
                score = answer.answer_value or 0
            else:
                score = 0

            total_score += score * weight
            total_weight += weight

        if total_weight == 0:
            return 0

        return int(total_score / total_weight)

    @staticmethod
    def _get_recommendation(rationality_index: int) -> str:
        """根据理性指数获取购买建议"""
        if rationality_index > 40:
            return "推荐购买"
        elif rationality_index >= 10:
            return "建议等待"
        elif rationality_index >= 0:
            return "建议寻找替代"
        else:
            return "不建议购买"

    async def calculate_score(
        self, session: PurchaseSession
    ) -> ScoreResult:
        """计算评分"""
        from sqlalchemy import select

        # 获取所有答案
        result = await select(SessionAnswer).where(
            SessionAnswer.session_id == session.id
        )
        answers = (await self.db.execute(result)).scalars().all()

        # 计算各类分值
        mei_score = self._calculate_category_score(answers, "mei")
        need_score = self._calculate_category_score(answers, "need")
        use_score = self._calculate_category_score(answers, "use")
        cost_score = self._calculate_category_score(answers, "cost")
        alternative_score = self._calculate_category_score(answers, "alternative")
        certainty_score = self._calculate_category_score(answers, "certainty")

        # 计算理性指数
        # 公式：理性指数 = 需求值 × 使用值 × 确定性 - 魅值 × 成本值 × 替代值
        # 归一化处理：将 0-100 的分值转换为 0-1 计算，再映射到 -100~100
        need_norm = need_score / 100
        use_norm = use_score / 100
        certainty_norm = certainty_score / 100
        mei_norm = mei_score / 100
        cost_norm = cost_score / 100
        alternative_norm = alternative_score / 100

        # 动力因素（正向）
        motivation = need_norm * use_norm * certainty_norm * 3

        # 阻力因素（负向）
        resistance = mei_norm * cost_norm * alternative_norm * 1.5

        # 理性指数：映射到 -100 ~ 100
        rationality_index = int((motivation - resistance) * 100)

        # 限制范围
        rationality_index = max(-100, min(100, rationality_index))

        # 获取建议
        recommendation = self._get_recommendation(rationality_index)

        # 创建评分结果
        score_result = ScoreResult(
            session_id=session.id,
            mei_score=mei_score,
            need_score=need_score,
            use_score=use_score,
            cost_score=cost_score,
            alternative_score=alternative_score,
            certainty_score=certainty_score,
            rationality_index=rationality_index,
            recommendation=recommendation,
        )

        self.db.add(score_result)
        await self.db.flush()

        return score_result


class SessionService:
    """会话服务"""

    def __init__(self, db: AsyncSession):
        self.db = db

    # 静态配置
    QUESTION_SCORE_MAP = {
        "mei": {
            "mei_1": {"解决实际问题": 20, "看到广告/推荐": 60, "一时冲动": 90, "别人都有": 70},
            "mei_2": lambda x: x,
        },
        "need": {
            "need_1": {"每天都会遇到": 100, "每周几次": 70, "偶尔遇到": 40, "很少遇到": 10},
            "need_2": lambda x: x,
        },
        "use": {
            "use_1": {"每天使用": 100, "每周使用": 70, "偶尔使用": 40, "很少使用": 10},
        },
        "cost": {
            "cost_1": {"< 5%": 20, "5-10%": 50, "10-20%": 75, "> 20%": 100},
            "cost_2": {"不需要": 10, "需要少量投入": 40, "需要较多投入": 70, "需要大量投入": 100},
        },
        "alternative": {
            "alternative_1": {"完全不能": 10, "很难替代": 30, "部分可以替代": 60, "容易替代": 90},
        },
        "certainty": {
            "certainty_1": lambda x: x,
        },
    }

    def _calculate_category_score(
        self, answers: list[SessionAnswer], category: str
    ) -> int:
        """计算类别分值"""
        category_answers = [a for a in answers if a.question_id.startswith(category)]
        if not category_answers:
            return 0

        score_map = self.QUESTION_SCORE_MAP.get(category, {})
        total_score = 0
        count = 0

        for answer in category_answers:
            question_key = answer.question_id.split("_")[0] + "_" + answer.question_id.split("_")[1]
            mapping = score_map.get(answer.question_id)

            if mapping is None and len(answer.question_key.split("_")) >= 2:
                base_key = "_".join(answer.question_id.split("_")[:2])
                mapping = score_map.get(base_key)

            if callable(mapping):
                score = mapping(answer.answer_value or 0)
            elif isinstance(mapping, dict) and answer.answer_text:
                score = mapping.get(answer.answer_text, 0)
            else:
                score = 0

            total_score += score
            count += 1

        return int(total_score / count) if count > 0 else 0

    def _get_recommendation(self, rationality_index: int) -> str:
        """获取购买建议"""
        if rationality_index > 40:
            return "推荐购买"
        elif rationality_index >= 10:
            return "建议等待"
        elif rationality_index >= 0:
            return "建议寻找替代"
        else:
            return "不建议购买"

    async def calculate_score(self, session: PurchaseSession) -> ScoreResult:
        """计算评分"""
        from sqlalchemy import select

        result = await self.db.execute(
            select(SessionAnswer).where(SessionAnswer.session_id == session.id)
        )
        answers = list(result.scalars().all())

        # 计算各类分值
        mei_score = self._calculate_category_score(answers, "mei")
        need_score = self._calculate_category_score(answers, "need")
        use_score = self._calculate_category_score(answers, "use")
        cost_score = self._calculate_category_score(answers, "cost")
        alternative_score = self._calculate_category_score(answers, "alternative")
        certainty_score = self._calculate_category_score(answers, "certainty")

        # 计算理性指数
        need_norm = need_score / 100
        use_norm = use_score / 100
        certainty_norm = certainty_score / 100
        mei_norm = mei_score / 100
        cost_norm = cost_score / 100
        alternative_norm = alternative_score / 100

        motivation = need_norm * use_norm * certainty_norm * 3
        resistance = mei_norm * cost_norm * alternative_norm * 1.5
        rationality_index = max(-100, min(100, int((motivation - resistance) * 100)))

        recommendation = self._get_recommendation(rationality_index)

        score_result = ScoreResult(
            session_id=session.id,
            mei_score=mei_score,
            need_score=need_score,
            use_score=use_score,
            cost_score=cost_score,
            alternative_score=alternative_score,
            certainty_score=certainty_score,
            rationality_index=rationality_index,
            recommendation=recommendation,
        )

        self.db.add(score_result)
        await self.db.flush()

        return score_result
