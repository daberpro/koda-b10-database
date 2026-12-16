# dbdiagram
```
TABLE users {
  id uuid PK
  fullname varchar(100)
  email varchar(100) unique
  phone varchar(13) 
  nik char(16) unique
  password varchar(200)
  avatar text
  role user_role
  created_at timestamp
  updated_at timestamp
}

ENUM user_role {
    admin,
    citizen,
    officer,
    head_officer
}

TABLE user_settings {
  id uuid PK
  user_id uuid unique//FK
  email_dispatch bool
  sms_dispatch bool
  weekly_subscription bool
}

TABLE reports {
  id varchar(13) PK
  title varchar(255)
  details text
  is_anon bool
  district varchar(100)
  street text
  coordinate varchar(100) 
  email_alert bool
  sms_alert bool 
  resolution_pipeline report_resolution
  report_status report_status
  created_at timestamp
  updated_at timestamp
  category_id uuid //FK
  user_id uuid //FK
  officer_id uuid //FK
}

TABLE report_upvotes {
  report_id varchar(13) [not null] //FK
  user_id uuid [not null] //FK
  PRIMARY KEY(report_id, user_id)
}

ENUM report_status {
  submitted
  received
  in_review
  assigned
  awaiting
  resolved
  closed
}

ENUM report_resolutions {
  submitted
  verified
  dispatched
  fixed
}

TABLE evidences {
  id uuid PK
  filename varchar(255)
  mime_type varchar(100)
  size int 
  report_id varchar(13) [not null] //FK
  created_at timestamp
  updated_at timestamp
}

TABLE categories {
  id uuid PK
  name varchar(100)
  agency_id uuid [not null] //FK
  sla int 
  icon categories_icon
  label varchar(100)
  hint text
  created_at timestamp
  updated_at timestamp
}

ENUM categories_icon {
  general
  water
}

TABLE agencies {
  id uuid PK
  name varchar(100)
  jurisdiction text
  hotline varchar(13)
  email varchar(100)
  address varchar(255)
  avg numeric
  created_at timestamp
  updated_at timestamp
}

TABLE officers {
  id uuid PK
  user_id uuid [unique] //FK
  agency_id uuid [not null] //FK
  badge_id varchar(11) unique
}

TABLE notifications {
  id uuid PK
  is_read bool
  report_id varchar(13) [not null] //FK
  user_id uuid [not null] //FK
}

TABLE action_histories {
  id uuid PK
  report_details text 
  report_id varchar(13) [not null] //FK
}

TABLE sessions {
  id uuid PK
  user_id uuid [not null, unique]
  token varchar(255) unique
  create_at timestamp
  expired_date timestamp
}

Ref: "user_settings"."user_id" - "users"."id"
Ref: "notifications"."user_id" ?> "users"."id"
Ref: "action_histories"."report_id" ?> "reports"."id"
Ref: "report_upvotes"."report_id" ?> "reports"."id"
Ref: "report_upvotes"."user_id" ?> "users"."id"
Ref: "officers"."user_id" - "users"."id"
Ref: "officers"."agency_id" ?> "agencies"."id"
Ref: "evidences"."report_id" ?> "reports"."id"
Ref: "categories"."agency_id" ?> "agencies"."id"
Ref: "notifications"."report_id" ?> "reports"."id"
Ref: "sessions"."user_id" - "users"."id"

```

# mermaid
```mermaid


erDiagram
    users {
        uuid id PK
        varchar fullname
        varchar email UK
        varchar phone
        char nik UK
        varchar password
        text avatar
        user_role role
        timestamp created_at
        timestamp updated_at
    }

    user_settings {
        uuid id PK
        uuid user_id FK, UK
        bool email_dispatch
        bool sms_dispatch
        bool weekly_subscription
    }

    reports {
        varchar id PK
        varchar title
        text details
        bool is_anon
        varchar district
        text street
        varchar coordinate
        bool email_alert
        bool sms_alert
        report_resolution resolution_pipeline
        report_status report_status
        timestamp created_at
        timestamp updated_at
        uuid category_id FK
        uuid user_id FK
        uuid officer_id FK
    }

    report_upvotes {
        varchar report_id PK, FK
        uuid user_id PK, FK
    }

    evidences {
        uuid id PK
        varchar filename
        varchar mime_type
        int size
        varchar report_id FK
        timestamp created_at
        timestamp updated_at
    }

    categories {
        uuid id PK
        varchar name
        uuid agency_id FK
        int sla
        categories_icon icon
        varchar label
        text hint
        timestamp created_at
        timestamp updated_at
    }

    agencies {
        uuid id PK
        varchar name
        text jurisdiction
        varchar hotline
        varchar email
        varchar address
        numeric avg
        timestamp created_at
        timestamp updated_at
    }

    officers {
        uuid id PK
        uuid user_id FK, UK
        uuid agency_id FK
        varchar badge_id UK
        officer_level level "head,member"
    }

    notifications {
        uuid id PK
        varchar report_id FK
        varchar user_id FK
        varchar title
        notification_category category "status, replied"
        timestamp created_at
        timestamp read_at
        varchar content
    }

    action_histories {
        uuid id PK
        text report_details
        varchar report_id FK
        timestamp created_at
    }

    sessions {
        uuid id PK
        uuid user_id "NOT NULL, UNIQUE"
        varchar token
        timestamp created_at
        timestamp expired_date 
    }

    users ||--o| user_settings : has
    users ||--o| officers : assigned
    agencies ||--o{ officers : employs
    agencies ||--o{ categories : manages

    users ||--o{ reports : submits
    officers |o--o{ reports : handles
    categories ||--o{ reports : categorizes

    reports ||--o{ evidences : contains
    reports ||--o{ report_upvotes : receives
    users ||--o{ report_upvotes : votes

    reports ||--o{ notifications : triggers
    users ||--o{ notifications : "received"

    reports ||--o{ action_histories : tracks
    sessions ||--|| users : logged


```