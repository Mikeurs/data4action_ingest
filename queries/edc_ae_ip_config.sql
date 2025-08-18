-- AE IP info
-- data from config file, not query, leave a hard coding here

WITH config_ae_ip (STUDY, IP_SEQ, IP_NAME) AS (
  SELECT 'BGB-16673-104', 1, 'BGB-16673' FROM DUAL
  UNION ALL
  SELECT 'BGB-16673-104', 2, 'Sonrotoclax' FROM DUAL
  UNION ALL
  SELECT 'BGB-16673-104', 3, 'Zanubrutinib' FROM DUAL
  UNION ALL
  SELECT 'BGB-16673-104', 4, 'Mosunetuzumab' FROM DUAL
  UNION ALL
  SELECT 'BGB-16673-104', 5, 'Glofitamab' FROM DUAL
  UNION ALL
  SELECT 'BGB-16673-104', 6, 'Obinutuzumab' FROM DUAL
  UNION ALL
  SELECT 'BGB-3111-309', 1, 'Zanubrutinib' FROM DUAL
  UNION ALL
  SELECT 'BGB-3111-309', 2, 'Tacrolimus' FROM DUAL
  UNION ALL
  SELECT 'BGB-58067-101', 1, 'BGB-58067' FROM DUAL
)
SELECT * FROM config_ae_ip;
