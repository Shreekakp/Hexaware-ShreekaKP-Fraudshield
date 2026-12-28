from datetime import datetime
from decimal import Decimal

from entity.validation import require_in, require_non_blank, require_range

REVIEW_STATUSES = ("Pending", "Approved", "Rejected", "Escalated")


class FraudFlag:
    def __init__(self, flag_id=0, transaction_id=0, risk_score=None, reason=None,
                 flagged_at=None, review_status="Pending"):
        self._flag_id = flag_id
        self._transaction_id = transaction_id
        self._risk_score = Decimal("0")
        self._reason = ""
        self._flagged_at = None
        self._review_status = "Pending"
        if risk_score is not None:
            self.risk_score = risk_score
        if reason is not None:
            self.reason = reason
        if flagged_at is not None:
            self.flagged_at = flagged_at
        self.review_status = review_status

    @property
    def flag_id(self): return self._flag_id
    @flag_id.setter
    def flag_id(self, value): self._flag_id = value

    @property
    def transaction_id(self): return self._transaction_id
    @transaction_id.setter
    def transaction_id(self, value): self._transaction_id = value

    @property
    def risk_score(self): return self._risk_score
    @risk_score.setter
    def risk_score(self, value):
        self._risk_score = require_range(value, Decimal("0"), Decimal("100"), "RiskScore")

    @property
    def reason(self): return self._reason
    @reason.setter
    def reason(self, value): self._reason = require_non_blank(value, "Reason")

    @property
    def flagged_at(self): return self._flagged_at
    @flagged_at.setter
    def flagged_at(self, value):
        if not isinstance(value, datetime):
            raise ValueError("FlaggedAt must be a datetime")
        self._flagged_at = value

    @property
    def review_status(self): return self._review_status
    @review_status.setter
    def review_status(self, value):
        self._review_status = require_in(value, REVIEW_STATUSES, "ReviewStatus")

    def is_pending(self): return self._review_status == "Pending"

    def pending_for(self, now):
        """How long the flag has been waiting for review."""
        return now - self._flagged_at

    def __str__(self):
        return f"FraudFlag({self._flag_id}, txn {self._transaction_id}, {self._risk_score}, {self._review_status})"