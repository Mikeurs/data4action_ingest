SELECT 
st.ROW_ID AS ctms_region_row_id,
st.PAR_PTCL_ID AS ctms_study_row_id,
st.REGION_CD AS region_name,
st.PTCL_STAT_CD AS region_status,
st.NUM_PLAN_SITE AS region_site_plan_num,
st.NUM_PLAN_SUBJ AS region_subj_plan_num,
st.NUM_COMPLTD AS region_subj_comp_num,   
st.NUM_ERLY_TERM AS region_subj_erl_term_num,
st.X_HSGBU_NUM_RANDOM AS region_subj_rand_num,
st.NUM_RE_SCREENED AS region_subj_re_scrn_num,
st.NUM_SCRN_FAIL AS region_subj_scrn_fail_num,
st.NUM_SUBJ_ENRL AS region_subj_enrl_num,
st.NUM_SUBJ_SCRN AS region_subj_scrn_num,
st.FST_SBJ_ENRL_DT AS region_fst_subj_enrl_dt,
st.FST_ST_INI_DT AS region_fst_site_ini_dt,
st.LST_SBJ_OFF_SDY AS region_lst_subj_off_dt,
st.DB_LOCK_DT AS region_db_lock_dt,
st.LST_CTR_TERM_DT AS region_lst_site_cls_dt,
st.X_HSGBU_LAST_SUB_ENR_DT AS region_lst_subj_enrl_dt,
st.PR_POSTN_ID prim_team_mbr_id,
'etl.user' AS etl_by,
sysdate AS etl_at
FROM CTMS_CDA.v_s_cl_ptcl_ls st
WHERE PAR_PTCL_ID IS NOT NULL
ORDER BY 2,3