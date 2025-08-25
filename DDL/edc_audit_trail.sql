CREATE TABLE data4action_import.edc_audit_trail (
    audit_id text NULL,
    study_name text NULL,
    study_environment_site_number text NULL,
    subject_name text NULL,
    folder_id text NULL,
    folder_name text NULL,
    form_name text NULL,
    field_name text NULL,
    log_number text NULL,
    record_id text NULL,
    audit_action text NULL,
    audit_action_type text NULL,
    audit_time timestamp NULL,
    audit_localized_time timestamp NULL,
	etl_by text NULL,
	etl_at date NULL,
    datapageid text NULL -- join from edc_rawdata_ae_logline
);
