Create proc [dbo].[Node_Api_Driver_TaxiMeter_Start]
 @smartCode bigint =0
,@carCode bigint =0
,@driverCode bigint =0
,@natCode char(10)
,@gender tinyint
,@tariffCode int
,@chairPosition int
,@tripType int
,@companyCode int = 1
AS
BEGIN
	set @tariffCode = 0

	
	--به دست اوردن موقعیت کنونی خودرو جهت دریافت ایستگاه مبدا راننده
	-- در صورت یافت نشدن ایستگاه تلاش برای به دست اوردن ایستگاه از سفر
	declare @startFromSt int = 0
	select top 1 @startFromSt = dbo.Node_FindSt(lat,lon,1,@companyCode) from Lastlatlon where 
	taxicod = @driverCode
	and smartCode =@smartCode
	and carCode = @carCode

	if(@startFromSt=0)
	begin
		select @startFromSt = stCode from ContactsTemp
		where taxicode = @driverCode 
		and isnull(Finished,0) = 0
	end

	
	
	declare @carDegree int,@carClass int,@lineCode int

	select  @carClass = CarClass,
	@carDegree = degree from Khodro 
	left outer join CarType  on TCode = Ctype where id = @carCode

	select @lineCode =khatId from CarKhat where khat2 = @driverCode

	declare @tripCode int = 0
	select @tripCode = dbo.Node_isDriverInTrip(@driverCode)

	INSERT INTO [dbo].[tblTaxiMeter]
           (
            [smartCode]
           ,[carCode]
           ,[natCode]
		   ,[driverCode]
           ,[passengerCode]
           ,[sex]
           ,[startDate]
		   ,[uuid]
		   ,[chairPosition]
		   ,[tariffCode]
		   ,tripCode
        )
     VALUES
           (
            @smartCode
           ,@carCode
           ,@natCode
		   ,@driverCode
           ,null
           ,@gender
           ,GETDATE()
		   ,newId()
		   ,@chairPosition
		   ,@tariffCode
		   ,@tripCode
     )

	declare @tripId int = @@identity

 	declare @minPrice numeric(18,0)
 	declare @minPriceNight numeric(18,0)

	declare @nightPercent Float
	declare @dayPercent Float
	declare @wetherPercent Float
	declare @incomePrice numeric(18, 0) 
	declare @pricePerKM numeric(18, 0) 
	declare @pricePerStopingMin numeric(18, 0) 
	declare @pricePerMovingMin numeric(18, 0) 
	declare @freeDistance int 
	declare @freeStopTime int 
	declare @freeMoveTime int 
	declare @increasePercent float = 1
	declare @firstKm	int
	declare @priceFirstKm numeric(18,0) 
	declare @maxStopSpeed float
	declare @nightFrom int
	declare @nightTo int
	declare @tmTitle nvarchar(100)
	declare @increasePercentDesc nvarchar(100)= ''
	declare @roundNumber int = 2
	declare @pricePerFirstKM numeric(18, 0) 
	declare @startFirstKm int
	 select 
	 @incomePrice =  incomePrice,
	 @minPrice = minPriceDay,--minPriceNight
	 @minPriceNight = minPriceNight,--minPriceNight

	 @pricePerKM = pricePerKM,
	 @pricePerFirstKM = priceFirstKm,
	 @startFirstKm = firstKm,
	 @pricePerStopingMin = pricePerStopingMin,
	 @pricePerMovingMin = pricePerMovingMin,
	 @freeDistance = freeDistance,
	 @freeStopTime = freeStopTime,
	 @freeMoveTime = freeMoveTime,
	 @maxStopSpeed = maxStopSpeed/3600,  --  km/h تبدیل میشه از  meter/second 
	 @dayPercent = (isnull(cast(increasePersentDay as float),0)+100)/100, --increasePersentDay
	 @wetherPercent = (isnull(cast(weatherAddedPercent as float),0)+100)/100, --increasePersentDay
	
	 @nightPercent = (isnull(cast(increasePersentNight as float),0)+100)/100, --increasePersentDay
	 @nightFrom = nightFrom,
	 @nightTo = nightTo,
	 @tmTitle = tariffName,
	 @roundNumber = roundNumber
	 from CarClassTaximeter

	 	where
		(classCode=(isnull(@carClass,0)) or (isnull(classCode,0)=0))
	and (carDegree=(isnull(@carDegree,0)) or (isnull(carDegree,0)=0))
	and (lineCode=(isnull(@lineCode,0)) or (isnull(lineCode,0)=0))
	and (companyCode=(isnull(@companyCode,0)) or (isnull(@companyCode,0)=0))
    --and ((@startFromSt>=startStation)and(@startFromSt<=endStation))
 	and (archiveDate > GETDATE() or archiveDate is null)
	and (saveDate < GETDATE() or saveDate is null)
	and useInTaximeter = 1
	 
	
	declare @isNight tinyint = 0
	declare @currentHour int = DATEPART(HOUR, GETDATE())
	if(@currentHour>= @nightFrom or @currentHour <= @nightTo)
	begin
		set  @isNight = 1
		set @increasePercent = @nightPercent
		--set @increasePercentDesc = CONCAT((@nightPercent-1)*100,'% افزایش نرخ شب ')
		set @minPrice = @minPriceNight
	end
	else 
	begin
		set  @isNight = 0
		set @increasePercent = @dayPercent
		--if(@dayPercent>1)
		--	set @increasePercentDesc =  CONCAT((@dayPercent-1)*100,'% افزایش نرخ روز ')
	end 

	declare @grade int = 0
	select @grade = grade from  tblWeatherConditions
	where startTime<getDate() 
		and (archiveTime is null or archiveTime>GETDATE())
		and @startFromSt<=toStCode
		and @startFromSt>=fromStCode
	
	
	

	if @wetherPercent > 1 
	begin
		if @increasePercent >0
			set @increasePercent = @increasePercent+@wetherPercent-1
		else 
			set @increasePercent = @wetherPercent

		set @increasePercentDesc = @increasePercentDesc+' + افزایش نرخ شرایط خاص '
	end
	else
	begin
		select @wetherPercent = case when @grade = 1 then orangeStatusPercent 
				when @grade = 2 then redStatusPercent 
				else 0 end 
		from Savabet
		set @wetherPercent = (isnull(cast(@wetherPercent as float),0)+100)/100
	
		if @wetherPercent > 1
		begin
			if @increasePercent >0
				set @increasePercent = @increasePercent+@wetherPercent-1
			else 
				set @increasePercent = @wetherPercent

			set @increasePercentDesc = @increasePercentDesc+' + افزایش نرخ شرایط خاص '
		end
	end

	if @increasePercent is null or @increasePercent=0
	begin
		set @increasePercent = 1 
		set @increasePercentDesc  = '' 
	end
	set @increasePercentDesc = 'مبنای دریافت نهایی مبلغ سفر از مسافر مبلغ نمایش داده شده پس از زدن دکمه خاتمه سفر میباشد.'
	select	
	@minPrice *dbo.GetCurrencyExchangeRate() as minPrice,
	cast((@increasePercent*100)-100 as int) as increasePercent,
	cast(@incomePrice as int)*dbo.GetCurrencyExchangeRate() as incomePrice,
	cast(@pricePerKM as int)*dbo.GetCurrencyExchangeRate() as pricePerKM,
	cast(@pricePerFirstKM as int)*dbo.GetCurrencyExchangeRate() pricePerFirstKM,
	@startFirstKm as startFirstKM,
	cast(@pricePerStopingMin as int)*dbo.GetCurrencyExchangeRate() as pricePerStoppingMin,
	cast(@pricePerMovingMin as int)*dbo.GetCurrencyExchangeRate() as pricePerMovingMin,
	@freeDistance as freeDistance,
	@freeStopTime as freeStopTime,
	@freeMoveTime as freeMoveTime,
	@roundNumber as roundNumber,
	0 as roundStatus, 
	@nightTo  as nightTo,
	@nightFrom as nightFrom,
    @increasePercentDesc as increasePercentDesc,
	@maxStopSpeed as maxStopSpeed,
	@gender as  gender,
	@tripId as tmCode,
	@tmTitle as tmTitle
	   
end