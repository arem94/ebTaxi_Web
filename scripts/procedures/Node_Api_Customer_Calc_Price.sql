Create proc [dbo].[Node_Api_Customer_Calc_Price]
	@backToOrigin bit = 0,
	@moreLoad bit=0,
	@morePeople bit=0,
	@addresses AddressModelV2 READONLY ,
	@disposal bit=0,
	@cooler bit=0,
	@driverSex tinyint=0,
	--0 not important  1  man  2 woman
	@tripType int,
	@stopTime int,
	@discountCode nvarchar(100),
	@userCode int,
	@extraFare decimal(18,0),
	@phoneNumber varchar(11),
	@reserveTime datetime2(7) = null,
	@escortCount int = null,
	@agentType tinyint
AS
BEGIN
	
	
	--declare @addressesSample AddressModel 
	declare @duration1 int
	declare @duration2 int
	declare @distance1 int
	declare @distance2 int
	declare @oLat numeric(18,6)
	declare @oLng numeric(18,6)
	declare @d1Lat numeric(18,6)
	declare @d1Lng numeric(18,6)
	declare @d2Lat numeric(18,6)
	declare @d2Lng numeric(18,6)
	declare @oAddress varchar(200)
	declare @d1Address varchar(200)
	declare @d2Address varchar(200)
	declare @rcount int

	if(ISNULL(@userCode, 0) <> 0)
	begin
		--if @discountCode is valid and not empty
		if(isnull(@discountCode,'')='' or dbo.isDiscountCodeValid(@discountCode,@userCode,@oLat,@oLng,@d1Lat,@d1Lng)=1)
		begin

			set @distance1=0
			set @distance2 =0

			select @oLat=lat, @oLng=lng, @oAddress=[address]
			from @addresses
			where [rowid]=1

			select @rcount=count([rowid])
			from @addresses
			if @rcount>=2
			begin
				select @distance1=isnull(distance,0), @duration1=isnull(duration,0), @d1Lat=lat, @d1Lng=lng, @d1Address=[address]
				from @addresses
				where [rowid]=2
			end

			if @rcount>=3
			begin
				select @distance2=isnull(distance,0), @duration2=isnull(duration,0), @d2Lat=lat, @d2Lng=lng, @d2Address=[address]
				from @addresses
				where [rowid]=3
			end

			declare @prow int

			select @prow=count(classCode)
			from CarClassCalcPrices


			declare @traffic int = cast ((isnull(@distance1,0)+isnull(@distance2,0))*0.06 as int)
			set @traffic = isnull(@duration1,0)+isnull(@duration2,0)-isnull(@traffic,0)
			
			

			declare @price  numeric(18,0)
			  	  set @price = dbo.Node_CalcPrice(
						@stopTime,--stopTime
						0,--backToOrign
						@addresses,-- addresses
						0,--extraKm
						@morePeople,--extraPassenger
						@moreLoad,--extraLoad
						0,--extraDistance
						@extraFare/dbo.GetCurrencyExchangeRate(),--extraFare
						@cooler,--cooler
						@tripType,--carClass
						0,--parking
						1,--companyCode
						0,--lineCode
						@tripType,--carType
						dbo.Node_FindSt(@oLat,@oLng,1,null)--ostCode
						)
			declare @CountClass int = 0
			select @CountClass = classId
			from CarClass
			where (@tripType = classId) and isActive = 1

			if(@CountClass=0)
			select top 1
				@tripType = classId
			from CarClass
			where isActive = 1

			declare @priceStr nvarchar(100) = ''
			select @priceStr=isnull(priceDescriptionCustomer,'') 
			from savabet

			INSERT INTO [dbo].[tblTripRequestTemp]
				([userCode]
				,[price]
				,[reqTime]
				,[isBackToOrigin]
				,[isMoreLoad]
				,[isMorePeople]
				,[stopTime]
				,[tripType]
				,[discountCode]
				,[oLat]
				,[oLng]
				,[d1Lat]
				,[d1Lng]
				,[d2Lat]
				,[d2Lng]
				,[oAddress]
				,[d1Address]
				,[d2Address]
				,[distance1]
				,[distance2]
				,[mobile]
				,duration1
				,duration2
				,extraFare
				,disposal
				,cooler
				,driverSex
				,reserveTime
				,escortCount
				,agentType)
			VALUES
				( @userCode
				   , case when @priceStr <> '' then 0 
					      when @disposal = 0  then @price/dbo.GetCurrencyExchangeRate() else 0 end
				   , GETDATE()
				   , @backToOrigin
				   , @moreLoad
				   , @morePeople
				   , @stopTime
				   , @tripType
				   , @discountCode
				   , @oLat 
				   , @oLng 
				   , @d1Lat
				   , @d1Lng
				   , @d2Lat
				   , @d2Lng
				   , @oAddress
				   , @d1Address
				   , @d2Address
				   , @distance1
				   , @distance2
				   , @phoneNumber
				   , @duration1
				   , @duration2
				   , @extraFare/dbo.GetCurrencyExchangeRate()
				   , @disposal
				   , @cooler
				   , @driverSex
				   , @reserveTime
				   , @escortCount
				   , @agentType
				   )


			declare @currentHour int
			declare @afterDay int

			SELECT @currentHour = DATEPART(HOUR, GETDATE());
			if(@currentHour>17)
				set	@afterDay = 2
			else
				set	@afterDay = 1

			set @price = 0

			select
				cast(1 as bit) as status,
				'پس کرایه' as priceDesc,
				@price as price,
				--dbo.GetPriceStr(@price, case when @disposal=0 then null else 0 end) as priceStr,
				'نمایش کرایه پس از دریافت راننده' as priceStr,

				'' as tripDesc,
				@tripType as tripType,
				@discountCode as discountCode,
				IDENT_CURRENT('tblTripRequestTemp') as tripTempId,
				className as tripTypeStr,
				classDesc as tripTypeDesc,
				classImage as tripTypeIcon,
				isnull(moreLoadOption,0) as moreLoadOption,
				isnull(morePeopleOption,0) as morePeopleOption,
				isnull(disposalOption,1) as disposalOption,
				isnull(coolerOption,0) as coolerOption,
				isnull(driverSexOption,0) as driverSexOption,
				@extraFare as extraFare,
				isnull(escortOption,0) as escortOption,
				isnull(reserveOption,0) as reserveOption,

				isnull(tripReasonOption ,0) as tripReasonOption ,
				isnull(tripReasonForce ,0) as tripReasonForce ,

				isnull(backToOriginOption,1) as backToOriginOption,
				isnull(descOption,1) as descOption,
				isnull(stopOption,1) as stopOption,
				cast(isnull(justReserve,0) as bit) as justReserve,
				isnull(maxDestCount,2) as maxDestCount,
				isnull(resMinStep,30) as resMinStep,
				CONVERT(varchar, dateadd(DD,@afterDay,getDate()), 23) + ' 07:00:00' as reserveFrom,
				CONVERT(varchar, dateadd(DD,@afterDay,getDate()), 23) + ' 21:00:00' as reserveTo

			from CarClass
			where (@tripType = classId)
			--select cast(0 as bit) as status,-1 as errType,'عدم سرویس دهی' as errMsg
		end
		else
		begin
			select cast(0 as bit) as status, -2 as errType, 'کد تخفیف وارد شده معتبر نمیباشد' as errMsg
		end
	end
	else
	begin
		select cast(0 as bit) as status, -2 as errType, 'خطایی در پردازش داده ها به وجود آمده است' as errMsg
	end
END