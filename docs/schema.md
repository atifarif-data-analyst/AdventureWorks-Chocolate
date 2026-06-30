# Database Schema — Adventure Chocolate Works (AWC)

The dataset models a chocolate-bar distributor's sales across six countries,
33 salespeople, and 22 products, covering **January 2021 – March 2022**.

## Entity-Relationship Diagram

```mermaid
erDiagram
    GEO ||--o{ SALES : "located in"
    PEOPLE ||--o{ SALES : "sold by"
    PRODUCTS ||--o{ SALES : "of product"

    GEO {
        TEXT GeoID PK
        TEXT Geo
        TEXT Region
    }
    PEOPLE {
        TEXT Salesperson
        TEXT SPID PK
        TEXT Team
        TEXT Location
    }
    PRODUCTS {
        TEXT PID PK
        TEXT Product
        TEXT Category
        TEXT Size
        REAL Cost_per_box
    }
    SALES {
        TEXT SPID FK
        TEXT GeoID FK
        TEXT PID FK
        TEXT SaleDate
        REAL Amount
        INTEGER Customers
        INTEGER Boxes
    }
```

## Tables

### `geo` — geography lookup (6 rows)
| Column | Type | Description |
|--------|------|-------------|
| GeoID  | TEXT (PK) | Surrogate key, e.g. `G1` |
| Geo    | TEXT | Country name (India, USA, UK, Australia, Canada, New Zealand) |
| Region | TEXT | APAC, Americas, or Europe |

### `people` — salesperson dimension (33 rows)
| Column | Type | Description |
|--------|------|-------------|
| Salesperson | TEXT | Full name |
| SPID | TEXT (PK) | Salesperson ID, e.g. `SP01` |
| Team | TEXT | Sales team (Yummies, Jucies, Delish, etc.) |
| Location | TEXT | Home office city |

### `products` — product dimension (22 rows)
| Column | Type | Description |
|--------|------|-------------|
| PID | TEXT (PK) | Product ID, e.g. `P01` |
| Product | TEXT | Product name |
| Category | TEXT | Bars, Bites, or Other |
| Size | TEXT | LARGE / MEDIUM / SMALL |
| Cost_per_box | REAL | Unit cost of one box (used for profit calc) |

### `sales` — fact table (7,617 rows)
| Column | Type | Description |
|--------|------|-------------|
| SPID | TEXT (FK → people) | Who made the sale |
| GeoID | TEXT (FK → geo) | Where it was sold |
| PID | TEXT (FK → products) | What was sold |
| SaleDate | TEXT | Date of sale (`YYYY-MM-DD HH:MM:SS`) |
| Amount | REAL | Revenue for the transaction |
| Customers | INTEGER | Number of customers |
| Boxes | INTEGER | Number of boxes sold |

## Derived metric

Gross profit is not stored; it is computed in the queries as:

```
GrossProfit = Amount − (Boxes × Cost_per_box)
```

## Notes on portability

Examples are written in **SQLite** so the repo runs with zero setup. The only
engine-specific function is date truncation:

| Engine | Month bucket |
|--------|--------------|
| SQLite | `strftime('%Y-%m', SaleDate)` |
| PostgreSQL | `to_char(SaleDate, 'YYYY-MM')` |
| SQL Server | `FORMAT(SaleDate, 'yyyy-MM')` |
| MySQL 8+ | `DATE_FORMAT(SaleDate, '%Y-%m')` |

Window functions and CTEs used in the advanced queries are supported by all of
the above.
