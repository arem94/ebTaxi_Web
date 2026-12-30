Create proc [dbo].[Node_Api_Voip_DriverCode2DriverMobile]
@driverCode bigInt
AS
BEGIN
	select dbo.Node_DriverCode2CarMobile(@driverCode) as mobile
end   
