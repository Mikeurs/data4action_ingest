-- IRT patient visit table, currently based on IRT_VISIT_AGG, which is manual aggregrated IRT_VISIT table from 3 pilot study
select
  irt_visit.STUDY_NUMBER,
  irt_visit.SITE_NUMBER,
  irt_visit.SUBJECT_ID,
  irt_visit.VISIT_NAME,
  irt_visit.KIT_ID,
  coalesce(irt_visit.LOT_ID, kit_info.BATCH_NUMBER) as LOT_ID,
  to_date(lot_info.EXPIRATION_DATE, 'DD-MM-YYYY') as EXPIRED_DATE,
  to_date(irt_visit.DISPENSE_DATE, 'DD-MM-YYYY') as DISPENSE_DATE,
  lot_info.KIT_TYPES_RELEASED as ITEM_DESCRIPTION,
  irt_visit.QUANTITY,
  'etl.user' AS ETL_BY,
  SYSDATE AS ETL_AT
from IRT_VISIT_AGG irt_visit
left join (select distinct KIT_IDENTIFIER, BATCH_NUMBER from KIT_HISTORY_DATASET where STUDY_IDENTIFIER in ('BGB-3111-309')) kit_info ON irt_visit.KIT_ID = kit_info.KIT_IDENTIFIER
left join (select distinct BATCH_NUMBER, EXPIRATION_DATE, KIT_TYPES_RELEASED from LOT_DATASET where STUDY_IDENTIFIER in ('BGB-16673-104', 'BGB-3111-309', 'BGB-58067-101')) lot_info ON irt_visit.LOT_ID = lot_info.BATCH_NUMBER or kit_info.BATCH_NUMBER = lot_info.BATCH_NUMBER
