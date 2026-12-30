Create proc [dbo].[Node_Api_Voip_Driver_StationIO]
 @driverCode int = 0
 ,@stCode int = 0
 ,@status int 
AS
BEGIN
	declare @companyCode int = 1
	declare @carCode int = dbo.Node_DriverCode2CarCode(@driverCode)
	declare @smartCode int =dbo.Node_DriverCode2SmartCode(@driverCode)

	exec [dbo].[Node_Api_Driver_SystemIO] @driverCode = @driverCode
		,@smartCode = @smartCode
		,@carCode = @carCode
		,@companyCode =1
		,@status = @status


	exec [dbo].[Node_Api_Driver_StationIO]	@driverCode = @driverCode
		,@smartCode = @smartCode
		,@carCode = @carCode
		,@StCode = @StCode
		,@status = @status 
		,@companyCode =1
	
END