
SELECT 
sd.skills
,round(median(jpf.salary_year_avg),2) as median_salary
--,count(sd.skills) as demand_count--
,round(ln(count(jpf.*)),1) as log_demand_count
,round(median_salary*log_demand_count/1000000,2) as weighted_score
FROM job_postings_fact AS jpf
INNER JOIN skills_job_dim AS sjp
    ON jpf.job_id = sjp.job_id
INNER JOIN skills_dim AS sd
    ON sjp.skill_id = sd.skill_id
where
    jpf.job_title_short = 'Data Engineer'
    and jpf.salary_year_avg > 0
   
group by sd.skills
HAVING
    count(sd.skills) > 100
order by median_salary desc
LIMIT 20

