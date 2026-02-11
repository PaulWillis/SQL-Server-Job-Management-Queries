CREATE VIEW  vw_CurrentlyRunningJobs as   
SELECT  
    j.name                          AS JobName,  
    ja.start_execution_date         AS StartTime,  
    DATEDIFF(SECOND, ja.start_execution_date, GETDATE()) AS RunSeconds,  
    suser_sname(j.owner_sid)        AS JobOwner,  
    ja.session_id                   AS AgentSessionId  
FROM msdb.dbo.sysjobactivity AS ja  
JOIN msdb.dbo.sysjobs         AS j  ON ja.job_id = j.job_id  
JOIN msdb.dbo.syssessions     AS ss ON ja.session_id = ss.session_id  
JOIN (  
    -- latest SQL Agent session  
    SELECT MAX(session_id) AS session_id  
    FROM msdb.dbo.syssessions  
) AS sess ON ja.session_id = sess.session_id  
WHERE  
    ja.start_execution_date IS NOT NULL  
    AND ja.stop_execution_date IS NULL  