# dbdiagram
```

// ENUM
Enum user_role_enum {
  admin
  citizen
  officer
}

Enum officer_division_enum {
  lead
  member
}

Enum report_status_enum {
  submitted
  received
  in_review
  assigned
  awaiting
  resolved
  closed
}

Enum priority_enum {
  high
  medium
  low
}

Enum notification_category_enum {
  status
  replied
}

// ACCOUNTS
Table accounts {
  id uuid [pk, default: `gen_random_uuid()`]
  email varchar(255) [not null, unique]
  password varchar(255) [not null]
  role user_role_enum [default: 'citizen']
  created_at timestamp [default: `now()`]
}

// AGENCIES
Table agencies {
  id uuid [pk, default: `gen_random_uuid()`]
  name varchar(255) [not null]
  jurisdiction text [not null]
  hotline varchar(200) [not null]
  email varchar(200) [not null]
  address varchar(255) [not null]
  avg_response_time float [not null]
  created_at timestamp [default: `now()`]
  updated_at timestamp
}

// OFFICERS
Table officers {
  id uuid [pk, default: `gen_random_uuid()`]
  account_id uuid [not null, unique]
  fullname varchar(255)
  agency_id uuid [not null]
  badge_number varchar(11) [not null, unique]
  division officer_division_enum [default: 'member']
}

// USERS
Table users {
  id uuid [pk, default: `gen_random_uuid()`]
  account_id uuid [not null, unique]
  fullname varchar(255)
  phone varchar(16) [not null]
  nik varchar(16) [not null, unique]
  avatar text
  email_dispatch boolean [default: false]
  sms_dispatch boolean [default: false]
  weekly_subscription boolean [default: false]
  updated_at timestamp
}

// ADMINS
Table admins {
  id uuid [pk, default: `gen_random_uuid()`]
  account_id uuid [not null, unique]
  fullname varchar(255)
}

// CATEGORIES
Table categories {
  id uuid [pk, default: `gen_random_uuid()`]
  name varchar(255) [not null]
  agency_id uuid [not null]
  sla int [not null]
  label varchar(255) [not null]
  hint text
  created_at timestamp [default: `now()`]
  updated_at timestamp
}

// REPORTS
Table reports {
  id varchar(13) [pk]
  title varchar(255) [not null]
  details text [not null]
  is_anon boolean [default: false]
  district varchar(255)
  street text [not null]
  coordinate point [not null]
  email_alert boolean [default: false]
  sms_alert boolean [default: false]
  report_status report_status_enum [default: 'submitted']
  created_at timestamp [default: `now()`]
  updated_at timestamp
  category_id uuid [not null]
  user_id uuid [not null]
  officer_id uuid
  priority priority_enum [default: 'medium']
}

// REPORT UPVOTES
Table report_upvotes {
  report_id varchar(13) [not null]
  user_id uuid [not null]

  indexes {
    (report_id, user_id) [pk]
  }
}

// EVIDENCES
Table evidences {
  id uuid [pk, default: `gen_random_uuid()`]
  filename varchar(255) [not null]
  file_type varchar(50) [not null]
  size int [not null]
  report_id varchar(13) [not null]
  created_at timestamp [default: `now()`]
  updated_at timestamp
}

// NOTIFICATIONS
Table notifications {
  id uuid [pk, default: `gen_random_uuid()`]
  report_id varchar(13) [not null]
  user_id uuid [not null]
  title varchar(200) [not null]
  category notification_category_enum
  created_at timestamp [default: `now()`]
  read_at timestamp
  content text [not null]
}

// ACTION HISTORIES
Table action_histories {
  id uuid [pk, default: `gen_random_uuid()`]
  action_description text [not null]
  report_id varchar(13) [not null]
  created_at timestamp [default: `now()`]
  account_id uuid [not null]
}

// SESSIONS
Table sessions {
  id uuid [pk, default: `gen_random_uuid()`]
  account_id uuid [not null]
  token varchar(255) [not null, unique]
  created_at timestamp [default: `now()`]
  expired_at timestamp
}

// REFERENCES
Ref: officers.account_id - accounts.id
Ref: officers.agency_id > agencies.id
Ref: users.account_id - accounts.id
Ref: admins.account_id - accounts.id
Ref: categories.agency_id > agencies.id
Ref: reports.category_id > categories.id
Ref: reports.user_id > users.id
Ref: reports.officer_id > officers.id
Ref: report_upvotes.report_id > reports.id
Ref: report_upvotes.user_id > users.id
Ref: evidences.report_id > reports.id
Ref: notifications.report_id > reports.id
Ref: notifications.user_id > users.id
Ref: action_histories.report_id > reports.id
Ref: action_histories.account_id > accounts.id
Ref: sessions.account_id > accounts.id

```

# mermaid
```mermaid


erDiagram
    accounts {
        uuid id PK
        varchar email UK
        varchar password
        user_role_enum role
        timestamp created_at
    }

    agencies {
        uuid id PK
        varchar name
        text jurisdiction
        varchar hotline
        varchar email
        varchar address
        float avg_response_time
        timestamp created_at
        timestamp updated_at
    }

    officers {
        uuid id PK
        uuid account_id FK, UK
        varchar fullname
        uuid agency_id FK
        varchar badge_number UK
        officer_division_enum division
    }

    users {
        uuid id PK
        uuid account_id FK, UK
        varchar fullname
        varchar phone
        varchar nik UK
        text avatar
        bool email_dispatch
        bool sms_dispatch
        bool weekly_subscription
        timestamp updated_at
    }

    admins {
        uuid id PK
        uuid account_id FK, UK
        varchar fullname
    }

    categories {
        uuid id PK
        varchar name
        uuid agency_id FK
        int sla
        varchar label
        text hint
        timestamp created_at
        timestamp updated_at
    }

    reports {
        varchar id PK
        varchar title
        text details
        bool is_anon
        varchar district
        text street
        point coordinate
        bool email_alert
        bool sms_alert
        report_status_enum report_status
        timestamp created_at
        timestamp updated_at
        uuid category_id FK
        uuid user_id FK
        uuid officer_id FK
        priority_enum priority
    }

    report_upvotes {
        varchar report_id PK, FK
        uuid user_id PK, FK
    }

    evidences {
        uuid id PK
        varchar filename
        varchar file_type
        int size
        varchar report_id FK
        timestamp created_at
        timestamp updated_at
    }

    notifications {
        uuid id PK
        varchar report_id FK
        uuid user_id FK
        varchar title
        notification_category_enum category
        timestamp created_at
        timestamp read_at
        text content
    }

    action_histories {
        uuid id PK
        text action_description
        varchar report_id FK
        timestamp created_at
        uuid account_id FK
    }

    sessions {
        uuid id PK
        uuid account_id FK
        varchar token UK
        timestamp created_at
        timestamp expired_at
    }

    accounts ||--o| officers : has
    accounts ||--o| users : has
    accounts ||--o| admins : has
    accounts ||--o{ sessions : owns
    accounts ||--o{ action_histories : performs

    agencies ||--o{ officers : employs
    agencies ||--o{ categories : manages

    users ||--o{ reports : submits
    officers o|--o{ reports : handles
    categories ||--o{ reports : categorizes

    reports ||--o{ report_upvotes : receives
    users ||--o{ report_upvotes : votes

    reports ||--o{ evidences : contains
    reports ||--o{ notifications : triggers
    users ||--o{ notifications : receives
    reports ||--o{ action_histories : tracks

```