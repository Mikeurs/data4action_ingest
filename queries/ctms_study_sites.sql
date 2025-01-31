SELECT
site.ROW_ID site_row_id,
site.cl_ptcl_id study_row_id,
site.PTCL_RGN_ID region_row_id,
site.SITE_NUM study_site_num,
site.X_HSGBU_EDC_SITE_NUM edc_site_num,
site.STATUS_CD study_site_status,
sorg.name site_name,
sorg_x.ATTRIB_44 local_site_name,
adr.addr street_address,
adr.COUNTRY country,
adr.PROVINCE state,
adr.CITY city,
adr.ZIPCODE postal_code,
c.LAST_NAME pi_lst_name, 
c.FST_NAME pi_fst_name,
cx.ATTRIB_44 local_pi_name,
c.email_addr pi_email,
site.NUM_PLAN_SUBJ num_subj_planned,
site.num_subj_scrn,
site.num_subj_enrl,
site.ST_INITN_CMPL_DT site_init_dt,
Site.site_term_dt,
sbjst.fst_subj_scrn_dt,
sbjst.lst_subj_scrn_dt,
site.fst_subj_enrl_dt,
site.X_HSGBU_LAST_SUB_ENR_DT last_sub_enr_dt,
site.PR_POSTN_ID prim_team_mbr_id,
'etl.user' AS etl_by,
sysdate AS etl_at
FROM CTMS_CDA.V_S_PTCL_SITE_LS site
LEFT JOIN ctms_cda.V_S_CONTACT c on c.par_row_id = site.pr_inves_con_id
LEFT JOIN ctms_cda.V_S_CONTACT_X cx on cx.row_id = c.row_id
LEFT JOIN ctms_cda.v_s_org_ext sorg on sorg.par_row_id = site.site_org_id
LEFT JOIN ctms_cda.v_s_org_ext_x sorg_x on sorg_x.row_id = sorg.row_id
LEFT JOIN CTMS_CDA.v_s_addr_per adr on adr.row_id = sorg.PR_ADDR_ID
LEFT JOIN (SELECT PTCL_SITE_ID, min(STATUS_DATE) FST_SUBJ_SCRN_DT, max(STATUS_DATE) LST_SUBJ_SCRN_DT FROM CTMS_CDA.V_S_CL_SUBJ_ST_LS WHERE STATUS_CD = 'Screened' and status_date IS NOT NULL GROUP BY PTCL_SITE_ID) sbjst on sbjst.PTCL_SITE_ID = site.row_id
ORDER BY site.ROW_ID