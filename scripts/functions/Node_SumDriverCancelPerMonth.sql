Create FUNCTION [dbo].[Node_SumDriverCancelPerMonth]  (@driverCode int,@cancelType int)
RETURNS int AS  
BEGIN 
	declare @cancelCount int = 0
	select @cancelCount = count(*) 
	from Contacts
	where taxiCode= @driverCode and status = 6 and sendDate > concat(SubString(dbo.Node_2ShamsiDate(getDate()),1,8),'01') and cancelType = @cancelType
	
	return @cancelCount
END