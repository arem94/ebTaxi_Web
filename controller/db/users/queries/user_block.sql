insert into ManageTaxi.dbo.UserStatus (userCode,lockTime,startTime,lockStatusCode,lockStatusDesc,blockedBy) values
( @userCode
, @toTime 
, getDate()
, @reasonCode 
, @description
, @blockedBy
)