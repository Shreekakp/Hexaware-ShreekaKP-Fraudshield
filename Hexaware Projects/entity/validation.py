from decimal import Decimal, InvalidOperation


def require_non_blank(value, field):
    if value is None or not str(value).strip():
        raise ValueError(f"{field} must not be blank")
    return str(value).strip()


def require_in(value, allowed, field):
    if value not in allowed:
        raise ValueError(f"{field} must be one of {list(allowed)}, got '{value}'")
    return value


def require_positive_amount(value, field="Amount"):
    try:
        amount = Decimal(str(value))
    except InvalidOperation:
        raise ValueError(f"{field} must be a number") from None
    if amount <= 0:
        raise ValueError(f"{field} must be greater than 0")
    return amount


def require_range(value, low, high, field):
    try:
        number = Decimal(str(value))
    except InvalidOperation:
        raise ValueError(f"{field} must be a number") from None
    if not low <= number <= high:
        raise ValueError(f"{field} must be between {low} and {high}, got {number}")
    return number


def require_email(value):
    email = require_non_blank(value, "Email")
    if "@" not in email or "." not in email.split("@")[-1]:
        raise ValueError(f"Email '{email}' is not a valid address")
    return email