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
    avg NUMERIC NOT NULL CHECK(avg > 0), -- average responses
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP
);

CREATE TABLE user_settings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID UNIQUE REFERENCES users(id) NOT NULL ON DELETE CASCADE,
    email_dispatch BOOLEAN DEFAULT FALSE,
    sms_dispatch BOOLEAN DEFAULT FALSE,
    weekly_subscription BOOLEAN DEFAULT FALSE
);

CREATE TABLE officers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID UNIQUE REFERENCES users(id) NOT NULL ON DELETE CASCADE,
    agency_id UUID NOT NULL REFERENCES agencies(id) ON DELETE CASCADE,
    badge_id VARCHAR(11) UNIQUE NOT NULL
);

CREATE TABLE categories (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(100) NOT NULL,
    agency_id UUID NOT NULL REFERENCES agencies(id) ON DELETE CASCADE,
    sla INTEGER NOT NULL CHECK(sla > 0),
    icon categories_icon DEFAULT 'general',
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
    category_id UUID NOT NULL REFERENCES categories(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    officer_id UUID NOT NULL REFERENCES officers(id) ON DELETE CASCADE
);

CREATE TABLE report_upvote (
    report_id VARCHAR(13) NOT NULL REFERENCES reports(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    PRIMARY KEY (report_id, user_id)
);

CREATE TABLE evidences (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    filename VARCHAR(255) NOT NULL,
    mime_type VARCHAR(100) NOT NULL,
    size INTEGER NOT NULL,
    report_id VARCHAR(13) NOT NULL REFERENCES reports(id) ON DELETE CASCADE,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP
);

CREATE TABLE notifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    is_read BOOLEAN DEFAULT FALSE,
    report_id VARCHAR(13) NOT NULL REFERENCES reports(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE
);

CREATE TABLE action_history (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    report_details TEXT NOT NULL,
    report_id VARCHAR(13) NOT NULL REFERENCES reports(id) ON DELETE CASCADE
);

CREATE TABLE sessions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) UNIQUE ON DELETE CASCADE,
    token VARCHAR(255),
    created_at TIMESTAMP DEFAULT NOW(),
    expired_at TIMESTAMP
);