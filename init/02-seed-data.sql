-- =============================================================
-- Seed Data: French EV Charging Infrastructure
-- =============================================================

-- -----------------------------------------------------------
-- 5 Operators
-- -----------------------------------------------------------
INSERT INTO operateurs (nom, contact_email, telephone, site_web, logo_url) VALUES
('Ionity', 'contact@ionity.eu', '+33 1 70 39 00 00', 'https://ionity.eu', 'https://ionity.eu/logo.png'),
('TotalEnergies Charging', 'ev@totalenergies.fr', '+33 1 47 44 45 46', 'https://totalenergies.fr', 'https://totalenergies.fr/logo.png'),
('Engie Solutions', 'mobilite@engie.fr', '+33 1 44 22 00 00', 'https://engie.fr', 'https://engie.fr/logo.png'),
('Freshmile', 'contact@freshmile.com', '+33 3 67 10 00 00', 'https://freshmile.com', 'https://freshmile.com/logo.png'),
('Allego', 'info@allego.eu', '+33 1 85 65 00 00', 'https://allego.eu', 'https://allego.eu/logo.png');

-- -----------------------------------------------------------
-- ~50 Stations across French cities
-- -----------------------------------------------------------
INSERT INTO stations (nom, adresse, ville, code_postal, position, puissance_kw, nombre_bornes, type_prise, statut, operateur_id, mise_en_service) VALUES
-- Paris area (5 stations)
('Station Ionity Paris Bercy', '12 Rue de Bercy', 'Paris', '75012', ST_SetSRID(ST_MakePoint(2.3822, 48.8396), 4326), 300.00, 6, 'CCS Combo 2', 'active', 1, '2023-03-15'),
('TotalEnergies Porte de Versailles', '1 Place de la Porte de Versailles', 'Paris', '75015', ST_SetSRID(ST_MakePoint(2.2885, 48.8322), 4326), 150.00, 4, 'CCS Combo 2', 'active', 2, '2022-11-20'),
('Engie Gare du Nord', '18 Rue de Dunkerque', 'Paris', '75010', ST_SetSRID(ST_MakePoint(2.3553, 48.8809), 4326), 50.00, 8, 'Type 2', 'active', 3, '2023-06-01'),
('Freshmile Paris Nation', '5 Place de la Nation', 'Paris', '75011', ST_SetSRID(ST_MakePoint(2.3963, 48.8486), 4326), 50.00, 4, 'Type 2', 'maintenance', 4, '2023-01-10'),
('Allego Paris La Défense', '1 Parvis de la Défense', 'Puteaux', '92800', ST_SetSRID(ST_MakePoint(2.2378, 48.8920), 4326), 150.00, 6, 'CCS Combo 2', 'active', 5, '2022-09-05'),

-- Lyon area (5 stations)
('Ionity Lyon Part-Dieu', '17 Rue de la Part-Dieu', 'Lyon', '69003', ST_SetSRID(ST_MakePoint(4.8590, 45.7610), 4326), 300.00, 4, 'CCS Combo 2', 'active', 1, '2023-02-20'),
('TotalEnergies Lyon Confluence', '86 Quai Perrache', 'Lyon', '69002', ST_SetSRID(ST_MakePoint(4.8180, 45.7440), 4326), 150.00, 6, 'CCS Combo 2', 'active', 2, '2023-04-12'),
('Engie Lyon Vaise', '10 Rue de Saint-Cyr', 'Lyon', '69009', ST_SetSRID(ST_MakePoint(4.8050, 45.7750), 4326), 50.00, 4, 'Type 2', 'active', 3, '2022-08-15'),
('Freshmile Lyon Bron', '130 Avenue Franklin Roosevelt', 'Bron', '69500', ST_SetSRID(ST_MakePoint(4.9080, 45.7380), 4326), 150.00, 4, 'CCS Combo 2', 'hors_service', 4, '2023-07-01'),

-- Marseille area (4 stations)
('Ionity Marseille Vieux-Port', '2 Quai du Port', 'Marseille', '13002', ST_SetSRID(ST_MakePoint(5.3690, 43.2960), 4326), 300.00, 4, 'CCS Combo 2', 'active', 1, '2023-05-10'),
('TotalEnergies Marseille Prado', '150 Avenue du Prado', 'Marseille', '13008', ST_SetSRID(ST_MakePoint(5.3880, 43.2740), 4326), 150.00, 4, 'CCS Combo 2', 'active', 2, '2022-12-01'),
('Allego Marseille Joliette', '24 Place de la Joliette', 'Marseille', '13002', ST_SetSRID(ST_MakePoint(5.3650, 43.3040), 4326), 50.00, 6, 'Type 2', 'active', 5, '2023-08-20'),
('Engie Marseille Timone', '264 Rue Saint-Pierre', 'Marseille', '13005', ST_SetSRID(ST_MakePoint(5.3980, 43.2890), 4326), 50.00, 4, 'CHAdeMO', 'maintenance', 3, '2023-01-25'),

