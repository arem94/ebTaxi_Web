Create FUNCTION [dbo].Node_GetDriverCarClass (@driverCode int)
RETURNS int  AS  
BEGIN 
	declare @carType int = null

	select  @carType =CarClass from  Khodro 
	where id = dbo.Node_DriverCode2CarCode(@driverCode)

	return @carType
END
