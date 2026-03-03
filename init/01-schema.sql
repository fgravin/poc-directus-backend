-- =============================================================
-- PostGIS Schema: EV Charging Infrastructure
-- =============================================================

-- Enable PostGIS extension
CREATE EXTENSION IF NOT EXISTS postgis;

-- -----------------------------------------------------------
-- Table: operateurs (Operators)
-- -----------------------------------------------------------
CREATE TABLE operateurs (
    id SERIAL PRIMARY KEY,
    nom VARCHAR(255) NOT NULL,
    contact_email VARCHAR(255),
    telephone VARCHAR(20),
    site_web VARCHAR(255),
    logo_url VARCHAR(500),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- -----------------------------------------------------------
-- Table: stations (Charging Stations)
-- -----------------------------------------------------------
CREATE TABLE stations (
    id SERIAL PRIMARY KEY,
    nom VARCHAR(255) NOT NULL,
    adresse TEXT,
    ville VARCHAR(100),
    code_postal VARCHAR(10),
    position GEOMETRY(Point, 4326),
    puissance_kw DECIMAL(10,2),
    nombre_bornes INTEGER,
    type_prise VARCHAR(100),
    statut VARCHAR(50) CHECK (statut IN ('active', 'maintenance', 'hors_service')),
    operateur_id INTEGER REFERENCES operateurs(id) ON DELETE SET NULL,
    mise_en_service DATE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- -----------------------------------------------------------
-- Table: sessions_de_charge (Charging Sessions)
-- -----------------------------------------------------------
CREATE TABLE sessions_de_charge (
    id SERIAL PRIMARY KEY,
    station_id INTEGER REFERENCES stations(id) ON DELETE CASCADE,
    debut TIMESTAMPTZ,
    fin TIMESTAMPTZ,
    energie_kwh DECIMAL(10,3),
    duree_minutes INTEGER,
    type_vehicule VARCHAR(100),
    cout_euros DECIMAL(8,2),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- -----------------------------------------------------------
-- Table: zones_de_couverture (Coverage Zones)
-- -----------------------------------------------------------
CREATE TABLE zones_de_couverture (
    id SERIAL PRIMARY KEY,
    operateur_id INTEGER REFERENCES operateurs(id) ON DELETE SET NULL,
    nom VARCHAR(255),
    description TEXT,
    perimetre GEOMETRY(Polygon, 4326),
    population_couverte INTEGER,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- -----------------------------------------------------------
-- Spatial indexes on geometry columns
-- -----------------------------------------------------------
CREATE INDEX idx_stations_position ON stations USING GIST (position);
CREATE INDEX idx_zones_perimetre ON zones_de_couverture USING GIST (perimetre);

-- -----------------------------------------------------------
-- Regular indexes on foreign keys
-- -----------------------------------------------------------
CREATE INDEX idx_stations_operateur_id ON stations (operateur_id);
CREATE INDEX idx_sessions_station_id ON sessions_de_charge (station_id);
CREATE INDEX idx_zones_operateur_id ON zones_de_couverture (operateur_id);