-- Toulouse area (4 stations)
('Ionity Toulouse Capitole', '1 Place du Capitole', 'Toulouse', '31000', ST_SetSRID(ST_MakePoint(1.4440, 43.6045), 4326), 300.00, 4, 'CCS Combo 2', 'active', 1, '2023-03-01'),
('TotalEnergies Toulouse Blagnac', '2 Avenue Didier Daurat', 'Blagnac', '31700', ST_SetSRID(ST_MakePoint(1.3680, 43.6290), 4326), 150.00, 6, 'CCS Combo 2', 'active', 2, '2022-10-15'),
('Freshmile Toulouse Saint-Cyprien', '45 Allée Charles de Fitte', 'Toulouse', '31300', ST_SetSRID(ST_MakePoint(1.4280, 43.5990), 4326), 50.00, 4, 'Type 2', 'active', 4, '2023-09-10'),
('Allego Toulouse Labège', '180 Route de Narbonne', 'Labège', '31670', ST_SetSRID(ST_MakePoint(1.5030, 43.5420), 4326), 150.00, 4, 'CCS Combo 2', 'active', 5, '2023-06-20'),

-- Bordeaux area (4 stations)
('Ionity Bordeaux Lac', '40 Rue Esprit des Lois', 'Bordeaux', '33000', ST_SetSRID(ST_MakePoint(-0.5740, 44.8630), 4326), 300.00, 6, 'CCS Combo 2', 'active', 1, '2023-04-05'),
('TotalEnergies Bordeaux Mérignac', '1 Avenue JFK', 'Mérignac', '33700', ST_SetSRID(ST_MakePoint(-0.6560, 44.8330), 4326), 150.00, 4, 'CCS Combo 2', 'active', 2, '2022-07-20'),
('Engie Bordeaux Bastide', '89 Quai des Queyries', 'Bordeaux', '33100', ST_SetSRID(ST_MakePoint(-0.5540, 44.8430), 4326), 50.00, 4, 'Type 2', 'maintenance', 3, '2023-02-15'),
('Freshmile Bordeaux Pessac', '10 Avenue Bougnard', 'Pessac', '33600', ST_SetSRID(ST_MakePoint(-0.6310, 44.8060), 4326), 50.00, 4, 'CHAdeMO', 'active', 4, '2023-10-01'),

-- Nantes area (3 stations)
('TotalEnergies Nantes Commerce', '2 Place du Commerce', 'Nantes', '44000', ST_SetSRID(ST_MakePoint(-1.5570, 47.2130), 4326), 150.00, 4, 'CCS Combo 2', 'active', 2, '2023-01-15'),
('Allego Nantes Beaujoire', '5 Route de Saint-Joseph', 'Nantes', '44300', ST_SetSRID(ST_MakePoint(-1.5220, 47.2510), 4326), 300.00, 6, 'CCS Combo 2', 'active', 5, '2022-11-10'),
('Engie Nantes Île de Nantes', '1 Boulevard de la Prairie au Duc', 'Nantes', '44200', ST_SetSRID(ST_MakePoint(-1.5640, 47.2050), 4326), 50.00, 4, 'Type 2', 'active', 3, '2023-07-25'),

-- Strasbourg area (3 stations)
('Ionity Strasbourg Wacken', '7 Place Adrien Zeller', 'Strasbourg', '67000', ST_SetSRID(ST_MakePoint(7.7560, 48.5900), 4326), 300.00, 4, 'CCS Combo 2', 'active', 1, '2023-05-20'),
('Freshmile Strasbourg Neudorf', '100 Route du Rhin', 'Strasbourg', '67100', ST_SetSRID(ST_MakePoint(7.7830, 48.5650), 4326), 50.00, 6, 'Type 2', 'active', 4, '2022-06-15'),
('TotalEnergies Strasbourg Hautepierre', '3 Route d''Oberhausbergen', 'Strasbourg', '67200', ST_SetSRID(ST_MakePoint(7.7120, 48.5920), 4326), 150.00, 4, 'CCS Combo 2', 'active', 2, '2023-08-01'),

