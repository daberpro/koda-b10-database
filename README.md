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
  created_at timestamp
  updated_at timestamp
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

TABLE report_upvote {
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

ENUM report_resolution {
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

TABLE action_history {
  id uuid PK
  report_details text 
  report_id varchar(13) [not null] //FK
}



Ref: "user_settings"."user_id" - "users"."id"
Ref: "notifications"."user_id" ?> "users"."id"
Ref: "action_history"."report_id" ?> "reports"."id"
Ref: "report_upvote"."report_id" ?> "reports"."id"
Ref: "report_upvote"."user_id" ?> "users"."id"
Ref: "officers"."user_id" - "users"."id"
Ref: "officers"."agency_id" ?> "agencies"."id"
Ref: "evidences"."report_id" ?> "reports"."id"
Ref: "categories"."agency_id" ?> "agencies"."id"
Ref: "notifications"."report_id" ?> "reports"."id"

```

