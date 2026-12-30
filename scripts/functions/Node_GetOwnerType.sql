Create FUNCTION [dbo].[Node_GetOwnerType]  (@smartCode int,@carCode int)
RETURNS int  AS  
BEGIN 

	declare @type int 

	select top 1 @type = [type] from  DrvCar where drvCode = @smartCode and carCode = @carCode
	order by toDate

	return @type
END