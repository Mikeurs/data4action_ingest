SELECT
b.row_id, 
ptcl.ptcl_num study_num,
rgn.region_cd region_name,
psl.site_num study_site_num, 
'submission' icf_level,
x.attrib_06 consent_type,
x.ATTRIB_37 type_of_entry,
b.appt_start_dt version_date,
x.attrib_43 version_description,
x.attrib_01 icf_language,
'' monitor_verified_consent_dt,
'' icf_signed_by_subj_dt,
c.fst_name||' '||c.last_name pi_name, 
b.cem_due_dt irb_ec_approval_dt,
b.appt_end_dt approval_dt, 
ptcl_doc.name protocol_icf_name, 
reg_doc.name regional_icf_name,
x.attrib_47 comments,
b.created created_on_dt,
b.last_upd changed_on_dt,
'etl.user' AS etl_by,
sysdate AS etl_at
FROM S_EVT_ACT b
LEFT JOIN S_EVT_ACT p ON p.row_ID = b.PREV_ACT_ID
LEFT JOIN S_EVT_ACT_X x ON b.ROW_ID = x.PAR_ROW_ID
LEFT JOIN S_PTCL_SITE_LS PSL on p.CL_PTCL_ST_ID = PSL.ROW_ID
LEFT JOIN S_CONTACT c on c.par_row_id = psl.pr_inves_con_id
LEFT JOIN (SELECT * FROM S_EVT_ACT WHERE TODO_CD = 'Informed Consent') ptcl_doc ON ptcl_doc.ROW_ID = x.ATTRIB_03
LEFT JOIN (SELECT * FROM S_EVT_ACT WHERE TODO_CD = 'Informed Consent') reg_doc ON reg_doc.ROW_ID = x.ATTRIB_04
LEFT JOIN (SELECT * FROM S_CL_PTCL_LS WHERE PAR_PTCL_ID is null) ptcl ON ptcl.row_id = p.CL_PTCL_ID
LEFT JOIN (SELECT * FROM S_CL_PTCL_LS WHERE PAR_PTCL_ID is not null) rgn ON rgn.row_id = psl.PTCL_RGN_ID
WHERE b.TODO_CD = 'ICD Submission'
and PTCL.PTCL_NUM IN ('BGB-16673-104', 'BGB-3111-309', 'BGB-58067-101')  