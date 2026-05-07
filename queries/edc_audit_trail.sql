-- audit trail
SELECT
  FLEX_ATTRIB_1_CHAR AS AUDIT_ID,
  REGEXP_REPLACE(STUDY_NAME, '\(PROD\)$', '') AS STUDY_NAME,
  STUDY_ENVIRONMENT_SITE_NUMBER, SUBJECT_NAME,
  FOLDER_ID, FOLDER_NAME, FORM_NAME, FIELD_NAME, LOG_NUMBER, RECORD_ID,
  AUDIT_ACTION, AUDIT_ACTION_TYPE, AUDIT_TIME, AUDIT_LOCALIZED_TIME,
  edc_ae.DATAPAGEID as DATAPAGE_ID,
  'etl.user' AS etl_by,
  sysdate AS etl_at
FROM
  BIOFLOW.WC_AUDIT_TRAIL_FR edc_audit
  left join (select distinct DATAPAGEID, RECORDID from BIOFLOW.AE_MIX) edc_ae on edc_audit.RECORD_ID = edc_ae.RECORDID
WHERE (STUDY_NAME IN ('BGB-16673-104(PROD)', 'BGB-3111-309(PROD)', 'BGB-58067-101(PROD)'))
  AND (
    -- action for ae/cm/pr_pc/pr_bpt
    (
      (AUDIT_ACTION_TYPE IN ('Created', 'Entered', 'EnteredWithChangeCode', 'EnteredEmptyWithChangeCode', 'EnteredWithChangeCodeMissingCode', 'ActivatedWithReasonCode'))
      AND (
        (FORM_NAME IN ('Prior/Concomitant Medications', 'Prior/Concomitant Procedures/Surgeries', 'Prior/Concomitant Blood Products Transfusions', 'Safety Report Form'))
        OR (FORM_NAME LIKE 'Adverse Event%')
      )
    )
    -- action for subject
    OR (AUDIT_ACTION = 'DataPage created.' AND FORM_NAME = 'Subject')
    -- action for rsrcsum
    OR (
      (AUDIT_ACTION_TYPE IN ('Entered', 'EnteredWithChangeCode'))
      AND (FORM_NAME IN ('Response Assessment Summary', 'Response Assessment Summary - RANO 2.0'))
      AND NOT (TRIM(FOLDER_NAME) IN ('Screening', 'Response Assessment EOT') OR FOLDER_NAME LIKE 'Unscheduled Response Assessments%')
      AND (FIELD_NAME IN ('IMGYN', 'RANO_PROCCUR', 'IMGYN2'))
      AND (TRIM(AUDIT_ACTION) LIKE 'User entered No%' OR TRIM(AUDIT_ACTION) LIKE 'User entered  No%')
    )
  )
