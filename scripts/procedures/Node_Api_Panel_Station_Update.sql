Create proc [dbo].[Node_Api_Panel_Station_Update]
@userCode int,
@stCode smallint,
@stName varchar(100),
@whiteTo tinyint = null,
@yellowTo  tinyint = null,
@lat Decimal(18,6),
@lng Decimal(18,6),
@polygonStation addressModel ReadOnly,
@polygonStationNight addressModel ReadOnly,
@radius smallint = null,
@capacity int = null,
@stAlt int = null,
@cancelCall tinyint =0,
@autoCancel tinyint =0,
@autoExit tinyint = 0,
@outOfCity tinyint =0 ,
@traffical tinyint=0,
@enableAutoService tinyint = 0,
@enableAutoFreeService tinyint = 0,
@pushSecond tinyint = 0,
@pushthird tinyint = 0,
@oddEven tinyint=0,
@displayForDriver tinyint = 0,
@trafficalStartTime char(8) = null,
@trafficalEndTime char(8) = null,
@oddEvenStartTime char(8) = null,
@oddEvenEndTime char(8) = null,
@politics varchar(150),
@companyCode int= 0,
@lineCode int = 0,
@tripFactorDesc varchar(500),
@autoFreeService tinyint = 0

as
begin
	declare @count int = 0
	select @count = count(*) from  Stations 
	where StId = @stCode
	if(@count>0)
	begin
		update Stations set
            StName=@StName
           ,White=@WhiteTo
           ,yellow=@yellowTo
           ,Traffical=@Traffical
           ,Lat=@Lat
           ,Long=@Lng
           ,Dist=@radius
           ,MaxRegister=@capacity
           ,secondStation=@stAlt
           ,enableForCancelCall=@CancelCall
           ,enableForCancelAuto=@AutoCancel
           ,enableAutoExit=@AutoExit
           ,outsideCity=@outOfCity
           ,enableAutoService=@enableAutoService
           ,enableAutoFreeService=@autoFreeService
           ,pushSecond=@pushSecond
           ,pushthird=@pushthird
           ,oddEven=@oddEven
           ,displayForDriver=isnull(@displayForDriver,0)
           ,trafficalStartTime=@trafficalStartTime
           ,trafficalEndTime=@trafficalEndTime
           ,oddEvenStartTime=@oddEvenStartTime
           ,oddEvenEndTime=@oddEvenEndTime
           ,politics=@politics
		   ,companyCode=@companyCode
		   ,lineCode=@lineCode
		   ,dayPolygon = [dbo].[Node_points2geometry](@stCode,@polygonStation)
		   ,nightPolygon = [dbo].[Node_points2geometry](@stCode,@polygonStationNight)
		   where StId=@StCode	

		select 1 as status,'با موفقیت ویرایش شد' as msg
	end
	else
	begin
		INSERT INTO [dbo].[Stations]
           ([StId]
           ,[StName]
           ,[White]
           ,[yellow]
           ,[Traffical]
           ,[Lat]
           ,[Long]
           ,[Dist]
           ,[MaxRegister]
           ,[secondStation]
           ,[enableForCancelCall]
           ,[enableForCancelAuto]
           ,[enableAutoExit]
           ,[outsideCity]
           ,[enableAutoService]
           ,[enableAutoFreeService]
           ,[pushSecond]
           ,[pushthird]
           ,[oddEven]
           ,[displayForDriver]
           ,[trafficalStartTime]
           ,[trafficalEndTime]
           ,[oddEvenStartTime]
           ,[oddEvenEndTime]
           ,[politics]
		   ,companyCode
		   ,lineCode
		   ,dayPolygon
		   ,nightPolygon
		   )
     VALUES
           (@stCode
           ,@stName
           ,@whiteTo
           ,@yellowTo
           ,@Traffical
           ,@lat
           ,@lng
           ,@radius
           ,@capacity
           ,@stAlt
           ,@cancelCall
           ,@autoCancel
           ,@autoExit
           ,@outOfCity
           ,@enableAutoService
           ,@autoFreeService
           ,@pushSecond
           ,@pushthird
           ,@oddEven
           ,isnull(@displayForDriver,0)
           ,@trafficalStartTime
           ,@trafficalEndTime
           ,@oddEvenStartTime
           ,@oddEvenEndTime
           ,@politics
		   ,@companyCode
		   ,@lineCode
		   ,[dbo].[Node_points2geometry](@stCode,@polygonStation)
		   ,[dbo].[Node_points2geometry](@stCode,@polygonStationNight)
		   )

		select 1 as status,'با موفقیت افزوده شد' as msg
	end
end