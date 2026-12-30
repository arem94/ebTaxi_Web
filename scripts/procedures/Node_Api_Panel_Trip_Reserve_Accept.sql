Create proc [dbo].[Node_Api_Panel_Trip_Reserve_Accept]
	@uuid uniqueidentifier,
	@driverCode int,
	@desc varchar(500),
	@opCode int
AS
BEGIN
	declare @carCode bigint,
	@smartCode bigint
	declare @tripReasonCode int
	select @carCode = carId from  CarKhat where Khat2 = @driverCode
	select @smartCode = drvCode from DrvCar  where carCode = @carCode and Todate is null and isnull(IsActive,0) = 1
	declare @reqId int
	select @reqId = reqId , @tripReasonCode = tripReasonCode
	from  tblReserve  
			where uuid = @uuid

	if(@reqId  is not null)
	begin
		declare @orginLat float
		declare @orginLon float
		declare @destLat float
		declare @destLon float
		declare @toLat2 float
		declare @toLng2 float
		declare @orginDesc varchar(150)
		declare @destDesc varchar(150)
		declare @destAddress2 varchar(150)
		declare @mobile char(10)
		declare @distance Numeric(18,0)
		declare @Price Numeric(18,0)=0
		declare @ServiceType tinyint=0
		declare @stopTime int
		declare @discountCode varchar(20)
		declare @isMorePeople bit = 0
		declare @isMoreLoad	bit	= 0
		declare @isBackToOrig bit
		declare @distance1	int
		declare @distance2	int
		declare @payType	tinyint
		declare @extraFare numeric(18,0)
		declare @disposal bit = 0
		declare @cooler bit = 0
		declare @driverSex tinyint = 0
		--0 not important  1  man  2 woman
		declare @tripType tinyint
		declare @reserveTime datetime2(7)
		declare @escortCount int


		select @ServiceType=tripType, @discountCode=discountCode, @isMorePeople=isMorePeople, @isMoreLoad=isMoreLoad, @isBackToOrig=isBackToOrigin
			   , @distance1=distance1, @distance2=distance2
			   , @orginLat=oLat, @orginLon=oLng, @destLat=d1Lat, @destLon=d1Lng, @toLat2=d2Lat, @toLng2=d2Lng
			   , @orginDesc=oAddress, @destDesc=d1Address, @destAddress2=d2Address
			   , @mobile=dbo.RemoveFirstZero(mobile), @distance=distance1+distance2, @Price=price, @stopTime=stopTime
			   , @extraFare=extraFare, @disposal=disposal, @cooler=cooler, @driverSex=driverSex, @tripType=tripType
			   , @reserveTime = reserveTime, @escortCount = escortCount

		from tblTripRequestTemp
		where id=@reqId

		declare @FromTakhMob varchar(10)
		declare @FromSerMob varchar(10)
		declare @ToTakhMob varchar(10)
		declare @ToSerMob varchar(10)
		declare @telcount int
		declare @Usedtelcount int
		declare @PerDiscountMob int
		declare @PerDiscountEnd int

				--محاسبه تخفیف
		if len(rtrim(ltrim(@FromTakhMob)))=10
		begin
			if (@FromSerMob<>@FromTakhMob) 
			begin
				if ((dbo.FN_MiladiToShamsi(GETDATE())<=@ToTakhMob) and (dbo.FN_MiladiToShamsi(GETDATE())>=@FromTakhMob)  ) 
				begin
					select @telcount=count(contid)
					from contacts left outer join Moshtarek on (MoshId=Moshcode)
					where status=1 and isnull(PerDiscount,0)=0
						and Moshtel=@mobile and ContDate>=@FromSerMob and ContDate<=@ToSerMob

					select @Usedtelcount=count(contid)
					from contacts left outer join Moshtarek on (MoshId=Moshcode)
					where status<=1 and isnull(PerDiscount,0)<>0 and Moshtel=@mobile
						and ContDate>=@FromTakhMob
						and ContDate<=@ToTakhMob


					if isnull(@telcount,0)>isnull(@Usedtelcount,0)
						set @PerDiscountEnd=@PerDiscountMob
					else
						set @PerDiscountEnd=0
				end
				else
				begin
					set @PerDiscountEnd=isnull(@PerDiscountMob,0)
				end
			end
			else
			begin
				set @PerDiscountEnd=isnull(@PerDiscountMob,0)
			end
		end
		set @PerDiscountEnd=isnull(@PerDiscountEnd,0)



		declare @Moshid int
		declare @Eshcode int
		declare @Moshname varchar(40)
		declare @curst int
		declare @Ins int

		select top 1
			@Eshcode =EshId, @Moshname =EshName
		from Eshterakat
		where MainMob=@mobile

		UPDATE  Moshtarek SET isarc=1 where MoshTel=@mobile and isarc=0


		
		set @curst= dbo.Node_FindSt(@orginLat,@orginLon,1,1)

		insert into Moshtarek
			(MoshTel,MoshName,MoshZone,MoshAddr,MoshZang,sharhSabet,LastSt,IsArc,UserId,UserDate,cartype,NotPhInSms)
		values(@mobile
		, @Moshname
		, @mobile
		, @orginDesc
		, ''
		, ''
		, @curst
		, 0
		, 0
		, dbo.FN_MiladiToShamsi(GETDATE()) 
		, 0
		, 0
		)

		select @Ins=max(MoshID)
		from Moshtarek
		where Moshtel=@mobile
			and IsArc=0



		insert into Contacts
			(
			taxiCode,
			SendDate,
			SendTime,
			ContDate,
			ContTime,
			MoshCode,
			StCode,
			[Status],
			UserId,
			SerType,
			CarType,
			[priority]
			,Canceled,
			sharh ,
			PcName,
			StReg,
			SharhInSms,
			EshCode,
			Masafat ,
			Maghsad,
			PerDiscount,
			Dest ,
			FromLat,
			FromLon,
			Tolat,
			ToLon,
			IMEIC,
			Mabdef,
			Per,
			stopTime,
			tolat2,
			tolng2,
			maghsad2,
			stcode2
			,extraPassenger
			,extraLoad
			,backToOrigin
			,mapDistance1
			,mapDistance2
			,payType
			,extraFare
			,cooler
			,uuid
			, hoshCode
			, khodroCode
			,tempTripCode
			,tripReasonCode
			)
		values(
			@driverCode
		  , dbo.FN_MiladiToShamsi(GETDATE()) 
		  , convert(char(8),CONVERT(time,GETDATE())) 
		  , dbo.FN_MiladiToShamsi(GETDATE()) 
		  , convert(char(8),CONVERT(time,GETDATE())) 
		  , @Ins
		  , @curst
		  , 1
		  , @opCode
		  , @disposal
		  , @tripType
		  , 0
		  , 0
		  , concat('مشتری برای ساعت ',dbo.Node_2ShamsiDate(@reserveTime),' ' ,dbo.Node_2Time( @reserveTime),' رزرو کرده است','---',@desc)
		  , 'Mobile'
		  , @curst
		  , 0
		  , @Eshcode
		  , @distance
		  , @destDesc
		  , @PerDiscountEnd
		  , ''
		  , @orginLat
		  , @orginLon
		  , @destLat
		  , @destLon
		  , '' 
		  , @Price 
		  , dbo.GetPercentInt()
		  , @stopTime
		  , isnull(@toLat2,0)
		  , isnull(@toLng2,0)
		  , isnull(@destAddress2,'')
		  , 0
		  , @isMorePeople
		  , @isMoreLoad
		  , @isBackToOrig
		  , @distance1
		  , @distance2
		  , @payType		
		  , @extraFare
		  , @cooler
		  , @uuid
		  ,@smartCode
		  ,@carCode
		  ,@reqId
		  ,@tripReasonCode
		  )

		DECLARE @RowCount INTEGER
		SELECT @RowCount = @@IDENTITY

		update tblTripRequestTemp set tripCode = @RowCount where id = @reqId

		exec selectFirstTaxi @RowCount,@curst,0

		-- declare @nearTaxi int
		-- set @nearTaxi=0
		-- set @nearTaxi= dbo.GetNearTaxi( @orginLat, @orginLon,@curst)  
		-- if (@nearTaxi<>0)
		-- begin
		-- 	if (isnull(@RowCount,0)<>0)
		-- 	begin
		-- 			   declare @StName varchar(70)
		-- 	   declare @msgMablagh varchar(20)

		-- 	   if @ServiceType=1
		-- 	      set @msgMablagh='[در اختيار]'
		--                else
		-- 	      set @msgmablagh= ' ['+CAST( cast (@Price as numeric(18,0)) as varchar)+' تومان ]'  
		-- 	   if dbo.GetIsTaxiMetr()=1
		--                   set @msgmablagh=''
		-- 	   select @StName=StName from Stations where StId=@curst
		-- 		set  @StName=isnull(@StName,' - ')

		-- 		insert into AndroidMes(CarCode,Mobile,SendRecType,Message,SaveDate,SaveTime,IMEI,TaxiCode)
		-- 		values(@nearTaxi
		-- 	   ,'09'
		-- 	   ,3
		-- 	   ,dbo.getInfoPushService(@RowCount)
		-- 	   --,'5^'+cast(@RowCount as varchar(10))+'^1'+'^'+@StName+' تا '+@destDesc+rtrim (@msgmablagh)
		-- 	   ,dbo.FN_MiladiToShamsi(GETDATE())
		-- 	   ,convert(char(8),CONVERT(time,GETDATE()))
		-- 		,dbo.GetIMEITaxi(@nearTaxi)
		-- 		,@nearTaxi
		-- 		) 
		-- 	end
		-- 	update contacts set WaitingAccept=1,PushTaxi1=@nearTaxi,ExpTime=dbo.NextSecond(convert(char(8),CONVERT(time,GETDATE())),20)
		-- 	,ExpTime2=dbo.NextSecond(convert(char(8),CONVERT(time,GETDATE())),40)
		-- 	,ExpTimeAll=dbo.NextSecond(convert(char(8),CONVERT(time,GETDATE())),60)
		-- 	 where contid=@RowCount
		-- end

		--   set @BackSt=5  --sabt service

		update tblReserve set acceptTime = getDate(),tripCode = @RowCount where uuid = @uuid

		exec [dbo].[Node_Api_Core_Driver_Message_Send]
		@receiver =@driverCode,
		@msgText= '{"type":0,"msg":"یک سفر رزرو برای شما ثبت گردید به مدیریت سفر مراجعه فرمایید "}',
		@ttl =60000


		
		select MobGPS as drvMob,@mobile as custMob,'سفر رزور شما تایید شد' as custMsg,'همکار محترم یک سفر رزرو برای شما ارسال گردید' as drvMsg from Khodro 
		left outer join CarKhat on CarKhat.CarId = Khodro.id
		where khat2= @driverCode
			
	end
		
END
