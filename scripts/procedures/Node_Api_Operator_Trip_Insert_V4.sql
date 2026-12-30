Create proc [dbo].[Node_Api_Operator_Trip_Insert_V4]
@tel varchar(11),			---تلفن
@mobile varchar(11),			---موبايل
@custName varchar(100)='',   --- نام مهمان
@tripType tinyint=0,     ---نوع در خواست سرويس --0سرويس --1دراختيار --2خانم --3آقا
@freeRoute tinyint=0,  

@stopTime int=0,				---مدت توقف
@payType int=0 ,				---نحوه پرداخت--0نقدي--1اعتباري
@carType int=0,               ---کلاس خودرو--0نامشخص--1اقتصادي--2ممتاز--3تشريفات--4تاکسي
@opCode int,
@price Numeric(18,3)=0 ,    ---مبلغ 

@tripCount int=1,
@permanentDesc varchar(100),
@desc varchar(100),
@voipId varchar(50),
@minFare  int,

@extraFare int,
@backToOrigin tinyint,
@extraPassenger int,
@extraLoad int,
@extraKm int,

@taxiCode varchar(7)='',
@force tinyint = 0,
@discountPercent tinyint=0,
@discountMaxPrice numeric(18, 0)=0,
@discountCode int=0,

@gender int=-1,
@accessibilities varchar(500) = null,
@accessibilitiesStr varchar(500) = null,
@moshCode int = null,
@addresses [AddressModelV4] READONLY ,
@checkId int = null,

