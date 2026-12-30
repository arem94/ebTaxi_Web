Create proc [dbo].[Node_Api_Driver_TaxiMeter_End]
 @smartCode bigint =0
,@carCode bigint =0
,@natCode char(10)
,@driverCode bigint
,@tmCode int
,@path varchar(max)
,@startLat float
,@startLng float
,@endLat float
,@endLng float
,@price int
,@distance int
,@stopTime int
,@movingTime int
,@pauseTime int
,@chairPosition int
AS
BEGIN
	declare @isExist int = 0
	declare @isExistLog int = 0

	select @isExistLog=count(*) from [ebLogs].[dbo].[tblTaxiMeter] where tmId = @tmCode
	select @isExist=count(*) from tblTaxiMeter where tmId = @tmCode
	
	if(@isExist>0)
	begin
		INSERT INTO [ebLogs].[dbo].[tblTaxiMeter]
		       ([tmId]
		       ,[smartCode]
		       ,[carCode]
		       ,[natCode]
			   ,[driverCode]
		       ,[passengerCode]
		       ,[sex]
		       ,[startDate]
		       ,[endDate]
		       ,[price]
		       ,[distance]
		       ,[movingTime]
		       ,[stopTime]
		       ,[pauseTime]
		       ,[moreLoading]
		       ,[uuId]
		       ,[chairPosition]
			   ,[tariffCode]
			   ,tripCode)
		select tmId,
			smartCode,
			carCode,
			natCode,
			driverCode,
			passengerCode,
			sex,
			startDate,
			GETDATE(),
			@price,
			@distance,
			@movingTime,
			@stopTime,
			@pauseTime,
			moreLoading,
			uuId,
			@chairPosition,
			tariffCode,
			tripCode
		from tblTaxiMeter where tmId = @tmCode
		INSERT INTO [ebLogs].[dbo].[tblTaxiMeterPath]
           ([tmId]
           ,[path]
           ,[startLat]
           ,[startLng]
           ,[endLat]
           ,[endLng])
		VALUES
		      (@tmCode
		      ,@path
		      ,@startLat
		      ,@startLng
		      ,@endLat
		      ,@endLng)
		delete from tblTaxiMeter where tmId = @tmCode

	end 
	else if (@isExistLog>0)
	begin
		update [ebLogs].[dbo].[tblTaxiMeter] set 
				[endDate] = GETDATE()
		       ,[price] = @price
		       ,[distance] = @distance
		       ,[movingTime] = @movingTime
		       ,[stopTime] = @stopTime
		       ,[pauseTime] = @pauseTime
		       ,[chairPosition] = @chairPosition
		where tmId = @tmCode

		update [ebLogs].[dbo].[tblTaxiMeterPath] set
            [path] = @path
           ,[startLat] = @startLat
           ,[startLng] = @startLng
           ,[endLat] = @endLat
           ,[endLng] = @endLng
		where tmId = @tmCode
	end
	

end




