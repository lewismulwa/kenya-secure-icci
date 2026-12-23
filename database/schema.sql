CREATE EXTENSION IF NOT EXISTS postgis;

CREATE TABLE IF NOT EXISTS personnel (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
 personnel_number VARCHAR(50) UNIQUE NOT NULL,
 full_name VARCHAR(150) NOT NULL,
 department VARCHAR(100),
 phone VARCHAR(30),
 status VARCHAR(30) DEFAULT 'ACTIVE',
 created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS vehicles (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
 registration_number VARCHAR(30) UNIQUE NOT NULL,
 vehicle_type VARCHAR(100),
 status VARCHAR(30) DEFAULT 'AVAILABLE',
 created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS incidents (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
 incident_type VARCHAR(100) NOT NULL,
 description TEXT,
 status VARCHAR(30) DEFAULT 'OPEN',
 location GEOGRAPHY(POINT,4326),
 created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS audit_logs (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
 action VARCHAR(150) NOT NULL,
 details JSONB,
 created_at TIMESTAMPTZ DEFAULT NOW()
);
