from abc import ABC, abstractmethod

from entity.card import Card

CREDIT_WEIGHT = 1.2   # credit cards are riskier: the thief spends the bank's money
DEBIT_WEIGHT = 1.0


class PaymentInstrument(ABC):
    """Abstract base class: every instrument knows its own risk weight."""

    def __init__(self, card_id, card_number_masked):
        self._card_id = card_id
        self._card_number_masked = card_number_masked

    @property
    def card_id(self): return self._card_id

    @property
    def card_number_masked(self): return self._card_number_masked

    @abstractmethod
    def risk_weight(self):
        """Multiplier applied to a base risk score."""

    def score(self, base_score):
        return round(base_score * self.risk_weight(), 2)

    def __str__(self):
        return f"{type(self).__name__}({self._card_number_masked})"


class CreditCard(PaymentInstrument):
    def risk_weight(self): return CREDIT_WEIGHT


class DebitCard(PaymentInstrument):
    def risk_weight(self): return DEBIT_WEIGHT


_KINDS = {"credit": CreditCard, "debit": DebitCard}


def create_instrument(kind, card: Card):
    """Factory: the only place that chooses a type. Scoring code never checks types."""
    try:
        return _KINDS[kind.lower()](card.card_id, card.card_number_masked)
    except KeyError:
        raise ValueError(f"Unknown card kind '{kind}'. Use 'credit' or 'debit'.") from None


def score_all(instruments, base_score):
    """Polymorphism: no isinstance, no if/else on the type."""
    return [(i, i.score(base_score)) for i in instruments]