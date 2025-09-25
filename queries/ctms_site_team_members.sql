SELECT DISTINCT
                t5105.study_site_identification STUDY_SITE_ID,
                t5105.study_name               STUDY ,
                t5105.site_name                 SITE_NAME,
                t5105.study_site_status_code   STUDY_SITE_STATUS,
                t5105.region_name               REGION_NAME,
                t130235.team_member_wid as team_member_wid,
                t107602.email_addr        EMAIL,
                t130235.effective_to_dt  as END_DATE,
                t107602.fst_name         FIRST_NAME ,
                t107602.last_name        LAST_NAME ,
                t130235.team_member_role ROLE ,
                t130235.effective_from_dt  as START_DATE,
                CASE WHEN t130235.src_eff_to_dt IS NOT NULL THEN
                                                CASE WHEN t130235.src_eff_from_dt <= sysdate AND 
                                                        t130235.src_eff_to_dt >= sysdate THEN 'Y'
                                                     ELSE 'N'  END
                                ELSE
                                                CASE
                                                                WHEN t130235.src_eff_from_dt <= sysdate THEN 'Y'
                                                                ELSE 'N'
                                                END
                END                             AS TEAM_MEMBER_ACTIVE,
                t130235.team_member_comments    TEAM_MEMBER_COMMENT,
    'etl.user' AS ETL_BY,
    SYSDATE AS ETL_AT                 
FROM            CTMS_CDA.V_w_rxi_study_site_d T5105,
                CTMS_CDA.V_w_rxi_study_site_team_dhl T130235,
                CTMS_CDA.V_w_employee_d T107602
WHERE           
           
t5105.row_wid = t130235.study_site_wid
AND             t107602.row_wid = t130235.team_member_wid
AND             t107602.delete_flg = 'N'
AND             t107602.merge_flag = 'N'
AND             t130235.delete_flg = 'N'
AND             t130235.merge_flag = 'N'
AND             Nvl(t5105.delete_flg , 'N') = 'N'
AND             Nvl(t5105.merge_flag , 'N') = 'N'

ORDER BY 2,5,1,9,8
