  
create view vw_AllJobs as   
SELECT   
    j.name AS JobName,  
    j.enabled AS IsEnabled,  
    CASE j.enabled   
        WHEN 1 THEN 'Yes'  
        WHEN 0 THEN 'No'  
    END AS EnabledStatus,  
    j.date_created,  
    j.date_modified,  
    suser_sname(j.owner_sid) AS OwnerName,  
    j.description  
FROM msdb.dbo.sysjobs j