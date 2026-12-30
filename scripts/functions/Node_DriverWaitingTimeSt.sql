Create FUNCTION [dbo].[Node_DriverWaitingTimeSt] (@driverCode int)  
RETURNS int
AS  
BEGIN 
	declare @diffmin int
	select top 1 @diffmin = DATEDIFF(MINUTE, regTime,getDate()) from  StRegisterTemp where taxiCode = @driverCode order by strId desc
	return @diffmin
END

