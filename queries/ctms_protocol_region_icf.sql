SELECT
b.row_id,
ptcl.ptcl_num study_num, 
ptcl.region_cd region_name,
case when ptcl.region_cd is not null then 'region'  else 'protocol' end as icf_level,
x.attrib_30 version_dt,
x.attrib_31 approval_dt, --
b.name icf_name,
x.attrib_07 version_no,
b.appt_start_dt exp_dt,
b.comments_long comments,
b.created created_on_dt,
b.last_upd changed_on_dt,
'etl.user' AS etl_by,
sysdate AS etl_at
FROM S_EVT_ACT b
LEFT JOIN S_EVT_ACT_X x ON x.PAR_ROW_ID = b.ROW_ID
LEFT JOIN S_CL_PTCL_LS ptcl ON ptcl.ROW_ID = b.CL_PTCL_ID
WHERE b.TODO_CD = 'Informed Consent'
and PTCL.PTCL_NUM IN ('BGB-16673-104', 'BGB-3111-309', 'BGB-58067-101')