SELECT 
sd.skills
,count(sd.skills) as demand_count
FROM job_postings_fact AS jpf
INNER JOIN skills_job_dim AS sjp
    ON jpf.job_id = sjp.job_id

INNER JOIN skills_dim AS sd
    ON sjp.skill_id = sd.skill_id
where
    jpf.job_title_short = 'Data Engineer'ue
group by sd.skills
order by count(sd.skills) desc
LIMIT 100;
