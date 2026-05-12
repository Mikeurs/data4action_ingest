-- Adverse Event
SELECT
  DISTINCT REGEXP_REPLACE(STUDYID, '\(PROD\)$', '') AS STUDY_ID,
  SITEID as SITE_ID, SUBJECT, INSTREP_NUM, DATAPAGEID as DATAPAGE_ID,
  AESPID1_RAW, AETERM1, AEGRPID1,
  AESER1, AESEV1,
  CASE
    -- avoid Oracle TO_TIMESTAMP error like '0000-01-01T00:00:00', '2024-08-UKT00:00:00' input
    WHEN VALIDATE_CONVERSION(AEODAT1_INT AS TIMESTAMP, 'YYYY-MM-DD"T"HH24:MI:SS') = 1 THEN TO_TIMESTAMP(AEODAT1_INT, 'YYYY-MM-DD"T"HH24:MI:SS')
    ELSE NULL
  END AS AEODAT1,
  CASE
    -- avoid Oracle TO_TIMESTAMP error like '0000-01-01T00:00:00', '2024-08-UKT00:00:00' input
    WHEN VALIDATE_CONVERSION(AESAWDAT1_INT AS TIMESTAMP, 'YYYY-MM-DD"T"HH24:MI:SS') = 1 THEN TO_TIMESTAMP(AESAWDAT1_INT, 'YYYY-MM-DD"T"HH24:MI:SS')
    ELSE NULL
  END AS AESAWDAT1,
  AESI1, AECI, AEOUT1,
  CASE
    -- avoid Oracle TO_TIMESTAMP error like '0000-01-01T00:00:00', '2024-08-UKT00:00:00' input
    WHEN VALIDATE_CONVERSION(AEHSPDAT1_INT AS TIMESTAMP, 'YYYY-MM-DD"T"HH24:MI:SS') = 1 THEN TO_TIMESTAMP(AEHSPDAT1_INT, 'YYYY-MM-DD"T"HH24:MI:SS')
    ELSE NULL
  END AS AEHSPDAT1,
  CASE
    -- avoid Oracle TO_TIMESTAMP error like '0000-01-01T00:00:00', '2024-08-UKT00:00:00' input
    WHEN VALIDATE_CONVERSION(AEDISDAT1_INT AS TIMESTAMP, 'YYYY-MM-DD"T"HH24:MI:SS') = 1 THEN TO_TIMESTAMP(AEDISDAT1_INT, 'YYYY-MM-DD"T"HH24:MI:SS')
    ELSE NULL
  END AS AEDISDAT1,
  RTRIM(
    CASE WHEN UPPER(AESDTH1) = 'YES' THEN 'Result in death, ' ELSE '' END ||
    CASE WHEN UPPER(AESLIFE1) = 'YES' THEN 'Life-threatening, ' ELSE '' END ||
    CASE WHEN UPPER(AESHOSP1) = 'YES' THEN 'Result in initial or prolonged hospitalization, ' ELSE '' END ||
    CASE WHEN UPPER(AESDISAB1) = 'YES' THEN 'Persistent or significant disability or incapacity, ' ELSE '' END ||
    CASE WHEN UPPER(AESCONG1) = 'YES' THEN 'Congenital anomaly or birth defect, ' ELSE '' END ||
    CASE WHEN UPPER(AESMIE1) = 'YES' THEN 'Medically important event not covered by other Serious criteria, ' ELSE '' END,
    ', '
  ) AS DERIVED_SERIOUSNESS_CRITERIA,
  AEREL1,
  RTRIM(
    CASE WHEN AEACN_NO1 = 1 THEN 'Dose not changed, ' ELSE '' END ||
    CASE WHEN AEACN_DR1 = 1 THEN 'Dose reduced, ' ELSE '' END ||
    CASE WHEN AEACN_DW1 = 1 THEN 'Drug withdrawn, ' ELSE '' END ||
    CASE WHEN AEACN_DI1 = 1 THEN 'Drug interrupted, ' ELSE '' END ||
    CASE WHEN AEACN_RD1 = 1 THEN 'Dose rate reduced, ' ELSE '' END ||
    CASE WHEN AEACN_NA1 = 1 THEN 'Not applicable, ' ELSE '' END,
    ', '
  ) AS DERIVED_ACTION_TAKEN_IP1,
  AEREL2,
  RTRIM(
    CASE WHEN AEACN_NO2 = 1 THEN 'Dose not changed, ' ELSE '' END ||
    CASE WHEN AEACN_DR2 = 1 THEN 'Dose reduced, ' ELSE '' END ||
    CASE WHEN AEACN_DW2 = 1 THEN 'Drug withdrawn, ' ELSE '' END ||
    CASE WHEN AEACN_DI2 = 1 THEN 'Drug interrupted, ' ELSE '' END ||
    CASE WHEN AEACN_RD2 = 1 THEN 'Dose rate reduced, ' ELSE '' END ||
    CASE WHEN AEACN_NA2 = 1 THEN 'Not applicable, ' ELSE '' END,
    ', '
  ) AS DERIVED_ACTION_TAKEN_IP2,
  AEREL3,
  RTRIM(
    CASE WHEN AEACN_NO3 = 1 THEN 'Dose not changed, ' ELSE '' END ||
    CASE WHEN AEACN_DR3 = 1 THEN 'Dose reduced, ' ELSE '' END ||
    CASE WHEN AEACN_DW3 = 1 THEN 'Drug withdrawn, ' ELSE '' END ||
    CASE WHEN AEACN_DI3 = 1 THEN 'Drug interrupted, ' ELSE '' END ||
    CASE WHEN AEACN_RD3 = 1 THEN 'Dose rate reduced, ' ELSE '' END ||
    CASE WHEN AEACN_NA3 = 1 THEN 'Not applicable, ' ELSE '' END,
    ', '
  ) AS DERIVED_ACTION_TAKEN_IP3,
  AEREL4,
  RTRIM(
    CASE WHEN AEACN_NO4 = 1 THEN 'Dose not changed, ' ELSE '' END ||
    CASE WHEN AEACN_DR4 = 1 THEN 'Dose reduced, ' ELSE '' END ||
    CASE WHEN AEACN_DW4 = 1 THEN 'Drug withdrawn, ' ELSE '' END ||
    CASE WHEN AEACN_DI4 = 1 THEN 'Drug interrupted, ' ELSE '' END ||
    CASE WHEN AEACN_RD4 = 1 THEN 'Dose rate reduced, ' ELSE '' END ||
    CASE WHEN AEACN_NA4 = 1 THEN 'Not applicable, ' ELSE '' END,
    ', '
  ) AS DERIVED_ACTION_TAKEN_IP4,
  AEREL5,
  RTRIM(
    CASE WHEN AEACN_NO5 = 1 THEN 'Dose not changed, ' ELSE '' END ||
    CASE WHEN AEACN_DR5 = 1 THEN 'Dose reduced, ' ELSE '' END ||
    CASE WHEN AEACN_DW5 = 1 THEN 'Drug withdrawn, ' ELSE '' END ||
    CASE WHEN AEACN_DI5 = 1 THEN 'Drug interrupted, ' ELSE '' END ||
    CASE WHEN AEACN_RD5 = 1 THEN 'Dose rate reduced, ' ELSE '' END ||
    CASE WHEN AEACN_NA5 = 1 THEN 'Not applicable, ' ELSE '' END,
    ', '
  ) AS DERIVED_ACTION_TAKEN_IP5,
  AEREL6,
  RTRIM(
    CASE WHEN AEACN_NO6 = 1 THEN 'Dose not changed, ' ELSE '' END ||
    CASE WHEN AEACN_DR6 = 1 THEN 'Dose reduced, ' ELSE '' END ||
    CASE WHEN AEACN_DW6 = 1 THEN 'Drug withdrawn, ' ELSE '' END ||
    CASE WHEN AEACN_DI6 = 1 THEN 'Drug interrupted, ' ELSE '' END ||
    CASE WHEN AEACN_RD6 = 1 THEN 'Dose rate reduced, ' ELSE '' END ||
    CASE WHEN AEACN_NA6 = 1 THEN 'Not applicable, ' ELSE '' END,
    ', '
  ) AS DERIVED_ACTION_TAKEN_IP6,
  AEREL7,
  RTRIM(
    CASE WHEN AEACN_NO7 = 1 THEN 'Dose not changed, ' ELSE '' END ||
    CASE WHEN AEACN_DR7 = 1 THEN 'Dose reduced, ' ELSE '' END ||
    CASE WHEN AEACN_DW7 = 1 THEN 'Drug withdrawn, ' ELSE '' END ||
    CASE WHEN AEACN_DI7 = 1 THEN 'Drug interrupted, ' ELSE '' END ||
    CASE WHEN AEACN_RD7 = 1 THEN 'Dose rate reduced, ' ELSE '' END ||
    CASE WHEN AEACN_NA7 = 1 THEN 'Not applicable, ' ELSE '' END,
    ', '
  ) AS DERIVED_ACTION_TAKEN_IP7,
  AEREL8,
  RTRIM(
    CASE WHEN AEACN_NO8 = 1 THEN 'Dose not changed, ' ELSE '' END ||
    CASE WHEN AEACN_DR8 = 1 THEN 'Dose reduced, ' ELSE '' END ||
    CASE WHEN AEACN_DW8 = 1 THEN 'Drug withdrawn, ' ELSE '' END ||
    CASE WHEN AEACN_DI8 = 1 THEN 'Drug interrupted, ' ELSE '' END ||
    CASE WHEN AEACN_RD8 = 1 THEN 'Dose rate reduced, ' ELSE '' END ||
    CASE WHEN AEACN_NA8 = 1 THEN 'Not applicable, ' ELSE '' END,
    ', '
  ) AS DERIVED_ACTION_TAKEN_IP8,
  AEREL9,
  RTRIM(
    CASE WHEN AEACN_NO9 = 1 THEN 'Dose not changed, ' ELSE '' END ||
    CASE WHEN AEACN_DR9 = 1 THEN 'Dose reduced, ' ELSE '' END ||
    CASE WHEN AEACN_DW9 = 1 THEN 'Drug withdrawn, ' ELSE '' END ||
    CASE WHEN AEACN_DI9 = 1 THEN 'Drug interrupted, ' ELSE '' END ||
    -- CASE WHEN AEACN_RD9 = 1 THEN 'Dose rate reduced, ' ELSE '' END ||
    CASE WHEN AEACN_NA9 = 1 THEN 'Not applicable, ' ELSE '' END,
    ', '
  ) AS DERIVED_ACTION_TAKEN_IP9,
  AEREL10,
  RTRIM(
    CASE WHEN AEACN_NO10 = 1 THEN 'Dose not changed, ' ELSE '' END ||
    -- CASE WHEN AEACN_DR10 = 1 THEN 'Dose reduced, ' ELSE '' END ||
    CASE WHEN AEACN_DW10 = 1 THEN 'Drug withdrawn, ' ELSE '' END ||
    CASE WHEN AEACN_DI10 = 1 THEN 'Drug interrupted, ' ELSE '' END ||
    CASE WHEN AEACN_RD10 = 1 THEN 'Dose rate reduced, ' ELSE '' END ||
    CASE WHEN AEACN_NA10 = 1 THEN 'Not applicable, ' ELSE '' END,
    ', '
  ) AS DERIVED_ACTION_TAKEN_IP10,
  RTRIM(
    CASE WHEN UPPER(AEACNOTH_YN1) = 'No' THEN 'No action taken, ' ELSE '' END ||
    CASE WHEN UPPER(AEACNOTH_CM1) = 'YES' THEN 'Concomitant medication, ' ELSE '' END ||
    CASE WHEN UPPER(AEACNOTH_PR1) = 'YES' THEN 'Concomitant procedure or surgery, ' ELSE '' END ||
    CASE WHEN UPPER(AEACNOTH_BPT1) = 'YES' THEN 'Concomitant blood products transfusions, ' ELSE '' END ||
    CASE WHEN UPPER(AEACNOTH_OTH1) = 'YES' THEN AEACNOTH_OTHSP1 ELSE '' END,
    ', '
  ) AS DERIVED_ACTION_TAKEN_AE,
  'etl.user' AS etl_by,
  sysdate AS etl_at
FROM
  CDP.AE_MIX
WHERE (STUDYID IN ('BGB-16673-104(PROD)', 'BGB-3111-309(PROD)', 'BGB-58067-101(PROD)'))
