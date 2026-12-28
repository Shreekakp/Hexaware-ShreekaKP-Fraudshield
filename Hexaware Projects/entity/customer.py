from entity.validation import require_email, require_non_blank


class Customer:
    def __init__(self, customer_id=0, first_name=None, last_name=None, email=None):
        self._customer_id = customer_id
        self._first_name = self._last_name = self._email = ""
        if first_name is not None:
            self.first_name = first_name
        if last_name is not None:
            self.last_name = last_name
        if email is not None:
            self.email = email

    @property
    def customer_id(self): return self._customer_id
    @customer_id.setter
    def customer_id(self, value): self._customer_id = value

    @property
    def first_name(self): return self._first_name
    @first_name.setter
    def first_name(self, value): self._first_name = require_non_blank(value, "FirstName")

    @property
    def last_name(self): return self._last_name
    @last_name.setter
    def last_name(self, value): self._last_name = require_non_blank(value, "LastName")

    @property
    def email(self): return self._email
    @email.setter
    def email(self, value): self._email = require_email(value)

    def full_name(self):
        return f"{self._first_name} {self._last_name}"

    def __str__(self):
        return f"Customer({self._customer_id}, {self.full_name()}, {self._email})"