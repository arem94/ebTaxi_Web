Create  FUNCTION [dbo].[Node_GetDriverNationalCode]  (@driverCode int)
RETURNS varchar(50)  AS  
BEGIN 
	declare @driverName varchar(50) = null
	if(isnull(@driverCode ,0) <> 0)
	begin
		select  @driverName=isnull(drivers.NatCode,'') 
		from  Drivers where parNo = dbo.Node_DriverCode2SmartCode(@driverCode)
	end
	return @driverName
END

