CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE EXTENSION IF NOT EXISTS postgis;

-- USER ACCOUNTS AND ROLES
CREATE TABLE IF NOT EXISTS users (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
 full_name VARCHAR(150) NOT NULL,
 email VARCHAR(255) NOT NULL,
 password_hash TEXT NOT NULL,
 is_active BOOLEAN DEFAULT TRUE,
 last_login_at TIMESTAMPTZ,
 created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE UNIQUE INDEX IF NOT EXISTS users_email_idx
ON users (LOWER(email));

CREATE TABLE IF NOT EXISTS roles (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
 role_name VARCHAR(80) UNIQUE NOT NULL,
 description TEXT
);

CREATE TABLE IF NOT EXISTS user_roles (
 user_id UUID REFERENCES users(id) ON DELETE CASCADE,
 role_id UUID REFERENCES roles(id) ON DELETE CASCADE,
 assigned_at TIMESTAMPTZ DEFAULT NOW(),
 PRIMARY KEY(user_id, role_id)
);

INSERT INTO roles(role_name, description) VALUES
('SUPER_ADMIN','Full system administration'),
('COMMANDER','Command centre operations'),
('DISPATCHER','Incident and resource dispatch'),
('ANALYST','Intelligence and reporting'),
('FIELD_OFFICER','Field operations'),
('VIEWER','Read-only access')
ON CONFLICT(role_name) DO NOTHING;

-- PERSONNEL
ALTER TABLE personnel
ADD COLUMN IF NOT EXISTS user_id UUID REFERENCES users(id) ON DELETE SET NULL;
ALTER TABLE personnel ADD COLUMN IF NOT EXISTS rank VARCHAR(100);
ALTER TABLE personnel ADD COLUMN IF NOT EXISTS duty_status VARCHAR(40) DEFAULT 'OFF_DUTY';
ALTER TABLE personnel ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ DEFAULT NOW();

-- VEHICLES
ALTER TABLE vehicles ADD COLUMN IF NOT EXISTS make VARCHAR(100);
ALTER TABLE vehicles ADD COLUMN IF NOT EXISTS model VARCHAR(100);
ALTER TABLE vehicles ADD COLUMN IF NOT EXISTS year INTEGER;
ALTER TABLE vehicles ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ DEFAULT NOW();

-- INCIDENTS
ALTER TABLE incidents ADD COLUMN IF NOT EXISTS severity VARCHAR(30) DEFAULT 'MEDIUM';
ALTER TABLE incidents ADD COLUMN IF NOT EXISTS reported_by UUID REFERENCES personnel(id) ON DELETE SET NULL;
ALTER TABLE incidents ADD COLUMN IF NOT EXISTS assigned_personnel_id UUID REFERENCES personnel(id) ON DELETE SET NULL;
ALTER TABLE incidents ADD COLUMN IF NOT EXISTS vehicle_id UUID REFERENCES vehicles(id) ON DELETE SET NULL;
ALTER TABLE incidents ADD COLUMN IF NOT EXISTS resolved_at TIMESTAMPTZ;
ALTER TABLE incidents ADD COLUMN IF NOT EXISTS updated_at TIMESTAMPTZ DEFAULT NOW();

CREATE INDEX IF NOT EXISTS incidents_status_idx ON incidents(status, created_at DESC);

-- GPS DEVICES
CREATE TABLE IF NOT EXISTS gps_devices (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
 device_identifier VARCHAR(120) UNIQUE NOT NULL,
 device_type VARCHAR(80) DEFAULT 'GPS_TRACKER',
 personnel_id UUID REFERENCES personnel(id) ON DELETE SET NULL,
 vehicle_id UUID REFERENCES vehicles(id) ON DELETE SET NULL,
 status VARCHAR(40) DEFAULT 'INACTIVE',
 last_seen_at TIMESTAMPTZ,
 created_at TIMESTAMPTZ DEFAULT NOW()
);

-- GPS HISTORY
CREATE TABLE IF NOT EXISTS gps_locations (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 device_id UUID NOT NULL REFERENCES gps_devices(id) ON DELETE CASCADE,
 personnel_id UUID REFERENCES personnel(id) ON DELETE SET NULL,
 vehicle_id UUID REFERENCES vehicles(id) ON DELETE SET NULL,
 location GEOGRAPHY(POINT,4326) NOT NULL,
 recorded_at TIMESTAMPTZ DEFAULT NOW(),
 speed_kph NUMERIC(8,2),
 heading NUMERIC(6,2),
 source VARCHAR(50) DEFAULT 'GPS'
);

CREATE INDEX IF NOT EXISTS gps_device_time_idx ON gps_locations(device_id, recorded_at DESC);
CREATE INDEX IF NOT EXISTS gps_location_gix ON gps_locations USING GIST(location);

-- PATROLS
CREATE TABLE IF NOT EXISTS patrols (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
 patrol_name VARCHAR(150) NOT NULL,
 description TEXT,
 status VARCHAR(40) DEFAULT 'PLANNED',
 start_time TIMESTAMPTZ,
 end_time TIMESTAMPTZ,
 start_location GEOGRAPHY(POINT,4326),
 end_location GEOGRAPHY(POINT,4326),
 created_by UUID REFERENCES users(id) ON DELETE SET NULL,
 created_at TIMESTAMPTZ DEFAULT NOW(),
 updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS patrol_personnel (
 patrol_id UUID REFERENCES patrols(id) ON DELETE CASCADE,
 personnel_id UUID REFERENCES personnel(id) ON DELETE CASCADE,
 assigned_at TIMESTAMPTZ DEFAULT NOW(),
 PRIMARY KEY(patrol_id, personnel_id)
);

-- VEHICLE ASSIGNMENTS
CREATE TABLE IF NOT EXISTS vehicle_assignments (
 id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
 vehicle_id UUID NOT NULL REFERENCES vehicles(id),
 personnel_id UUID NOT NULL REFERENCES personnel(id),
 patrol_id UUID REFERENCES patrols(id) ON DELETE SET NULL,
 assigned_at TIMESTAMPTZ DEFAULT NOW(),
 returned_at TIMESTAMPTZ,
 notes TEXT
);

-- AUDIT LOGGING
ALTER TABLE audit_logs ADD COLUMN IF NOT EXISTS actor_user_id UUID REFERENCES users(id) ON DELETE SET NULL;
ALTER TABLE audit_logs ADD COLUMN IF NOT EXISTS entity_type VARCHAR(100);
ALTER TABLE audit_logs ADD COLUMN IF NOT EXISTS entity_id VARCHAR(120);
ALTER TABLE audit_logs ADD COLUMN IF NOT EXISTS ip_address INET;
ALTER TABLE audit_logs ADD COLUMN IF NOT EXISTS user_agent TEXT;

CREATE INDEX IF NOT EXISTS audit_created_idx ON audit_logs(created_at DESC);
