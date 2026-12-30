Create proc [dbo].[Node_Api_Operator_Trip_Insert_V5]
@custTel VarChar(15),									
@custMobile VarChar(15),								
@custName VarChar(50),									
@desc VarChar(500),										
@permanentDesc VarChar(500),							
@voipId VarChar(100),									
@tripUUID VarChar(100),									
@accessibilitiesStr VarChar(500),						
@accessibilities VarChar(500),							
@routePath VarChar(2000) = null,						
@routeSummary varchar(500) = null,						
@discountCode VarChar(50),								
@vehicleClass Int,										
@fareAlternative Int,									
@fareExtra Int,		
@fareMinimum Int,
@agentType Int,											
@durationTimeSec Int,									
@stopTimeSec Int,										
@trafficTimeSec Int ,									
@payType Int,											
@opCode Int,											
@targetDriverCode Int,									
@distanceMeter Int,										
@gender Int,											
@subscriptionCode Int,									
@payablePrice Int,										
@totalPrice Int,		
@totalPriceDistance int,
@totalPriceMoving int,
@totalPriceStopping int,
@totalPriceTraffic int,
@tariffCode int,
@priceDetails NVarChar(MAX),								
@addresses NVarChar(MAX),
@reserveTime numeric(18,0) = null,
@isInPerson int = 0
AS
BEGIN

    SET NOCOUNT ON;
	DECLARE 
        @RetryCount INT = 0,
        @MaxRetry   INT = 3;  -- تعداد تلاش مجدد
    WHILE (1 = 1)
    BEGIN
		BEGIN TRY
			BEGIN TRANSACTION;
			declare @reserveTimeDT2 datetime2(7)
			set @reserveTimeDT2 = dbo.Node_TimestampUTC2DateTime(@reserveTime)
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
						rowId int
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
					[key]+1 AS rn
				from  OPENJSON(@addresses);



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

					--{"rangePrice":1350000,"pricePerUnit":1350000,"conditionCode":7,"priceType":0,"ruleId":0,"startValue":1,"endValue":1,"desc":"مبلغ ورودی"},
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
			
				declare @companyCode int = 1;
	
				declare @Temp int
				set @custTel = dbo.RemoveFirstZero(@custTel)
				set @custMobile = dbo.RemoveFirstZero(@custMobile)
				declare @normalizedTel varchar(11) = dbo.Node_NormalizePhone(@custTel)
				declare @FromTakhMob varchar(10) 
				declare @FromSerMob varchar(10)
				declare @ToTakhMob varchar(10)
				declare @ToSerMob varchar(10)
				declare @telcount int
				declare @Usedtelcount int
				declare @PerDiscountMob int
				declare @lockCount int
				declare @BackStr varchar(250)
				declare @black int
				declare @Moshid int
				declare @Moshname varchar(40)
				declare @Destination varchar(150)
				declare @curst int
				declare @custCode int

				declare @fromMin int
				declare @ToMin  int
				declare @currentTime  char(8)
				declare @today  char(10)

				declare @oStCode int 
				declare @d1StCode int
				declare @d2StCode int

				declare @oAddress varchar(150)
				declare @d1Address varchar(150)
				declare @d2Address varchar(150) = ''

				declare @oLat numeric(18,6)
				declare @oLng numeric(18,6)
				declare @d1Lat numeric(18,6)
				declare @d1Lng numeric(18,6)

				declare @d2Lat numeric(18,6)
				declare @d2Lng numeric(18,6)


				if(@voipId is null)
				begin
					select @voipId = voipId from  UsersCallerId
					where telNo = @custTel
					and userId = @opCode
				end

				declare @addressesCount int = 0
				select @addressesCount = count(*) from #tmpAddresses
							
				select top 1 @oStCode = neighbourhoodCode,
							@oAddress = fullAddress,
							@oLat = lat,
							@oLng = lng
				from #tmpAddresses 
				
				select top 1 @d1StCode = neighbourhoodCode,
							@d1Address = fullAddress,
							@d1Lat = lat,
							@d1Lng = lng
				from #tmpAddresses where rowId = 2

				select @d2StCode = neighbourhoodCode,
							@d2Address = fullAddress,
							@d2Lat = lat,
							@d2Lng = lng
				from #tmpAddresses where rowId >= 3

				set @currentTime= dbo.Node_2Time(getDate())
				set @today= dbo.Node_2ShamsiDate(getDate())

				declare @eshterak int
	
				select top 1 @eshterak=isnull(EshId,0) 
				from Eshterakat
				left outer join EshTels on(EshCode=EshId) 
				where MainMob=@custTel 
				or EshTel=@custTel



				insert into Moshtarek(MoshTel,MoshName,MoshZone,MoshAddr,MoshZang,sharhSabet,LastSt,IsArc,UserId,UserDate,cartype,NotPhInSms,lat,lng,findStGeocoding)
				select top 1 
						 @custTel
						,@custName
						,@custMobile
						,[fullAddress]
						,''--@zang
						,@permanentDesc
						,@ostCode
						,0
						,@opCode
						,@today
						,0
						,0
						,[lat]
						,[lng]
						,@oStCode
				
				from #tmpAddresses
				select @custCode=max(MoshID) from Moshtarek 
				where Moshtel=@custTel 
				and IsArc=0 


		
				DECLARE @custAddressIDs TABLE (caId INT,distanceMeter int,durationSec int,trafficSec int,rowId int);

				if (isnull(@custCode,0)<>0) 
				begin
	  
					begin transaction

						declare @custCode2 int
						select @custCode2 = custId from tblCustomer where @normalizedTel = callTel
					
						SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
						BEGIN TRAN;
						
							;WITH src AS (
								SELECT
									fullAddress,
									neighbourhood,
									lat,
									lng,
									addressPhone,
									neighbourhoodCode,
									@custCode2 AS custCode,
									dbo.Node_AddressHash(fullAddress) AS hashFullAddress,
									ROW_NUMBER() OVER (
										PARTITION BY dbo.Node_AddressHash(fullAddress)
										ORDER BY rowId
									) AS rn
								FROM #tmpAddresses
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
									src.addressPhone,
									src.neighbourhoodCode,
									src.custCode,
									src.hashFullAddress,
									@opCode,
									getDate()
								);


							MERGE tblNeshanAddresses WITH (HOLDLOCK) AS tgt
							USING (
								 SELECT distinct
								    findAddress,
									neighbourhood,
									lat,
									lng,
									dbo.Node_AddressHash(findAddress) AS hashFullAddress
									FROM #tmpAddresses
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
					
							INSERT INTO @custAddressIDs (caId, rowId, distanceMeter, durationSec,trafficSec)
							SELECT
								tgt.caId,
								src.rowId,
								src.distanceMeter,
								src.durationTimeSec,
								src.trafficTimeSec

							FROM #tmpAddresses AS src
							JOIN tblCustAddresses AS tgt
							  ON tgt.custCode = @custCode2
							 AND tgt.hashFullAddress = dbo.Node_AddressHash(src.fullAddress)
							 AND isnull(tgt.isArchive,0) = 0;

						COMMIT;
					commit transaction
				end

				declare @callResultId int
				declare @opResult int
				declare @caller varchar(50)

				--مربوط به پایان وضعیت تماس
				select top 1 @callResultId = id,@opResult = opResult,@caller =caller from tblCallResult where opCode = @opCode and voiceId = @voipId
				order by id desc
				
				if(@opResult=10)
				begin
					select @callResultId = id from tblCallResult where opCode = @opCode and caller = @caller and opResult is null and startTime =answerTime order by id desc
				end


				declare @callDate char(10)
				declare @callTime char(8)
				declare @callEndTime datetime2(7)

				select @callEndTime = dbo.Node_TimestampUTC2DateTime(endTime) from tblCallResult 
				where id = @callResultId
				

				set  @callDate = dbo.Node_2ShamsiDate(@callEndTime) 
				set @callTime = dbo.Node_2Time(@callEndTime)  

	
				DECLARE @InsertedIDs TABLE (ID INT);
			
				





				  declare @cdid int=0
				  declare @DPercent tinyint=0
				  declare @PricePer numeric(18, 0)=0
				  declare @discountDescription varchar(100) 
				  declare @UsingCount int

				  select top 1 
						@cdid=cdid,@DPercent=DPercent,@PricePer=Price
				  from CustomerDiscount where rtrim(CustMobile)=@custTel
				  and isnull(UsedContId,0)=0 and StartDate+StartTime<=dbo.GetServerDate()+dbo.GetServertime()
				  and EndDate+EndTime>=dbo.GetServerDate()+dbo.GetServertime()
				  and DPercent<>0 
				 
				 if (isnull(@cdid,0)<>0)
				 begin
				    declare @tid int
					select top 1 @tid=ContId from Contacts where discountCode=@cdid and status in(0,1)
					if  isnull(@tid,0)=0 
					begin
				  	  set @discountDescription=cast(@DPercent as varchar(5))+' '+'تخفیف تا سقف '+' '+cast(floor(@PricePer/10) as varchar(12))+' '+'تومان' 
				    end
					else
				    begin
					  set @cdid=0
					  set @DPercent=0
					  set @PricePer=0
					end  
				 end







				insert into Contacts(
					publishTime,
					ContDate,
					ContTime,
					MoshCode,
					StCode,
					[Status],

					UserId,
					SerType,
					CarType,
					[priority],
					Canceled,

					sharh,
					PcName,
					StReg,
					SharhInSms,
					EshCode,

					Maghsad,
					PerDiscount,
					Dest,			
					FromLat,
					FromLon,

					Tolat,
					ToLon,
					tolat2,
					tolng2,	  
					Mabdef,

					Per,
					stopTime,
					maghsad2,
					stcode2,
					St3,		
			
					MaxDiscount,
					voipId,
					extraFare ,
					backToOrigin ,
					extraPassenger,

					extraLoad ,
					mapDistance1 ,
					mapDistance2 ,
					extraKm ,
					ServiceCompany,

					discountCode,
					serviceGroupCode,
					agentType,
					gender,
					accessibilityStr,

					calcDistance,
					callDate,
					callTime,
					totalDistance,
					totalDuration,
					calcPrice,
					custCode,
					mobile,
					uuid,

					Presence

				
				)
				OUTPUT INSERTED.contid INTO @InsertedIDs
				SELECT 
					 getDate()
					,dbo.FN_MiladiToShamsi(isnull(@reserveTimeDT2,getDate()))
					,convert(char(8),CONVERT(time,isnull(@reserveTimeDT2,getDate()))) 
					,@custCode
					,@oStCode
					,case when @reserveTimeDT2 is null then 0 else 2 end

					,@opCode
					,0--@tripType
					,0--@CarType
					,10
					,''

					,@desc--,case when @force = 1 then ' |force|' else '' end)
					,case when @isInPerson = 1 then 'InPerson' else ''  end
					,NULL
					,''
					,@eshterak

					,@d1Address
					,@DPercent
					,''
					,@oLat  
					,@oLng 

					,@d1Lat 
					,@d1Lng
					,@d2Lat
					,@d2Lng
					,case when @distanceMeter > 0 then @totalPrice else null end

					,dbo.GetPercentInt()
					,@stopTimeSec / 60
					,@d2Address
					,@d1StCode
					,@d2StCode

					,@PricePer
					,@voipId
					,@fareExtra
					,0 
					,0

					,0 
					,0 
					,0 
					,0 
					,1

					,@cdid
					,1
					,3
					,@gender
					,@accessibilitiesStr

					,@distanceMeter
					,@callDate
					,@callTime
					,@distanceMeter
					,@durationTimeSec
					,@totalPrice
					,@custCode2
					,dbo.Node_NormalizePhone(@custMobile)
					,@tripUUID

					,isnull(@isInPerson,0)
			

				declare @tripCode int 
			    select top 1 @tripCode = ID from  @InsertedIDs

				-- ثبت هزینه اپراتور
				declare @operatorAutoCalcCahrge int
				declare @validOpAnswerForPayment int

				select @operatorAutoCalcCahrge=operatorAutoCalcCahrge,@validOpAnswerForPayment=validOpAnswerForPayment from Savabet
				if( isnull(@operatorAutoCalcCahrge,0)=1) and(@validOpAnswerForPayment=0)
				begin
					exec OperatorSetCreditDebitService @opCode,@opCode,1,@tripCode,0,0,'',1
				end


				-- حلقه بر روی تمام IDهای وارد شده
				
					if (isnull(@targetDriverCode,'')<>'')
					begin				
						INSERT INTO [dbo].[tblTripAlarm]
						       ([policy]
						       ,[processTime]
						       ,[sendTo]
						       ,[tripCode]
							   ,[saveTime]
							   ,[stCode]
							   ,[eshCode]
							   ,[tripType]
							   ,pushMessage)
						Select	
							    '1'
							   ,getDate()
							   ,@targetDriverCode
							   ,@tripCode
							   ,getDate()
							   ,@ostCode
							   ,@eshterak
							   ,0
							   ,dbo.Node_GetPushMessage(@tripCode,0,@targetDriverCode,0,'D')
					end
					else
					begin
						if(@reserveTimeDT2 is null)
						begin
							exec dbo.Node_Api_Core_TripAlarm_Insert 
							@tripCode = @tripCode,
							@stCode = @oStCode,
							@tripType = 0,
							@eshCode = @eshterak
						end
					end

					insert into tblAccessibilityTrip (tripCode,accessibilityCode)
					select @tripCode,[value] from STRING_SPLIT(@accessibilities,',') where isnull(@accessibilities,'')<>''

					insert into tblSms (receiver,msgText)
					select @custMobile,smsText from tblAccessibilityTrip 
					left outer join tblAccessibilities on accessibilityCode = tblAccessibilities.id 
					where tripCode = @tripCode
					group by smsText

					insert into tblTripAddresses (tripCode,custAddressCode,distance,duration,traffic,orderRow)
					select @tripCode,caId,distanceMeter,durationSec,trafficSec,rowId from @custAddressIDs
				
					insert into tblTripOpActions (tripCode,opCode,actionTime,actionType)
					values (@tripCode,@opCode, getDate(),1)

					insert into tblTripPath (tripCode,distance,duration,traffic,routePath,routeSummary)
					select @tripCode,@distanceMeter,@durationTimeSec,@trafficTimeSec,@routePath,@routeSummary 
					if(@distanceMeter > 40000 or (@distanceMeter < 100 and @addressesCount > 1) )  
						insert into tblSupportRequest (reqTime,acceptTime,tripCode,opCode) values (getDate(),getDate(),@tripCode,1)

					insert into tblTripPrice (tripCode,distancePrice,movingPrice,trafficPrice,stopTimePrice,increasePrice,staticPrice,minPrice,finalPrice,saveTime,tariffCode)
					select @tripCode,@totalPriceDistance,@totalPriceMoving,@totalPriceTraffic ,@totalPriceStopping,0,0,0,@totalPrice,getDate(),@tariffCode
					declare @tpCode int = @@IDENTITY

					insert into tblTripPriceDetails (tpCode,pricePerUnit,amount,priceType,startValue,endValue)
					select @tpCode,case when pricePerUnit = 0 then 1 else pricePerUnit end,(endValue-startValue),conditionCode,startValue,endValue from  #tmpPriceDetails
					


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
						

				declare @haveRecorde int = 0
				select @haveRecorde = count(*) from  tblCallResult where opCode = @opCode and voiceId = @voipId
				if(@haveRecorde=0)
				begin
					insert into tblCallResult (opResult,tripCode,opCode,voiceId) values (7,@tripCode,@opCode,@voipId)
				end
				else
				begin
					update tblCallResult set opResult = 7,tripCode = @tripCode,addResultTime = getDate() where id = @callResultId
				end

				select @tripCode as tripCode

			












			COMMIT TRANSACTION;
			return 0;
		END TRY
		BEGIN CATCH
				IF @@TRANCOUNT > 0
					ROLLBACK TRANSACTION;

				-- Deadlock
				IF ERROR_NUMBER() = 1205 AND @RetryCount < @MaxRetry
				BEGIN
					SET @RetryCount += 1;

					-- لاگ خطا
					INSERT INTO ebLogs.dbo.crashReport
					(
						saveDate, saveTime, type, eventName,
						error, packageName, appVersion
					)
					VALUES
					(
						dbo.GetServerDate(),
						dbo.GetServerTime(),
						'SQL',
						'Node_Api_Operator_Trip_Insert_V5',
						CONCAT('Retry ', @RetryCount, ' - ', ERROR_MESSAGE()),
						@custTel,
						ERROR_STATE()
					);

					-- مکث کوتاه قبل از Retry
					WAITFOR DELAY '00:00:05';
					CONTINUE; -- تلاش مجدد
				END

				-- سایر خطاها یا اتمام Retry
				INSERT INTO ebLogs.dbo.crashReport
				(
					saveDate, saveTime, type, eventName,
					error, packageName, appVersion
				)
				VALUES
				(
					dbo.GetServerDate(),
					dbo.GetServerTime(),
					'SQL',
					'Node_Api_Operator_Trip_Insert_V5',
					ERROR_MESSAGE(),
					@custTel,
					ERROR_STATE()
				);

				RETURN -1;
		END CATCH
	END
END
