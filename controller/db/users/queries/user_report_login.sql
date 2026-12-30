select top 15 ipAddress,userAgent,reqTime,status,statusStr
from  ManageTaxi.dbo.UserLogginLogs
where userCode = @userCode
order by id desc