SELECT DISTINCT
ptcl.PTCL_NUM Study,
rgn.REGION_CD Region,
PSL.SITE_NUM Site_Num,
sorg.name Account_name,
c.FST_NAME||' '||c.LAST_NAME PI_Name,
subj.SUBJ_NUM Screening_Num,
x.ATTRIB_37 Type_of_Entry,
attr.ATTRIB_06 Consent_Type,
ptcl_doc.name Protocol_ICF_Version,
rgn_doc.name Regional_ICF_Version,
par.APPT_START_DT Version_Date, 
attr.ATTRIB_43 Version_Description,
attr.ATTRIB_01 ICF_Language,
SEA.CEM_PLAN_START_DT Date_Monitor_Verified_Consent,
x.ATTRIB_12 DATE_ICF_SIGNED,
x.ATTRIB_01 ICF_COLLECTED_BY,
x.ATTRIB_02 ICF_OPTIONAL_CHOICE,
x.ATTRIB_26 SCREENED_DATE,
SEA.X_HSGBU_ATTRIB_02 CORRECT_VERSION_OF_ICF_USE,
SEA.X_HSGBU_COMMENTS_1 DESCRIBE_DEFICIENCIES,
SEA.COMMENTS_LONG COMMENTS,
'etl.user' AS ETL_BY,
SYSDATE AS ETL_AT
FROM S_EVT_ACT SEA
LEFT JOIN S_EVT_ACT PAR ON PAR.ROW_ID = SEA.PAR_EVT_ID
LEFT JOIN S_EVT_ACT_X x on x.PAR_ROW_ID = SEA.ROW_ID
LEFT JOIN S_EVT_ACT_X attr on attr.PAR_ROW_ID = SEA.PAR_EVT_ID
LEFT JOIN S_PTCL_SITE_LS PSL on SEA.CL_PTCL_ST_ID = PSL.ROW_ID
LEFT JOIN v_s_org_ext sorg on sorg.par_row_id = psl.site_org_id
LEFT JOIN S_CONTACT c on c.par_row_id = psl.pr_inves_con_id
LEFT JOIN s_cl_subj_ls subj ON subj.row_id = SEA.cl_subj_id
LEFT JOIN (SELECT * FROM S_EVT_ACT WHERE TODO_CD = 'Informed Consent')ptcl_doc ON ptcl_doc.ROW_ID = attr.ATTRIB_03
LEFT JOIN (SELECT * FROM S_EVT_ACT WHERE TODO_CD = 'Informed Consent')rgn_doc ON rgn_doc.cl_ptcl_st_id = SEA.CL_PTCL_ST_ID
LEFT JOIN (SELECT * FROM S_CL_PTCL_LS WHERE PAR_PTCL_ID is null) ptcl ON ptcl.row_id = psl.CL_PTCL_ID
LEFT JOIN (SELECT * FROM S_CL_PTCL_LS WHERE PAR_PTCL_ID is not null) rgn ON rgn.row_id = psl.PTCL_RGN_ID
WHERE ptcl.PTCL_NUM IS NOT NULL 
AND ptcl.PTCL_NUM IN ('BGB-16673-104','BGB-3111-309','BGB-58067-101')
