Create FUNCTION [dbo].[Node_GetDriverShift] (@driverCode int,@smartCode int)
RETURNS int
AS
BEGIN

	declare @currentTime time(0) = getDate()
	declare @currentDate date = getDate()
	declare @shiftCode int

	select @shiftCode = tsh.id from  tblShiftHeader tsh
	left outer join tblShiftDetails tsd on tsd.shiftCode = tsh.id and tsd.shiftDate = @currentDate
	left outer join tblShiftGroups tsg on tsg.id = tsd.shiftGroupCode 
	left outer join tblShiftGroupDrv tsgd on tsgd.shiftGroupCode = tsg.id 

	where driverCode = @driverCode
	and smartCode = @smartCode
	and @currentTime >= tsh.startTime 
	and @currentTime <= tsh.endTime
	and tsd.archiveDate is null
	and tsh.archiveDate is null

	return @shiftCode
END
