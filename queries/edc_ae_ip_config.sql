-- AE IP info
-- data from config file, not query, leave a hard coding here

WITH config_ae_ip (STUDY, IP_SEQ, IP_NAME, ETL_BY, ETL_AT) AS (
  SELECT 'BGB-16673-104', 1, 'BGB-16673', 'etl.user' AS etl_by, sysdate AS etl_at FROM DUAL
  UNION ALL
  SELECT 'BGB-16673-104', 2, 'Sonrotoclax', 'etl.user' AS etl_by, sysdate AS etl_at FROM DUAL
  UNION ALL
  SELECT 'BGB-16673-104', 3, 'Zanubrutinib', 'etl.user' AS etl_by, sysdate AS etl_at FROM DUAL
  UNION ALL
  SELECT 'BGB-16673-104', 4, 'Mosunetuzumab', 'etl.user' AS etl_by, sysdate AS etl_at FROM DUAL
  UNION ALL
  SELECT 'BGB-16673-104', 5, 'Glofitamab', 'etl.user' AS etl_by, sysdate AS etl_at FROM DUAL
  UNION ALL
  SELECT 'BGB-16673-104', 6, 'Obinutuzumab', 'etl.user' AS etl_by, sysdate AS etl_at FROM DUAL
  UNION ALL
  SELECT 'BGB-3111-309', 1, 'Zanubrutinib', 'etl.user' AS etl_by, sysdate AS etl_at FROM DUAL
  UNION ALL
  SELECT 'BGB-3111-309', 2, 'Tacrolimus', 'etl.user' AS etl_by, sysdate AS etl_at FROM DUAL
  UNION ALL
  SELECT 'BGB-58067-101', 1, 'BGB-58067', 'etl.user' AS etl_by, sysdate AS etl_at FROM DUAL
  UNION ALL
  SELECT 'BGB-58067-101', 2, 'Pemetrexed', 'etl.user' AS etl_by, sysdate AS etl_at FROM DUAL
  UNION ALL
  SELECT 'BGB-58067-101', 3, 'Cisplatin', 'etl.user' AS etl_by, sysdate AS etl_at FROM DUAL
  UNION ALL
  SELECT 'BGB-58067-101', 5, 'BG-89894', 'etl.user' AS etl_by, sysdate AS etl_at FROM DUAL
  UNION ALL
  SELECT 'BGB-58067-101', 7, 'Carboplatin', 'etl.user' AS etl_by, sysdate AS etl_at FROM DUAL
  UNION ALL
  SELECT 'BGB-58067-101', 8, 'Paclitaxel', 'etl.user' AS etl_by, sysdate AS etl_at FROM DUAL
  UNION ALL
  SELECT 'BGB-58067-101', 9, 'Nab-paclitaxel', 'etl.user' AS etl_by, sysdate AS etl_at FROM DUAL
  UNION ALL
  SELECT 'BGB-58067-101', 10, 'Tislelizumab', 'etl.user' AS etl_by, sysdate AS etl_at FROM DUAL
)
SELECT * FROM config_ae_ip
