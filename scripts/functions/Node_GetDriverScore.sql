Create FUNCTION [dbo].[Node_GetDriverScore]  (@driverCode int,@smartCode int)
RETURNS int AS  
BEGIN 
	declare @score int = 0
	select @score = score
	from tblActiveDriver where driverCode =@driverCode and smartCode = @smartCode
	return @score
END