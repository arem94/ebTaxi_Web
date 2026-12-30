Create proc [dbo].[Node_API_Driver_SOS]

 @driverCode int =0
,@smartCode int =0
,@carCode int =0
,@lat numeric(18,6)= null
,@lng numeric(18,6) = null

AS
BEGIN
	
 if @lat is null
 begin
	select @lat = lat,@lng = lon from  Lastlatlon
	where taxicod = @driverCode
end
INSERT INTO [dbo].[SosEmergency]
           ([CoCode]
           ,[TaxiCode]
           ,[SosText]
           ,[NewMessage]
           ,[SendDate]
           ,[SendTime]
           ,[Lat]
           ,[Long]
		   ,IMEI)
     VALUES
           (0
		   ,@driverCode
		   ,'تماس اضطراري با راننده'
		   ,1
		   ,dbo.FN_MiladiToShamsi(GETDATE())
		   ,convert(char(8),CONVERT(time,GETDATE())) 
		   ,@lat
		   ,@lng
		   ,null
		   )
END

