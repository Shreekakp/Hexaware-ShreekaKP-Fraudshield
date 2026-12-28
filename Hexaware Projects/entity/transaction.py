from datetime import datetime
from decimal import Decimal

from entity.validation import require_in, require_positive_amount

TXN_STATUSES = ("Pending", "Approved", "Flagged", "Declined")


class Transaction:
    def __init__(self, transaction_id=0, card_id=0, merchant_id=0, amount=None,
                 occurred_at=None, status="Pending"):
        self._transaction_id = transaction_id
        self._card_id = card_id
        self._merchant_id = merchant_id
        self._amount = Decimal("0")
        self._occurred_at = None
        self._status = "Pending"
        if amount is not None:
            self.amount = amount
        if occurred_at is not None:
            self.occurred_at = occurred_at
        self.status = status

    @property
    def transaction_id(self): return self._transaction_id
    @transaction_id.setter
    def transaction_id(self, value): self._transaction_id = value

    @property
    def card_id(self): return self._card_id
    @card_id.setter
    def card_id(self, value): self._card_id = value

    @property
    def merchant_id(self): return self._merchant_id
    @merchant_id.setter
    def merchant_id(self, value): self._merchant_id = value

    @property
    def amount(self): return self._amount
    @amount.setter
    def amount(self, value): self._amount = require_positive_amount(value)

    @property
    def occurred_at(self): return self._occurred_at
    @occurred_at.setter
    def occurred_at(self, value):
        if not isinstance(value, datetime):
            raise ValueError("OccurredAt must be a datetime")
        self._occurred_at = value

    @property
    def status(self): return self._status
    @status.setter
    def status(self, value): self._status = require_in(value, TXN_STATUSES, "Transaction status")

    def is_within_window(self, start, end):
        return self._occurred_at is not None and start <= self._occurred_at <= end

    def __str__(self):
        return (f"Transaction({self._transaction_id}, card {self._card_id}, "
                f"{self._amount}, {self._status})")