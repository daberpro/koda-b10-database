-- REGISTER CITIZEN
WITH new_account AS (
    INSERT INTO accounts (email, password, role)
    VALUES ($1, $2, 'citizen')
    RETURNING id
)
INSERT INTO users (account_id, fullname, phone, nik, avatar)
SELECT id, $3, $4, $5, $6
FROM new_account
RETURNING *;


-- LOGIN
INSERT INTO sessions (account_id, token, expired_at)
SELECT id, $3, $4
FROM accounts
WHERE email = $1
  AND password = $2
RETURNING *;


-- RECENT REPORTS
SELECT *
FROM reports
WHERE created_at >= NOW() - INTERVAL '1 DAY'
ORDER BY created_at DESC;


-- GET REPORTS
WITH evidence_count AS (
    SELECT report_id, COUNT(*) AS total_evidences
    FROM evidences
    GROUP BY report_id
)
SELECT
    r.*,
    COALESCE(e.total_evidences, 0) AS total_evidences,
    c.name AS category_name
FROM reports r
JOIN categories c ON c.id = r.category_id
LEFT JOIN evidence_count e ON e.report_id = r.id
WHERE
    ($1 IS NULL OR r.title ILIKE '%' || $1 || '%')
    AND ($2 IS NULL OR r.category_id = $2)
    AND ($3 IS NULL OR r.report_status = $3)
ORDER BY r.created_at DESC
LIMIT $4 OFFSET $5;


-- GET REPORT BY ID
SELECT *
FROM reports
WHERE id = $1;


-- GET CATEGORIES
SELECT *
FROM categories
ORDER BY created_at DESC
LIMIT $1 OFFSET $2;


-- CREATE REPORT
INSERT INTO reports (
    id,
    title,
    details,
    is_anon,
    district,
    street,
    coordinate,
    email_alert,
    sms_alert,
    category_id,
    user_id
)
VALUES (
    $1, $2, $3, $4, $5, $6,
    POINT($7, $8),
    $9, $10, $11, $12
)
RETURNING *;


-- GET USER NOTIFICATIONS
SELECT
    n.*,
    r.title AS report_title,
    n.read_at IS NOT NULL AS is_read
FROM notifications n
JOIN reports r ON r.id = n.report_id
WHERE n.user_id = $1
ORDER BY n.created_at DESC
LIMIT $2 OFFSET $3;


-- GET USER REPORTS
SELECT *
FROM reports
WHERE user_id = $1
ORDER BY created_at DESC
LIMIT $2 OFFSET $3;


-- GET USER PROFILE
SELECT
    u.*,
    a.email,
    a.role
FROM users u
JOIN accounts a ON a.id = u.account_id
WHERE u.id = $1;


-- UPDATE USER PROFILE
UPDATE users
SET
    fullname = COALESCE($2, fullname),
    phone = COALESCE($3, phone),
    avatar = COALESCE($4, avatar),
    updated_at = NOW()
WHERE id = $1
RETURNING *;


-- UPDATE PASSWORD
UPDATE accounts
SET password = $3
WHERE id = $1
  AND password = $2
RETURNING id;


-- GET ESCALATION DESK REPORTS
WITH evidence_count AS (
    SELECT report_id, COUNT(*) AS total_evidences
    FROM evidences
    GROUP BY report_id
)
SELECT
    r.*,
    c.name AS category_name,
    c.sla,
    a.name AS agency_name,
    COALESCE(e.total_evidences, 0) AS total_evidences
FROM reports r
JOIN categories c ON c.id = r.category_id
JOIN agencies a ON a.id = c.agency_id
LEFT JOIN evidence_count e ON e.report_id = r.id
ORDER BY r.created_at DESC
LIMIT $1 OFFSET $2;


-- ASSIGN OFFICER
UPDATE reports
SET
    officer_id = $2,
    updated_at = NOW()
WHERE id = $1
RETURNING *;


-- GET SLA BENCHMARK
SELECT
    c.id AS category_id,
    c.name AS category_name,
    c.sla,
    c.sla / 4 AS escalation_threshold,
    COUNT(r.id) AS total_reports
FROM categories c
LEFT JOIN reports r ON r.category_id = c.id
GROUP BY c.id, c.name, c.sla
ORDER BY total_reports DESC;


-- CREATE CATEGORY
INSERT INTO categories (
    name,
    agency_id,
    sla,
    label,
    hint
)
VALUES ($1, $2, $3, $4, $5)
RETURNING *;


-- UPDATE CATEGORY
UPDATE categories
SET
    name = COALESCE($2, name),
    agency_id = COALESCE($3, agency_id),
    sla = COALESCE($4, sla),
    label = COALESCE($5, label),
    hint = COALESCE($6, hint),
    updated_at = NOW()
