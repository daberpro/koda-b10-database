CREATE TYPE user_role AS ENUM (
    'admin',
    'citizen',
    'officer',
    'head_officer'
);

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
