# Directus + PostGIS Prototype — EV Charging Infrastructure

## Goal
Build a full prototype demonstrating Directus headless CMS connected to an **existing** PostGIS database, managing EV charging station infrastructure in France.

## Use Case
Management of electric vehicle charging infrastructure with geospatial data:
- Charging stations (points)
- Operators (business entities)
- Charging sessions (time-series data)
- Coverage zones (polygons)

## Database Schema

### Table: `operateurs` (Operators)
| Column | Type | Description |
|--------|------|-------------|
| id | SERIAL PK | |
| nom | VARCHAR(255) | Operator name |
| contact_email | VARCHAR(255) | Contact email |
| telephone | VARCHAR(20) | Phone |
| site_web | VARCHAR(255) | Website |
| logo_url | VARCHAR(500) | Logo URL |
| created_at | TIMESTAMPTZ | Creation date |

### Table: `stations` (Charging Stations)
| Column | Type | Description |
|--------|------|-------------|
| id | SERIAL PK | |
| nom | VARCHAR(255) | Station name |
| adresse | TEXT | Address |
| ville | VARCHAR(100) | City |
| code_postal | VARCHAR(10) | Postal code |
| position | GEOMETRY(Point, 4326) | Geographic point |
| puissance_kw | DECIMAL(10,2) | Power in kW |
| nombre_bornes | INTEGER | Number of charging points |
| type_prise | VARCHAR(100) | Connector type (Type2, CCS, CHAdeMO) |
| statut | VARCHAR(50) | Status (active, maintenance, hors_service) |
| operateur_id | INTEGER FK | Reference to operateurs |
| mise_en_service | DATE | Commissioning date |
| created_at | TIMESTAMPTZ | |

### Table: `sessions_de_charge` (Charging Sessions)
| Column | Type | Description |
|--------|------|-------------|
| id | SERIAL PK | |
| station_id | INTEGER FK | Reference to stations |
| debut | TIMESTAMPTZ | Session start |
| fin | TIMESTAMPTZ | Session end |
| energie_kwh | DECIMAL(10,3) | Energy delivered (kWh) |
| duree_minutes | INTEGER | Duration in minutes |
| type_vehicule | VARCHAR(100) | Vehicle type |
| cout_euros | DECIMAL(8,2) | Cost in EUR |
| created_at | TIMESTAMPTZ | |

### Table: `zones_de_couverture` (Coverage Zones)
| Column | Type | Description |
|--------|------|-------------|
| id | SERIAL PK | |
| operateur_id | INTEGER FK | Reference to operateurs |
| nom | VARCHAR(255) | Zone name |
| description | TEXT | Zone description |
| perimetre | GEOMETRY(Polygon, 4326) | Geographic polygon |
| population_couverte | INTEGER | Covered population |
| created_at | TIMESTAMPTZ | |

## Architecture

```
┌─────────────┐     ┌──────────────┐     ┌──────────────┐
│  Frontend    │────▶│   Directus   │────▶│   PostGIS    │
│  (Leaflet)  │     │   (CMS API)  │     │  (PostgreSQL)│
│  Port 3000  │     │  Port 8055   │     │  Port 5432   │
└─────────────┘     └──────────────┘     └──────────────┘
```

## Docker Compose Services
1. **postgis** — `postgis/postgis:16-3.4` — Database with init scripts
2. **directus** — `directus/directus:11` — Headless CMS
3. **frontend** — Simple HTML/JS with Leaflet map

## Data Population
- 5 operators (real-ish French companies)
- ~50 charging stations across major French cities
- ~200 charging sessions (historical data)
- 5 coverage zone polygons

## Directus Configuration
- Connects to the existing PostGIS database
- Auto-discovers existing tables
- Map interface for geospatial columns
- Relations configured (operateurs → stations, stations → sessions)
- Admin user created on first boot
