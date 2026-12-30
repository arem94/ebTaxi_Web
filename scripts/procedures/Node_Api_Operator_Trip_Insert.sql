Create proc [dbo].[Node_Api_Operator_Trip_Insert]
@tel varchar(11),			---تلفن
@mobile varchar(11),			---موبايل
@custName varchar(100)='',   --- نام مهمان
@custAddr   varchar(200)='',  ---آدرس مهمان
@tripType tinyint=0,     ---نوع در خواست سرويس --0سرويس --1دراختيار --2خانم --3آقا
@freeRoute tinyint=0,  
@stopTime int=0,				---مدت توقف
@payType int=0 ,				---نحوه پرداخت--0نقدي--1اعتباري
@carType int=0,               ---کلاس خودرو--0نامشخص--1اقتصادي--2ممتاز--3تشريفات--4تاکسي
@ostCode int=0,				---ايستگاه
@ostAddr varchar(50)='',	--- نام ايستگاه مبدا
@dst1Code int=0 ,
@dst1Addr varchar(50)='', ---نام ايستگاه مقصد 2
@dst2Code int=0 ,
@dst2Addr varchar(50)='', ---نام ايستگاه مقصد 2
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
@mapDistance1 int,
@mapDistance2 int,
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
@oLat numeric(18,6) = null,
@oLng numeric(18,6)  = null, 
@findStByAI int  = null ,
@oAddressName varchar(100) = null,
@oAddressNumber Int = null