-- Lille area (3 stations)
('Allego Lille Flandres', '1 Place des Buisses', 'Lille', '59000', ST_SetSRID(ST_MakePoint(3.0690, 50.6370), 4326), 150.00, 4, 'CCS Combo 2', 'active', 5, '2023-03-10'),
('Ionity Lille Euralille', '100 Centre Commercial', 'Lille', '59777', ST_SetSRID(ST_MakePoint(3.0750, 50.6380), 4326), 300.00, 6, 'CCS Combo 2', 'active', 1, '2022-12-20'),
('Engie Lille Villeneuve-d''Ascq', '1 Boulevard de Valmy', 'Villeneuve-d''Ascq', '59650', ST_SetSRID(ST_MakePoint(3.1310, 50.6230), 4326), 50.00, 4, 'Type 2', 'active', 3, '2023-09-15'),

-- Nice area (3 stations)
('TotalEnergies Nice Promenade', '50 Promenade des Anglais', 'Nice', '06000', ST_SetSRID(ST_MakePoint(7.2490, 43.6950), 4326), 150.00, 4, 'CCS Combo 2', 'active', 2, '2023-04-18'),
('Freshmile Nice Arénas', '455 Promenade des Anglais', 'Nice', '06200', ST_SetSRID(ST_MakePoint(7.2100, 43.6770), 4326), 50.00, 4, 'Type 2', 'active', 4, '2023-02-28'),
('Allego Nice Nord', '30 Boulevard du Mercantour', 'Nice', '06200', ST_SetSRID(ST_MakePoint(7.2730, 43.7260), 4326), 300.00, 4, 'CCS Combo 2', 'maintenance', 5, '2022-10-05'),

-- Rennes area (3 stations)
('Ionity Rennes Alma', '1 Esplanade Général de Gaulle', 'Rennes', '35000', ST_SetSRID(ST_MakePoint(-1.6740, 48.1130), 4326), 300.00, 4, 'CCS Combo 2', 'active', 1, '2023-06-15'),
('Engie Rennes Cleunay', '2 Rue de Lorient', 'Rennes', '35000', ST_SetSRID(ST_MakePoint(-1.7080, 48.1100), 4326), 50.00, 6, 'Type 2', 'active', 3, '2023-01-20'),
('TotalEnergies Rennes Cesson', '15 Rue de Châtillon', 'Cesson-Sévigné', '35510', ST_SetSRID(ST_MakePoint(-1.6010, 48.1210), 4326), 150.00, 4, 'CCS Combo 2', 'active', 2, '2022-09-25'),

-- Montpellier area (3 stations)
('Allego Montpellier Odysseum', '2 Place de Lisbonne', 'Montpellier', '34000', ST_SetSRID(ST_MakePoint(3.9190, 43.6030), 4326), 150.00, 4, 'CCS Combo 2', 'active', 5, '2023-07-10'),
('Freshmile Montpellier Antigone', '1 Place du Nombre d''Or', 'Montpellier', '34000', ST_SetSRID(ST_MakePoint(3.8920, 43.6080), 4326), 50.00, 4, 'Type 2', 'active', 4, '2023-05-05'),
('Ionity Montpellier Lattes', '1350 Avenue de la Mer', 'Lattes', '34970', ST_SetSRID(ST_MakePoint(3.9060, 43.5680), 4326), 300.00, 4, 'CCS Combo 2', 'active', 1, '2022-08-30'),

-- Grenoble area (2 stations)
('TotalEnergies Grenoble Europole', '5 Rue Félix Poulat', 'Grenoble', '38000', ST_SetSRID(ST_MakePoint(5.7240, 45.1880), 4326), 150.00, 4, 'CCS Combo 2', 'active', 2, '2023-03-25'),
('Engie Grenoble Meylan', '36 Chemin de la Dhuy', 'Meylan', '38240', ST_SetSRID(ST_MakePoint(5.7810, 45.2100), 4326), 50.00, 4, 'Type 2', 'active', 3, '2023-11-01'),

-- Rouen area (2 stations)
('Allego Rouen Rive Gauche', '12 Quai de Boisguilbert', 'Rouen', '76000', ST_SetSRID(ST_MakePoint(1.0910, 49.4330), 4326), 150.00, 4, 'CCS Combo 2', 'active', 5, '2023-04-22'),
('Freshmile Rouen Mont-Saint-Aignan', '3 Place Colbert', 'Mont-Saint-Aignan', '76130', ST_SetSRID(ST_MakePoint(1.0800, 49.4630), 4326), 50.00, 4, 'CHAdeMO', 'active', 4, '2023-08-15'),

-- Tours area (2 stations)
('Ionity Tours Centre', '26 Boulevard Heurteloup', 'Tours', '37000', ST_SetSRID(ST_MakePoint(0.6970, 47.3910), 4326), 300.00, 4, 'CCS Combo 2', 'active', 1, '2023-02-10'),
('TotalEnergies Tours Nord', '62 Avenue de l''Europe', 'Tours', '37100', ST_SetSRID(ST_MakePoint(0.7130, 47.4130), 4326), 150.00, 4, 'CCS Combo 2', 'hors_service', 2, '2022-06-30');

