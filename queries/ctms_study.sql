WITH IND_VAL AS (
SELECT DISTINCT DESC_TEXT, VAL
FROM CTMS_CDA.v_s_lst_of_val
WHERE TYPE ='CLNCL_PROG_INDICATION'
)
SELECT 
st.ROW_ID AS ctms_study_row_id,
st.PTCL_NUM AS study_num,
st.PTCL_TITLE AS study_title, 
st.PTCL_PHASE AS study_phase, 
st.PTCL_STAT_CD AS study_status,
pga.Indicator_cd AS study_icd9,
va.DESC_TEXT AS study_indc_icd9,
st.NUM_PLAN_SITE AS stdy_site_plan_num,
st.NUM_PLAN_SUBJ AS stdy_subj_plan_num,
st.NUM_COMPLTD AS stdy_subj_comp_num,   
st.NUM_ERLY_TERM AS stdy_subj_erl_term_num,
st.X_HSGBU_NUM_RANDOM AS stdy_subj_rand_num,
st.NUM_RE_SCREENED AS stdy_subj_re_scrn_num,
st.NUM_SCRN_FAIL AS stdy_subj_scrn_fail_num,
st.NUM_SUBJ_ENRL AS stdy_subj_enrl_num,
st.NUM_SUBJ_SCRN AS stdy_subj_scrn_num,
st.FST_SBJ_ENRL_DT AS stdy_fst_subj_enrl_dt,
st.FST_ST_INI_DT AS stdy_fst_site_ini_dt,
st.LST_SBJ_OFF_SDY AS stdy_lst_subj_off_dt,
st.PLANNED_END_DT AS stdy_plan_end_dt,  
st.PLANNED_START_DT AS stdy_plan_strt_dt,
st.ACTUAL_END_DT AS stdy_act_end_dt,  
st.ACTUAL_START_DT AS stdy_act_strt_dt,
st.APPROVAL_DT AS stdy_orin_prot_appr_dt,
st.DB_LOCK_DT AS stdy_db_lock_dt,
st.LST_CTR_TERM_DT AS stdy_lst_site_cls_dt,
st.X_HSGBU_LAST_SUB_ENR_DT AS stdy_lst_subj_enrl_dt,
st.X_HSGBU_PR_COM_DT AS stdy_prmy_comp_dt,
pgd.NAME AS study_product_name,
pgl.name AS program,
pgl.desc_text AS program_desc,
pgl.PROG_MCHNSM_CD portfolio,
st.PR_POSTN_ID prim_team_mbr_id,
st.X_HSGBU_PIV_STUDY AS pivot_study,
st.X_HSGBU_STUDY_TYPE AS study_type,
st.X_HSGBU_COMMENTS AS study_comments,
st.SPONSOR_ID AS sponsor_id,
st.EUDRA_NUM AS eudra_num,
st.X_HSGBU_CENTRAL_GOV AS nct_num,
st.X_HSGBU_CHN_CDT AS ctr_num,
st.X_HSGBU_IRT_PLTFRM AS irt_system,
st.X_HSGBU_EDC_PLTFRM AS edc_system,
st.X_HSGBU_EDC_PROTOCOL_ID AS edc_protocol_id,
st.X_HSGBU_EDC_LAST_RUN_DT AS edc_last_run_dt,
st.X_HSGBU_EDC_INT_FLG AS edc_int_flg,
st.X_HSGBU_EDC_HOST_URL AS edc_host_url,
st.X_HSGBU_EDC_SOURCE AS edc_source_type,
st.X_HSGBU_EDC_WF_COMP_NAME AS edc_wf_comp_name,
st.X_HSGBU_STATUS_FORM AS edc_status_form,
st.X_HSGBU_SUBJECT_FORM AS edc_subject_form, 
st.X_HSGBU_VISIT_FORM AS edc_visit_form,
st.X_HSGBU_EDC_ENV AS edc_env,
st.X_HSGBU_ENR_FORM AS edc_enrollment_form,
'etl.user' AS etl_by,
sysdate AS etl_at
FROM CTMS_CDA.v_s_cl_ptcl_ls st
LEFT JOIN CTMS_CDA.v_s_prod_int pgd on pgd.row_id = st.prdint_id 
LEFT JOIN CTMS_CDA.v_s_cl_pgm_App_ls pga on pga.row_id = st.pgm_appln_id
LEFT JOIN IND_VAL va on va.val = pga.Indicator_cd
LEFT JOIN CTMS_CDA.v_s_cl_pgm_ls pgl on pgl.row_Id = st.CL_PGM_ID
WHERE PAR_PTCL_ID IS NULL
ORDER BY 2