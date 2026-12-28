from datetime import datetime, timedelta
from entity.card import Card
from entity.customer import Customer
from entity.fraud_flag import FraudFlag
from entity.merchant import Merchant
from entity.payment_instrument import create_instrument, score_all
from entity.risk_rule import RiskRule
from entity.transaction import Transaction


def section(title):
    print(f"\n=== {title} ===")


def main():
    section("1. Creating objects (default and parameterised constructors)")
    empty = Customer()
    print("Default constructor :", empty)
    customer = Customer(1, "Aarav", "Sharma", "aarav.sharma@example.com")
    card = Card(1, 1, "**** **** **** 1001")
    merchant = Merchant(5, "VoltElectro", "Electronics")
    txn = Transaction(200, 1, 5, "49.99", datetime(2026, 12, 18, 14, 5, 10))
    flag = FraudFlag(1, 200, 72.5, "Velocity exceeded", datetime(2026, 12, 18, 14, 5, 11))
    rule = RiskRule(1, "Max transactions per minute", 5)
    for obj in (customer, card, merchant, txn, flag, rule):
        print(obj)

    section("2. Domain behaviour")
    card.block()
    print("After block()       :", card, "| is_blocked =", card.is_blocked())
    card.unblock()
    print("After unblock()     :", card, "| is_blocked =", card.is_blocked())
    window_start = datetime(2026, 12, 18, 14, 5, 0)
    print("Inside 1-minute window:", txn.is_within_window(window_start, window_start + timedelta(minutes=1)))
    print("Flag pending for    :", flag.pending_for(datetime(2026, 12, 18, 14, 20, 11)))

    section("3. Polymorphism: scoring a mixed list, base score 50")
    mixed = [
        create_instrument("credit", Card(1, 1, "**** **** **** 1001")),
        create_instrument("debit", Card(2, 2, "**** **** **** 1002")),
        create_instrument("credit", Card(3, 3, "**** **** **** 1003")),
    ]
    for instrument, scored in score_all(mixed, 50):
        print(f"{str(instrument):<32} weight {instrument.risk_weight()} -> score {scored}")

    section("4. Validation: every bad value is rejected")
    bad_actions = [
        ("Negative amount", lambda: Transaction(amount=-5)),
        ("Zero amount", lambda: Transaction(amount=0)),
        ("Email without @", lambda: Customer(email="not-an-email")),
        ("Blank first name", lambda: Customer(first_name="   ")),
        ("Risk score 150", lambda: FraudFlag(risk_score=150)),
        ("Card status Frozen", lambda: Card(status="Frozen")),
        ("Unknown card kind", lambda: create_instrument("prepaid", card)),
    ]
    for label, action in bad_actions:
        try:
            action()
            print(f"{label:<20} -> NOT rejected (this is a bug)")
        except ValueError as error:
            print(f"{label:<20} -> rejected: {error}")


if __name__ == "__main__":
    main()