Create proc [dbo].[Node_Api_Operator_Station_Add2Turn]
 @userCode int	
,@driverCode int	
,@stCode int
,@companyCode int
As
Begin
	declare @smartCode bigint = dbo.Node_DriverCode2SmartCode(@driverCode)
	declare @carCode bigint = dbo.Node_DriverCode2CarCode(@driverCode)

	exec [dbo].[Node_Api_Driver_StationIO]
		 @driverCode = @driverCode
		,@smartCode = @smartCode
		,@carCode = @carCode
		,@StCode = @stCode
		,@status = 1 
		,@companyCode = @companyCode

end


