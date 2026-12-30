Create FUNCTION [dbo].[Node_isDriverOnline]  (@driverCode int)
RETURNS int  AS  
BEGIN 
	declare @count int = 0
	select @count = count(*) from tblActiveDriver where driverCode = @driverCode and isActive = 1
	if(@count > 0)
		set @count = 1
	return @count
END
