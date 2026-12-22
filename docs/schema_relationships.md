# Schema relationships

```mermaid
erDiagram
    COMPANY ||--o{ COMPANY_SIC : classified_by
    SIC_LOOKUP ||--o{ COMPANY_SIC : describes
    COMPANY ||--o{ PREVIOUS_NAMES : had
    COMPANY {
        varchar company_number PK
        varchar company_name
        varchar company_category
        varchar company_status
        date incorporation_date
        date dissolution_date
        varchar reg_address_post_town
    }
    SIC_LOOKUP {
        varchar sic_code PK
        varchar sic_description
    }
    COMPANY_SIC {
        varchar company_number PK,FK
        tinyint sic_rank PK
        varchar sic_code FK
    }
    PREVIOUS_NAMES {
        varchar company_number PK,FK
        date change_date PK
        varchar previous_company_name
    }
```

Address attributes remain on `company` in the supplied DDL for simpler regional queries. Treat the diagram as a representation of the SQL schema; review it if the schema changes.
