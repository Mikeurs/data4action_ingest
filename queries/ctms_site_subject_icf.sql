SELECT DISTINCT
SEA.row_id,
ptcl.PTCL_NUM Study,
rgn.REGION_CD Region,
PSL.SITE_NUM Site_Num,
subj.SUBJ_NUM Screening_Num,
stat.STATUS_CD subject_status,
x.ATTRIB_37 Type_of_entry,
attr.ATTRIB_06 consent_type,
ptcl_doc.name protocol_icf_version,
rgn_doc.name regional_icf_version,
par.APPT_START_DT version_date,
attr.ATTRIB_43 version_description,
attr.ATTRIB_01 icf_language,
SEA.CEM_PLAN_START_DT date_monitor_verified_consent,
x.ATTRIB_12 date_icf_signed,
x.ATTRIB_01 icf_collected_by,
x.ATTRIB_02 icf_optional_choice,
x.ATTRIB_26 screened_date,
SEA.X_HSGBU_ATTRIB_02 correct_version_date,
SEA.X_HSGBU_COMMENTS_1 describe_deficiency,
SEA.COMMENTS_LONG comments,
SEA.created created_on_dt,
SEA.last_upd changed_on_dt,
'etl.user' AS etl_by,
sysdate AS etl_at
FROM S_EVT_ACT SEA
LEFT JOIN S_EVT_ACT PAR ON PAR.ROW_ID = SEA.PAR_EVT_ID
LEFT JOIN S_EVT_ACT_X x on x.PAR_ROW_ID = SEA.ROW_ID
LEFT JOIN S_EVT_ACT_X attr on attr.PAR_ROW_ID = SEA.PAR_EVT_ID
LEFT JOIN S_PTCL_SITE_LS PSL on SEA.CL_PTCL_ST_ID = PSL.ROW_ID
LEFT JOIN s_cl_subj_ls subj ON subj.row_id = SEA.cl_subj_id
LEFT JOIN S_CL_SUBJ_ST_LS stat ON subj.PR_STATUS_ID = stat.ROW_ID
LEFT JOIN (SELECT * FROM S_EVT_ACT WHERE TODO_CD = 'Informed Consent')ptcl_doc ON ptcl_doc.ROW_ID = attr.ATTRIB_03
LEFT JOIN (SELECT * FROM S_EVT_ACT WHERE TODO_CD = 'Informed Consent')rgn_doc ON rgn_doc.ROW_ID = attr.ATTRIB_04
LEFT JOIN (SELECT * FROM S_CL_PTCL_LS WHERE PAR_PTCL_ID is null) ptcl ON ptcl.row_id = psl.CL_PTCL_ID
LEFT JOIN (SELECT * FROM S_CL_PTCL_LS WHERE PAR_PTCL_ID is not null) rgn ON rgn.row_id = psl.PTCL_RGN_ID
where SEA.TODO_CD = 'Subject ICD' 
AND ptcl.PTCL_NUM IN ('BGB-16673-104','BGB-3111-309','BGB-58067-101')