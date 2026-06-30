# Data Dictionary

Detailed field reference for the four source CSV files. All files are
**semicolon (`;`) delimited** with a quoted header row.

## geo.csv
| Field | Example | Notes |
|-------|---------|-------|
| GeoID | `G1` | Primary key |
| Geo | `India` | Country name |
| Region | `APAC` | One of: APAC, Americas, Europe |

## people.csv
| Field | Example | Notes |
|-------|---------|-------|
| Salesperson | `Barr Faughny` | Full name |
| SPID | `SP01` | Primary key |
| Team | `Yummies` | Sales team grouping |
| Location | `Hyderabad` | Office city |

## products.csv
| Field | Example | Notes |
|-------|---------|-------|
| PID | `P01` | Primary key |
| Product | `Milk Bars` | Product name |
| Category | `Bars` | One of: Bars, Bites, Other |
| Size | `LARGE` | LARGE / MEDIUM / SMALL |
| Cost_per_box | `1.52` | Decimal; cost of a single box |

## sales.csv
| Field | Example | Notes |
|-------|---------|-------|
| SPID | `SP01` | Foreign key → people.SPID |
| GeoID | `G4` | Foreign key → geo.GeoID |
| PID | `P04` | Foreign key → products.PID |
| SaleDate | `2021-01-01 00:00:00` | Timestamp; time portion is always midnight |
| Amount | `8414` | Transaction revenue |
| Customers | `276` | Customer count for the transaction |
| Boxes | `495` | Boxes sold in the transaction |

## Row counts
| Table | Rows |
|-------|-----:|
| geo | 6 |
| people | 33 |
| products | 22 |
| sales | 7,617 |
