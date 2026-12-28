from entity.validation import require_in, require_non_blank

CARD_STATUSES = ("Active", "Blocked")


class Card:
    def __init__(self, card_id=0, customer_id=0, card_number_masked=None, status="Active"):
        self._card_id = card_id
        self._customer_id = customer_id
        self._card_number_masked = ""
        self._status = "Active"
        if card_number_masked is not None:
            self.card_number_masked = card_number_masked
        self.status = status

    @property
    def card_id(self): return self._card_id
    @card_id.setter
    def card_id(self, value): self._card_id = value

    @property
    def customer_id(self): return self._customer_id
    @customer_id.setter
    def customer_id(self, value): self._customer_id = value

    @property
    def card_number_masked(self): return self._card_number_masked
    @card_number_masked.setter
    def card_number_masked(self, value):
        self._card_number_masked = require_non_blank(value, "CardNumberMasked")

    @property
    def status(self): return self._status
    @status.setter
    def status(self, value): self._status = require_in(value, CARD_STATUSES, "Card status")

    def is_blocked(self): return self._status == "Blocked"
    def block(self): self._status = "Blocked"
    def unblock(self): self._status = "Active"

    def __str__(self):
        return f"Card({self._card_id}, {self._card_number_masked}, {self._status})"