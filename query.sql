-- Register
INSERT INTO users (
    fullname, 
    email, 
    phone, 
    nik, 
    password, 
    avatar, 
    created_at
)
VALUES
(
    'JASON', 
    'jason@wargarepot.go.id', 
    '082154733569', 
    '1234567891234567', 
    'RAHASIA DEH POKOKNYA', 
    '/images/avatar/user1.jpg', 
    NOW()
);

INSERT INTO sessions (user_id) 
VALUES
('dee16fdc-ec4f-4a94-8e48-fc1597a7b12f'); 

table users;
table sessions;

-- Login

UPDATE sessions 
SET 
token = 'token123',
created_at = NOW(),
expired_at = NOW() + INTERVAL '1 DAY' 
FROM users u
WHERE sessions.user_id = u.id
AND u.password = 'RAHASIA DEH POKOKNYA'
AND u.email = 'jason@wargarepot.go.id';

table sessions;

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

-- Get recent community report with search, filter, and pagination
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
WHERE 
    lower(r.title) LIKE '%<substring>%'
    AND
    r.category_id = '<uuid>'
    AND
    (
        SELECT COUNT(*) AS FROM evidences e WHERE r.id = e.report_id GROUP BY e.id 
    ) >= 0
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
FROM categories
LIMIT 10 OFFSET 0;

-- Create report
INSERT INTO reports (
    id,
    title, 
    details,
    is_anon,
    district,
    street,
    coordinate,
    user_id,
    category_id
)
VALUES (
    'CMP-2027-0001',
    'Digimon liar menerkam warga',
    'terlihat digimon di perumahan warga dan menerkam anak - anak',
    TRUE,
    'Ngawi',
    'Jl. ambaria',
    '7°2413.68"S, 111°2645.96"E',
    'dee16fdc-ec4f-4a94-8e48-fc1597a7b12f',
    'd84b0908-3a7c-4c82-b602-ca7cb856e5b3'
);

table reports;

-- Get user notifications
SELECT n.is_read, r.id, r.report_status, r.updated_at
FROM notifications n
JOIN reports r ON r.id = n.report_id
WHERE user_id = '<user id>'
LIMIT 10 OFFSET 0;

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
    r.created_at,
    r.category_id,
    c.agency_id,
    a.name AS "agency_name",
    c.name AS "category_name",
    COALESCE(e.total_evidences,0) AS "total_evidences"
FROM reports r
JOIN categories c ON r.category_id = c.id
JOIN agencies a ON a.id = c.agency_id
LEFT JOIN (
        SELECT 
            COUNT(*) AS "total_evidences", 
            ev.report_id 
        FROM 
            evidences ev
        GROUP BY 
            ev.report_id
    ) e ON e.report_id = r.id
LIMIT 10 OFFSET 0;

-- Update report information
UPDATE reports SET officer_id = '<assigned officer id>'
WHERE id = '<report id>';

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
INSERT INTO categories (name, agency_id, sla, label, hint)
VALUES 
    (
        'Digimon Controling',
        '1ba51929-da54-4bed-b707-bf11559682fc',
        48,
        'Wild Animal Control',
        'Wild animal inside a residents'
    );
table categories;

-- Edit report category
UPDATE categories SET 
    name = COALESCE('<new name>',name), 
    agency_id = COALESCE('<new agency id>',agency_id), 
    sla = COALESCE('<new sla>',sla), 
    label = COALESCE('<new label>',label), 
    hint = COALESCE('<new label>',hint)
WHERE id = '<category id>';
 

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
INSERT INTO agencies (name, jurisdiction, hotline, email, address, avg)
VALUES
    (
        'Badan Pengurus Digimon (Digimon Control)',
        'penangkapan dan pengelolaan digimon', 
        '+6828888', 
        'badanpengurusdigimon@fans.id',
        'Jl. Cempak-a', 
        2.1
    );
table agencies;

-- Edit agencies
UPDATE agencies SET 
    name = COALESCE('<new name>',name), 
    jurisdiction = COALESCE('<new jurisdiction>',jurisdiction), 
    hotline = COALESCE('<new hotline>',hotline), 
    email = COALESCE('<new email>', email), 
    address = COALESCE('<new address>', address) ,
    avg = COALESCE('<new average response>', avg)
WHERE id = '<agency id>';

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
INSERT INTO users (
    fullname, 
    email, 
    phone, 
    nik, 
    password, 
    avatar,
    role,
    created_at
)
VALUES
(
    'FUAD', 
    'fuad@ngawi.go.id', 
    '082154733569', 
    '1234567891234568', 
    'RAHASIA DEH POKOKNYA', 
    '/images/avatar/user2.jpg',
    'officer', 
    NOW()
);

INSERT INTO sessions (user_id) 
VALUES
('7b64232b-6b19-4998-8571-107f3919a02e'); 

INSERT INTO officers (user_id, agency_id, badge_id)
VALUES 
    (
        '7b64232b-6b19-4998-8571-107f3919a02e', 
        '1ba51929-da54-4bed-b707-bf11559682fc',
        'WR-OFF-174'
    );

table users;
table sessions;
table officers;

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
AND officer_id = '<head officer id>'
LIMIT 10 OFFSET 0;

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
AND officer_id = '<officer id>'
LIMIT 10 OFFSET 0;