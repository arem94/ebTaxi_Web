Create proc [dbo].[Node_Api_Operator_Trip_Edit]
@opCode int,
@tripCode int,
@addresses [AddressModelV4] READONLY ,
@stopTime int,
@accessibilities varchar(500) = null,
@accessibilitiesStr varchar(500) = null,
@traffic int = 0,
@distance int = 0,
@duration int = 0,
@routePath varchar(5000) = null,
@custMobile varChar(15) = null,
@custName varChar(50) = null,
@description varChar(500) = null,
@permanentDesc varChar(500) = null,
@routeSummary varChar(500) = null,
@fareAlternative int = null,
@fareExtra int = null

as
begin
		
		declare @oStCode int 
		declare @custCode int
		declare @driverCode int 
		declare @saveTimeTrip datetime2(7)
		declare @sendTimeTrip datetime2(7)
		declare @_custMobile varchar(100) = null
		declare @_custName varchar(100) = null
		declare @_description varchar(500) = null
		declare @_permanentDesc varchar(500) = null
		declare @moshCode int = null
		select 
		@custCode = custCode,
		@oStCode = StCode,
		@driverCode = taxiCode,
		@_custMobile = moshzone,
		@_custName = moshName,
		@_description = sharh,
		@_permanentDesc = sharhSabet,
		@moshCode = moshCode,
		@saveTimeTrip = dbo.Node_2DateTime(contDate,contTime),
		@sendTimeTrip = dbo.Node_2DateTime(SendDate,sendTime) 
		from contacts left outer join moshtarek on moshCode = moshId where contid = @tripCode

		set @custMobile = isnull(@custMobile,@_custMobile)
		set @custName = isnull(@custName,@_custName)
		set @description = isnull(@description,@_description)
		set @permanentDesc = isnull(@permanentDesc,@_permanentDesc)


		
		if(isnull(@custCode,0)=0)
		begin
			declare @normalizedTel varchar(12) =  dbo.Node_NormalizePhone(@_custMobile)
			select @custCode = custId from tblCustomer where @normalizedTel = callTel
		end


		select tc.* 
		into #lastTripAddresses
		from tblTripAddresses  ta
		left outer join tblCustAddresses tc on custAddressCode = caId AND isnull(tc.isArchive,0) = 0
		where tripCode = @tripCode
		and isnull(ta.isArchive,0) = 0


		--ذخیره در یک جدول موقت برای پردازش های بعدی
		;WITH src AS (
			SELECT
				fullAddress,
				neighbourhood,
				lat,
				lng,
				phoneNumber,
				addressCode,
				distance,
				duration,
				traffic,
				@custCode AS custCode,
				rowId,
				dbo.Node_AddressHash(fullAddress) AS hashFullAddress,
				ROW_NUMBER() OVER (
					PARTITION BY dbo.Node_AddressHash(fullAddress)
					ORDER BY rowId
				) AS rn
			FROM @addresses
		)		
		select * 
		into #tempAddresses
		from src 


		--پیدا کردن آدرس های که تغییر نکرده اند

		select src.rowId,src.lat,src.lng,src.fullAddress ,src.hashFullAddress,tc.caId
		into #notChangedAddress 
		from #lastTripAddresses tc
		left outer join #tempAddresses as src on src.hashFullAddress = tc.hashFullAddress and src.lat = tc.lat and src.lng = tc.lng
		where isnull(src.lat,0) > 0

		--تمامی ادرس های که به جز تغییر نکرده باشند جزئی از ادرس های تغییر یافته محاسبه میشود
		select * 
		into #ChangedAddress
		from #lastTripAddresses 
		where caId not in (select caId from #notChangedAddress )
		
	




		declare @extraDistance int = 0     
		declare @backToOrigin int = 0            
		declare @extraKm int = 0            
		declare @extraPassenger int = 0            
		declare @extraLoad int = 0            
		declare @extraFare int = 0            
		
		declare @cooler int = 0
		declare @carClass int = dbo.Node_GetDriverCarClass(@driverCode)
		declare @parking int = 0
		declare @companyCode int = 1
		declare @lineCode int = dbo.Node_DriverCode2LineCode(@driverCode)
		declare @carDegree int = dbo.Node_GetDriverCarType(@driverCode)
		declare @extraPercent int = 0
		declare @extraStopTimeMin int = 0

		declare @addressesCount int = 0
		declare @lastAddressesCount int = 0

		select @addressesCount = count(*) from @addresses
		SELECT @lastAddressesCount = count(*) FROM tblTripAddresses where tripCode = @tripCode	and isnull(isArchive,0) = 0


		if(@addressesCount>2)
		begin
			set @stopTime = @stopTime +((@addressesCount-2) * 5) - ((@lastAddressesCount-2) * 5)
		end

		declare @oLat numeric(18,6)
		declare @oLng numeric(18,6)

		select top 1 @oLat = lat,@oLng = lng from  @addresses


		select @extraPercent = sum(case when price> 0 then price else 0 end),@extraStopTimeMin = sum(stopTimeMin)
		from tblAccessibilities 
		where id in (select value from string_split(@accessibilities,',')) 

		select @carDegree = degree from  CarType where @carDegree = TCode
		
		declare @changeAddressCount int = 0
		select @changeAddressCount = count(*) from  #ChangedAddress
		
		select
		@traffic = case when isnull(traffic,0) < @traffic then @traffic else traffic end
--		@duration = case when isnull(duration,0) < @duration then @duration else duration end
		from tblTripPath where tripCode = @tripCode

		declare @cNew int = 0
		declare @cOld int = 0

		select @cNew = count(*) from #tempAddresses 
		select @cOld = count(*) from #lastTripAddresses
		if(@changeAddressCount = 0 and @cNew = @cOld)
		begin
			select top 1 @distance= distance,@duration = duration,@traffic = traffic from  tblTripPath
			where tripCode = @tripCode
			order by id desc
		end
		else
		begin
			update tblTripPath set isArchive = 1 where tripCode = @tripCode 
			insert into tblTripPath (routePath,distance,duration,traffic,tripCode,routeSummary)
			values (@routePath,@distance,@duration ,@traffic,@tripCode,null)
		end

		

		declare @returnValue int
		declare @c_stopTimeSec int = (@stopTime+isnull(@extraStopTimeMin,0))*60
		declare @c_durationSec int = (@duration+@c_stopTimeSec)
		declare @c_trafficSec int = @traffic
		exec @returnValue = [dbo].[Node_Api_Core_CalcPrice_V2] @carClass ,
						@carDegree  ,
						@lineCode ,
						@companyCode ,
						@addresses,
						@c_stopTimeSec, 
						@distance ,
						@c_durationSec,
						@c_trafficSec,
						@extraPercent ,
						@saveTimeTrip


						
		declare @calcprice int
		select @calcprice = finalPrice from  tblTripPrice where id= @returnValue

		update tblTripPrice set tripCode = @tripCode where id = @returnValue

		declare @d1 int = 0
		set @d1 = @duration
		if(@d1 = 0)
		begin
			set @d1 = 7200
		end
		update tblActiveDriver set allowStRegAfter = dateadd(SECOND,@d1/2,@saveTimeTrip) where  driverCode = @driverCode
	  	  

		--set @calcprice = [dbo].[Node_AddNightPercent2Price](@calcprice,@saveTimeTrip,dateAdd(SECOND,@duration ,@saveTimeTrip))

		begin transaction		
			SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
			BEGIN TRAN;

				--تمام ادرس های تغییر یافته بایگانی میشود
				update tblCustAddresses set isArchive = 1
				where caId in (select caId from #ChangedAddress)
		
				--آدرس های جدید وارد دیتابیس میشود
				MERGE tblCustAddresses WITH (HOLDLOCK) AS tgt
				USING (
					 SELECT *
						FROM #tempAddresses
						WHERE rn = 1
				) AS src
				ON tgt.custCode = src.custCode
				AND tgt.hashFullAddress = src.hashFullAddress
				AND tgt.lat = src.lat
				AND tgt.lng = src.lng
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
						@opCode,
						getDate()
					);

				--تمامی ادرس های سفر بایگانی میشود
				update tblTripAddresses set isArchive = 1 
				where tripCode = @tripCode



				--به روز رسانی جدول نشان
				MERGE tblNeshanAddresses WITH (HOLDLOCK) AS tgt
				USING (
					 SELECT distinct
					    findAddress,
						neighbourhood,
						lat,
						lng,
						dbo.Node_AddressHash(findAddress) AS hashFullAddress
						FROM @addresses
				) AS src
				ON tgt.hashFullAddress = src.hashFullAddress

				WHEN NOT MATCHED THEN
					INSERT (
						fullAddress,
						areaName,
						lat,
						lng,
						hashFullAddress
					)
					VALUES (
						src.findAddress,
						src.neighbourhood,
						src.lat,
						src.lng,
						src.hashFullAddress
					);
				
				DECLARE @custAddressIDs TABLE (caId INT,distance int,duration int,rowId int);

				INSERT INTO @custAddressIDs (caId, rowId, distance, duration)
				SELECT
					tgt.caId,
					src.rowId,
					src.distance,
					src.duration
				FROM #tempAddresses AS src
				JOIN tblCustAddresses AS tgt
				  ON tgt.custCode = @custCode
				 AND tgt.hashFullAddress = src.hashFullAddress
				 AND isnull(tgt.isArchive,0) = 0;




				insert into tblTripAddresses (tripCode,custAddressCode,distance,duration,orderRow)
				select @tripCode,caId,distance,duration,rowId from @custAddressIDs 
				


				delete from tblAccessibilityTrip where tripCode = @tripCode
				insert into tblAccessibilityTrip (tripCode,accessibilityCode) select @tripCode,[value] from STRING_SPLIT(@accessibilities,',') where isnull(@accessibilities,'')<>''
				declare @lastStopTime int = 0
				select @lastStopTime = stopTime from Contacts where contid = @tripCode



				select @calcPrice = 0 from tblAccessibilities where id in (select value from string_split(@accessibilities,',')) and price = -1

				update Contacts set stopTime = @stopTime ,
				mabDef = @calcprice, calcPrice = @calcprice,
				totalDistance = @distance,calcdistance=@distance,
				totalDuration = @duration ,accessibilityStr = @accessibilitiesStr,
				mobile = @custMobile,
				sharh = @description
				where contid = @tripCode

				update moshtarek set SharhSabet = @permanentDesc,moshZone = @custMobile,moshName = @custName where moshId = @moshCode
				update tblCustomer set staticDesc = @permanentDesc,mobile = @custMobile,custName = @custName where custId = @custCode


				update tblTripPath set routePath = @routePath where tripCode = @tripCode and @routePath is not null
				declare @updateCount int 
				select @updateCount = count(*) from tblSupportRequest where tripCode = @tripCode and finishedTime is null
				update tblSupportRequest set finishedTime = getDate() where tripCode = @tripCode
				
				declare @operatorAutoCalcCahrge int
				select @operatorAutoCalcCahrge=operatorAutoCalcCahrge from Savabet
				if( isnull(@operatorAutoCalcCahrge,0)=1 and (@changeAddressCount > 0 or @stopTime <> @lastStopTime))
				begin
					if ISNULL(@tripCode,0)<>0
					  exec OperatorSetCreditDEbitService @opCode,@opCode,6,@tripCode,0,0,'',1
				    --else
					--begin
					--if isnull(trim(@driverVoipId),'')<>''
					    --exec OperatorSetCreditDEbitService @opCode,@opCode,9,@tripCode,0,0,'',0
				   -- end
				end




				insert into tblPush (receiver,msgText,sendTime,ttl,chanel) values (@driverCode, '{"type":0,"msg":"سفر شما ویرایش شد لطفا جهت به روز رسانی قیمت صفحه خود را رفرش کنید"}',getDate(),500,'driver')
				if(@calcprice = 0)
				begin
					insert into tblSms (receiver,msgText) values (@custMobile,'مشترک گرامی وضعیت سفر به درخواست شما توسط تاکسیران به در اختیار تغییر یافت مبلغ نهایی پس از پایان سفر به شما اعلام میگردد')
				end
				else
				begin
					insert into tblSms (receiver,msgText) values (@custMobile,concat('مشترک گرامی مبلغ سفر به درخواست شما توسط تاکسیران به قیمت ',cast((@calcprice * dbo.GetCurrencyExchangeRate()) as numeric(18,0)),' تومان تغییر یافت'))
				end
				select 1 as status,'سفر با موفقیت ویرایش شد' as msg
				
				insert into tblTripOpActions (tripCode,opCode,actionTime,actionType)
				values (@tripCode,@opCode, getDate(),2)	


				declare @newStCode int = 0
				declare @newAddr Varchar(100) = ''
				
				select top 1 @newStCode = dbo.Node_FindSt(lat,lng,1,@companyCode),@newAddr = fullAddress from  @addresses
			
				if(isnull(datediff(minute,@sendTimeTrip,getDate()),0) < 7)
					exec [dbo].[Node_Api_Operator_Trip_ChangeStCode] @opCode,@tripCode,@newStCode,@newAddr
			COMMIT;
		commit transaction


end