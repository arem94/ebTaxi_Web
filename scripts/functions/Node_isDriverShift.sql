Create  FUNCTION [dbo].[Node_isDriverShift] (@driverCode int,@smartCode int,@datetime datetime2(0))
RETURNS int
AS
BEGIN

	declare @currentTime time(0) = @datetime
	declare @currentDate date = @datetime

	declare @isDriverShift int = -1
	select @isDriverShift = forcePresence from  tblShiftHeader tsh
	left outer join tblShiftDetails tsd on tsd.shiftCode = tsh.id and tsd.shiftDate = @currentDate
	left outer join tblShiftGroups tsg on tsg.id = tsd.shiftGroupCode 
	left outer join tblShiftGroupDrv tsgd on tsgd.shiftGroupCode = tsg.id 

	where tsh.archiveDate is null
	and @currentTime >= tsh.startTime 
	and @currentTime <= tsh.endTime
	and tsd.archiveDate is null
	and tsgd.archiveDate is null
	and @driverCode = driverCode

	return @isDriverShift
END