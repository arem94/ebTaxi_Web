Create proc [dbo].[Node_Api_Panel_Calc_Price]
	@backToOrigin bit,
	@moreLoad bit=0,
	@morePeople bit=0,
	@addresses AddressModelV2 READONLY ,
	@disposal bit=0,
	@cooler bit=0,
	@driverSex tinyint=0,
	--0 not important  1  man  2 woman
	@classCode int,
	@stopTime int,
	@discountCode nvarchar(100),
	@userCode int,
	@extraFare decimal(18,0),
	@phoneNumber varchar(15),
	@custName varchar(100),
	@reserveTime datetime2(7) = null,
	@escortCount int = null,
	@companyCode int = 1,
	@lineCode int = 901,
	@oStCode int = 0,
	@parking int=0,
	@driverCode int = 0,
	@smartCode int ,
	@carCode int,
	@p2 int= null,
	@p3 int= null,
	@ph char(1)= null,
	@pIran int = null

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

	--در صورت عدم ارسال کد خودرو از سمت کاربر 
	--اولین خودرو در صف به عنوان راننده ی پیشنهادی انتخاب میشود
	if(isnull(@driverCode,0) =0 )
	begin
		select @driverCode = taxiCode,@smartCode = smartCode ,@carCode = carCode  from  StRegister where stRId = [dbo].[Node_FindStFirstPriority_StRegId](@oStCode,null,@classCode,'')
	end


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



			
			declare @price  numeric(18,0)
			declare @carType int

			set @carType = dbo.Node_GetDriverCarType(@driverCode)

			--set @price=dbo.CalcPriceByStation(@stopTime,0,@backToOrigin,@distance1,@distance2,0,@morePeople,@moreLoad,0,@extraFare/dbo.GetCurrencyExchangeRate(),@cooler,0,@traffic,@parking)
			set @price = dbo.Node_CalcPrice(@stopTime,@backToOrigin,@addresses,0,@morePeople,@moreLoad,0,@extraFare/dbo.GetCurrencyExchangeRate(),@cooler,@classCode,@parking,@companyCode,@lineCode,@driverCode,@oStCode)

			declare @CountClass int = 0
			select @CountClass = classId
			from CarClass
			where (@classCode = classId) and isActive = 1

			if(@CountClass=0)
			select top 1
				@classCode = classId
			from CarClass
			where isActive = 1


			

			declare @extraFareLine int = 0
			select @extraFareLine = extraFare from  khat where KhCode = @lineCode
			set @extraFareLine =  cast((@price/100*@extraFareLine ) as numeric(18,0))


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
				,companyCode 
				,lineCode 
				,custName 
				,oStCode
				,driverCode
				,smartCode
				,carCode)
			VALUES
				( @userCode
				   , case when @disposal = 0  then @price/dbo.GetCurrencyExchangeRate() else 0 end
				   , GETDATE()
				   , @backToOrigin
				   , @moreLoad
				   , @morePeople
				   , @stopTime
				   , @classCode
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
				   , @extraFareLine/dbo.GetCurrencyExchangeRate()
				   , @disposal
				   , @cooler
				   , @driverSex
				   , @reserveTime
				   , @escortCount
				   , @companyCode
				   , @lineCode
				   , @custName
				   , @oStCode
				   , @driverCode
				   , @smartCode
				   , @carCode
				   )
			declare @lastTripRequestTempId int
			set  @lastTripRequestTempId = SCOPE_IDENTITY() 

	

			declare @currentHour int
			declare @afterDay int

			SELECT @currentHour = DATEPART(HOUR, GETDATE());
			if(@currentHour>17)
				set	@afterDay = 2
			else
				set	@afterDay = 1


			
			select @p3 = p3,@ph = ph,@p2 = p2,@pIran= Piran from  Khodro 
			left outer join CarType on CType = CarType.TCode
			where id = dbo.Node_DriverCode2CarCode(@driverCode)
			and isnull(p3,0)<>''

			select
				cast(1 as bit) as status,
				'پس کرایه' as priceDesc,
				concat('مازاد کرایه : ',dbo.AddSeperator(@extraFareLine),' تومان') as extraFareLineStr,
				@extraFareLine as extraFareLine,

				@price as price,
				dbo.GetPriceStr(@price, case when @disposal=0 then null else 0 end) as priceStr,
				'' as tripDesc,
				@driverCode as sugDrvCode,
				@smartCode as sugSmartCode,
				@carCode as sugCarCode,
				replace(cast( @driverCode as varchar(10)),cast (@lineCode as varchar(10)),'') as drv3Code,
				dbo.Node_GetDriverPlaqueStr(@driverCode) as plaqueStr,
				@p2 as p2,
				@p3 as p3,
				@ph as ph,
				12 as pIran,
				@classCode as tripType,
				@discountCode as discountCode,
				@lastTripRequestTempId as tripTempId,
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
				isnull(backToOriginOption,1) as backToOriginOption,
				isnull(descOption,1) as descOption,
				isnull(stopOption,1) as stopOption,
				concat((isnull(@distance1,0)+isnull(@distance2,0)),' متر') as distance,
				concat((isnull(@duration1,0) + isnull(@duration2,0))/60,' دقیقه') as duration,
				isnull(maxDestCount,2) as maxDestCount,
				isnull(resMinStep,30) as resMinStep,
				CONVERT(varchar, dateadd(DD,@afterDay,getDate()), 23) + ' 07:00:00' as reserveFrom,
				CONVERT(varchar, dateadd(DD,@afterDay,getDate()), 23) + ' 21:00:00' as reserveTo

			from CarClass
			where (@classCode = classId)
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

