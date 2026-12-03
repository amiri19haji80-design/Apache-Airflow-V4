SELECT /*+ BROADCAST(dt) */
       'CRM+' AS interaction_source,
       'Meeting' interaction_type,
       pcp.file_date,
       pcp.call_id,
       pcp.fst_name first_name,
       pcp.last_name,
       pcp.per_title,
       pcp.job_title,
       pcp.contact_id,
       pcp.coverage_role,
       pcp.position_name,
       pcp.function_name,
       pcp.client_id,
       pcp.client_name,
       pcp.client_country,
       pcp.type_of_attendee,
       CAST(NULL AS STRING) registration_status,
       pm.meeting_date interaction_date,
       COALESCE(ct.bnpp_employee_flag, ' ') bnpp_employee_flag
FROM   fact_client_ptcpt pcp
       LEFT JOIN  fact_meeting pm ON pcp.call_id = pm.call_id
       LEFT JOIN  dim_contact_info ct ON pcp.contact_id = ct.contact_id
       INNER JOIN dim_date dt ON DATE_TRUNC('DAY', pm.meeting_date) = dt.date_value
WHERE  dt.year_value BETWEEN YEAR(CURRENT_DATE() - INTERVAL '1' DAY) - 2
                         AND YEAR(CURRENT_DATE() - INTERVAL '1' DAY) + 1
  AND  (COALESCE(ct.bnpp_employee_flag, ' ') IN ('N', ' ')
        OR EXISTS (SELECT 1 FROM dim_client_info cli
                   WHERE pcp.client_id = cli.marketing_client_id
                     AND cli.bl_marketing_group IN ('BNP PARIBAS ASSET MANAGEMENT - AM',
                                                    'BNP PARIBAS WEALTH MANAGEMENT - WM')))








SELECT
    -- Fixed
    'BBG Chat'                                            AS interaction_source,
    'Chat'                                                AS interaction_type,
    -- General
    TO_DATE(REPLACE(bbg.day_date, '_', '-'))              AS interaction_date,
    -- same YTD derivation as CRM Plus fact_all_interactions (MMDD vs current MMDD)
    CASE
        WHEN MONTH(TO_DATE(REPLACE(bbg.day_date, '_', '-'))) * 100
             + DAY(TO_DATE(REPLACE(bbg.day_date, '_', '-')))
             < MONTH(CURRENT_DATE()) * 100 + DAY(CURRENT_DATE())
        THEN 'Y'
        ELSE 'N'
    END                                                   AS ytd_flag,
    bbg.interaction_id                                    AS call_id,
    bbg.bnpp_uid                                          AS employee_uid,
    COALESCE(CONCAT(e.first_name, ' ', e.last_name), 'N/A') AS employee_name,
    e.corporate_email_address                             AS employee_email_address,
    rp.country_name                                       AS employee_country,
    rp.region_name                                        AS employee_region,
    rp.team_name                                          AS team_name,
    rp.sub_business_line                                  AS sub_business_line,
    e.status                                              AS employee_registration_status,
    rp.sam                                                AS employee_nt_login,
    rp.employee_role                                      AS employee_role,
    rp.gbl                                                AS employee_gbl,
    rp.coverage                                           AS coverage,
    rp.role_type                                          AS role_type,
    rp.jad_emp_label                                      AS jad_emp_label,
    rp.disabled                                           AS disabled,
    rp.fic_flag                                           AS employee_fic_flag,
    ARRAY_JOIN(
        COLLECT_SET(
            CONCAT(
                COALESCE(CONCAT(e.first_name, ' ', e.last_name), 'N/A'),
                ' (',
                COALESCE(rp.gbl, 'TRANSVERSAL'),
                ' - ',
                COALESCE(rp.employee_role, 'Other'),
                ')'
            )
        ) OVER (PARTITION BY bbg.room_id),
        ', '
    )                                                     AS all_attendees,
    -- Chat specific (casts: Nucleus got these types from pandas)
    bbg.room_id                                           AS chat_room_id,
    SPLIT(bbg.room_id, '-')[0]                            AS chat_room_type,
    CAST(bbg.sales_msg_count_blast AS BIGINT)             AS chat_sales_msg_count_blast,
    CAST(bbg.client_msg_count_blast AS BIGINT)            AS chat_client_msg_count_blast,
    CAST(bbg.sales_msg_count_without_blast AS BIGINT)     AS chat_sales_msg_count_without_blast,
    CAST(bbg.client_msg_count_without_blast AS BIGINT)    AS chat_client_msg_count_without_blast,
    CAST(bbg.is_interaction_without_blast AS BOOLEAN)     AS chat_is_interaction_without_blast,
    -- Mappings
    m.APPVENUE_CONTACT_ID                                 AS map_appvenue_contact_id,
    m.CRM_CONTACT_ID                                      AS map_crm_contact_id,
    m.CRM_CONTACT_NAME                                    AS map_crm_contact_name,
    m.CRM_CONTACT_CITY                                    AS map_crm_contact_city,
    m.CRM_CONTACT_COUNTRY                                 AS map_crm_contact_country,
    m.CRM_CONTACT_STATUS                                  AS map_crm_contact_status,
    m.CRM_CLIENT_ID_BLMG                                  AS map_crm_client_id_blmg,
    m.CRM_CLIENT_BLMG                                     AS map_crm_client_blmg,
    m.CRM_CLIENT_ID_MC                                    AS map_crm_client_id_mc,
    m.CRM_CLIENT_MC                                       AS map_crm_client_mc,
    m.CRM_CLIENT_TYPE                                     AS map_crm_client_type,
    m.CRM_CLIENT_COUNTRY                                  AS map_crm_client_country,
    CURRENT_TIMESTAMP()                                   AS last_update_date
FROM bbg_chat_monitor_bronze bbg
LEFT JOIN bbg_contact_mapping m
       ON bbg.client_uuid = m.APPVENUE_CONTACT_ID
LEFT JOIN dim_emp_info e
       ON bbg.bnpp_uid = e.global_uid
LEFT JOIN (
    SELECT uid, sam, country_name, region_name, team_name, sub_business_line,
           employee_role, gbl, coverage, role_type, jad_emp_label, disabled, fic_flag
    FROM (
        SELECT *, ROW_NUMBER() OVER (PARTITION BY uid ORDER BY call_id) AS rn
        FROM bnp_role_priority
        WHERE uid IS NOT NULL
    ) t
    WHERE rn = 1
) rp ON bbg.bnpp_uid = rp.uid
WHERE bbg.bnpp_uid IS NOT NULL
  AND bbg.client_uuid IS NOT NULL