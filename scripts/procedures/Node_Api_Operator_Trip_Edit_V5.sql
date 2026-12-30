Create proc [dbo].[Node_Api_Operator_Trip_Edit_V5]
@opCode int,
@tripUUID Varchar(100),
@custMobile varchar(15),
@priceDetails VarChar(MAX),								
@addresses VarChar(MAX),

@totalPrice numeric(18,0) ,
@archiveAddressList Varchar(max),
@stopTimeSec int,
@accessibilities varchar(500) = null,
@accessibilitiesStr varchar(500) = null,

@trafficSec int = 0,
@distanceMeter int = 0,
@durationSec int = 0,
@routePath varchar(5000) = null,
@routeSummary varchar(5000) = null,

@tariffCode int,
@totalPriceDistance int,
@totalPriceMoving int,
@totalPriceStopping int,
@totalPriceTraffic int,

@custName varChar(50) = null,
@description varChar(500) = null,
@permanentDesc varChar(500) = null,
@voipId varchar(100) =null
as
begin

		declare @lastTripDriverCode int
		declare @tripCode int
		declare @custCode int
		declare @saveTimeTrip datetime2(7)
		declare @sendTimeTrip datetime2(7)
		declare @moshCode int
		declare @_custMobile varchar(15)
		declare @_custName varchar(100)
		declare @_desc varchar(500)
		declare @_permanentDesc varchar(500)
		declare @lastStopTimeSec int
		declare @subscriptionCode int
		declare @lastTripStCode int
		declare @lastTripPrice int
		
		select 
		@tripCode = contid
		,@custCode = custCode 
		,@moshCode = MoshCode
		,@lastTripDriverCode = taxiCode
		,@_custMobile = moshzone
		,@_custName = MoshName
		,@_desc = sharh
		,@_permanentDesc = SharhSabet
		,@saveTimeTrip = dbo.Node_2DateTime(contDate,contTime) 
		,@sendTimeTrip = dbo.Node_2DateTime(SendDate,sendTime) 
		,@lastStopTimeSec = stopTime*60
		,@lastTripPrice = mabDef
		,@subscriptionCode =EshCode
		,@lastTripStCode = stCode
		from contacts left outer join moshtarek on moshCode = moshId  
		where uuid = @tripUUID

		--تمام آدرس های جدید سفر 
		Create Table #tmpAddresses(
				fullAddress Nvarchar(200),
				findAddress Nvarchar(200),
				lat numeric(18,6),
				lng numeric(18,6),
				neighbourhood NVarchar(200),
				neighbourhoodCode int,
				cityCode int,
				addressPhone  Nvarchar(15),
				distanceMeter int,
				durationTimeSec int,
				trafficTimeSec int,
				hashFullAddress BINARY(32),
				rowId int,
				rn int
			)
		insert into #tmpAddresses
		select 
			JSON_VALUE(value, '$.fullAddress') as fullAddress,
			JSON_VALUE(value, '$.findAddress') as findAddress,
			JSON_VALUE(value, '$.lat') as lat,
			JSON_VALUE(value, '$.lng') as lng,
			JSON_VALUE(value, '$.neighbourhood') as neighbourhood,
			JSON_VALUE(value, '$.neighbourhoodCode') as neighbourhoodCode,
			JSON_VALUE(value, '$.cityCode') as cityCode,
			JSON_VALUE(value, '$.addressPhone') as addressPhone,
			JSON_VALUE(value, '$.distanceMeter') as distanceMeter,
			JSON_VALUE(value, '$.durationTimeSec') as durationTimeSec,
			JSON_VALUE(value, '$.trafficTimeSec') as trafficTimeSec,
			dbo.Node_AddressHash(JSON_VALUE(value, '$.fullAddress')) hashFullAddress,
			[key]+1 AS rowId,
			ROW_NUMBER() OVER (
				PARTITION BY dbo.Node_AddressHash(JSON_VALUE(value, '$.fullAddress'))
				ORDER BY [key]
			) AS rn
		from  OPENJSON(@addresses);
	
		--آدرس های تغییر یافته 
		Create Table #tmpArchiveAddresses(
				fullAddress Nvarchar(200),
				hashFullAddress BINARY(32),
				lat numeric(18,6),
				lng numeric(18,6),
				caId int,
				rowId int
			)
		insert into #tmpArchiveAddresses
		select 
			JSON_VALUE(value, '$.fullAddress') as fullAddress,
			dbo.Node_AddressHash(JSON_VALUE(value, '$.fullAddress')) hashFullAddress,
			JSON_VALUE(value, '$.lat') as lat,
			JSON_VALUE(value, '$.lng') as lng,
			null,
			[key]+1 AS rn
		from  OPENJSON(@archiveAddressList)	;

		update t1 set caId = t2.caId  from  #tmpArchiveAddresses t1
		left outer join tblCustAddresses t2 on t2.custCode = @custCode and  t1.hashFullAddress = t2.hashFullAddress and t1.lat = t2.lat and t1.lng = t2.lng

		--جزییات ادرس  
		Create Table #tmpPriceDetails(
				rangePrice numeric(18,2),
				pricePerUnit numeric(18,2),
				conditionCode int,
				ruleId int,
				priceType int,
				startValue numeric(18,2),
				endValue numeric(18,2),
				[desc] Nvarchar(100),
				rowId int 
		);
		insert into #tmpPriceDetails
		select 
			JSON_VALUE(value, '$.rangePrice') as rangePrice,
			JSON_VALUE(value, '$.pricePerUnit') as pricePerUnit,
			JSON_VALUE(value, '$.conditionCode') as conditionCode,
			JSON_VALUE(value, '$.ruleId') as ruleId,
			JSON_VALUE(value, '$.priceType') as priceType,
			JSON_VALUE(value, '$.startValue') as startValue,
			JSON_VALUE(value, '$.endValue') as endValue,
			JSON_VALUE(value, '$.desc') as [desc],
			[key]+1 AS rn
		from  OPENJSON(@priceDetails);


	
		select tc.* 
		into #lastTripAddresses
		from tblTripAddresses  ta
		left outer join tblCustAddresses tc on custAddressCode = caId AND isnull(tc.isArchive,0) = 0
		where tripCode = @tripCode
		and isnull(ta.isArchive,0) = 0

		
		update t1 set isArchive = 1 
		from #lastTripAddresses t1
		left outer join #tmpArchiveAddresses t2
		on  t1.hashFullAddress = t2.hashFullAddress
		WHERE t2.hashFullAddress is not null
	
		update tblCustAddresses set isArchive = 1
		where caId in (select caId from #tmpArchiveAddresses)
	
		declare @changeAddressCount int = 0
		select @changeAddressCount = count(*) from #tmpArchiveAddresses

		declare @newAddrCount int = 0
		declare @oldAddrCount int = 0

		select @newAddrCount = count(*) from  #tmpAddresses
		select @oldAddrCount = count(*) from  #lastTripAddresses

		if @changeAddressCount > 0 or @newAddrCount <> @oldAddrCount
		begin

			update tblTripAddresses set isArchive = 1 
			where tripCode = @tripCode

			--update customer address
			MERGE tblCustAddresses WITH (HOLDLOCK) AS tgt
			USING (
				 SELECT 
					*
					,@custCode AS custCode

					FROM #tmpAddresses
					WHERE rn = 1
			) AS src
			ON tgt.custCode = src.custCode
			AND tgt.hashFullAddress = src.hashFullAddress
			and isnull(tgt.isArchive,0) = 0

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
					src.addressPhone,
					src.neighbourhoodCode,
					src.custCode,
					src.hashFullAddress,
					@opCode,
					getDate()
				);



			-- افزودن به لیست آدرس های سفر
			INSERT INTO tblTripAddresses (custAddressCode, orderRow, distance, duration,traffic,tripCode)
			SELECT
				tgt.caId,
				src.rowId,
				src.distanceMeter,
				src.durationTimeSec,
				src.trafficTimeSec,
				@tripCode

			FROM #tmpAddresses AS src
			JOIN tblCustAddresses AS tgt
			  ON tgt.custCode = @custCode
			 AND tgt.hashFullAddress = dbo.Node_AddressHash(src.fullAddress)
			 and isnull(tgt.isArchive,0) = 0;


			--به روزرسانی مسیر سفر
			update tblTripPath set isArchive = 1 where tripCode = @tripCode 
			insert into tblTripPath (routePath,distance,duration,traffic,tripCode,routeSummary) values (@routePath,@distanceMeter,@durationSec,@trafficSec,@tripCode,@routeSummary)

		end
	--	DECLARE @custAddressIDs TABLE (caId INT,distanceMeter int,durationSec int,trafficSec int,rowId int);
		
	
	--	declare @oLat numeric(18,6)
	--	declare @oLng numeric(18,6)

	--	select top 1 @oLat = lat,@oLng = lng from  #tmpAddresses
				
		declare @d1 int = 0
		set @d1 = @durationSec
		if(@d1 = 0)
		begin
			set @d1 = 7200
		end
		update tblActiveDriver set allowStRegAfter = dateadd(SECOND,@d1/2,@saveTimeTrip) where  driverCode = @lastTripDriverCode

		--به روز رسانی ویژگی های سفر
		delete from tblAccessibilityTrip where tripCode = @tripCode
		insert into tblAccessibilityTrip (tripCode,accessibilityCode) select @tripCode,[value] from STRING_SPLIT(@accessibilities,',') where isnull(@accessibilities,'')<>''

		--به روزرسانی جزییات قیمت دهی
		insert into tblTripPrice (tripCode,distancePrice,movingPrice,trafficPrice,stopTimePrice,increasePrice,staticPrice,minPrice,finalPrice,saveTime,tariffCode)
		select @tripCode,@totalPriceDistance,@totalPriceMoving,@totalPriceTraffic ,@totalPriceStopping,0,0,0,@totalPrice,getDate(),@tariffCode
		declare @tpCode int = @@IDENTITY

		INSERT INTO [dbo].[tblTripPriceDetailsV2]
				   ([rangePrice]
				   ,[pricePerUnit]
				   ,[conditionCode]
				   ,[priceType]
				   ,[ruleId]
				   ,[startValue]
				   ,[endValue]
				   ,[desc]
				   ,[tripPriceCode])
		select rangePrice , pricePerUnit,conditionCode,ruleId,priceType,startValue,endValue,[desc],@tpCode
		from  #tmpPriceDetails
						


		--remove moshtarek comming soon
		if(@custMobile <> @_custMobile and len(isnull(@custMobile,''))>0)
		begin
			update Moshtarek set MoshZone = @custMobile where moshId = @moshCode
			update tblCustomer set mobile = @custMobile where custId = @custCode
		end

		if(@custName <> @_custName and len(isnull(@custName,''))>0)
		begin
			update Moshtarek set MoshName = @custName where moshId = @moshCode
			update tblCustomer set custName = @custName where custId = @custCode
		end

		if(@permanentDesc <> @_permanentDesc)
		begin
			update Moshtarek set SharhSabet = @permanentDesc where moshId = @moshCode
			update tblCustomer set staticDesc = @permanentDesc where custId = @custCode
		end


		--به روز رسانی مقادیر سفر
		update Contacts set 
		stopTime = @stopTimeSec/60 ,
		mabDef = @totalPrice, 
		calcPrice = @totalPrice ,
		accessibilityStr = @accessibilitiesStr,
		--*********************************mobile = @custMobile
		sharh = @description
		where contid = @tripCode


		--در صورت داشتن پشتیبانی فعال پایان میخرورد
		update tblSupportRequest set finishedTime = getDate() where tripCode = @tripCode
				
		-- بررسی تغییر سفر
		declare @isTripChange int = 0
		declare @isChangeAccessibility int
		select @isChangeAccessibility = 1 from (
			(
				SELECT accessibilityCode FROM tblAccessibilityTrip where tripCode = @tripCode
				EXCEPT
				SELECT value FROM string_split(@accessibilities,',')
			)
			UNION ALL
			(
				SELECT value FROM string_split(@accessibilities,',')
				EXCEPT
				SELECT accessibilityCode FROM tblAccessibilityTrip where tripCode = @tripCode
			)
		) as a
		where accessibilityCode > 0

		select @isTripChange = 1 where (@changeAddressCount > 0 or @stopTimeSec <> @lastStopTimeSec or  @totalPrice <> @lastTripPrice) 

		declare @operatorAutoCalcCharge int
		declare @validOpAnswerForPayment int

		select @operatorAutoCalcCharge = operatorAutoCalcCahrge,@validOpAnswerForPayment = validOpAnswerForPayment from Savabet

		if(@isTripChange > 0)
		begin
			--سند مالی برای اپراتور
			if( isnull(@operatorAutoCalcCharge,0)=1)
			begin
				if ISNULL(@tripCode,0)<>0
				  exec OperatorSetCreditDEbitService @opCode,@opCode,6,@tripCode,0,0,'',1
			end

			--ارسال پیامک به مشتری جهت اطلاع رسانی
			if(@totalPrice > 0 )
			begin
				insert into tblSms (receiver,msgText) values (@custMobile,concat('مشترک گرامی مبلغ سفر به درخواست شما توسط تاکسیران به قیمت ',cast((@totalPrice * dbo.GetCurrencyExchangeRate()) as numeric(18,0)),' تومان تغییر یافت'))
			end
			else
			begin
				insert into tblSms (receiver,msgText) values (@custMobile,'مشترک گرامی وضعیت سفر به درخواست شما توسط تاکسیران به در اختیار تغییر یافت مبلغ نهایی پس از پایان سفر به شما اعلام میگردد')
			end
			
			--ارسال پیام برای راننده جهت اطلاع رسانی
			insert into tblPush (receiver,msgText,sendTime,ttl,chanel) values (@lastTripDriverCode, '{"type":0,"msg":"سفر شما ویرایش شد لطفا جهت به روز رسانی قیمت صفحه خود را رفرش کنید"}',getDate(),500,'driver')
		
		end		
		


		--ثبت تغییر دهنده سفر
		insert into tblTripOpActions (tripCode,opCode,actionTime,actionType)
		values (@tripCode,@opCode, getDate(),2)	


		declare @newStCode int = 0
		declare @newAddr Varchar(100) = ''
		
		select top 1 @newStCode = neighbourhoodCode from #tmpAddresses
		where rowId = 1
		order by rowId asc

		if(isnull(datediff(minute,@sendTimeTrip,getDate()),0)< 7)
		begin
			
			if(@newStCode<>@lastTripStCode )
			begin
			
				update Contacts set status = 6 ,Finishdate = dbo.Node_2ShamsiDate(GetDate()) ,FinishTime = dbo.Node_2Time(GetDate()) 
						,dest=concat(' لغو سفر به دلیل اشتباه بودن موقعیت مبدا ',@opCode) where contid = @tripCode 
		
				if(@lastTripDriverCode>0)
				begin


					exec [dbo].[Node_Api_Core_Driver_Return2FirstTurn] @lastTripDriverCode,@tripCode,5,@opCode

					declare @driverCountInSt int = [dbo].[Node_GetDriverCountInSt](@newStCode) 
					--در صورت وحود راننده در ایستگاه جدید سفر از راننده لغو به به اولویت ایستگاه جدید ارسال میشود 
					--در غیر این صورت اگر راننده وجود نداشته باشد سفر با راننده قبلی ادامه  پیدا میکند 
					declare @lat numeric(18,6)
					declare @lng numeric(18,6)
					declare @driver2passDistance numeric(18,6)

					select top 1 
						@lat = lat,
						@lng = lng
					from  #tmpAddresses
	
					select @driver2passDistance = dbo.DistanceFast(lat,lon,@lat,@lng) from  Lastlatlon where taxiCod = @lastTripDriverCode
				
					if(@driverCountInSt>0 or @driver2passDistance > 2000 or  dbo.Node_isNightTime() = 1)
					begin
						declare @driverMobile varchar(15)

						exec dbo.Node_Api_Core_TripAlarm_Cancel @tripCode = @tripCode
					
						select @driverMobile = dbo.Node_DriverCode2CarMobile(taxiCode) from ContactsTemp where contId = @tripCode
						insert into tblSms (receiver,msgText) values (@driverMobile, 'همکار گرامی ایستگاه سفر اشتباه بود بنابراین سفر برای شما لغو و در ایستگاه درست مجدد ارسال گردید. در صورت سوار نمودن مهمان تعرفه باید به همکار اعزام شده پرداخت نمایید')
				    
						set @lastTripDriverCode = null
					end	
				end

				-- برای اپراتور سند جریمه جهت ثبت اشتباه موقعیت
				declare @insertedAddressOpCode int 
				select top 1 @insertedAddressOpCode = opCode from #lastTripAddresses 
				if( isnull(@operatorAutoCalcCharge,0)=1) and (@validOpAnswerForPayment=0)
				begin
					exec OperatorSetCreditDebitService @opCode,@insertedAddressOpCode,20,@tripCode,0,0,'',1
				end


				--سفر با اطلاعات جدید کپی میشود
				DECLARE	@newTripCode int
				exec @newTripCode = dbo.[Node_Api_Core_Trip_Copy] @tripCode,@opCode,@newStCode,-1

				update Contacts set
					changeStOp = @opCode,
					changeStTime =getDate()
				where contId  = @newTripCode
		
				if(@lastTripDriverCode is null)
				begin
					exec dbo.Node_Api_Core_TripAlarm_Insert 
						@tripCode = @tripCode,
						@stCode = @newStCode,
						@tripType = 0,
						@eshCode = @subscriptionCode
				end
				else
				begin
					update Contacts set taxiCode = @lastTripDriverCode where contid = @newTripCode
				end
			end
		end
		
		update tblWrongStReport set checked = getDate() where tripCode = @tripCode

		select 1 as status,'سفر با موفقیت ویرایش شد' as msg



end