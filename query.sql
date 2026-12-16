CREATE DATABASE wargarepot;

-- enum

CREATE TYPE user_role AS ENUM (
    'admin',
    'citizen',
    'officer',
    'head_officer'
)

CREATE TYPE report_status AS ENUM (
    'submitted',
    'received',
    'in_review',
    'assigned',
    'awaiting',
    'resolved',
    'closed'
);

CREATE TYPE report_resolution AS ENUM (
    'submitted',
    'verified',
    'dispatched',
    'fixed'
);

CREATE TYPE categories_icon AS ENUM (
    'general',
    'water'
);

CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    fullname VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(13),
    nik CHAR(16) UNIQUE,
    password VARCHAR(200) NOT NULL,
    avatar TEXT,
    role user_role DEFAULT 'citizen',
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP
);

CREATE TABLE agencies (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(100) NOT NULL,
    jurisdiction TEXT,
    hotline VARCHAR(13) NOT NULL,
    email VARCHAR(100) NOT NULL,
    address VARCHAR(255),
    avg NUMERIC, -- average responses
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP
);

CREATE TABLE user_settings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID UNIQUE REFERENCES users(id),
    email_dispatch BOOLEAN DEFAULT FALSE,
    sms_dispatch BOOLEAN DEFAULT FALSE,
    weekly_subscription BOOLEAN DEFAULT FALSE
);

CREATE TABLE officers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID UNIQUE REFERENCES users(id),
    agency_id UUID NOT NULL REFERENCES agencies(id),
    badge_id VARCHAR(11) UNIQUE NOT NULL
);

CREATE TABLE categories (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(100) NOT NULL,
    agency_id UUID NOT NULL REFERENCES agencies(id),
    sla INTEGER NOT NULL,
    icon categories_icon,
    label VARCHAR(100) NOT NULL,
    hint TEXT,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP
);

CREATE TABLE reports (
    id VARCHAR(13) PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    details TEXT NOT NULL,
    is_anon BOOLEAN DEFAULT FALSE,
    district VARCHAR(100) NOT NULL,
    street TEXT NOT NULL,
    coordinate VARCHAR(100) NOT NULL,
    email_alert BOOLEAN DEFAULT FALSE,
    sms_alert BOOLEAN DEFAULT FALSE,
    resolution_pipeline report_resolution DEFAULT 'submitted',
    report_status report_status DEFAULT 'submitted',
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP,
    category_id UUID REFERENCES categories(id),
    user_id UUID REFERENCES users(id),
    officer_id UUID REFERENCES officers(id)
);

CREATE TABLE report_upvote (
    report_id VARCHAR(13) NOT NULL REFERENCES reports(id),
    user_id UUID NOT NULL REFERENCES users(id),
    PRIMARY KEY (report_id, user_id)
);

CREATE TABLE evidences (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    filename VARCHAR(255) NOT NULL,
    mime_type VARCHAR(100) NOT NULL,
    size INTEGER NOT NULL,
    report_id VARCHAR(13) NOT NULL REFERENCES reports(id),
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP
);

CREATE TABLE notifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    is_read BOOLEAN DEFAULT FALSE,
    report_id VARCHAR(13) NOT NULL REFERENCES reports(id),
    user_id UUID NOT NULL REFERENCES users(id)
);

CREATE TABLE action_history (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    report_details TEXT NOT NULL,
    report_id VARCHAR(13) NOT NULL REFERENCES reports(id)
);

CREATE TABLE sessions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) UNIQUE,
    token VARCHAR(255) UNIQUE,
    created_at TIMESTAMP DEFAULT NOW(),
    expired_at TIMESTAMP
);

-- Register
INSERT INTO users (
    fullname, 
    email, 
    phone, 
    nik, 
    password, 
    avatar, 
    created_at, 
    updated_at
)
VALUES
(
    'JASON', 
    'jason@wargarepot.go.id', 
    '082154733569', 
    '1234567891234567', 
    'RAHASIA DEH POKOKNYA', 
    '/images/avatar/user1.jpg', 
    NOW(), 
    NOW()
);

INSERT INTO sessions (user_id) 
VALUES
('dee16fdc-ec4f-4a94-8e48-fc1597a7b12f'); 

table sessions;

-- Login

UPDATE sessions 
SET 
token = 'token123',
expired_at = NOW() + INTERVAL '1 DAY' 
FROM  
    (
        SELECT id
        FROM users 
        WHERE id = 'dee16fdc-ec4f-4a94-8e48-fc1597a7b12f'
        AND password = 'RAHASIA DEH POKOKNYA'
    ) u
WHERE u.id IS NOT NULL
RETURNING u.id;