WHERE id = $1
RETURNING *;


-- GET AGENCIES
SELECT *
FROM agencies
ORDER BY created_at DESC
LIMIT $1 OFFSET $2;


-- CREATE AGENCY
INSERT INTO agencies (
    name,
    jurisdiction,
    hotline,
    email,
    address,
    avg_response_time
)
VALUES ($1, $2, $3, $4, $5, $6)
RETURNING *;


-- UPDATE AGENCY
UPDATE agencies
SET
    name = COALESCE($2, name),
    jurisdiction = COALESCE($3, jurisdiction),
    hotline = COALESCE($4, hotline),
    email = COALESCE($5, email),
    address = COALESCE($6, address),
    avg_response_time = COALESCE($7, avg_response_time),
    updated_at = NOW()
WHERE id = $1
RETURNING *;


-- GET OFFICER ACCOUNTS
SELECT
    o.id,
    o.account_id,
    o.fullname,
    o.badge_number,
    o.division,
    o.agency_id,
    a.email,
    ac.created_at,
    ag.name AS agency_name
FROM officers o
JOIN accounts a ON a.id = o.account_id
JOIN agencies ag ON ag.id = o.agency_id
JOIN accounts ac ON ac.id = o.account_id
ORDER BY ac.created_at DESC
LIMIT $1 OFFSET $2;


-- CREATE OFFICER ACCOUNT
WITH new_account AS (
    INSERT INTO accounts (email, password, role)
    VALUES ($1, $2, 'officer')
    RETURNING id
)
INSERT INTO officers (
    account_id,
    fullname,
    agency_id,
    badge_number,
    division
)
SELECT id, $3, $4, $5, $6
FROM new_account
RETURNING *;


-- GET LEAD OFFICER QUEUE
SELECT
    r.*,
    c.name AS category_name,
    a.name AS agency_name
FROM reports r
JOIN categories c ON c.id = r.category_id
JOIN agencies a ON a.id = c.agency_id
WHERE
    a.id = $1
    AND r.officer_id IS NULL
    AND r.report_status = 'assigned'
ORDER BY r.created_at ASC
LIMIT $2 OFFSET $3;


-- GET MEMBER ASSIGNED REPORTS
SELECT
    r.*,
    c.name AS category_name
FROM reports r
JOIN categories c ON c.id = r.category_id
WHERE r.officer_id = $1
ORDER BY r.created_at DESC
LIMIT $2 OFFSET $3;


-- GET OFFICER PROFILE
SELECT
    o.*,
    a.email,
    a.role,
    ag.name AS agency_name
FROM officers o
JOIN accounts a ON a.id = o.account_id
JOIN agencies ag ON ag.id = o.agency_id
WHERE o.id = $1;


-- UPDATE OFFICER PROFILE
UPDATE officers
SET
    fullname = COALESCE($2, fullname),
    agency_id = COALESCE($3, agency_id),
    badge_number = COALESCE($4, badge_number),
    division = COALESCE($5, division)
WHERE id = $1
RETURNING *;


-- UPDATE REPORT STATUS
UPDATE reports
SET
    report_status = $2,
    updated_at = NOW()
WHERE id = $1
RETURNING *;


-- CREATE ACTION HISTORY
INSERT INTO action_histories (
    action_description,
    report_id,
    account_id
)
VALUES ($1, $2, $3)
RETURNING *;


-- GET ACTION HISTORIES
SELECT
    h.*,
    a.email,
    a.role
FROM action_histories h
JOIN accounts a ON a.id = h.account_id
WHERE h.report_id = $1
ORDER BY h.created_at DESC;


-- MARK NOTIFICATION AS READ
UPDATE notifications
SET read_at = NOW()
WHERE id = $1
  AND user_id = $2
  AND read_at IS NULL
RETURNING *;


-- LOGOUT
DELETE FROM sessions
WHERE token = $1
RETURNING *;


-- GET ACTIVE SESSION
SELECT *
FROM sessions
WHERE token = $1
  AND (expired_at IS NULL OR expired_at > NOW());


-- GET ADMIN ACCOUNTS
SELECT
    ad.id,
    ad.account_id,
    ad.fullname,
    a.email,
    a.created_at
FROM admins ad
JOIN accounts a ON a.id = ad.account_id
ORDER BY a.created_at DESC
LIMIT $1 OFFSET $2;


-- CREATE ADMIN ACCOUNT
WITH new_account AS (
    INSERT INTO accounts (email, password, role)
    VALUES ($1, $2, 'admin')
    RETURNING id
)
INSERT INTO admins (account_id, fullname)
SELECT id, $3
FROM new_account
RETURNING *;