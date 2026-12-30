Create FUNCTION [dbo].[Node_CheckAutoAcceptByDriverCode] (@DriverCode int)  
RETURNS tinyint
AS  
BEGIN 

	declare @autoAcceptTrip tinyint = 0
	declare @forceDriverAutoAccept tinyint = 0
	declare @startForceAutoAccept int = 0
	declare @endForceAutoAccept int = 0

	declare @driverCanAutoAcceptEnable tinyint = 0
	declare @result tinyint = 0
	select
	@forceDriverAutoAccept = forceDriverAutoAccept ,
	@startForceAutoAccept = startForceAutoAccept,
	@endForceAutoAccept = endForceAutoAccept,
	@driverCanAutoAcceptEnable = driverCanAutoAcceptEnable
	from  Savabet
	
	declare @smartCode int 
	declare @isAutoAcceptEnable tinyint = 0
	declare @isAutoAcceptAccess tinyint = 0
	declare @isAutoAcceptForce tinyint = 0
	set @smartCode = dbo.Node_DriverCode2SmartCode(@driverCode)

	select 
	@isAutoAcceptEnable = isAutoAcceptEnable,
	@isAutoAcceptAccess = isAutoAcceptAccess,
	@isAutoAcceptForce = isAutoAcceptForce 
	from drivers  where  parNo = @smartCode
	--دریافت خودکار اجباری برای تمام رانندگان میباشد
	if(@forceDriverAutoAccept=1 and dbo.Node_TimeIsInBound(@startForceAutoAccept,@endForceAutoAccept) = 1  and @driverCanAutoAcceptEnable = 1)
		set @result = 1

	--دریافت خودکار اختیاری توسط راننده 
	if(@isAutoAcceptEnable = 1 and @driverCanAutoAcceptEnable = 1)
		set @result = 1
	
	--دریافت خودکار اجباری برای راننده خاص
	if(@isAutoAcceptForce = 1 and @driverCanAutoAcceptEnable = 1 )
		set @result = 1

	return @result


END