-- Get recent community report 
SELECT 
    id,
    title, 
    details,
    is_anon,
    district,
    street,
    coordinate,
    email_alert,
    sms_alert,
    resolution_pipeline,
    report_status,
    created_at
FROM reports
WHERE created_at >= NOW() - INTERVAL '1 DAY';

-- Get recent community report search by title, category, 
WITH evidence AS (
    SELECT COUNT(e.id) AS "total_evidences", report_id
    FROM evidences e
    GROUP BY e.id
)
SELECT 
    r.id,
    r.title, 
    r.details,
    r.is_anon,
    r.district,
    r.street,
    r.coordinate,
    r.email_alert,
    r.sms_alert,
    r.resolution_pipeline,
    r.report_status,
    r.created_at
FROM reports r
JOIN evidence e ON e.report_id = r.id
WHERE 
    lower(r.title) LIKE '%<substring>%'
    AND
    r.category_id = '<uuid>'
    AND
    e.total_evidences >= 0
    AND
    r.report_status = '<status>'
LIMIT 10 OFFSET 0;

-- Get community report by tracking code
SELECT 
    id,
    title, 
    details,
    is_anon,
    district,
    street,
    coordinate,
    email_alert,
    sms_alert,
    resolution_pipeline,
    report_status,
    created_at
FROM reports
WHERE id = '<report id>';

-- Get report categories
SELECT * 
FROM categories;

-- Create report

-- Get user notifications
SELECT n.is_read, r.id, r.report_status, r.updated_at
FROM notifications n
JOIN reports r ON r.id = n.report_id
WHERE user_id = '<user id>';

-- Get user reports
SELECT 
    r.id,
    r.title, 
    r.details,
    r.is_anon,
    r.district,
    r.street,
    r.coordinate,
    r.email_alert,
    r.sms_alert,
    r.resolution_pipeline,
    r.report_status,
    r.created_at
FROM reports r
WHERE r.user_id = '<user id>'
LIMIT 10 OFFSET 0;

-- Get user profile
SELECT 
    id,
    fullname,
    email,
    phone,
    nik,
    avatar,
    role,
    created_at,
    updated_at
FROM users
WHERE id = '<user id>';

-- Edit user profile
UPDATE users 
SET
    fullname = COALESCE('<input fullname>',fullname),
    phone = COALESCE('<input phone>',phone),
    avatar = COALESCE('<input avatar url/path>',avatar),
    updated_at = NOW()
WHERE 
    id = '<user id>';

-- Edit user password
UPDATE users
SET 
    password = '<new encrypt password>'
WHERE 
    password = '<old encrypt password>';

-- Get escalation desk report
SELECT 
    id,
    title, 
    details,
    is_anon,
    district,
    street,
    coordinate,
    email_alert,
    sms_alert,
    resolution_pipeline,
    report_status,
    created_at
FROM reports
LIMIT 10 OFFSET 0;

-- Update report information


-- Get sla benchmark
WITH category_reports AS (
    SELECT COUNT(r.category_id) AS "total_report", r.category_id
    FROM reports r
    GROUP BY r.category_id
)
SELECT c.sla, c.label, a.name, c.sla / 4 AS "escalation_treshold", cr.total_report
FROM categories c
JOIN agencies a ON c.agency_id = a.id
JOIN category_reports cr ON c.id = cr.category_id
LIMIT 10 OFFSET 0;

-- Create report category

-- Edit report category

-- Get agencies
SELECT 
    id,
    name,
    jurisdiction,
    hotline,
    email,
    address,
    avg
FROM agencies
LIMIT 10 OFFSET 0;

-- Create agencies
-- Edit agencies

-- Get officer account
SELECT 
    u.id,
    u.fullname,
    u.email,
    u.phone,
    u.created_at,
    o.badge_id,
    a.name AS "agency_name"
FROM officers o
JOIN users u ON o.user_id = u.id
JOIN agencies a ON a.id = o.agency_id
WHERE u.role = 'officer';

-- Create officer account

-- Get officer queue report
SELECT 
    id,
    title, 
    details,
    is_anon,
    district,
    street,
    coordinate,
    email_alert,
    sms_alert,
    resolution_pipeline,
    report_status,
    created_at
FROM reports 
WHERE officer_id IS NULL
AND officer_id = '<head officer id>';

SELECT 
    id,
    title, 
    details,
    is_anon,
    district,
    street,
    coordinate,
    email_alert,
    sms_alert,
    resolution_pipeline,
    report_status,
    created_at
FROM reports 
WHERE officer_id IS NOT NULL
AND officer_id = '<officer id>';