CREATE PROCEDURE [dbo].[Node_Api_Panel_Trip_Edit_Origin]
@tripCode INT, @addresses [AddressModelV4] READONLY, @totalDistance INT, @totalDuration INT, @opCode INT
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @RetryCount AS INT = 0, @MaxRetry AS INT = 3; -- تعداد تلاش مجدد
	WHILE (1 = 1)
		BEGIN
			BEGIN TRY
				BEGIN TRANSACTION;
				DECLARE @companyCode AS INT = 1;
				DECLARE @accessibility AS VARCHAR (500);
				SELECT	@accessibility = String_Agg(accessibilityCode, ',')
				FROM	tblAccessibilityTrip
				WHERE	tripCode = @tripCode;
				DECLARE @tel AS VARCHAR (11), @mobile AS VARCHAR (11), @custName AS VARCHAR (100), @tripType AS TINYINT = 0, @freeRoute AS TINYINT = 0, @stopTime AS INT = 0, @payType AS INT = 0, @carType AS INT = 0, @price AS NUMERIC (18, 3) = 0, @tripCount AS INT = 1, @permanentDesc AS VARCHAR (100), @desc AS VARCHAR (100), @voipId AS VARCHAR (50), @minFare AS INT, @extraFare AS INT, @backToOrigin AS TINYINT, @extraPassenger AS INT, @extraLoad AS INT, @extraKm AS INT, @discountPercent AS TINYINT = 0, @discountMaxPrice AS NUMERIC (18, 0) = 0, @discountCode AS INT = 0, @gender AS INT = -1, @accessibilities AS VARCHAR (500) = NULL, @accessibilitiesStr AS VARCHAR (500) = NULL, @moshCode AS INT = NULL, @checkId AS INT = NULL, @ostCode AS INT = 0, @driverCode AS INT = NULL, @lastOpCode AS INT = NULL;
				SELECT	@tel = moshTel,
						@mobile = MoshZone,
						@ostCode = stCode,
						@custName = moshName,
						@tripType = 0, ---نوع در خواست سرويس --0سرويس --1دراختيار --2خانم --3آقا
						@freeRoute = 0,
						@driverCode = taxiCode,
						@stopTime = stopTime, ---مدت توقف
						@payType = 0, ---نحوه پرداخت--0نقدي--1اعتباري
						@carType = 0, ---کلاس خودرو--0نامشخص--1اقتصادي--2ممتاز--3تشريفات--4تاکسي
						@lastOpCode = contactsTemp.userId,
						@price = 0, ---مبلغ 
						@tripCount = 1,
						@permanentDesc = sharhSabet,
						@desc = sharh,
						@voipId = NULL,
						@minFare = minFare,
						@extraFare = extraFare,
						@backToOrigin = 0,
						@extraPassenger = extraPassenger,
						@extraLoad = extraLoad,
						@extraKm = extraKm,
						@discountPercent = PerDiscount,
						@discountMaxPrice = maxDiscount,
						@discountCode = discountCode,
						@gender = gender,
						@accessibilitiesStr = accessibilityStr,
						@moshCode = NULL,
						@checkId = NULL
				FROM	contactsTemp
						LEFT OUTER JOIN
						moshtarek
						ON moshCode = moshId
				WHERE	contid = @tripCode;
				DECLARE @newStCode AS INT;
				DECLARE @_lat AS NUMERIC (18, 6), @_lng AS NUMERIC (18, 6), @_fullAddress AS VARCHAR (500);
				DECLARE @zoneType AS INT = 0;
				SELECT	TOP 1 @_lat = lat,
								@_lng = lng,
								@_fullAddress = fullAddress
				FROM	@addresses;
				SELECT		TOP 1 @zoneType = limitZoneType
				FROM		MapCities
				ORDER BY	dbo.DistanceFast(centerLat, centerLon, @_lat, @_lng) ASC;
				DECLARE @changeStCode AS INT;
				SELECT	@changeStCode = fromSt
				FROM	Savabet
						LEFT OUTER JOIN
						Chanels
						ON operatorChangeStChanel = chid;
				SET @newStCode = [dbo].[Node_FindSt](@_lat, @_lng, 1, @companyCode);
				--بایگانی موقعیت آدرس اشتباه
				DECLARE @caId AS INT;
				DECLARE @insertedAddressOpCode AS INT;
				SELECT	@caId = custAddressCode
				FROM	tblTripAddresses
				WHERE	tripCode = @tripCode
						AND orderRow = 1;
				UPDATE	tblCustAddresses
				SET		lat			= @_lat,
						lng			= @_lng,
						fullAddress	= @_fullAddress
				WHERE	caId = @caId;
				SELECT	@insertedAddressOpCode = opCode
				FROM	tblCustAddresses
				WHERE	caId = @caId;
				IF (@ostCode = @changeStCode)
					BEGIN
						DECLARE @oAddr AS VARCHAR (300);
						SELECT	TOP 1 @oAddr = fullAddress
						FROM	@addresses;
						EXECUTE [dbo].[Node_Api_Operator_Trip_ChangeStCode] @opCode = @opCode, @tripCode = @tripCode, @stCode = @newStCode, @newAddr = @oAddr;
					END
				ELSE
					IF (@newStCode <> @ostCode)
						BEGIN
							UPDATE	Contacts
							SET		status		= 6,
									Finishdate	= dbo.Node_2ShamsiDate(GetDate()),
									FinishTime	= dbo.Node_2Time(GetDate()),
									dest			= concat(' لغو سفر به دلیل اشتباه بودن موقعیت مبدا ', @opCode)
							WHERE	contid = @tripCode;
							IF (@driverCode > 0)
								BEGIN
									EXECUTE [dbo].[Node_Api_Core_Driver_Return2FirstTurn] @driverCode, @tripCode, 5, @opCode;
									DECLARE @driverCountInSt AS INT = [dbo].[Node_GetDriverCountInSt](@newStCode);
									--در صورت وحود راننده در ایستگاه جدید سفر از راننده لغو به به اولویت ایستگاه جدید ارسال میشود 
									--در غیر این صورت اگر راننده وجود نداشته باشد سفر با راننده قبلی ادامه  پیدا میکند 
									DECLARE @lat AS NUMERIC (18, 6);
									DECLARE @lng AS NUMERIC (18, 6);
									DECLARE @driver2passDistance AS NUMERIC (18, 6);
									SELECT	TOP 1 @lat = lat,
													@lng = lng
									FROM	@addresses;
									SELECT	@driver2passDistance = dbo.DistanceFast(lat, lon, @lat, @lng)
									FROM	Lastlatlon
									WHERE	taxiCod = @driverCode;
									IF (@driverCountInSt > 0
										OR @driver2passDistance > 2000
										OR dbo.Node_isNightTime() = 1)
										BEGIN
											DECLARE @driverMobile AS VARCHAR (15);
											EXECUTE dbo.Node_Api_Core_TripAlarm_Cancel @tripCode = @tripCode;
											SELECT	@driverMobile = dbo.Node_DriverCode2CarMobile(taxiCode)
											FROM	ContactsTemp
											WHERE	contId = @tripCode;
											INSERT	INTO tblSms (
												receiver,
												msgText
											)
											VALUES              (@driverMobile, 'همکار گرامی ایستگاه سفر اشتباه بود بنابراین سفر برای شما لغو و در ایستگاه درست مجدد ارسال گردید. در صورت سوار نمودن مهمان تعرفه باید به همکار اعزام شده پرداخت نمایید');
											SET @driverCode = NULL;
										END
								END
							-- برای اپراتور سند جریمه جهت ثبت اشتباه موقعیت
							DECLARE @operatorAutoCalcCahrge AS INT;
							DECLARE @validOpAnswerForPayment AS INT;
							SELECT	@operatorAutoCalcCahrge = operatorAutoCalcCahrge,
									@validOpAnswerForPayment = validOpAnswerForPayment
							FROM	Savabet;
							IF (isnull(@operatorAutoCalcCahrge, 0) = 1)
								AND (@validOpAnswerForPayment = 0)
								BEGIN
									EXECUTE OperatorSetCreditDebitService @opCode, @insertedAddressOpCode, 20, @tripCode, 0, 0, '', 1;
								END
							--ثبت مجدد سفر با مشخصات جدید
							DECLARE @return_value AS INT;
							EXECUTE @return_value = dbo.Node_Api_Operator_Trip_Insert_V4 @tel = @tel, @mobile = @mobile, ---موبايل
							@custName = @custName, --- نام مهمان
							@tripType = @tripType, ---نوع در خواست سرويس --0سرويس --1دراختيار --2خانم --3آقا
							@freeRoute = @tripType, @stopTime = @stopTime, ---مدت توقف
							@payType = @payType, ---نحوه پرداخت--0نقدي--1اعتباري
							@carType = @carType, ---کلاس خودرو--0نامشخص--1اقتصادي--2ممتاز--3تشريفات--4تاکسي
							@opCode = 0, @price = @price, ---مبلغ 
							@tripCount = @tripCount, @permanentDesc = @permanentDesc, @desc = @desc, @voipId = @voipId, @minFare = @minFare, @extraFare = @extraFare, @backToOrigin = @backToOrigin, @extraPassenger = @extraPassenger, @extraLoad = @extraLoad, @extraKm = @extraKm, @taxiCode = @driverCode, @force = 1, @discountPercent = @discountPercent, @discountMaxPrice = @discountMaxPrice, @discountCode = @discountCode, @gender = @gender, @accessibilities = @accessibilities, @accessibilitiesStr = @accessibilitiesStr, @moshCode = @moshCode, @addresses = @addresses, @checkId = @checkId, @distance = @totalDistance, @duration = @totalDuration;
							IF @return_value < 0
								THROW 50099, N'Test controlled error (no retry)', 1;
						END
				UPDATE	tblWrongStReport
				SET		checked	= getDate()
				WHERE	tripCode = @tripCode;
				-- پیام به راانده
				COMMIT TRANSACTION;
				RETURN @RetryCount;
			END TRY
			BEGIN CATCH
				IF @@TRANCOUNT > 0
					ROLLBACK;
				-- Deadlock
				IF @RetryCount < @MaxRetry
					BEGIN
						SET @RetryCount += 1;
						-- لاگ خطا
						INSERT	INTO ebLogs.dbo.crashReport (
							saveDate,
							saveTime,
							type,
							eventName,
							error,
							packageName,
							appVersion
						)
						VALUES                              (dbo.GetServerDate(), dbo.GetServerTime(), 'SQL', 'Node_Api_Panel_Trip_Edit_Origin', CONCAT('Retry ', @RetryCount, ' - ', ERROR_MESSAGE()), @tripCode, ERROR_STATE());
						-- مکث کوتاه قبل از Retry
						WAITFOR DELAY '00:00:02';
						CONTINUE; -- تلاش مجدد
					END
				-- سایر خطاها یا اتمام Retry
				INSERT	INTO ebLogs.dbo.crashReport (
					saveDate,
					saveTime,
					type,
					eventName,
					error,
					packageName,
					appVersion
				)
				VALUES                              (dbo.GetServerDate(), dbo.GetServerTime(), 'SQL', 'Node_Api_Panel_Trip_Edit_Origin', ERROR_MESSAGE(), @tripCode, ERROR_STATE());
				RETURN -1;
			END CATCH
		END
END