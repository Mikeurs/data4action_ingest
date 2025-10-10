select
PTCL.PTCL_NUM as Study,
SITE.SITE_NUM as Site_num, 
s_evt_act.row_id as submission_id,
s_evt_act.todo_cd as submission_type,
s_evt_act_x.attrib_07 as submission_name,
sorg.NAME as submission_to,
s_evt_act_x.attrib_03 as submission_status,
s_evt_act_x.attrib_13 as submission_date_planned, --
s_evt_act.todo_due_tm  as submission_date_baseline, --
s_evt_act_x.attrib_29 as submission_date_actual,--
s_evt_act_x.attrib_30 as meeting_date_planned,--
s_evt_act_x.attrib_31 as meeting_date_actual, --
s_evt_act_x.attrib_32 as approval_date_planned,--
s_evt_act_x.attrib_33 as approval_date_actual,--
s_evt_act_x.attrib_27 as Planned_contract_date,
ver.amnd_version as protocol_version,
s_evt_act.comments_long as submission_comments,
usr.email_addr as submitter, 
s_evt_act_x.attrib_12 as date_of_expiration,
s_evt_act_x.attrib_26 as core_package_release_planned,
s_evt_act.todo_after_tm as core_package_release_baseline,
s_evt_act.doc_sent_dt as core_package_release_actual, -- ?
reviewer.email_addr as reviewer,
'etl.user' AS etl_by,
sysdate AS etl_at
FROM S_EVT_ACT s_evt_act
left join S_EVT_ACT_X s_evt_act_x on s_evt_act_x.par_row_id = s_evt_act.row_id
LEFT JOIN (SELECT * FROM S_CL_PTCL_LS WHERE PAR_PTCL_ID IS NULL ) PTCL ON s_evt_act.cl_ptcl_id = PTCL.ROW_ID
LEFT JOIN S_PTCL_SITE_LS SITE ON s_evt_act.cl_ptcl_st_id = SITE.ROW_ID
LEFT JOIN s_org_ext sorg on sorg.par_row_id = site.site_org_id
LEFT JOIN S_CONTACT usr ON s_evt_act_x.attrib_06 = usr.PERSON_UID
LEFT JOIN S_CONTACT reviewer ON s_evt_act_x.attrib_36 = reviewer.PERSON_UID
LEFT JOIN S_PTCL_VER_LS ver ON s_evt_act.x_hsgbu_ptcl_ver_id = ver.row_id
where s_evt_act.subtype_cd = 'Submission' 
and s_evt_act.cl_ptcl_id is not null
and PTCL.PTCL_NUM IN ('BGB-16673-104', 'BGB-3111-309', 'BGB-58067-101')  