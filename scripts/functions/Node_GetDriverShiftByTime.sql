Create FUNCTION [dbo].[Node_GetDriverShiftByTime] (@driverCode int,@smartCode int,@time dateTime2(7) )
RETURNS Varchar(100)
AS
BEGIN

	declare @currentTime time(0) = @time
	declare @currentDate date = @time
	declare @shiftCode int
	declare @shiftName varchar(100)
	
	select @shiftCode = tsh.id,@shiftName = tsh.shiftName  from  tblShiftHeader tsh
	left outer join tblShiftDetails tsd on tsd.shiftCode = tsh.id and tsd.shiftDate = @currentDate
	left outer join tblShiftGroups tsg on tsg.id = tsd.shiftGroupCode 
	left outer join tblShiftGroupDrv tsgd on tsgd.shiftGroupCode = tsg.id 

	where driverCode = @driverCode
	and smartCode = @smartCode
	and @currentTime >= tsh.startTime 
	and @currentTime <= tsh.endTime
	and tsd.archiveDate is null
	and tsh.archiveDate is null


	return @shiftName
END
