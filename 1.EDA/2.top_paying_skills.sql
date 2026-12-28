
SELECT 
sd.skills
,round(median(jpf.salary),2) as median_salary
,count(sd.skills) as demand_count
FROM job_postings_fact AS jpf
INNER JOIN skills_job_dim AS sjp
    ON jpf.job_id = sjp.job_id
INNER JOIN skills_dim AS sd
    ON sjp.skill_id = sd.skill_id
where
    jpf.job_title_short = 'Data Engineer'
   
group by sd.skills
where 
demand_count > 100
order by median_salary desc
LIMIT 10


