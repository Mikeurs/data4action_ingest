CREATE TABLE study_import.load_control (
	process_name text NOT NULL,
	load_status bit(1) NOT NULL,
	etl_by text NULL,
	etl_at timestamp NULL,
	CONSTRAINT load_control_pkey PRIMARY KEY (process_name)
);