-- -----------------------------------------------------------
-- ~200 Charging Sessions (generated with realistic variation)
-- -----------------------------------------------------------

-- Vehicle types for random assignment
DO $$
DECLARE
    vehicle_types TEXT[] := ARRAY[
        'Tesla Model 3', 'Tesla Model Y', 'Renault Zoe', 'Peugeot e-208',
        'Peugeot e-308', 'Hyundai Ioniq 5', 'Hyundai Kona EV', 'VW ID.3',
        'VW ID.4', 'BMW iX3', 'BMW i4', 'Kia EV6', 'Kia Niro EV',
        'Mercedes EQA', 'Fiat 500e', 'Citroën ë-C4', 'MG4 Electric',
        'Dacia Spring', 'Audi Q4 e-tron', 'Nissan Leaf'
    ];
    station_count INTEGER;
    v_station_id INTEGER;
    v_debut TIMESTAMPTZ;
    v_duree INTEGER;
    v_energie DECIMAL(10,3);
    v_cout DECIMAL(8,2);
    v_vehicle TEXT;
    i INTEGER;
BEGIN
    SELECT COUNT(*) INTO station_count FROM stations;

    FOR i IN 1..200 LOOP
        -- Random station (1 to station_count)
        v_station_id := 1 + floor(random() * station_count)::int;
        IF v_station_id > station_count THEN v_station_id := station_count; END IF;

        -- Random date within last 6 months
        v_debut := NOW() - (random() * interval '180 days') - (random() * interval '12 hours');

        -- Random duration 15-120 minutes
        v_duree := 15 + floor(random() * 106)::int;

        -- Random energy 10-80 kWh
        v_energie := round((10 + random() * 70)::numeric, 3);

        -- Random cost 5-40 EUR
        v_cout := round((5 + random() * 35)::numeric, 2);

        -- Random vehicle type
        v_vehicle := vehicle_types[1 + floor(random() * array_length(vehicle_types, 1))::int];

        INSERT INTO sessions_de_charge (station_id, debut, fin, energie_kwh, duree_minutes, type_vehicule, cout_euros)
        VALUES (
            v_station_id,
            v_debut,
            v_debut + (v_duree || ' minutes')::interval,
            v_energie,
            v_duree,
            v_vehicle,
            v_cout
        );
    END LOOP;
END $$;

-- -----------------------------------------------------------
-- 5 Coverage Zones (approximate polygons)
-- -----------------------------------------------------------
INSERT INTO zones_de_couverture (operateur_id, nom, description, perimetre, population_couverte) VALUES

-- Ionity: major highway corridors across France (rough outline)
(1, 'Réseau Autoroutes France', 'Couverture le long des principaux axes autoroutiers français',
 ST_SetSRID(ST_GeomFromText('POLYGON((
    -1.8 43.3,
    3.1 43.3,
    7.7 43.7,
    7.7 48.8,
    3.1 51.1,
    -1.8 48.4,
    -1.8 43.3
 ))'), 4326), 45000000),

-- TotalEnergies: Île-de-France region
(2, 'Île-de-France', 'Couverture de la région Île-de-France et grande couronne',
 ST_SetSRID(ST_GeomFromText('POLYGON((
    1.4500 48.1200,
    3.5600 48.1200,
    3.5600 49.2400,
    1.4500 49.2400,
    1.4500 48.1200
 ))'), 4326), 12200000),

-- Engie: Auvergne-Rhône-Alpes region
(3, 'Auvergne-Rhône-Alpes', 'Couverture de la région Auvergne-Rhône-Alpes',
 ST_SetSRID(ST_GeomFromText('POLYGON((
    2.0700 44.7000,
    6.6300 44.7000,
    6.6300 46.3000,
    2.0700 46.3000,
    2.0700 44.7000
 ))'), 4326), 8100000),

-- Freshmile: Grand Est region (historically strong presence)
(4, 'Grand Est', 'Couverture de la région Grand Est et Alsace',
 ST_SetSRID(ST_GeomFromText('POLYGON((
    3.3800 47.4200,
    7.9500 47.4200,
    7.9500 49.6100,
    3.3800 49.6100,
    3.3800 47.4200
 ))'), 4326), 5600000),

-- Allego: Hauts-de-France and northern corridor
(5, 'Hauts-de-France', 'Couverture de la région Hauts-de-France et corridor nord',
 ST_SetSRID(ST_GeomFromText('POLYGON((
    1.3800 49.0500,
    4.2500 49.0500,
    4.2500 51.1000,
    1.3800 51.1000,
    1.3800 49.0500
 ))'), 4326), 6000000);