@distance int,
@duration int,
@traffic int = 0,
@routePath varchar(max) = null,
@routeSummary varchar(500) = null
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
			begin
				declare @companyCode int = 1
				declare @isDuplicate int = 0
				select top 1 @isDuplicate = 1 from ContactsTemp where voipId = @voipId order by contid desc

				if(@isDuplicate=0)
				begin
	
					declare @Temp int
					set @tel = dbo.RemoveFirstZero(@tel)
					set @mobile = dbo.RemoveFirstZero(@mobile)
					declare @normalizedTel varchar(11) = dbo.Node_NormalizePhone(@tel)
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
						where telNo = @tel
						and userId = @opCode
					end
					declare @addressesCount int = 0
					select @addressesCount = count(*) from @addresses
									
					select top 1 @oStCode = [dbo].[Node_FindSt](Lat,lng,1,@companyCode),
								@oAddress = [fullAddress],
								@oLat = lat,
								@oLng = lng
					from @addresses 
					
					select top 1 @d1StCode = [dbo].[Node_FindSt](lat,lng,1,@companyCode),
								@d1Address = [fullAddress],
								@d1Lat = lat,
								@d1Lng = lng
					from @addresses where rowId = 2

					select @d2StCode = [dbo].[Node_FindSt](lat,lng,1,@companyCode),
								@d2Address = concat(isnull(@d2Address,''),'[',[fullAddress],'] '),
								@d2Lat = lat,
								@d2Lng = lng
					from @addresses where rowId >= 3


			

					if(@addressesCount>2)
					begin
						set @stopTime = @stopTime + ((@addressesCount-2) * 5)						
					end
					
					if(@freeRoute =1)
						set @tripType = 1

					set @currentTime= dbo.Node_2Time(getDate())
					set @today= dbo.Node_2ShamsiDate(getDate())

					declare @eshterak int
	
					select top 1 @eshterak=isnull(EshId,0) 
					from Eshterakat
					left outer join EshTels on(EshCode=EshId) 
					where MainMob=@tel 
					or EshTel=@tel

					insert into Moshtarek(MoshTel,MoshName,MoshZone,MoshAddr,MoshZang,sharhSabet,LastSt,IsArc,UserId,UserDate,cartype,NotPhInSms,lat,lng,findStGeocoding)
					select top 1 
							 @tel
							,@custName
							,@mobile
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
					
					from @addresses
					select @custCode=max(MoshID) from Moshtarek 
					where Moshtel=@tel 
					and IsArc=0 

	
					declare @airDistance int
		
					set @airDistance = dbo.DistanceFast(@oLat,@oLng,@d1Lat,@d1Lng)
		

					if( @airDistance>60000 or  isnull(@oLat,0) = 0 or isnull(@d1Lat,0) = 0)
					begin
						select @airDistance = dbo.DistanceFast(ost.Lat,ost.Long,dst.Lat,dst.Long) from  (select  @oStCode as ostCode,@d1StCode as dst1Code) as t1
						left outer join Stations ost on ost.StId = ostCode
						left outer join Stations dst on dst.StId = dst1Code
					end

			
					if(isnull(@oLat,0) = 0 or isnull(@d1Lat,0) = 0)
					begin
						select @distance = dbo.DistanceFast(ost.Lat,ost.Long,dst.Lat,dst.Long) from  (select  @oStCode as ostCode,@d1StCode as dst1Code) as t1
						left outer join Stations ost on ost.StId = ostCode
						left outer join Stations dst on dst.StId = dst1Code
					end


			

					DECLARE @custAddressIDs TABLE (caId INT,distance int,duration int,rowId int);

					if (isnull(@custCode,0)<>0) 
					begin
	  
						begin transaction

							declare @isShort tinyint = 0
							declare @isMedium tinyint = 0
							declare @isLong tinyint = 0
							declare @internalDistance int = 0
				
							select @internalDistance = internalDistance from  Savabet 
				
							set @isLong = case when @internalDistance > 2 * @distance then 1 else 0 end
							if (@isLong = 0)
								set @isMedium = case when @internalDistance > @distance then 1 else 0 end
							if (@isMedium = 0 and @isLong = 0)
								set @isShort = 1
				
							declare @isExist int = 0
							select @isExist = count(*) from tblCustomer where @normalizedTel = callTel
				
							if(@isExist>0)
							begin
							  update tblCustomer set  
							  custName = @custName,
							  totalTripCount = isnull(totalTripCount,0)+1,
							  shortDistCount = isnull(shortDistCount,0)+@isShort,
							  mediumDistCount = isnull(mediumDistCount,0)+@isMedium,
							  longDistCount = isnull(longDistCount,0)+@isLong,
							  staticDesc = @permanentDesc,
							  avgDistance = (isnull(avgDistance,0)*isnull(totalTripCount,0) + @distance)/(totalTripCount+1)	
							  where @normalizedTel = callTel
				
							end
							else
							begin
				
							  insert into tblCustomer (custName,callTel,mobile,totalTripCount,shortDistCount,mediumDistCount,longDistCount,staticDesc,avgDistance)
							  values (
								@custName,
								@normalizedTel,
								dbo.Node_NormalizePhone(@mobile),
								1,
								@isShort,
								@isMedium,
								@isLong,
								@permanentDesc,
								@distance
							  )
							end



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
					end


					declare @callResultId int
					declare @opResult int
					declare @caller varchar(50)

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


					declare @extraDistance int = 0            
					declare @cooler int = 0
					declare @carClass int = null
					declare @parking int = 0
					declare @lineCode int = null
					declare @carType_ int = 3
					declare @carDegree int = 2

					if(@taxiCode>0)
					begin
						select @carType_ = dbo.Node_GetDriverCarType(@taxiCode)
						declare @carCode int 
						select @carCode = dbo.Node_DriverCode2CarCode(@taxiCode)
						select @carClass = CarClass from Khodro where Id = @carCode

						select @carDegree = Degree from carType
						where TCode = @carType_
					end
					declare @extraPercent int = 0
					declare @extraStopTimeMin int = 0


				
					select @extraPercent = sum(case when price> 0 then isnull(price,0) else 0 end),@extraStopTimeMin = sum(isnull(stopTimeMin,0))
					from tblAccessibilities 
					where id in (select value from string_split(@accessibilities,',')) 

					declare @returnValue int
					declare @c_stopTimeSec int = (@stopTime+isnull(@extraStopTimeMin,0))*60
					declare @c_durationSec int = @duration + @c_stopTimeSec
					declare @c_trafficSec int = @traffic
					declare @tripSaveTime datetime2(7) = getDate()

					if(@duration>13*60 and @traffic <60)
					begin
						set @traffic = @duration  /10 *0.8
					end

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
						@tripSaveTime

				
				declare @calcprice int 
				select @calcprice = finalPrice from tblTripPrice where id = @returnValue
					--set @calcprice = [dbo].[Node_AddNightPercent2Price](@calcprice,getDate() ,dateAdd(SECOND,@duration ,getDate()))
				
				--  نمایش در سفر
				declare @dur int = case when @duration = 0 then 1 else @duration end
				select @accessibilities =  String_agg(Id,',') , @accessibilitiesStr =  String_agg(title,',') 
				from tblAccessibilities 
				where 
				id in (select value from string_split(@accessibilities,',')) 
				or 
				dbo.Node_CalcPrice_V5_PersentInRange (forceStartTime,forceEndTime,getDate(),@dur)>0
				or 
				(
					( fromDistance is not null and fromDistance < @distance ) or  ( toDistance is not null and toDistance > @distance )
					and isnull(withoutDestination,0) = 0
				)				
			

				-- عدم نمایش در سفر
				select @accessibilities =  String_agg(Id,',')
				from tblAccessibilities 
				where 
				id in (select value from string_split(@accessibilities,',')) 
				or
				(
					(fromPrice is null or fromPrice < @calcprice) 
					and (toPrice is null or toPrice > @calcprice) 
					and (fromPrice is not null or toPrice is not null)
					and isnull(withoutDestination,0) = 0
				)

					select @calcPrice = 0 from tblAccessibilities where id in (select value from string_split(@accessibilities,',')) and price = -1;

					insert into Contacts(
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
						mobile
						
					)
					OUTPUT INSERTED.contid INTO @InsertedIDs
					SELECT 
						 dbo.FN_MiladiToShamsi(GETDATE()) 
						,convert(char(8),CONVERT(time,GETDATE())) 
						,@custCode
						,@oStCode
						,0

						,@opCode
						,@tripType
						,@CarType
						,10
						,''

						,concat(@desc,' ',(case when @tripCount>1 then concat(@tripCount,' ', 'سفر همزمان' )else '' end),case when @force = 1 then ' |force|' else '' end)
						,''
						,NULL
						,''
						,@eshterak

						,@d1Address
						,@discountPercent
						,''
						,@oLat  
						,@oLng 

						,@d1Lat 
						,@d1Lng
						,@d2Lat
						,@d2Lng
						,case when @distance > 0 then @calcprice else null end

						,dbo.GetPercentInt()
						,@stopTime
						,@d2Address
						,@d1StCode
						,@d2StCode

						,@discountMaxPrice
						,@voipId
						,@extraFare 
						,@backToOrigin 
						,@extraPassenger

						,@extraLoad 
						,0 
						,0 
						,@extraKm 
						,1

						,@discountCode
						,1
						,3
						,@gender
						,@accessibilitiesStr

						,@distance
						,@callDate
						,@callTime
						,@airDistance
						,@duration
						,@calcPrice
						,@custCode2
						,dbo.Node_NormalizePhone(@mobile)

					FROM (
					VALUES (1), (2), (3), (4), (5),
						   (6), (7), (8), (9), (10)
					) [1 to 10](V)
					where v<=@tripCount

					DECLARE @RowCount INTEGER
					SELECT @RowCount = @@IDENTITY

					declare @operatorAutoCalcCahrge int
					declare @validOpAnswerForPayment int

					select @operatorAutoCalcCahrge=operatorAutoCalcCahrge,@validOpAnswerForPayment=validOpAnswerForPayment from Savabet
					if( isnull(@operatorAutoCalcCahrge,0)=1) and(@validOpAnswerForPayment=0)
					begin
						exec OperatorSetCreditDebitService @opCode,@opCode,1,@RowCount,0,0,'',1
					end


					-- حلقه بر روی تمام IDهای وارد شده
					DECLARE @Counter INT = 0;
			 
				
					WHILE @Counter < (select Count(*) from @InsertedIDs)
					BEGIN
						SET @Counter += 1;
						declare @_currentTripCode int
						select @_currentTripCode = tripCode from (	select ROW_NUMBER() over (order by ID desc) as rowId,ID as tripCode from @InsertedIDs) as a where @counter = rowId

						if (isnull(@taxiCode,'')<>'' and @Counter = 1)
						begin
							declare @smartCode int
							declare @khodroCode int
							declare @mobgps varchar(15) 
							declare @imei varchar(20)
				  
							set @smartCode = dbo.Node_DriverCode2SmartCode(@taxiCode)
							set @khodroCode = dbo.Node_DriverCode2CarCode(@taxiCode)
							set @mobgps = dbo.Node_DriverCode2CarMobile(@taxiCode)

							update Contacts set status=1,taxicode=@taxiCode
									,SendDate=dbo.GetServerDate()
									,SendTime=dbo.GetServerTime()
									,UserChId=@opCode
									,ChCode=1
									,KhodroCode=@khodroCode
									 ,hoshCode=@smartCode
									 ,StCode=@ostCode
									 ,mabdef = @calcPrice
							where ContId=@RowCount

							update StRegister set StrOutDate=dbo.GetServerDate()
									  ,StrOutTime=dbo.GetServerTime()
									  ,ExitType=0
									  ,tripCode = @RowCount
							where TaxiCode=@taxiCode and   StrOutDate is null
 
							update StRegisterTemp set StrOutDate=dbo.GetServerDate()
									  ,StrOutTime=dbo.GetServerTime()
									  ,ExitType=0
									  ,tripCode = @RowCount

							where TaxiCode=@taxiCode and   StrOutDate is null
 
 							declare @d1 int = 0
							set @d1 = @duration
							if(@d1 = 0)
							begin
								set @d1 = 7200
							end
							update tblActiveDriver set allowStRegAfter = dateadd(SECOND,@d1/2,getDate()) where  driverCode = @taxiCode
	  	  


							exec setCommission @taxiCode,@RowCount

							declare @msg varchar(max) = dbo.Node_GetPushMessage(@RowCount,
								0,
								@taxiCode,
								0,
								'D')
							exec dbo.Node_Api_Core_Driver_Message_Send @taxiCode ,@msg ,120
						end
						else
						begin
							exec dbo.Node_Api_Core_TripAlarm_Insert 
							@tripCode = @_currentTripCode,
							@stCode = @oStCode,
							@tripType = @carType ,
							@eshCode = @eshterak
						end

						insert into tblAccessibilityTrip (tripCode,accessibilityCode)
						select @_currentTripCode,[value] from STRING_SPLIT(@accessibilities,',') where isnull(@accessibilities,'')<>''
						
						insert into tblTripAddresses (tripCode,custAddressCode,distance,duration,orderRow)
						select @_currentTripCode,caId,distance,duration,rowId from @custAddressIDs
						
						insert into tblTripOpActions (tripCode,opCode,actionTime,actionType)
						values (@_currentTripCode,@opCode, getDate(),1)

						insert into tblTripPath (tripCode,distance,duration,traffic,routePath,routeSummary)
						select @_currentTripCode,@distance,@duration,@traffic,@routePath,@routeSummary 
						if(@distance > 40000 or (@distance < 100 and @addressesCount > 1) )  
							insert into tblSupportRequest (reqTime,acceptTime,tripCode,opCode) values (getDate(),getDate(),@_currentTripCode,1)

							
						update tblTripPrice set tripCode = @_currentTripCode where id = @returnValue
						select @calcprice = finalPrice from tblTripPrice where id = @returnValue

					END;
			
					delete from tblTripsLost where id = @checkId

					declare @tripCode int
					select @tripCode = ID
					from @InsertedIDs 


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

					select 1 as status,*
					from @InsertedIDs 

				end
				else
				begin
					select  0 as status,'رکورد تکراری است' as msg
				end
			end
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
                    'Node_Api_Operator_Trip_Insert_V4',
                    CONCAT('Retry ', @RetryCount, ' - ', ERROR_MESSAGE()),
                    @tel,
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
                'Node_Api_Operator_Trip_Insert_V4',
                ERROR_MESSAGE(),
                @tel,
                ERROR_STATE()
            );

            RETURN -1;
        END CATCH
    END
END
