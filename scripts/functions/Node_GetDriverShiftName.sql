Create FUNCTION [dbo].[Node_GetDriverShiftName] (@driverCode int,@smartCode int)
RETURNS Varchar(100)
AS
BEGIN
	declare @shiftName varchar(100)
	declare @shiftCode int =  [dbo].[Node_GetDriverShift] (@driverCode,@smartCode)

	select @shiftName = shiftName from tblShiftHeader where id = @shiftCode

	return @shiftName
END