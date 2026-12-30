Create proc [dbo].[Node_Api_Driver_TaxiMeter_Cancel]
 @smartCode bigint =0
,@carCode bigint =0
,@driverCode bigint =0
,@natCode char(10)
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
			   ,tmStatus)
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
			-1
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
end

