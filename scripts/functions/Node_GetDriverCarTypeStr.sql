Create FUNCTION [dbo].[Node_GetDriverCarTypeStr]  (@driverCode int)
RETURNS varchar(50)  AS  
BEGIN 
	 declare @carPlaque varchar(50) = null

	select  @carPlaque =concat(Tname,' ',color) from  Khodro 
	left outer join CarType on CType = CarType.TCode
	where id = dbo.Node_DriverCode2CarCode(@driverCode)

	return @carPlaque
END
