Create proc [dbo].[Node_Api_Customer_Trip_Request_V2]
	@reqId int,
	@deviceId varchar(20),
	@desc varchar(500) = null,
	@isForAnotherPerson bit = 0,
	@otherPersonName varchar(50) = null,
	@otherPersonPhoneNumber varchar(11)= null,
	@tripReasonId int = null
AS
BEGIN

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
	declare @duration int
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
	declare @userCode int
	declare @extraFare numeric(18,0)
	declare @disposal bit = 0
	declare @cooler bit = 0
	declare @driverSex tinyint = 0
	--0 not important  1  man  2 woman
	declare @tripType tinyint
	
	declare @reserveTime datetime2(7)
	declare @escortCount int
	declare @agentType tinyint
	declare @oStCode int
								


	select @ServiceType=tripType, @discountCode=discountCode, @isMorePeople=isMorePeople, @isMoreLoad=isMoreLoad, @isBackToOrig=isBackToOrigin
	       , @distance1=distance1, @distance2=distance2
		   , @orginLat=oLat, @orginLon=oLng, @destLat=d1Lat, @destLon=d1Lng, @toLat2=d2Lat, @toLng2=d2Lng
		   , @orginDesc=oAddress, @destDesc=d1Address, @destAddress2=d2Address
		   , @mobile=dbo.RemoveFirstZero(mobile), @distance=distance1+distance2, @Price=price, @stopTime=stopTime, @userCode=userCode
		   , @extraFare=extraFare, @disposal=disposal, @cooler=cooler, @driverSex=driverSex, @tripType=tripType
		   , @reserveTime = reserveTime, @escortCount = escortCount
		   , @agentType = agentType
		   , @duration = duration1+duration2
	from tblTripRequestTemp
	where id=@reqId

	set @oStCode = [dbo].[Node_FindSt](@orginLat,@orginLon,1,1)

	declare @priceActive numeric(18,0)

	select @priceActive=sum(ISNULL(mabdef,0))
	from Contacts
	where EshCode=@userCode
		and Status=1 and ISNULL(Finished,0)=0 and payType=1


	set @payType=0
	if @Price+isnull(@priceActive,0)<=(dbo.GetBalance(@userCode)/dbo.GetCurrencyExchangeRate())
	  set @payType=1




	declare @Temp int
	declare @BackStatus bit = 1

	declare @FromTakhMob varchar(10)
	declare @FromSerMob varchar(10)
	declare @ToTakhMob varchar(10)
	declare @ToSerMob varchar(10)
	declare @telcount int
	declare @Usedtelcount int
	declare @PerDiscountMob int
	declare @PerDiscountEnd int
	declare @lockCount int

	select @lockCount=count(MLId)
	from MoshLock
	where MoshTel=@mobile and isnull(IsArc,0)=0

	if ISNULL(@lockCount,0)=0 
    begin


		select @FromTakhMob=FromTakhMob, @FromSerMob=FromSerMob, @ToTakhMob=ToTakhMob, @ToSerMob=ToSerMob, @PerDiscountMob=PerDiscountMob
		from Savabet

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



		if @BackStatus=1 
		begin

			select @Temp= @oStCode
			if (ISNULL(@Temp,0)=0)
			begin
				--      set @BackSt=2  --adam service
				set @BackStatus=0
			end
		end;

		declare @uuid uniqueidentifier = null
		if(@reserveTime is null) 
		begin
			set  @uuid = newID()
			if @BackStatus=1 
			begin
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

			set @curst= @oStCode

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


			declare @airDistance int
		
			set @airDistance = dbo.DistanceFast(@orginLat,@orginLon,@destLat,@destLon)



			/************************************************************************/
		
					
					DECLARE @custAddressIDs TABLE (caId INT,distance int,duration int,rowId int);
					declare @addresses [AddressModelV4]
					insert into @addresses (fullAddress,findAddress,lat,lng,distance,duration,traffic)
					select oAddress,oAddress,oLat,oLng,0,0,0 from tblTripRequestTemp
					where id = @reqId
					union all
					select d1Address,d1Address,d1Lat,d1Lng,distance1,duration1,10 from tblTripRequestTemp
					where id = @reqId
					union all
					select d2Address,d2Address,d2Lat,d2Lng,distance2,duration2,10 from tblTripRequestTemp
					where id = @reqId and d2Lat is not null 


			
						begin transaction

							declare @custCode2 int

							declare @normalizedMobile varchar(15) = dbo.Node_NormalizePhone(@mobile)
							select @custCode2 = custId from tblCustomer where callTel = @normalizedMobile 
							
							SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
							BEGIN TRAN;
								
								;WITH src AS (
									SELECT
										fullAddress,
										neighbourhood,
										lat,
										lng,
										phoneNumber,
										addressCode,
										@custCode2 AS custCode,
										dbo.Node_AddressHash(fullAddress) AS hashFullAddress,
										ROW_NUMBER() OVER (
											PARTITION BY dbo.Node_AddressHash(fullAddress)
											ORDER BY rowId
										) AS rn
									FROM @addresses
								)
								
								MERGE tblCustAddresses WITH (HOLDLOCK) AS tgt
								USING (
									 SELECT *
										FROM src
										WHERE rn = 1
								) AS src
								ON tgt.custCode = src.custCode
								AND tgt.hashFullAddress = src.hashFullAddress
								AND isnull(tgt.isArchive,0) = 0

								WHEN NOT MATCHED THEN
									INSERT (
										fullAddress,
										areaName,
										lat,
										lng,
										addressTel,
										stCode,
										custCode,
										hashFullAddress,
										opCode,
										insertTime
									)
									VALUES (
										src.fullAddress,
										src.neighbourhood,
										src.lat,
										src.lng,
										src.phoneNumber,
										src.addressCode,
										src.custCode,
										src.hashFullAddress,
										1,
										getDate()
									);

				
								INSERT INTO @custAddressIDs (caId, rowId, distance, duration)
								SELECT
									tgt.caId,
									src.rowId,
									src.distance,
									src.duration
								FROM @addresses AS src
								JOIN tblCustAddresses AS tgt
								  ON tgt.custCode = @custCode2
								 AND tgt.hashFullAddress = dbo.Node_AddressHash(src.fullAddress)
  						 		AND isnull(tgt.isArchive,0) = 0;
							COMMIT;
						commit transaction
			/************************************************************************/



			insert into Contacts
				(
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
				sharh,
				PcName,
				StReg,
				SharhInSms,
				EshCode,
				Masafat ,
				Maghsad,
				PerDiscount,
				Dest,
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
				,serviceGroupCode
				,isForAnotherPerson
				,otherPersonName 
				,otherPersonPhoneNumber
				,agentType
				,ServiceCompany
				
				,calcDistance
				,totalDistance
				,totalDuration
				,calcPrice
				)
			values(
					dbo.FN_MiladiToShamsi(GETDATE()) 
			  , convert(char(8),CONVERT(time,GETDATE())) 
			  , @Ins
			  , @curst
			  , 0
			  , 0
        	   , @disposal
			  , @tripType
			  , 0
			  , 0
			  , ''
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
			  , @deviceId 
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
			  ,2
			  ,@isForAnotherPerson
			  ,@otherPersonName 
			  ,@otherPersonPhoneNumber
			  ,@agentType
			  ,1

			  	,@distance
				,@airDistance
				,@duration
				,@Price
			  )

			DECLARE @RowCount INTEGER
			SELECT @RowCount = @@IDENTITY


			insert into tblTripAddresses (tripCode,custAddressCode,distance,duration,orderRow)
			select @RowCount,caId,distance,duration,rowId from @custAddressIDs
			
			insert into tblTripPath (tripCode,distance,duration,traffic,routePath,routeSummary)
			select @RowCount,@distance,@duration,0,null,null 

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


			exec dbo.Node_Api_Core_TripAlarm_Insert 
			@tripCode = @RowCount,
			@stCode = @curst,
			@tripType = @tripType ,
			@eshCode = @Eshcode

			set @BackStatus=1

			
		end
		end
		else
		begin
			set  @uuid = newID()
			INSERT INTO [dbo].[tblReserve]
				([saveTime]
				,[reqId]
				,[uuid]
				,[description]
				,tripReasonCode)
			VALUES
			       (getDate()
			       ,@reqId
				   ,@uuid
				   ,@desc
				   ,@tripReasonId)
		end
	end

	select @BackStatus as status, @uuid as uuid
END