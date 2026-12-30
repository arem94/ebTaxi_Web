Create FUNCTION [dbo].[Node_GetDriverGroupName] (@driverCode int,@smartCode int)
RETURNS Varchar(100)
AS
BEGIN
	declare @groupName varchar(100)

	select top 1 @groupName = shiftGroupName from tblShiftGroupDrv
	left outer join tblShiftGroups on shiftGroupCode = tblShiftGroups.id
	where smartCode = @smartCode
	and driverCode = @driverCode
	and tblShiftGroupDrv.archiveDate is null
	order by tblShiftGroupDrv.id desc 

	return @groupName
END