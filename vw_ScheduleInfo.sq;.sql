   
  
alter view vw_ScheduleInfo as     
WITH ScheduleInfo AS (    
    SELECT    
        j.name AS JobName,    
        s.name AS ScheduleName,    
        s.enabled AS ScheduleEnabled,    
        s.freq_type,    
        s.freq_interval,    
        s.freq_subday_type,    
        s.freq_subday_interval,    
        s.freq_relative_interval,    
        s.freq_recurrence_factor,    
        s.active_start_date,    
        s.active_end_date,    
        s.active_start_time,    
        s.active_end_time,    
        -- Build day/interval description    
        CASE s.freq_type    
            WHEN 1 THEN 'One time'    
            WHEN 4 THEN    
                'Every ' + CAST(s.freq_interval AS varchar(10)) + ' day(s)'    
            WHEN 8 THEN    
                'Every ' +    
                STUFF(    
                    CASE WHEN s.freq_interval & 1  = 1  THEN ', Sunday'    ELSE '' END +    
                    CASE WHEN s.freq_interval & 2  = 2  THEN ', Monday'    ELSE '' END +    
                    CASE WHEN s.freq_interval & 4  = 4  THEN ', Tuesday'   ELSE '' END +    
                    CASE WHEN s.freq_interval & 8  = 8  THEN ', Wednesday' ELSE '' END +    
                    CASE WHEN s.freq_interval & 16 = 16 THEN ', Thursday'  ELSE '' END +    
                    CASE WHEN s.freq_interval & 32 = 32 THEN ', Friday'    ELSE '' END +    
                    CASE WHEN s.freq_interval & 64 = 64 THEN ', Saturday'  ELSE '' END    
                ,1,2,'')    
            WHEN 16 THEN    
                'On day ' + CAST(s.freq_interval AS varchar(10)) + ' of every ' +    
                CAST(s.freq_recurrence_factor AS varchar(10)) + ' month(s)'    
            WHEN 32 THEN    
                'On the ' +    
                CASE s.freq_relative_interval    
                    WHEN 1 THEN 'first'    
                    WHEN 2 THEN 'second'    
                    WHEN 4 THEN 'third'    
                    WHEN 8 THEN 'fourth'    
                    WHEN 16 THEN 'last'    
                    ELSE 'nth'    
                END + ' ' +    
                CASE s.freq_interval    
                    WHEN 1 THEN 'Sunday'    
                    WHEN 2 THEN 'Monday'    
                    WHEN 3 THEN 'Tuesday'    
                    WHEN 4 THEN 'Wednesday'    
                    WHEN 5 THEN 'Thursday'    
                    WHEN 6 THEN 'Friday'    
                    WHEN 7 THEN 'Saturday'    
                    WHEN 8 THEN 'day'    
                    WHEN 9 THEN 'weekday'    
                    WHEN 10 THEN 'weekend day'    
                    ELSE 'day'    
                END +    
                ' of every ' + CAST(s.freq_recurrence_factor AS varchar(10)) + ' month(s)'    
            WHEN 64 THEN 'When SQL Server Agent starts'    
            WHEN 128 THEN 'When the computer is idle'    
            ELSE 'Unknown frequency'    
        END AS FrequencyText,    
        -- Build time-of-day description    
        CASE s.freq_subday_type    
            WHEN 1 THEN    
                ' at ' +    
                STUFF(STUFF(RIGHT('000000' + CAST(s.active_start_time AS varchar(6)), 6),    
                            3, 0, ':'), 6, 0, '')    
            WHEN 2 THEN    
                ' every ' + CAST(s.freq_subday_interval AS varchar(10)) + ' second(s)' +    
                ' between ' +    
                STUFF(STUFF(RIGHT('000000' + CAST(s.active_start_time AS varchar(6)), 6),    
                            3, 0, ':'), 6, 0, '') +    
                ' and ' +    
                STUFF(STUFF(RIGHT('000000' + CAST(s.active_end_time AS varchar(6)), 6),    
                            3, 0, ':'), 6, 0, '')    
            WHEN 4 THEN    
                ' every ' + CAST(s.freq_subday_interval AS varchar(10)) + ' minute(s)' +    
                ' between ' +    
                STUFF(STUFF(RIGHT('000000' + CAST(s.active_start_time AS varchar(6)), 6),    
                            3, 0, ':'), 6, 0, '') +    
                ' and ' +    
                STUFF(STUFF(RIGHT('000000' + CAST(s.active_end_time AS varchar(6)), 6),    
                            3, 0, ':'), 6, 0, '')    
            WHEN 8 THEN    
                ' every ' + CAST(s.freq_subday_interval AS varchar(10)) + ' hour(s)' +    
                ' between ' +    
                STUFF(STUFF(RIGHT('000000' + CAST(s.active_start_time AS varchar(6)), 6),    
                            3, 0, ':'), 6, 0, '') +    
                ' and ' +    
                STUFF(STUFF(RIGHT('000000' + CAST(s.active_end_time AS varchar(6)), 6),    
                            3, 0, ':'), 6, 0, '')    
            ELSE ''    
        END AS TimeText,    
        -- Active date range    
        ' (active from ' +    
            CONVERT(varchar(10), CONVERT(date,    
                STUFF(STUFF(RIGHT('00000000' + CAST(s.active_start_date AS varchar(8)), 8),    
                            5, 0, '-'), 8, 0, '-')), 120) +    
            CASE WHEN s.active_end_date <> 99991231 THEN    
                ' to ' +    
                CONVERT(varchar(10), CONVERT(date,    
                    STUFF(STUFF(RIGHT('00000000' + CAST(s.active_end_date AS varchar(8)), 8),    
                                5, 0, '-'), 8, 0, '-')), 120)    
            ELSE ''    
            END +    
        ')' AS DateRangeText    
    FROM msdb.dbo.sysjobs j    
    JOIN msdb.dbo.sysjobschedules js    
        ON j.job_id = js.job_id    
    JOIN msdb.dbo.sysschedules s    
        ON js.schedule_id = s.schedule_id    
)    
SELECT    
    JobName    
, 't' = 'EXEC msdb.dbo.sp_update_schedule @name    = N'''+ScheduleName+''', @enabled = 0;   ',    
    ScheduleName,    
    ScheduleEnabled,    
    FrequencyText + TimeText + DateRangeText AS ScheduleDescription    
FROM ScheduleInfo      