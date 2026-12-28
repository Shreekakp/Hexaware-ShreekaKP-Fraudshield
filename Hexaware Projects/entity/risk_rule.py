from decimal import Decimal

from entity.validation import require_non_blank, require_positive_amount


class RiskRule:
    def __init__(self, rule_id=0, rule_name=None, threshold=None, active=True):
        self._rule_id = rule_id
        self._rule_name = ""
        self._threshold = Decimal("0")
        self._active = True
        if rule_name is not None:
            self.rule_name = rule_name
        if threshold is not None:
            self.threshold = threshold
        self.active = active

    @property
    def rule_id(self): return self._rule_id
    @rule_id.setter
    def rule_id(self, value): self._rule_id = value

    @property
    def rule_name(self): return self._rule_name
    @rule_name.setter
    def rule_name(self, value): self._rule_name = require_non_blank(value, "RuleName")

    @property
    def threshold(self): return self._threshold
    @threshold.setter
    def threshold(self, value): self._threshold = require_positive_amount(value, "Threshold")

    @property
    def active(self): return self._active
    @active.setter
    def active(self, value): self._active = bool(value)

    def __str__(self):
        return f"RiskRule({self._rule_id}, {self._rule_name}, {self._threshold}, active={self._active})"