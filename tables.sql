-- ACCOUNTS

CREATE TABLE accounts (
    id UUID DEFAULT gen_random_uuid(),
    email VARCHAR(255) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    role user_role_enum DEFAULT 'citizen',
    created_at TIMESTAMP DEFAULT NOW(),
    PRIMARY KEY(id)
);

-- AGENCIES

CREATE TABLE agencies (
    id UUID DEFAULT gen_random_uuid(),
    name VARCHAR(255) NOT NULL,
    jurisdiction TEXT NOT NULL,
    hotline VARCHAR(200) NOT NULL,
    email VARCHAR(200) NOT NULL,
    address VARCHAR(255) NOT NULL,
    avg_response_time FLOAT NOT NULL CHECK(avg_response_time > 0),
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP,
    PRIMARY KEY(id)
);

-- OFFICERS

CREATE TABLE officers (
    id UUID DEFAULT gen_random_uuid(),
    account_id UUID NOT NULL UNIQUE REFERENCES accounts(id),
    fullname VARCHAR(255),
    agency_id UUID NOT NULL REFERENCES agencies(id),
    badge_number VARCHAR(11) NOT NULL UNIQUE,
    division officer_division_enum DEFAULT 'member',
    PRIMARY KEY(id),
    UNIQUE(agency_id, badge_number)
);

-- USERS

CREATE TABLE users (
    id UUID DEFAULT gen_random_uuid(),
    account_id UUID NOT NULL UNIQUE REFERENCES accounts(id),
    fullname VARCHAR(255),
    phone VARCHAR(16) NOT NULL,
    nik VARCHAR(16) NOT NULL UNIQUE,
    avatar TEXT,
    email_dispatch BOOLEAN DEFAULT FALSE,
    sms_dispatch BOOLEAN DEFAULT FALSE,
    weekly_subscription BOOLEAN DEFAULT FALSE,
    updated_at TIMESTAMP,
    PRIMARY KEY(id)
);

-- ADMINS

CREATE TABLE admins (
    id UUID DEFAULT gen_random_uuid(),
    account_id UUID NOT NULL UNIQUE REFERENCES accounts(id),
    fullname VARCHAR(255),
    PRIMARY KEY(id)
);

-- CATEGORIES

CREATE TABLE categories (
    id UUID DEFAULT gen_random_uuid(),
    name VARCHAR(255) NOT NULL,
    agency_id UUID NOT NULL REFERENCES agencies(id),
    sla INTEGER NOT NULL CHECK(sla > 0),
    label VARCHAR(255) NOT NULL,
    hint TEXT,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP,
    PRIMARY KEY(id)
);

-- REPORTS

CREATE TABLE reports (
    id VARCHAR(13),
    title VARCHAR(255) NOT NULL,
    details TEXT NOT NULL,
    is_anon BOOLEAN DEFAULT FALSE,
    district VARCHAR(255),
    street TEXT NOT NULL,
    coordinate POINT NOT NULL,
    email_alert BOOLEAN DEFAULT FALSE,
    sms_alert BOOLEAN DEFAULT FALSE,
    report_status report_status_enum DEFAULT 'submitted',
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP,
    category_id UUID NOT NULL REFERENCES categories(id),
    user_id UUID NOT NULL REFERENCES users(id),
    officer_id UUID REFERENCES officers(id),
    priority priority_enum DEFAULT 'medium',
    PRIMARY KEY(id)
);

-- REPORT UPVOTES

CREATE TABLE report_upvotes (
    report_id VARCHAR(13) NOT NULL REFERENCES reports(id),
    user_id UUID NOT NULL REFERENCES users(id),
    PRIMARY KEY(report_id, user_id)
);

-- EVIDENCES

CREATE TABLE evidences (
    id UUID DEFAULT gen_random_uuid(),
    filename VARCHAR(255) NOT NULL,
    file_type VARCHAR(50) NOT NULL,
    size INT NOT NULL,
    report_id VARCHAR(13) NOT NULL REFERENCES reports(id),
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP,
    PRIMARY KEY(id)
);

-- NOTIFICATIONS

CREATE TABLE notifications (
    id UUID DEFAULT gen_random_uuid(),
    report_id VARCHAR(13) NOT NULL REFERENCES reports(id),
    user_id UUID NOT NULL REFERENCES users(id),
    title VARCHAR(200) NOT NULL,
    category notification_category_enum,
    created_at TIMESTAMP DEFAULT NOW(),
    read_at TIMESTAMP,
    content TEXT NOT NULL,
    PRIMARY KEY(id)
);

-- ACTION HISTORIES

CREATE TABLE action_histories (
    id UUID DEFAULT gen_random_uuid(),
    action_description TEXT NOT NULL,
    report_id VARCHAR(13) NOT NULL REFERENCES reports(id),
    created_at TIMESTAMP DEFAULT NOW(),
    account_id UUID NOT NULL REFERENCES accounts(id),
    PRIMARY KEY(id)
);

-- SESSIONS

CREATE TABLE sessions (
    id UUID DEFAULT gen_random_uuid(),
    account_id UUID NOT NULL REFERENCES accounts(id),
    token VARCHAR(255) NOT NULL UNIQUE,
    created_at TIMESTAMP DEFAULT NOW(),
    expired_at TIMESTAMP,
    PRIMARY KEY(id)
);
