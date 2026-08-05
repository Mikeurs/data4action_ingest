select distinct STUDY	,
STUDY_REGION	,
STUDY_SITE	,
PD_ID	,
PD_TYPE	,
PD_CODE	,
PD_CATEGORY	,
PD_CATEGORY_SUBTYPE	,
PD_STATUS	,
PD_OCCURRED_DATE	,
PD_IDENTIFIED_DATE	,
PI_NOTIFIED_DATE,
PD_SPONSOR_CLASSIFICATION,
VISIT_NAME,
PD_DESCRIPTION,
PD_CORRECTIVE_ACTION,
PD_PREVENTIVE_ACTION,
PD_ROOT_CAUSE,
REVIEWER_LOGIN,
REVIEWED_FLAG	,
REVIEWED_DATE,
PD_CREATED_BY	,
ACCOUNT_NAME	,
PI_NAME	,
PD_LEVEL	,
CREATED ,
UPDATED ,
SITE_VISIT_PD	,
INDIVIDUALLY_REPORTABLE_TO_IRB	,
IRB_REPORTED_DATE	,
IRB_ACKNOWLEDGED_DATE	,
IF_OTHERS_SPECIFY	,
SCREENING_NUMBER	,
SENT_FOR_REVIEW_DATE ,
REVIEWER_COMMENTS	,
LINKED_SITE_VISIT_ID	,
LINKED_SITE_VISIT_NAME	,
RESOLUTION_DATE	,
DUPLICATE	,
IPD_ESCALATION	,
IPD_ESCALATION_ASSIGNED_TO	,
PUBLIC_HEALTH_EMERGENCY_TYPE	,
CRA_COMMENTS	,
MEDICAL_MONITOR_COMMENTS	,
ISSUES_AND_ACTIONS	,
RATIONALE_FOR_CHANGE_IN_CLASSIFICATION_OR_CATEGORY	,
IPD_ESCALATION_DATE ,
MM_REVIEW_COMPLETE_DATE , 
PROGRAMMED_PD ,
SUBJECT_NUMBER,
'etl.user' AS ETL_BY,
SYSDATE AS ETL_AT
from 
     (SELECT ptcl.ptcl_num                           AS study,
       rgn.region_cd                           AS study_region,
       s_ptcl_site_ls.site_num                 AS study_site,
       s_evt_act.row_id                        AS pd_id,
       s_evt_act_x.attrib_06                   AS pd_type,
       s_evt_act_x.attrib_39                   AS screening_number,
       s_evt_act_x.attrib_35
       ||s_evt_act_x.attrib_36                 AS pd_code,
       s_evt_act_x.attrib_34                   AS pd_category,
       s_evt_act.comm_session_hndl             AS pd_category_subtype,
       s_evt_act_x.attrib_02                   AS If_Others_specify,
       s_evt_act_x.attrib_07                   AS pd_status,
       s_evt_act_x.attrib_26                   AS pd_occurred_date,
       s_evt_act_x.attrib_13                   AS pd_Identified_Date,
       s_evt_act_x.attrib_30                   AS pi_notified_date,
       s_evt_act_x.attrib_45                   AS pd_sponsor_classification,
       s_evt_act_x.attrib_42                   AS visit_name,
       s_evt_act.email_cc_line                 AS pd_description,
       s_evt_act.email_bcc_line                AS pd_corrective_action,
       s_evt_act.x_hsgbu_review_comment        AS pd_preventive_action,
       s_evt_act.comments_long                 AS pd_root_cause,
       s_evt_act_x.attrib_43                   AS
       INDIVIDUALLY_REPORTABLE_TO_IRB,
       s_evt_act_x.attrib_27                   AS IRB_REPORTED_DATE,
       s_evt_act_x.attrib_12                   AS IRB_ACKNOWLEDGED_DATE,
       s_evt_act_x.attrib_28                   AS sent_for_review_date,
       reviewer.login                          AS reviewer_login,
       s_evt_act_x.attrib_08                   AS reviewed_flag,
       s_evt_act_x.attrib_29                   AS reviewed_date,
       pd_created.login                        AS pd_created_by,
       s_evt_act.email_to_line                 AS reviewer_comments,
       s_evt_act_x.attrib_31                   AS resolution_date,
       s_org_ext.name                          AS account_name,
       s_contact.fst_name
       ||' '
       ||s_contact.last_name                   AS pi_name,
       ( CASE
           WHEN ( s_evt_act_x.attrib_06 = 'Site Deviation'
                   OR s_evt_act_x.attrib_06 = 'Subject Deviation' ) THEN 'Site'
           WHEN s_evt_act_x.attrib_06 = 'Region Deviation' THEN 'Region'
           WHEN s_evt_act_x.attrib_06 = 'Protocol Deviation' THEN 'Protocol'
         END )                                 AS pd_level,
       s_evt_act_x.attrib_37                   AS duplicate,
       s_evt_act.created                       AS created,
       s_evt_act.last_upd                      AS updated,
       s_evt_act_x.attrib_09                   AS site_visit_pd,
       s_evt_act_x.attrib_38                   AS Linked_Site_Visit_Id,
       site_visit.name                         AS Linked_Site_Visit_Name,
       s_evt_act.x_hsgbu_ipd_escl              AS IPD_Escalation,
       ipd_escl_assign_to.login                AS IPD_Escalation_Assigned_To,
       s_evt_act.x_hsgbu_health_emergency_type AS Public_Health_Emergency_Type,
       s_evt_act.x_hsgbu_comments_1            AS CRA_Comments,
       s_evt_act.x_hsgbu_comments_4            AS Medical_Monitor_Comments,
       s_evt_act.name                          AS Issues_AND_Actions,
       s_evt_act.x_hsgbu_comments_2
       Rationale_for_Change_in_Classification_or_Category,
       s_evt_act.CEM_PLAN_START_DT AS IPD_Escalation_Date,
       s_evt_act.CEM_PLAN_END_DT AS MM_Review_Complete_Date, 
       s_evt_act.ASSESS_1 AS Programmed_PD,
       s_evt_act_x.attrib_03 as subject_number
FROM   CTMS_CDA.V_s_evt_act s_evt_act,
       CTMS_CDA.V_s_evt_act_x s_evt_act_x,
       CTMS_CDA.V_s_ptcl_site_ls s_ptcl_site_ls,
       (SELECT *
        FROM   CTMS_CDA.V_s_cl_ptcl_ls
        WHERE  par_ptcl_id IS NULL) ptcl,
       (SELECT *
        FROM   CTMS_CDA.V_s_cl_ptcl_ls
        WHERE  par_ptcl_id IS NOT NULL) rgn,
       s_user reviewer,
       s_user pd_created,
       s_evt_act site_visit,
       s_org_ext,
       s_contact,
       s_user ipd_escl_assign_to
WHERE  s_evt_act.todo_cd = 'Protocol Deviation'
       AND s_evt_act.cl_ptcl_st_id = s_ptcl_site_ls.row_id(+)
       AND s_evt_act.x_hsgbu_region_id = rgn.row_id(+)
       AND s_evt_act.cl_ptcl_id = ptcl.row_id(+)
       AND s_evt_act.row_id = s_evt_act_x.par_row_id
       AND s_evt_act_x.attrib_04 = reviewer.par_row_id(+)
       AND s_evt_act_x.created_by = pd_created.par_row_id
       AND s_evt_act_x.attrib_38 = site_visit.row_id(+)
       AND s_ptcl_site_ls.site_org_id = s_org_ext.par_row_id(+)
       AND s_ptcl_site_ls.pr_inves_con_id = s_contact.par_row_id(+)
       AND s_evt_act.x_hsgbu_ipd_escl_assign_to =
           ipd_escl_assign_to.par_row_id(+) 
       AND ptcl.ptcl_num in ('BGB-11417-301','BGB-3111-308') ) T1000005