AS
BEGIN
  declare @BackStatus int 
  declare @Temp int
  set @BackStatus=0
  set @tel = dbo.RemoveFirstZero(@tel)
  set @mobile = dbo.RemoveFirstZero(@mobile)

  declare @FromTakhMob varchar(10) 
  declare @FromSerMob varchar(10)
  declare @ToTakhMob varchar(10)
  declare @ToSerMob varchar(10)
  declare @telcount int
  declare @Usedtelcount int
  declare @PerDiscountMob int
  declare @PerDiscountEnd int
  declare @lockCount int
  declare @BackStr varchar(250)
  declare @White int
  declare @yellow int
  declare @black int
  declare @tedad int
  declare @rowCnt char(8)
  declare @Moshid int
  declare @Eshcode int
  declare @Moshname varchar(40)
  declare @addr varchar(150)
  declare @Destination varchar(150)
  declare @curst int
  declare @Ins int
  declare @fromMin int
  declare @ToMin  int
  declare @dateNow  char(10)
 
  declare @opOStCode int 
  declare @geocodingStCode int = 0
  set @opOStCode = @ostCode

  set @ostCode = isnull(@findStByAI,100)
  declare @osmCount int
  declare @ostCodeOSM int = null

	select @osmCount = count(*) from  OSM_Addresses where @oAddressName like '%'+streetName+'%' and streetNumber = @oAddressNumber and ltrim(rtrim(streetName))<>'' and len(streetName) > 2  group by stCode
	select @ostCodeOSM = stCode,@oLat = Latitude,@oLng = Longitude from  OSM_Addresses where @oAddressName like '%'+streetName+'%' and streetNumber = @oAddressNumber and ltrim(rtrim(streetName))<>'' and len(streetName) > 2
	if(@osmCount>1) 
		set @ostCodeOSM =null

   if(@osmCount = 0)
   begin
		  select @osmCount = count(*) from  OSM_Addresses where @oAddressName like '%'+streetName+'%' and (streetNumber > @oAddressNumber-3 or streetNumber < @oAddressNumber+3) and ltrim(rtrim(streetName))<>'' and len(streetName) > 2  group by stCode
		  select @ostCodeOSM = stCode ,@oLat = Latitude,@oLng = Longitude from  OSM_Addresses where @oAddressName like '%'+streetName+'%' and (streetNumber > @oAddressNumber-3 or streetNumber < @oAddressNumber+3) and ltrim(rtrim(streetName))<>'' and len(streetName) > 2
		  if(@osmCount>1) 
				set @ostCodeOSM =null
   end

   if(@ostCodeOSM <> @findStByAI)
	begin
	set @oLat =0 
	set @oLng = 0
	end
  if(@freeRoute =1)
	set @tripType = 1

  if len( ltrim(rtrim(@tel)))<=4
  begin
	set @BackStatus=3
	set @BackStr='تلفن را وارد نمائید'
  end
  
  if dbo.Node_IsValidPhoneNumber(@tel)=0
  begin
	set @BackStatus=3
	set @BackStr='تلفن را وارد نمائید'
  end
  


  if @tripCount>5
  begin
     set @BackStatus=3
	 set @BackStr='تعداد سرويس بيشتر از حد مجاز مي باشد آيا تعداد درست وارد شده است'
  end
  if @mobile=''
  begin
	 set @BackStatus=3
	set @BackStr='لطفا موبايل را وارد نماييد'
  end

  if @custName=''
  begin
		set @BackStatus=3
		set @BackStr='لطفا نام مهمان را وارد نماييد'
  end

  if @custAddr=''
  begin
		set @BackStatus=3
		set @BackStr='لطفا آدرس را وارد نماييد'
  end
  --if @ostCode=''
  --begin
		--set @BackStatus=3
		--set @BackStr='لطفا ايستگاه را وارد نماييد'
  --end
	

  select @White= White,@yellow=yellow,@tedad=count(Status)  from Contacts left outer join stations on(stid=stcode)
  where Status=0 and Stcode=@ostCode
  group by Stcode,White,yellow order by Stcode

  select @black=StId from stations where  StId=@ostCode

  if @black=0 
  begin
		set @BackStatus=3
		set @BackStr='ايستگاه وجود ندارد'
  end
  if @tedad>@yellow 
  begin
		set @BackStatus=3
		set @BackStr='ايستگاه قرمز ميباشد'
  end

  declare @tripCount1 Datetime2(0)
 
 select top 1 @tripCount1 = dbo.Node_2DateTime(ContDate ,ContTime) from  contacts left outer join moshtarek on(MoshId=MoshCode)
  where MoshTel=@tel and ContDate = dbo.GetServerDate() 
  and isnull(status,0)<>6 
  order by contid desc
 
  if datediff(minute,@tripCount1,getDate())<15 and @force = 0
  begin
       set @BackStatus=3
	   set @BackStr='این فرم لحظاتی پیش ثبت شده است آیا از ثبت مجدد این فرم اطمینان دارید؟ در صورت ثبت سرویس تکراری مشمول 100 هزار تومان جریمه میشوید'
  end

  declare @lcount int
  select top 1 @lcount=LSt  from LockStations where lst=@ostCode
     and((LFromDate<dbo.GetServerDate())
     or((LFromDate=dbo.GetServerDate())
     and(LFromTime<dbo.GetServerTime())))
     and((LToDate>dbo.GetServerDate())
     or((LToDate=dbo.GetServerDate())
     and(LToTime>dbo.GetServerTime())))

  if isnull(@lcount,0)<>0 
  begin
	set @BackStatus=3
    set @BackStr='ايستگاه قرمز ميباشد'
  end

  set @dateNow=convert(char(8),CONVERT(time,GETDATE())) 
  select top 1 @rowCnt=Conttime from moshtarek left outer join contacts on(MoshCode=MoshId) where MoshTel=@tel
  and ContDate=dbo.FN_MiladiToShamsi(GETDATE()) 
  order by contid desc 

   --if (isnull(@rowCnt,'') )<>''
   --begin           
	  --set @fromMin=(cast( substring(@rowCnt,4,2) as int)+cast( substring(@rowCnt,1,2) as int)*60)
   --   set @ToMin=(cast( substring(@dateNow,4,2) as int)+cast( substring(@dateNow,1,2) as int)*60)
   --   if (abs( @ToMin-@fromMin)) <15 
   --   begin   
      
   --    set @BackStatus=3
	  -- set @BackStr='مشترك كمتر از 15 دقيقه قبل تماس گرفته است آيا مجددا ارسال شود'
       
   --   end
   --end
  
 
  select @lockCount=count(MLId) from MoshLock where (MoshTel=@tel or MoshTel=@mobile) and isnull(IsArc,0)=0

  if ISNULL(@lockCount,0)=0 
  begin

    if @BackStatus=0 
    begin
		--comment for panel web
	  select  top 1  @Eshcode =MoshId,@Moshname =MoshName  , @addr=MoshAddr
	  from Moshtarek where MoshTel=@tel order by  MoshId desc
	  if isnull(@Eshcode,0)=0
	  begin
		set @Moshname=@custName 
		  --set @addr=@adresMosh 
		  --set @zang=@zang 
	  end
	  UPDATE  Moshtarek SET isarc=1 where MoshTel=@tel and isarc=0        
			
	  declare @eshterak int
	  select top 1 @eshterak=EshId from  Eshterakat left outer join EshTels on(EshCode=EshId) where EshId IS NOT NULL 
	  and ((MainMob=@tel)or(EshTel=@tel))
      set @eshterak=isnull(@eshterak,0)



	  insert into Moshtarek(MoshTel,MoshName,MoshZone,MoshAddr,MoshZang,sharhSabet,LastSt,IsArc,UserId,UserDate,cartype,NotPhInSms,lat,lng,findStGeocoding,findStAI)
	  values(@tel
			--,@Moshname
			,@custName
			,@mobile
			,@custAddr
			,''--@zang
			,@permanentDesc
			,@ostCode
			,0
			,@opCode
			,dbo.FN_MiladiToShamsi(GETDATE()) 
			,0
			,0
			,@oLat
			,@oLng
			,@geocodingStCode
			,@findStByAI

	  )
	  select @Ins=max(MoshID) from Moshtarek where Moshtel=@tel 
	  and IsArc=0 

	  if (isnull(@Ins,0)<>0) 
      begin
	  
	  declare @calcDistance int = 0

	  select @calcDistance = dbo.Distance(ost.Lat,ost.Long,dst.Lat,dst.Long) from  (select  @ostCode as ostCode,@dst1Code as dst1Code) as t1
	  left outer join Stations ost on ost.StId = ostCode
	  left outer join Stations dst on dst.StId = dst1Code


	  begin transaction

		  declare @isShort tinyint = 0
		  declare @isMedium tinyint = 0
		  declare @isLong tinyint = 0
		  declare @internalDistance int = 0
	  
		  select @internalDistance = internalDistance from  Savabet 
		  set @isLong = case when @internalDistance > 2 * @calcDistance then 1 else 0 end
		  if (@isLong = 0)
			set @isMedium = case when @internalDistance > @calcDistance then 1 else 0 end
		  if (@isMedium = 0 and @isLong = 0)
			set @isShort = case when @internalDistance > 2*@calcDistance then 1 else 0 end

		  declare @normalizedTel varchar(11) = dbo.Node_NormalizePhone(@tel)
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
			  avgDistance = (isnull(avgDistance,0)*isnull(totalTripCount,0) + @calcDistance)/(totalTripCount+1)	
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
				@calcDistance
			  )
		  end

	  commit transaction




	  declare @callDate char(10)
	  declare @callTime char(8)
	  declare @callEndTime datetime2(7)

	  select @callEndTime = dbo.Node_TimestampUTC2DateTime(endTime) from tblCallResult 
	  where voiceId = @voipId
	  order by startTime desc

	  set  @callDate = dbo.Node_2ShamsiDate(@callEndTime) 
	  set @callTime = dbo.Node_2Time(@callEndTime)  
	
	  DECLARE @InsertedIDs TABLE (ID INT);

	  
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
			  agentType
			  ,gender
			  ,accessibilityStr
			  ,calcDistance
			  ,callDate
			  ,callTime
		  )
		  OUTPUT INSERTED.contid INTO @InsertedIDs
		  SELECT  dbo.FN_MiladiToShamsi(GETDATE()) 
				  ,convert(char(8),CONVERT(time,GETDATE())) 
				  ,@Ins
				  ,@ostCode
				  ,0
				  ,@opCode
				  ,@tripType
				  ,@CarType
				  ,10
				  ,''
				  ,concat(@desc,' ',(case when @tripCount>1 then concat(@tripCount,' ', 'سفر همزمان' )else '' end))
				  ,''
				  ,@ostCode
				  ,''
				  ,@eshterak
				  ,@dst1Addr
				   ,@discountPercent
			--	  ,@PerDiscountEnd
				  ,''
			 
				  ,null  
				  ,null 
				  ,null 
				  ,null 
				  ,null 
				  ,null 
			  
				 ,@Price*10
				 ,dbo.GetPercentInt()
				 ,@stopTime
				 ,''
				 ,@dst1Code
     			 ,@dst2Code
			  
				 ,@discountMaxPrice
				 ,@voipId
				 ,@extraFare 
				 ,@backToOrigin 
				 ,@extraPassenger
				 ,@extraLoad 
				 ,@mapDistance1 
				 ,@mapDistance2 
				 ,@extraKm 
				 ,1
				 ,@discountCode
				 ,1
				 ,3
				 ,@gender
				 ,@accessibilitiesStr
				 ,@calcDistance
				 ,@callDate
				 ,@callTime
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
			exec OperatorSetCreditDEbitService @opCode,@opCode,1,@RowCount,0,0,'',1
		  end

		  delete from tripDriverTemp where taxiCode = @taxicode

		  if isnull(@taxiCode,'')=''
		  begin
			 -- حلقه بر روی تمام IDهای وارد شده
			 DECLARE @CurrentID INT;
			 
			 DECLARE ID_Cursor CURSOR FOR 
			 SELECT ID FROM @InsertedIDs;
			 
			 OPEN ID_Cursor;
			 FETCH NEXT FROM ID_Cursor INTO @CurrentID;
			 
			 WHILE @@FETCH_STATUS = 0
			 BEGIN
				 exec selectFirstTaxi @CurrentID,@ostCode,0
				 exec dbo.Node_Api_Core_TripAlarm_Insert 
				 	@tripCode = @CurrentID,
				 	@stCode = @ostCode,
				 	@tripType = @carType ,
				 	@eshCode = @eshterak
				 insert into tblAccessibilityTrip (tripCode,accessibilityCode) select @CurrentID,[value] from STRING_SPLIT(@accessibilities,',') where isnull(@accessibilities,'')<>''
			     FETCH NEXT FROM ID_Cursor INTO @CurrentID;
			 END;
			 
			 CLOSE ID_Cursor;
			 DEALLOCATE ID_Cursor;

		  end
		  else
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
			where ContId=@RowCount



			update StRegister set StrOutDate=dbo.GetServerDate()
				  ,StrOutTime=dbo.GetServerTime()
				  ,ExitType=0
			where TaxiCode=@taxiCode and   StrOutDate is null
 
			update StRegisterTemp set StrOutDate=dbo.GetServerDate()
				  ,StrOutTime=dbo.GetServerTime()
				  ,ExitType=0
			where TaxiCode=@taxiCode and   StrOutDate is null
 
			exec setCommission @taxiCode,@RowCount

			insert into AndroidMes(CarCode,Mobile,SendRecType,Message,SaveDate,SaveTime,IMEI,Taxicode)
			values(@taxiCode
				  ,@mobgps
				  ,3
				  ,'8^'+' يک سرويس براي شما ارسال گرديد لطفا جهت مشاهده به بخش مديريت سفر مراجعه نمائيد '
				  , dbo.GetServerDate()
				  ,dbo.GetServerTime()
				  ,@imei
				  ,@taxiCode
			)

			declare @msg varchar(max) = dbo.Node_GetPushMessage(@RowCount,
					0,
					@taxiCode,
					0,
					'D')
			exec dbo.Node_Api_Core_Driver_Message_Send @taxiCode ,@msg ,120
		  end
	 
		  set @BackStatus=1
		  set @BackStr='ارسال با موفقيت انجام شد'

      end
	  else
	  begin
	    set @BackStatus=3
        set @BackStr='خطا در ثبت اشتراک'
	  end
	end -- backstatus=0
  end   -- lockcount<>0

  declare @token1 varchar(50)
  declare @token2 varchar(50)
  declare @token3 varchar(50)
  declare @token20 varchar(50)
  declare @template varchar(50)
  declare @receptor varchar(50)

  declare @smsType int
  declare @smsText vARCHAR(300)=''
  declare @smsExtra vARCHAR(300)
  declare @surveyLink vARCHAR(300)

  declare @smsPrice varchar(500) = '' 
  declare @defPrice numeric(18,0)=0
	
  select @smsType=SmsCustService,@smsExtra=smsCustExtra,@surveyLink=surveyLink from Savabet

  if isnull(@smsType,0)<>0 and(@BackStatus=1)
  begin
	select @receptor = MoshZone
	   ,@token1 = Tname
	   ,@token2 = P3+ph+P2
	   ,@token3=MobCar
	   ,@token20 =encryptId ,
	   @defPrice=FLOOR(isnull(mabdef,0)/10)
		from Contacts left outer join Moshtarek on(moshid=moshcode)
		left outer join Khodro on(id=KhodroCode)
		left outer join CarType on (CarType.TCode=Khodro.CType)
	where ContId=@RowCount 

	if (@defPrice<>0)
	begin
	  set @smsPrice=' '+'كرايه'+' '+cast(@defPrice as varchar(15))+' '+'تومان'
	end  


	if (@smsType=1)
	begin
		set  @smsText =  + @token1 + ' ' + @token2 + 'به شماره ' + @token3 + ' ' + 'اعزام شد'+@smsPrice;
	end
	else
	if (@smsType=2)
	begin
		set  @template ='carinfo';
	end
	else
	if (@smsType=3)
	begin
		set @smsText=@smsExtra
		select @smsText =replace(@smsText,'[plak]', @token2);
		select @smsText =replace(@smsText,'[cartype]', @token1);
		select @smsText =replace(@smsText,'[taxicode]', @taxiCode);
        set @smsText=@surveyLink+@token20
	end
	else
	if (@smsType=4)
	begin
		set  @template ='carinfo2';
	end

  end   
  select  @BackStatus [status] ,isnull(@RowCount,0) tripCode,isnull(@BackStr,'') msg
  ,@template as template 
  ,@token1 as token1
  ,@token2 as token2 
  ,@token3 as token3 
  ,@token20 as token20 
  ,@smsText as smsMsg
  ,@receptor as receptor
  ,@taxiCode as taxiCode
END