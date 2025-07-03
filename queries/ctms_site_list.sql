SELECT DISTINCT
st.PTCL_NUM AS study_num,
st.PTCL_STAT_CD AS study_status, 
st.PTCL_PHASE AS study_phase,
--site.PTCL_RGN_ID region_row_id,
reg.REGION_CD AS region_name,
reg.PTCL_STAT_CD AS region_status,
site.SITE_NUM study_site_num,
site.X_HSGBU_EDC_SITE_NUM edc_site_num,
site.STATUS_CD study_site_status,
sorg.name site_name,
adr.addr street_address,
adr.COUNTRY country,
adr.PROVINCE state,
adr.CITY city,
adr.ZIPCODE postal_code,
c.LAST_NAME pi_last_name, 
c.FST_NAME pi_first_name,
c.email_addr pi_email,
'etl.user' AS etl_by,
sysdate AS etl_at
FROM CTMS_CDA.V_S_PTCL_SITE_LS site
LEFT JOIN CTMS_CDA.v_s_cl_ptcl_ls st on site.cl_ptcl_id = st.row_id
LEFT JOIN (SELECT * FROM CTMS_CDA.v_s_cl_ptcl_ls WHERE PAR_PTCL_ID IS NOT NULL)reg on site.PTCL_RGN_ID = reg.row_id
LEFT JOIN ctms_cda.v_s_org_ext sorg on sorg.par_row_id = site.site_org_id
LEFT JOIN CTMS_CDA.v_s_addr_per adr on adr.row_id = sorg.PR_ADDR_ID
LEFT JOIN ctms_cda.V_S_CONTACT c on c.par_row_id = site.pr_inves_con_id