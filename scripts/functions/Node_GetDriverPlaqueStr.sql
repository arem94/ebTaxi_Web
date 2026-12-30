Create FUNCTION [dbo].[Node_GetDriverPlaqueStr]  (@driverCode int)
RETURNS varchar(50)  AS  
BEGIN 
	 declare @carPlaque varchar(50) = null

	select @carPlaque = concat(p3,ph,p2) from  Khodro 
	left outer join CarType on CType = CarType.TCode
	where id = dbo.Node_DriverCode2CarCode(@driverCode)

	return @carPlaque
END

