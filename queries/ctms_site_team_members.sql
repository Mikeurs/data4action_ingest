SELECT DISTINCT
--psh.ROW_ID pos_row_id,
st.SITE_NUM AS STUDY_SITE,
ptcl.PTCL_NUM AS STUDY,
sorg.Name AS SITE_NAME,
st.Status_CD AS STUDY_SITE_STATUS,
rgn.REGION_CD  AS REGION_NAME,
psn.pr_emp_id AS pr_emp_id,
c.email_addr EMAIL,
psh.end_dt END_DATE,
c.FST_NAME AS FIRST_NAME,
c.LAST_NAME AS LAST_NAME,
psh.role_cd AS ROLE,
psh.start_dt START_DATE,
CASE WHEN psh.END_DT IS NULL THEN 'Y' ELSE 'N' END AS TEAM_MEMBER_ACTIVE,
psh.comments TEAM_MEMBER_COMMENT,
'etl.user' AS etl_by,
sysdate AS etl_at
FROM CTMS_CDA.S_ST_POS_HST_LS psh
INNER JOIN CTMS_CDA.V_S_PTCL_SITE_LS st ON st.row_id = psh.PTCL_SITE_ID
LEFT JOIN CTMS_CDA.V_S_POSTN psn on psn.ROW_ID = psh.postn_id
LEFT JOIN CTMS_CDA.V_S_CONTACT c on c.ROW_ID=psn.pr_emp_id
LEFT JOIN CTMS_CDA.V_S_USER ur on c.ROW_ID=ur.ROW_ID 
LEFT JOIN CTMS_CDA.s_org_ext sorg on sorg.par_row_id = st.site_org_id
LEFT JOIN (SELECT * FROM CTMS_CDA.S_CL_PTCL_LS WHERE PAR_PTCL_ID IS NULL)ptcl on ptcl.row_id = st.CL_PTCL_ID 
LEFT JOIN (SELECT * FROM CTMS_CDA.S_CL_PTCL_LS WHERE PAR_PTCL_ID IS NOT NULL)rgn on rgn.ROW_ID = st.PTCL_RGN_ID 
