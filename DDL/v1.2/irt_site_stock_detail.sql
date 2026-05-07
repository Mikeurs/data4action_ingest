CREATE TABLE study_import.irt_site_stock_detail (
  study_name text NULL,
  site_number text NULL,
  group_level text NULL,
  item_desc text NULL,
  lot_id text NULL,
  kit_id text NULL,
  num_received int NOT NULL,
  num_in_transit int NOT NULL,
  lot_expired_date date NULL,
  num_lost int NOT NULL,
  num_quarantined int NOT NULL,
  num_damaged int NOT NULL,
  num_available int NOT NULL,
  etl_by text null,
  etl_at date null
);