Create procedure [dbo].[Node_Api_Driver_Trip_Accept_V5]
@driverCode bigInt
,@carCode bigInt
,@smartCode bigInt
,@companyCode int = 0
,@tripCode  bigInt
,@finalPrice BigInt
,@force tinyint=0
AS
BEGIN

	begin try
		BEGIN TRANSACTION
			set @force = 0
			declare @msg varchar(500)
			declare @backst int
			declare @taxicode int
			declare @HasSer int
			declare @Eshcode int
			declare @IsLock int
			declare @DeleteStatus int
			declare @timeStopSendService int
			declare @sertype int
			declare @userid int
			declare @isDontCharge int
			declare @CurSt int
			declare @isoutSide int
			declare @IsInternetService int
			declare @maxPriceNotFilled int
			declare @CountPriceNotFiiled int=0
		--  declare @serviceIsValid int

			declare @isInPerson int = 0
			declare @tripStopTime int = 0
			declare @stCode int = 0
			declare @cooler int = 0
			declare @extraFare int = 0
			declare @extraDistance int = 0
			declare @extraLoad int = 0
			declare @extraPassenger int = 0
			declare @extraKm int = 0
			declare @calcprice int
			declare @stopTime int = 0
			declare @freeService int = 0
			declare @tripSaveTime datetime2(7)
			--تعداد سفر های مجاز همزمان
			select  @maxPriceNotFilled=dbo.GetMaxPriceNotFilled(@driverCode)
			declare @_fromDate char(10) = dbo.Node_2ShamsiDate(dateadd(day,-3,getDate()))

			--تعداد سفر های فعال راننده
			select @CountPriceNotFiiled=count(contid) from Contacts where taxicode=@driverCode and isnull(finished,0)=0 and status=1
			and contDate > @_fromDate
			
			declare @isAllowMultiTrip int = 1
			if isnull(@CountPriceNotFiiled,0)>=@maxPriceNotFilled 
			begin
			-- در صورتی که تعداد سفر فعال بیشتر از حد مجاز باشد اجازه دریافت سفر وجود ندارد
			-- در صورتی که سفر جدید از آزاد دریافت شود مجاز به دریافت سفر میباشد
				declare @f int = 0
				select @f = 1 from  Contacts where contid = @tripCode and FreeService = 1 
				set @isAllowMultiTrip = 0
				if(@f=1)
					set @isAllowMultiTrip=1
			end 



	  
			set @isDontCharge=0
			set @taxicode=0
			set  @HasSer=0
			set  @IsLock=0
			set @DeleteStatus=0
			select @taxicode=taxicode,
				@tripSaveTime = dbo.Node_2DateTime(contDate,contTime),
				@CurSt=isnull(stcode,0),
				@tripStopTime = stopTime,
				@extraKm = extraKm ,
				@extraPassenger = extraPassenger,
				@extraLoad = extraLoad,
				@extraDistance = extraDistance,
				@extraFare = extraFare,
				@cooler = cooler,
				@stCode = stCode,
				@calcprice = calcPrice,
				@stopTime = stopTime,
				@taxicode=taxicode,
				@DeleteStatus=[status] ,
				@sertype=sertype,
				@userid=isnull(userid,0),
				@IsInternetService=UserId,
				@freeService = isnull(freeService,0),
				@Eshcode=isnull(Eshcode,0),
				@isInPerson = isnull(Presence,0)
			from Contacts where ContId=@tripCode


			select @isoutSide=isnull(outsideCity,0) from Stations where stid=@CurSt
			
			select @timeStopSendService=dbo.GetTimeStopSendService()
			
			set @DeleteStatus=ISNULL(@DeleteStatus,0)
			
			if (ISNULL(@IsInternetService,0)=0)
			begin
				set @IsInternetService=1
			end
			else
			begin
				set @IsInternetService=0
			end 
  
			if dbo.GetLimitServiceCharge()=1
			if  dbo.GetDriverCreditPrice(@driverCode,@carcode)>=-dbo.GetLimitServiceChargePrice() 
				  set @isDontCharge=1

			if (isnull(@taxicode,0)=0) and (@DeleteStatus=0) and (@force=0)
				select @HasSer=contid from Contacts where ContDate= dbo.FN_MiladiToShamsi(GETDATE())  and [status]=1 and
				taxicode=@driverCode and dbo.DiffMin(SendTime,convert(char(8),CONVERT(time,GETDATE())) )<@timeStopSendService
   
			if (isnull(@taxicode,0)=0) and(isnull(@HasSer,0)=0) and (@DeleteStatus=0)
			begin
				select @IsLock=dbo.CheckLockForEshterak(@driverCode,isnull(@Eshcode,0))
			end

			if (isnull(@taxicode,0)=0) and(isnull(@HasSer,0)=0) and(isnull(@IsLock,0)=0) and (@DeleteStatus=0)
			begin
		--	    select @HasSer=TLId, @IsLock=TLId from LockTaxi where TLCode=@driverCode
				select  @IsLock=TLId from LockTaxi where TLCode=@driverCode
				and TLArc=0 and LType=1
				and((TLFromDate<dbo.FN_MiladiToShamsi(GETDATE()) )
				or((TLFromDate=dbo.FN_MiladiToShamsi(GETDATE()) )
				and(TLFromTime<convert(char(8),CONVERT(time,GETDATE())) )))
				and((TLToDate>dbo.FN_MiladiToShamsi(GETDATE()) )
				or((TLToDate=dbo.FN_MiladiToShamsi(GETDATE()) )
				and(TLToTime>convert(char(8),CONVERT(time,GETDATE())) )))
			end;

  
			if isnull(@SerType,0)<2 
			begin
				 set @SerType=0
			end
			else
			if isnull(@SerType,0)=3
				 set @SerType=1
			else
			if isnull(@SerType,0)=2
				 set @SerType=2


			if @SerType<>0 
			begin
				if (dbo.GetDriverSex(@taxicode)<>@SerType) 
					set @HasSer=1
			end 

			set @taxicode=isnull(@taxicode,0)
			set @HasSer=isnull(@HasSer,0)


			if(
					(
						@taxicode=0
						and (@HasSer=0 or (@HasSer=1 and @force=1 ))
						and @IsLock=0
					) 
					and 
					(
						@isDontCharge<>1 or(@isDontCharge=1 and @force=1)
					)
					and @isAllowMultiTrip = 1
					and @DeleteStatus = 0
				)
			begin
				declare @carClass int = null
				declare @carType int = null
				declare @tripDistance int = 0
				declare @tripDuration int = 0
				declare @traffic int = 0
				declare @carDegree int = 2

				select @tripDistance = distance ,@tripDuration = duration, @traffic = traffic from  tblTripPath where tripCode = @tripCode


				select @carType = dbo.Node_GetDriverCarType(@driverCode)
				select @carClass = CarClass,@carDegree = Degree from Khodro
				left outer join carType on TCode = CType where Id = @carCode
				declare @lineCode int = dbo.GetLineFromDriverCode(@driverCode)
				declare @addresses AddressModelV4 
	
	
				insert into @addresses (rowId,fullAddress,lat,lng,distance,duration,traffic) 
				select orderRow,fullAddress,lat,lng,distance,duration,0 from  tblTripAddresses 
				left outer join tblCustAddresses on custAddressCode = caId and isnull(tblCustAddresses.isArchive,0) = 0
				where tripCode = @tripCode
				and isnull(tblTripAddresses.isArchive,0) = 0

				declare @extraPercent int = 0
				declare @extraStopTimeMin int = 0
				select @extraPercent = sum(case when price> 0 then price else 0 end),@extraStopTimeMin = sum(stopTimeMin) from tblAccessibilityTrip 
				left outer join tblAccessibilities on accessibilityCode = tblAccessibilities.id
				where tripCode = @tripCode
	

				update Contacts set status=1,taxicode=@driverCode
				 ,driverPolicyAccept=dbo.Node_GetDriverTurn(@driverCode)
				 ,driverStationAccept=dbo.Node_GetDriverStation(@driverCode)
				 ,SendDate=dbo.FN_MiladiToShamsi(GETDATE()) 
				 ,SendTime=convert(char(8),CONVERT(time,GETDATE())) 
	 --			   ,per=18
				 ,khodroCode=@carcode
				 ,HoshCode=@smartcode
				 ,DriverCompany = @companyCode
				 ,calcPrice = @finalPrice
				 ,mabDef = 	case when @tripDistance > 0 then @finalPrice else null end
				 where ContId=@tripCode
				 and taxicode is null


				declare @RowCount int
				SET @RowCount = @@ROWCOUNT;

				if(@RowCount>0)
				begin

	
					if  dbo.ismoreCommissionAll(@driverCode)=1
					begin
						UPDATE contacts 
						SET    per = dbo.GetPercentTaxi(@driverCode,@IsInternetService)
						WHERE  contid = @tripCode 
					end
					declare @Tname varchar(20)
					declare @color varchar(20)
					declare @P3 varchar(20)
					declare @ph varchar(20)
					declare @p2 varchar(20)
					declare @Piran varchar(20)
					declare @Khat2 varchar(10)
					declare @FullName varchar(70)
					declare @MobCar varchar(20)
					declare @pic1 varchar(20)
     

					select top 1 @Tname=Tname,@Color=Color,@P3=P3,@ph=ph,@p2=p2,@Piran=Piran,@Khat2=cast(Khat2 as varchar(10)),@FullName=Name+' '+family,@MobCar=MobCar,@pic1='driverPic/'+Natcode+'.jpg'  from khodro 
					left outer join CarType on(TCode=CType)
					left outer join CarKhat on(CarId=Id)
					left outer join DrvCar on(Carcode=Id)
					left outer join Drivers on(ParNo=DrvCode)
					where  isnull(DrvCar.IsActive,1)=1 and ((CarKhat.ToDate is null)or(CarKhat.ToDate='1   /  /  '))  and Khat2=@driverCode


					UPDATE stRegister 
					SET stroutdate = dbo.Node_2ShamsiDate(Getdate()), 
					 strouttime = dbo.Node_2Time(getDate()),
					 tripCode=@tripCode,
					 exitType=0
					WHERE stroutdate IS NULL 
					AND taxicode = @driverCode 


					UPDATE stRegisterTemp 
					SET stroutdate = dbo.Node_2ShamsiDate(Getdate()), 
					 strouttime = dbo.Node_2Time(getDate()),
					 tripCode=@tripCode,
					 exitType=0
					WHERE stroutdate IS NULL 
					AND taxicode = @driverCode 

	
					set @backst='0'
					set @msg = 'سفر خوبی داشته باشید'

					exec [dbo].[Node_Api_Core_TripAlarm_Cancel] @tripCode = @tripCode

					exec [dbo].[Node_Api_Core_Customer_Trip_Status_Message_Send] @tripCode = @tripCode ,@tripStatus = 1;

					 --ایجاد اتاق گفتگوی راننده و مسافر
					declare @rId int
					exec @rId = dbo.Node_Api_Core_Chat_DriverPassenger_Create 
						@userCode = @Eshcode,
						@driverCode = @driverCode,
						@companyCode = @companyCode,
						@smartCode = null,
						@lineCode = null,
						@tripCode = @tripCode 


					declare @isInPriority int = 0
	
					select @isInPriority = count(*) from contacts where 
					isnull(userChId,0) = 0
					and isnull(Presence,0) = 0
					and isnull(FreeService,0) = 0
					and contid = @tripCode

					declare @internalDistance int = dbo.[Node_GetShortTripDistance]()

					update tblDriverReport 
					set acceptMedium = isnull(acceptMedium,0) + case when @internalDistance < @tripDistance then 1 else 0 end,
						 acceptShort = isnull(acceptShort,0) + case when @internalDistance >= @tripDistance then 1 else 0 end
					where driverCode = @driverCode 
					and smartCode = @smartCode 
					and carCode = @carCode 
					and [day] = dbo.Node_2ShamsiDate(getDate())
					and @isInPriority > 0


					declare @duration int = 0
					select @duration = duration from  tblTripPath where tripCode = @tripCode
					if(@duration = 0)
					begin
						set @duration = 7200
					end
					
					update tblActiveDriver set allowStRegAfter = dateadd(SECOND,@duration/2,getDate()) where  driverCode = @driverCode
					
				end  	  
				else
				begin
					set @msg = 'راننده دیگری سریع تر درخواست داده است'
					set @backst=-1
				end
			end
			else
			begin

				if (@HasSer<>0 )
				begin
					set @msg = concat(' کمتر از ',dbo.GetTimeStopSendService(),' دقيقه قبل سرويس گرفته')
					set @backst=-1
				end
				else
				if @IsLock<>0
				begin
					set @msg = 'کد شما قفل میباشد'
					set @backst=-3   --   کد قفل مي باشد
				end
				else
				if @DeleteStatus=17
				begin
					set @msg = 'این سفر لغو شده است'
					set @backst=-4   --   سيستم کنسل کرده
				end
				else
				if (@DeleteStatus=1 and isnull(@taxicode,0)<>0)
				begin
					set @msg = concat(' کد  ',cast( @taxicode as varchar(10)),'قبل از شما درخواست داده است'		)
					set @backst=@taxicode
				end
				else
				if (@DeleteStatus<>0 )
				begin
					set @msg = 'این سفر توسط مهمان لغو شده است'		
					set @backst=-2   --   مهمان کنسل کرده
				end
				else
				if (@isDontCharge=1)  -- 
				begin
					set @msg = 'عدم موجودی کافی حساب'		
					set @backst=-5      
				end
				else
				if (@isAllowMultiTrip=0) 
				begin
					set @backst=-6     
					set @msg = ' تعداد سرویس مبلغ نخورده شما بشتر از حد مجاز می باشد  '	

		  --	  set @backst='0^'+' کد  '+'قبل از شما درخواست داده است'
				end;
			end;


			DECLARE @Results TABLE (
				driverCode INT,
				tripCode INT
			)
    
			DELETE FROM [dbo].[tblAutoAcceptTrip] 
			OUTPUT deleted.driverCode, deleted.tripCode INTO @Results
			where (tripCode = @tripCode
			and driverCode = @driverCode)
			or  tripCode < @tripCode-20

			insert into [ebLogs].[dbo].[tblAutoAcceptTrip] 
			select * from  @Results

			declare @tripAssignDriverNotify int = 0
			select @tripAssignDriverNotify = tripAssignDriverNotify from Savabet

			if(@isInPerson=1)
			begin
				set @tripAssignDriverNotify = 0
			end

			select @backst as [status],@msg as [msg],@tripAssignDriverNotify as tripAssignDriverNotify 
		COMMIT TRANSACTION
	end try
	BEGIN CATCH
		ROLLBACK;
	end catch
	
 end