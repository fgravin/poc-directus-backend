# Prototype Directus + PostGIS — Infrastructure de Recharge EV

Prototype demonstrating **Directus headless CMS** connected to an **existing PostGIS database** managing electric vehicle charging infrastructure in France.

## Architecture

```
┌─────────────────┐     ┌──────────────────┐     ┌──────────────────┐
│   Frontend       │────▶│    Directus       │────▶│    PostGIS        │
│   (Leaflet)      │     │    (CMS + API)    │     │   (PostgreSQL)    │
│   localhost:3000  │     │  localhost:8055   │     │  localhost:5432   │
└─────────────────┘     └──────────────────┘     └──────────────────┘
```

## Quick Start

```bash
docker compose up -d
```

Wait ~30 seconds for initialization, then:

| Service    | URL                          | Credentials             |
|-----------|------------------------------|-------------------------|
| Directus  | http://localhost:8055        | admin@example.com / admin123 |
| Frontend  | http://localhost:3000        | —                       |
| PostGIS   | localhost:5432               | postgres / postgres     |

## Database Schema

4 tables with geospatial data (PostGIS/SRID 4326):

- **operateurs** — 5 charging network operators (Ionity, TotalEnergies, Engie, Freshmile, Allego)
- **stations** — 50 charging stations with `GEOMETRY(Point)` across 14 French cities
- **sessions_de_charge** — 200 charging sessions (time-series data)
- **zones_de_couverture** — 5 coverage areas with `GEOMETRY(Polygon)`

## Directus Setup (first time)

After `docker compose up`, Directus auto-discovers the existing tables. To configure:

### 1. Enable Public API Access

1. Go to **Settings** > **Access Policies** > **Public**
2. Enable read access on all 4 tables (`operateurs`, `stations`, `sessions_de_charge`, `zones_de_couverture`)
3. For each table, check **All Fields** under read permissions

### 2. Configure Map Interface for Geometry Columns

1. Go to **Settings** > **Data Model** > **stations**
2. Click on the `position` field
3. Change the **Interface** to **Map**
4. Set Geometry Type to **Point**
5. Repeat for **zones_de_couverture** > `perimetre` field (Geometry Type: **Polygon**)

### 3. Configure Relations (auto-detected)

Directus should auto-detect foreign keys. Verify in Data Model:
- `stations.operateur_id` → `operateurs.id`
- `sessions_de_charge.station_id` → `stations.id`
- `zones_de_couverture.operateur_id` → `operateurs.id`

## API Examples

```bash
# List all operators
curl http://localhost:8055/items/operateurs

# List stations with operator details
curl "http://localhost:8055/items/stations?fields=*,operateur_id.nom,operateur_id.id&limit=-1"

# List stations near Paris (within 50km)
curl "http://localhost:8055/items/stations?filter[position][_intersects_bbox]=2.0,48.6,2.7,49.0"

# Recent charging sessions
curl "http://localhost:8055/items/sessions_de_charge?sort=-debut&limit=10&fields=*,station_id.nom"

# Coverage zones with operator info
curl "http://localhost:8055/items/zones_de_couverture?fields=*,operateur_id.nom"
```

## Project Structure

```
.
├── docker-compose.yml          # All services
├── .env                        # Environment variables
├── init/
│   ├── 01-schema.sql          # PostGIS tables, indexes, constraints
│   └── 02-seed-data.sql       # Realistic seed data (France)
├── frontend/
│   ├── index.html             # Leaflet map application
│   ├── style.css              # Styles
│   └── app.js                 # API integration & map logic
├── SPECIFICATION.md           # Full specification
└── README.md                  # This file
```

## Reset

To reset everything and start fresh:

```bash
docker compose down -v
docker compose up -d
```
