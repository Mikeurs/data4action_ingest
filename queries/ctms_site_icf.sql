SELECT DISTINCT
SEA.row_id,
ptcl.PTCL_NUM Study,
rgn.REGION_CD Region,
PSL.SITE_NUM Site_Num,
x.ATTRIB_06 consent_type,
SEA.APPT_START_DT version_date, 
x.ATTRIB_43 version_description,
SEA.EVT_STAT_CD status,
x.ATTRIB_01 ICF_Language,
SEA.CEM_DUE_DT date_of_irb_ec_approval,	
SEA.DOC_RCVD_DT date_of_irb_ec_submission,
SEA.APPT_END_DT Approval_date,
ptcl_doc.name protocol_icf_name,
rgn_doc.name regional_icf_name,
x.ATTRIB_47 comments,
SEA.created created_on_dt,
SEA.last_upd changed_on_dt,
'etl.user' AS etl_by,
sysdate AS etl_at
FROM S_EVT_ACT SEA
LEFT JOIN S_EVT_ACT_X x on x.PAR_ROW_ID = SEA.ROW_ID
LEFT JOIN S_PTCL_SITE_LS PSL on SEA.CL_PTCL_ST_ID = PSL.ROW_ID
LEFT JOIN (SELECT * FROM S_EVT_ACT WHERE TODO_CD = 'Informed Consent')ptcl_doc ON ptcl_doc.ROW_ID = x.ATTRIB_03
LEFT JOIN (SELECT * FROM S_EVT_ACT WHERE TODO_CD = 'Informed Consent')rgn_doc ON rgn_doc.ROW_ID= x.ATTRIB_04
LEFT JOIN (SELECT * FROM S_CL_PTCL_LS WHERE PAR_PTCL_ID is null) ptcl ON ptcl.row_id = psl.CL_PTCL_ID
LEFT JOIN (SELECT * FROM S_CL_PTCL_LS WHERE PAR_PTCL_ID is not null) rgn ON rgn.row_id = psl.PTCL_RGN_ID
where SEA.TODO_CD = 'Site ICD' 
AND ptcl.PTCL_NUM IN ('BGB-16673-104','BGB-3111-309','BGB-58067-101')
