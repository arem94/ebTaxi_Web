Create FUNCTION [dbo].[Node_DriverIsLeave] (@DriverCode int)  
RETURNS tinyint
AS  
BEGIN 
	DECLARE @now DATETIME2(7) = GETDATE();
	declare @result int = 0
	select @result = 1 from tblDriverLeave where driverCode = @DriverCode and @now > startTime and @now < endTime 

	return @result


END

