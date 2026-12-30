Create FUNCTION [dbo].[Node_isDriverInPriorityList]  (@driverCode int,@tripCode int)
RETURNS tinyint  AS  
BEGIN 
	declare @cont1 int
   select @cont1=count(id)from tblTripPriorityAlarms where tripCode=@tripCode and driverCode =cast(@driverCode as varchar(10)) 
	return isnull(@cont1,0)
END