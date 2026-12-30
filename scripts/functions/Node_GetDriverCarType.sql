Create FUNCTION [dbo].[Node_GetDriverCarType]  (@driverCode int)
RETURNS int  AS  
BEGIN 
	declare @carType int = null

	select  @carType =TCode from  Khodro 
	left outer join CarType on CType = CarType.TCode
	where id = dbo.Node_DriverCode2CarCode(@driverCode)

	return @carType
END
