-- shipment info at study+site+lot level, as main table
WITH shipment_summary AS (
  SELECT 
    STUDY_IDENTIFIER AS study_name,
    SHIPMENT_TO AS site_number,
    LOT_NUMBER AS lot_id,
    SUM(CASE WHEN SHIPMENT_STATUS IN ('Acknowledged', 'Received') THEN CAST(KIT_QUANTITY AS NUMBER) ELSE 0 END) AS num_received,
    SUM(CASE WHEN SHIPMENT_STATUS = 'In Transit' THEN CAST(KIT_QUANTITY AS NUMBER) ELSE 0 END) AS num_in_transit,
    MAX(KIT_DESCRIPTION) AS item_desc
  FROM SHIPMENT_DATASET
  WHERE REGEXP_LIKE(SHIPMENT_TO, '^\d+$') 
    AND SHIPMENT_STATUS IN ('Acknowledged', 'Received', 'In Transit')
    AND STUDY_IDENTIFIER IN ('BGB-16673-104', 'BGB-3111-309', 'BGB-58067-101')
  GROUP BY STUDY_IDENTIFIER, SHIPMENT_TO, LOT_NUMBER
),

-- combined kit management info at given site
kit_info AS (
  -- study+site+lot level, all study have lot level summary
  SELECT 
    STUDY_IDENTIFIER AS study_name,
    CURRENT_LOCATION AS site_number,
    BATCH_NUMBER AS lot_id,
    NULL AS kit_id,
    'LOT' AS group_level,
    -- treat quantity as 1 if quantity is null, means 1 row of kit 1 quantity
    SUM(CASE WHEN KIT_STATUS IN ('Lost', 'Missing') THEN COALESCE(CAST(QUANTITY AS NUMBER), 1) ELSE 0 END) AS num_lost,
    SUM(CASE WHEN KIT_STATUS IN ('Quarantined', 'Temporary Hold') THEN COALESCE(CAST(QUANTITY AS NUMBER), 1) ELSE 0 END) AS num_quarantined,
    SUM(CASE WHEN KIT_STATUS IN ('Damaged') THEN COALESCE(CAST(QUANTITY AS NUMBER), 1) ELSE 0 END) AS num_damaged,
    SUM(CASE WHEN KIT_STATUS IN ('Available') THEN COALESCE(CAST(QUANTITY AS NUMBER), 1) ELSE 0 END) AS num_available
  FROM KIT_HISTORY_DATASET
  WHERE REGEXP_LIKE(CURRENT_LOCATION, '^\d+$')
    AND STUDY_IDENTIFIER IN ('BGB-16673-104', 'BGB-3111-309', 'BGB-58067-101')
  GROUP BY STUDY_IDENTIFIER, CURRENT_LOCATION, BATCH_NUMBER

  UNION

  -- study+site+lot+lit level, if study design have kit infomation, then give kit level summary
  SELECT 
    STUDY_IDENTIFIER AS study_name,
    CURRENT_LOCATION AS site_number,
    BATCH_NUMBER AS lot_id,
    KIT_IDENTIFIER AS kit_id,
    'KIT' AS group_level,
    -- treat quantity as 1 if quantity is null, means 1 row of kit 1 quantity
    SUM(CASE WHEN KIT_STATUS IN ('Lost', 'Missing') THEN COALESCE(CAST(QUANTITY AS NUMBER), 1) ELSE 0 END) AS num_lost,
    SUM(CASE WHEN KIT_STATUS IN ('Quarantined', 'Temporary Hold') THEN COALESCE(CAST(QUANTITY AS NUMBER), 1) ELSE 0 END) AS num_quarantined,
    SUM(CASE WHEN KIT_STATUS IN ('Damaged') THEN COALESCE(CAST(QUANTITY AS NUMBER), 1) ELSE 0 END) AS num_damaged,
    SUM(CASE WHEN KIT_STATUS IN ('Available') THEN COALESCE(CAST(QUANTITY AS NUMBER), 1) ELSE 0 END) AS num_available
  FROM KIT_HISTORY_DATASET
  WHERE REGEXP_LIKE(CURRENT_LOCATION, '^\d+$')
    AND KIT_IDENTIFIER IS NOT NULL
    AND STUDY_IDENTIFIER IN ('BGB-16673-104', 'BGB-3111-309', 'BGB-58067-101')
  GROUP BY STUDY_IDENTIFIER, CURRENT_LOCATION, BATCH_NUMBER, KIT_IDENTIFIER
),

-- lot information with expiration dates
lot_info AS (
  SELECT DISTINCT
    STUDY_IDENTIFIER AS study_name,
    BATCH_NUMBER AS lot_id,
    TO_DATE(EXPIRATION_DATE, 'DD-MM-YYYY') AS lot_expired_date
  FROM LOT_DATASET
  WHERE STUDY_IDENTIFIER IN ('BGB-16673-104', 'BGB-3111-309', 'BGB-58067-101')
)

-- Combine all summaries
SELECT 
  ss.study_name,
  ss.site_number,
  COALESCE(ki.group_level, 'LOT') AS group_level,
  ss.item_desc,
  ss.lot_id,
  ki.kit_id,
  CASE WHEN ki.group_level = 'KIT' THEN 1 ELSE COALESCE(ss.num_received, 0) END AS num_received,
  COALESCE(ss.num_in_transit, 0) AS num_in_transit,
  li.lot_expired_date,
  COALESCE(ki.num_lost, 0) AS num_lost,
  COALESCE(ki.num_quarantined, 0) AS num_quarantined,
  COALESCE(ki.num_damaged, 0) AS num_damaged,
  CASE WHEN SYSDATE > li.lot_expired_date THEN 0 ELSE COALESCE(ki.num_available, 0) END AS num_available,
  'etl.user' AS etl_by,
  sysdate AS etl_at
FROM shipment_summary ss
LEFT JOIN lot_info li ON ss.study_name = li.study_name AND ss.lot_id = li.lot_id
LEFT JOIN kit_info ki ON ss.study_name = ki.study_name AND ss.site_number = ki.site_number AND ss.lot_id = ki.lot_id

