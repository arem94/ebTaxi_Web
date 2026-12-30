declare @status int = 1
declare @resultMsg varchar(500)
declare @ipFilter varchar(500)
declare @isLocked tinyint = 0
declare @isAdmin tinyint = 0
declare @timeNow datetime2(7) = getDate()
declare @isPasswordExpire tinyint


Select top 1 
	@isLocked = case when isnull(lockStatusCode,0) > 0 then 1 else 0 end
from ManageTaxi.dbo.UserStatus 
WHERE userCode = @userCode
order by id desc


Select top 1 
@isPasswordExpire = case when isnull(archiveTime,@timeNow)< @timeNow then 1 else 0 end
from ManageTaxi.dbo.UserPassword 
WHERE userCode = @userCode
order by id desc

if(@isLocked = 1 )
begin
	set @resultMsg = 'کاربر مسدود میباشد'
	set @status = -2
end
else if(@ipv4 not like '%'+isnull(@ipFilter,@ipv4)+'%') 
begin
	set @resultMsg = 'شما مجاز به ورود از این آدرس نیستید'
	set @status = -4
end
else if(@isPasswordExpire = 1)
begin
	set @resultMsg = 'پسورد منقضی شده است'
	set @status = -1
end

select case when @status < 0 then -1 else @status end as [status],@resultMsg as msg
