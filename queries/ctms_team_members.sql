SELECT 
psh.ROW_ID pos_row_id,
c.ROW_ID contact_row_id,
RG.row_id study_row_id,
NULL region_row_id,
NULL site_row_id,
'STUDY_TEAM' AS team_level,
psn.ROW_ID postn_row_id,
c.FST_NAME fst_name,
c.LAST_NAME last_name,
c.email_addr email,
ur.login as user_id,
psh.role_cd role_nm,
psh.start_dt,
psh.end_dt,
psh.comments,
CASE WHEN psh.END_DT IS NULL THEN 'Y' ELSE 'N' END AS act_team_mbr,
'etl.user' AS etl_by,
sysdate AS etl_at
FROM v_s_pt_pos_hst_ls psh
INNER JOIN (SELECT ROW_ID FROM CTMS_CDA.v_s_cl_ptcl_ls st
WHERE PAR_PTCL_ID IS NULL) RG  ON RG.row_id =psh.CL_PTCL_ID
LEFT JOIN V_S_POSTN psn on psn.ROW_ID = psh.postn_id
LEFT JOIN V_S_CONTACT c on c.ROW_ID=psn.pr_emp_id 
LEFT JOIN CTMS_CDA.V_S_USER ur on c.ROW_ID=ur.ROW_ID
UNION
SELECT 
psh.ROW_ID pos_row_id,
c.ROW_ID contact_row_id,
st.CL_PTCL_ID study_row_id,
st.PTCL_RGN_ID region_row_id,
psh.PTCL_SITE_ID site_row_id,
'SITE_TEAM' AS team_level,
psn.ROW_ID postn_row_id,
c.FST_NAME fst_name,
c.LAST_NAME last_name,
c.email_addr email,
ur.login as user_id,
psh.role_cd role_nm,
psh.start_dt,
psh.end_dt,
psh.comments,
CASE WHEN psh.END_DT IS NULL THEN 'Y' ELSE 'N' END AS act_team_mbr,
'etl.user' AS etl_by,
sysdate AS etl_at
FROM CTMS_CDA.V_S_ST_POS_HST_LS psh
INNER JOIN V_S_PTCL_SITE_LS st ON st.row_id = psh.PTCL_SITE_ID
LEFT JOIN V_S_POSTN psn on psn.ROW_ID = psh.postn_id
LEFT JOIN V_S_CONTACT c on c.ROW_ID=psn.pr_emp_id
LEFT JOIN CTMS_CDA.V_S_USER ur on c.ROW_ID=ur.ROW_ID
UNION
SELECT 
psh.ROW_ID pos_row_id,
c.ROW_ID contact_row_id,
RG.PAR_PTCL_ID study_row_id,
psh.CL_PTCL_ID region_row_id,
NULL site_row_id,
'REGION_TEAM' AS team_level,
psn.ROW_ID postn_row_id,
c.FST_NAME fst_name,
c.LAST_NAME last_name,
c.email_addr email,
ur.login as user_id,
psh.role_cd role_nm,
psh.start_dt,
psh.end_dt,
psh.comments,
CASE WHEN psh.END_DT IS NULL THEN 'Y' ELSE 'N' END AS act_team_mbr,
'etl.user' AS etl_by,
sysdate AS etl_at
FROM v_s_pt_pos_hst_ls psh
INNER JOIN (SELECT ROW_ID, PAR_PTCL_ID FROM CTMS_CDA.v_s_cl_ptcl_ls st
WHERE PAR_PTCL_ID IS NOT NULL) RG  on RG.row_id =psh.CL_PTCL_ID
LEFT JOIN V_S_POSTN psn on psn.ROW_ID = psh.postn_id
LEFT JOIN V_S_CONTACT c on c.ROW_ID=psn.pr_emp_id
LEFT JOIN CTMS_CDA.V_S_USER ur on c.ROW_ID=ur.ROW_ID