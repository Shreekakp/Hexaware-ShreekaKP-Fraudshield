from entity.validation import require_non_blank


class Merchant:
    def __init__(self, merchant_id=0, merchant_name=None, category=None):
        self._merchant_id = merchant_id
        self._merchant_name = self._category = ""
        if merchant_name is not None:
            self.merchant_name = merchant_name
        if category is not None:
            self.category = category

    @property
    def merchant_id(self): return self._merchant_id
    @merchant_id.setter
    def merchant_id(self, value): self._merchant_id = value

    @property
    def merchant_name(self): return self._merchant_name
    @merchant_name.setter
    def merchant_name(self, value): self._merchant_name = require_non_blank(value, "MerchantName")

    @property
    def category(self): return self._category
    @category.setter
    def category(self, value): self._category = require_non_blank(value, "Category")

    def __str__(self):
        return f"Merchant({self._merchant_id}, {self._merchant_name}, {self._category})"