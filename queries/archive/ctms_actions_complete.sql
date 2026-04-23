select distinct STUDY,	
STUDY_REGION	,
STUDY_SITE	,
ISSUE_ID	,
ISSUE_DESCRIPTION	,
ISSUE_IDENTIFIED_DATE	,
ISSUE_OCCURRED_DATE	,
PROPOSED_ACTION	,
RESOLUTION	,
ESCALATE_ISSUE	,
ISSUE_STATUS	,
ISSUE_CREATED_BY	,
ACTUAL_ACTION_COMPLETION_DATE	,
ISSUE_CATEGORY	,
ISSUE_SUBCATEGORY	,
CREATED	,
ISSUE_TEAM	,
ISSUE_TYPE	,
TARGET_ACTION_COMPLETION_DATE	,
CRA_COMMENTS	,
ESCALATION_ASSIGNED_TO	,
ESCALATION_ASSIGNED_TO_DATE	,
CURRENT_UPDATES	,
DUPLICATE	,
MANAGER_OR_DIRECTOR_COMMENTS	,
ROOT_CAUSE	,
ISSUE_SEVERITY,
'etl.user' AS ETL_BY,
SYSDATE AS ETL_AT
from (SELECT ptcl.ptcl_num                AS study,
       rgn.region_cd                AS study_region,
       s_ptcl_site_ls.site_num      AS study_site,
       s_evt_act.row_id             AS issue_id,
       s_evt_act_x.attrib_07        AS issue_type,
       s_evt_act.name               AS issue_description,
       s_evt_act.cem_plan_start_dt  AS issue_identified_date,
       s_evt_act_x.attrib_26        AS issue_occurred_date,
       s_evt_act_x.attrib_12        AS target_action_completion_date,
       s_evt_act.x_hsgbu_comments_5 AS root_cause,
       s_evt_act.comments_long      AS proposed_action,
       s_evt_act.x_hsgbu_comments_1 AS resolution,
       s_evt_act.x_hsgbu_comments_2 AS cra_comments,
       s_evt_act.x_hsgbu_comments_3 AS manager_or_director_comments,
       s_evt_act.x_hsgbu_attrib_02  AS escalate_issue,
       ia_escalate.login            AS escalation_assigned_to,
       s_evt_act.evt_stat_cd        AS issue_status,
       s_evt_act_x.attrib_13        AS escalation_assigned_to_date,
       ia_created.login             AS issue_created_by,
       s_evt_act.cem_plan_end_dt    AS actual_action_completion_date,
       s_evt_act.x_hsgbu_comments_4 AS current_updates,
       s_evt_act_x.attrib_35        AS issue_category,
       s_evt_act_x.attrib_41        AS issue_subcategory,
       s_evt_act.created            AS created,
       s_evt_act_x.attrib_42        AS duplicate,
       s_user.login                 AS issue_team,
       s_evt_act.x_hsgbu_attrib_03  AS Severty,
       s_evt_act.loc_desc           AS Effectiveness,
       s_evt_act.x_hsgbu_attrib_05  AS Retraining_Conducted,
       s_evt_act.xtrnl_access_flg   AS Identified_by_Central_Monitor,
       ( CASE
           WHEN ( s_evt_act.cl_ptcl_st_id IS NOT NULL ) THEN 'Site'
           WHEN ( s_evt_act.cl_ptcl_id IS NOT NULL
                  AND s_evt_act.x_hsgbu_region_id IS NOT NULL
                  AND s_evt_act.cl_ptcl_st_id IS NULL ) THEN 'Region'
           ELSE 'Protocol'
         END )                      Issue_Level,
       s_evt_act.x_hsgbu_attrib_06  SQE_Number,
       s_evt_act.x_hsgbu_attrib_04  Frequency,
       s_evt_act.last_upd           Updated,
       s_evt_act.last_upd_by        Updated_By,
       s_evt_act.X_HSGBU_ATTRIB_03 Issue_severity
FROM   CTMS_CDA.V_s_evt_act s_evt_act,
       CTMS_CDA.V_s_evt_act_x s_evt_act_x,
       CTMS_CDA.V_s_ptcl_site_ls s_ptcl_site_ls,
       (SELECT *
        FROM   CTMS_CDA.V_s_cl_ptcl_ls
        WHERE  par_ptcl_id IS NULL) ptcl,
       (SELECT *
        FROM   CTMS_CDA.V_s_cl_ptcl_ls
        WHERE  par_ptcl_id IS NOT NULL) rgn,
       s_user ia_escalate,
       s_user ia_created,
       s_user
WHERE  s_evt_act.todo_cd = 'Issue Action'
       AND s_evt_act.cl_ptcl_st_id = s_ptcl_site_ls.row_id(+)
       AND s_evt_act.x_hsgbu_region_id = rgn.row_id(+)
       AND s_evt_act.cl_ptcl_id = ptcl.row_id(+)
       AND s_evt_act.row_id = s_evt_act_x.par_row_id
       AND s_evt_act_x.attrib_06 = ia_escalate.par_row_id(+)
       AND s_evt_act.created_by = ia_created.par_row_id
       AND s_evt_act.owner_per_id = s_user.par_row_id(+)
       AND ptcl.ptcl_num in ('BGB-11417-301','BGB-3111-308'))T1000005