-- ENUM TYPES

CREATE TYPE user_role_enum AS ENUM (
    'admin',
    'citizen',
    'officer'
);

CREATE TYPE officer_division_enum AS ENUM (
    'lead',
    'member'
);

CREATE TYPE report_status_enum AS ENUM (
    'submitted',
    'received',
    'in_review',
    'assigned',
    'awaiting',
    'resolved',
    'closed'
);

CREATE TYPE priority_enum AS ENUM (
    'high',
    'medium',
    'low'
);

CREATE TYPE notification_category_enum AS ENUM (
    'status',
    'replied'
);