-- audit trail
SELECT
  FLEX_ATTRIB_1_CHAR AS AUDIT_ID,
  REGEXP_REPLACE(STUDY_NAME, '\(PROD\)$', '') AS STUDY_NAME,
  STUDY_ENVIRONMENT_SITE_NUMBER, SUBJECT_NAME,
  FOLDER_ID, FOLDER_NAME, FORM_NAME, FIELD_NAME, LOG_NUMBER, RECORD_ID,
  AUDIT_ACTION, AUDIT_ACTION_TYPE, AUDIT_TIME, AUDIT_LOCALIZED_TIME,
  NULL as DATAPAGE_ID,
  'etl.user' AS etl_by,
  sysdate AS etl_at
FROM
  CAD.WC_AUDIT_TRAIL_FR
WHERE (STUDY_NAME IN ('BGB-16673-104(PROD)', 'BGB-3111-309(PROD)', 'BGB-58067-101(PROD)'))
  AND (AUDIT_ACTION_TYPE IN ('Created', 'Entered', 'EnteredWithChangeCode', 'EnteredEmptyWithChangeCode', 'EnteredWithChangeCodeMissingCode', 'ActivatedWithReasonCode'))
  AND (
    (FORM_NAME IN (
      'Prior/Concomitant Medications',
      'Prior/Concomitant Procedures/Surgeries',
      'Prior/Concomitant Blood Products Transfusions',
      'Safety Report Form'
    ))
    OR (FORM_NAME LIKE 'Adverse Event%')
    )
