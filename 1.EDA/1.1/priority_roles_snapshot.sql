-- 1. Stage the source rows (TEMP table lives only for this session)
CREATE OR REPLACE TEMP TABLE src_priority_jobs AS
SELECT
    jpf.job_id,
    jpf.job_title_short,
    cd.name AS company_name,
    jpf.job_posted_date,
    jpf.salary_year_avg,
    r.role_level AS priority_lvl,
    CURRENT_TIMESTAMP AS updated_at
FROM data_jobs.job_postings_fact AS jpf
LEFT JOIN data_jobs.company_dim AS cd
    ON jpf.company_id = cd.company_id
INNER JOIN staging.priority_roles AS r
    ON jpf.job_title_short = r.role_name;

-- -- 2. Update rows whose priority changed
-- UPDATE main.priority_jobs_snapshot AS tgt
-- SET
--     priority_lvl = src.priority_lvl,
--     updated_at   = src.updated_at
-- FROM src_priority_jobs AS src
-- WHERE tgt.job_id = src.job_id
--   AND tgt.priority_lvl IS DISTINCT FROM src.priority_lvl;

-- -- 3. Insert rows not in the snapshot yet
-- INSERT INTO main.priority_jobs_snapshot
-- SELECT src.*
-- FROM src_priority_jobs AS src
-- WHERE NOT EXISTS (
--     SELECT 1 FROM main.priority_jobs_snapshot AS tgt
--     WHERE tgt.job_id = src.job_id
-- );

merge into main.priority_jobs_snapshot AS tgt
using src_priority_jobs AS src
on tgt.job_id = src.job_id
when matched and tgt.priority_lvl is distinct from src.priority_lvl then
    update set
        priority_lvl = src.priority_lvl,
        updated_at   = src.updated_at
when not matched then
    insert (job_id, job_title_short, company_name,
     job_posted_date, salary_year_avg, priority_lvl,
      updated_at)
    values (src.job_id, src.job_title_short, 
    src.company_name, src.job_posted_date,
     src.salary_year_avg, src.priority_lvl, src.updated_at);
when not matched by source then
    delete;
-- 4. Check
SELECT
    job_title_short,
    COUNT(*) AS job_count,
    MAX(priority_lvl) AS priority_lvl,
    MAX(updated_at) AS updated_at
FROM main.priority_jobs_snapshot
GROUP BY job_title_short
ORDER BY job_count DESC;