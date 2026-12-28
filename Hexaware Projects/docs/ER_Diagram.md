# FraudShield ER Diagram

```mermaid
erDiagram
    Customer ||--o{ Card : has
    Card ||--o{ Transaction : makes
    Merchant ||--o{ Transaction : receives
    Transaction ||--o{ FraudFlag : raises

    Customer {
        int CustomerID PK
        varchar FirstName
        varchar LastName
        varchar Email UK
    }

    Card {
        int CardID PK
        int CustomerID FK
        varchar CardNumberMasked
        varchar Status
    }

    Merchant {
        int MerchantID PK
        varchar MerchantName
        varchar Category
    }

    Transaction {
        bigint TransactionID PK
        int CardID FK
        int MerchantID FK
        decimal Amount
        datetime OccurredAt
        varchar Status
    }

    FraudFlag {
        int FlagID PK
        bigint TransactionID FK
        decimal RiskScore
        varchar Reason
        datetime FlaggedAt
        varchar ReviewStatus
    }

    RiskRule {
        int RuleID PK
        varchar RuleName
        decimal Threshold
        boolean Active
    }
```