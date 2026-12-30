Create proc [dbo].[Node_Api_Driver_Trip_SetPickUp]
 @tripCode int =0
,@driverCode int =0
AS
BEGIN
	exec [dbo].[Node_Api_Core_Customer_Trip_Status_Message_Send] @tripCode = @tripCode ,@tripStatus = 3;
	
	declare @lat numeric(18,6) = 0 
	declare @lng numeric(18,6) = 0 

	select @lat = lat,@lng = lon from Lastlatlon 
    update  contacts set PUGTime=convert(char(8),CONVERT(time,GETDATE()))
	,PUGDate=dbo.FN_MiladiToShamsi(GETDATE()),PUGLat = @lat,PUGLon = @lng
	where ContId= @tripCode and taxicode=@driverCode
	
end
