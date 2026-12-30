
Create procedure [dbo].[Node_Api_Voip_DriverMobile2DriverCode]
@driverMobile varchar(11)
as
begin
	declare @Result int
	set @Result = [dbo].[Node_DriverMobile2DriverCode](@driverMobile)
	select isnull(@Result,-1)  as driverCode
end