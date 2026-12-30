Create FUNCTION [dbo].[Node_DriverCanCancelTrip] (@tripCode int, @driverCode int)  
RETURNS bit
AS  
BEGIN  
	return 1
END