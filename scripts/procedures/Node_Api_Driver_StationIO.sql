Create proc [dbo].[Node_Api_Driver_StationIO]
 @driverCode int = 0
 ,@smartCode int = 0
 ,@carCode int = 0
 ,@StCode int = 0
 ,@status int 
 ,@companyCode int=1
AS
BEGIN
	declare @lineCode int
    declare @curServerTime char(8)
	declare @activeTimeEnable tinyint
	declare @activeTimeStart char(8)
	declare @activeTimeEnd char(8)
	declare @activeTimeStart2 char(8)
	declare @activeTimeEnd2 char(8)
	set @lineCode =dbo.GetLineFromDriverCode(@driverCode)

	if(isnull(@status,1)=1) and(isnull(@lineCode,0)<>0)
	begin
		
		declare @lat float = 0 
		declare @lng float = 0

		select @lat = lat , @lng = lon from Lastlatlon where taxicod = @driverCode
			

		if(isnull(@stCode,0)=0)
			select @stCode=dbo.Node_FindSt(@lat,@lng,0,@companyCode)


		declare @contid int
		declare @backStatus int = 1 
		declare @message varchar(500) = concat('با موفقیت ثبت ایستگاه ',@stCode,' شدید')

		declare @timeBackToPriority int    
		declare @onlyRegisterStInAround int = 0    
		declare @StRegisterManual int = 0
		select top 1 @timeBackToPriority=isnull(timeBackToPriority,3),@onlyRegisterStInAround = isnull(onlyRegisterStInAround,0),@StRegisterManual = isnull(manualStRegister,0) from Savabet

		select top 1 @activeTimeEnable=isnull(activeTimeEnable,0)
		,@activeTimeStart=isnull(activeTimeStart,'00:00:00'),@activeTimeEnd=isnull(activeTimeEnd,'00:00:00') 
		,@activeTimeStart2=isnull(activeTimeStart2,'00:00:00'),@activeTimeEnd2=isnull(activeTimeEnd2,'00:00:00') 
		from Stations where StId=@StCode

		if (@activeTimeEnable=1) 
        begin
		  
		  declare @isvalidtime int=0
		  set @curServerTime=dbo.GetServerTime()
		  if (
		  (@curServerTime>@activeTimeStart) and(@curServerTime<@activeTimeEnd)
		  or 
		  (@curServerTime>@activeTimeStart2) and(@curServerTime<@activeTimeEnd2)
		  )
   		  begin
		    set @isvalidtime=1
		  end
          if @isvalidtime=0
   		  begin
			set @BackStatus=-1 
			set @message = 'همکار گرامی دراین ساعت ایستگاه شبانه فعال است و فقط می توانید در ایستگاه های شبانه ثبت نمائید'
--			set @message = 'شروع'+@activeTimeStart2+' - '+'پایان'+@activeTimeEnd2+' - '+'جاری'+@curServerTime
		  end

		end

		--exec EB_StRegister_Cancel @driverCode,1
		declare @dfd tinyint = 0
		select @dfd=isnull(displayForDriver,1) from stations where stid=@StCode
 
		if( dbo.Node_isDriverOnline(@driverCode)=0)
		begin
			set @BackStatus=-1   
			set @message = 'لطفا ابتدا دکمه شروع فعالیت را بزنید'
		end

		
		
		if @BackStatus=1 
		begin

			declare @tripCode22 int 
			declare @duration22 int 
			declare @tripSaveTime22 datetime2(7) 

			select top 1 @tripCode22 = contid,@duration22 = tblTripPath.duration,@tripSaveTime22 = dbo.Node_2DateTime(contDate,contTime) from ContactsTemp
			left outer join tblTripPath on tripCode =contid
			where taxiCode = @driverCode
			and tblTripPath.duration > 0
			and status= 1 
			order by id desc
			
			select top 1  @duration22 = (dbo.DistanceFast(t2.lat,t2.lng,t3.lat,t3.long) *1.5*  0.055) + @duration22*0.55  from  tblTripAddresses t1
			left outer join tblCustAddresses t2 on t1.custAddressCode = t2.caId and isnull(t2.isArchive,0) = 0
			left outer join stations t3 on t3.StId = @StCode
			where tripCode = @tripCode22
			and t2.lat > 0
			and isnull(t1.isArchive,0) = 0
			order by orderRow desc

			if(@stCode =102 or @stCode = 13 or @stCode= 115)
			begin
				set @duration22 = @duration22 - (10*60)
				if(@duration22 < 0) 
				begin
					set @duration22 = 5*60
				end
			end

			declare @punish int
			SELECT @punish = SUM([value]) from (
			select TOP 2 (distance -((duration-stoptime)*12)) AS [value],distance  from  travelRoute
				where 
				duration > 200
				and taxiCode = @driverCode
				order by serviceId desc
			) as a
			where distance < 50

			declare @moreMsg varchar(500) = ''
			--if(@punish<-5000)
			--begin
			--	set @duration22 = @duration22 + (20*60)
			--	set @moreMsg = 'همکار گرامی به دلیل عدم ارسال موقعیت مکانی صحیح ،امکان ثبت ایستگاه شما به مدت 20 دقیقه افزایش یافت و '
			--end

			if(@duration22<10*60) 
			begin
				set @duration22 = @duration22 - (3*60)
			end
			select @tripSaveTime22 = dateAdd(second,@duration22,@tripSaveTime22)
			
			if (@tripSaveTime22 > getDate())
			begin
				declare @dateDiff22 int = datediff(minute,getDate(),@tripSaveTime22)
				set @message = concat(@moreMsg ,'طبق محاسبه سیستم شما تا ثبت در ایستگاه ',@stCode,' مدت ', @dateDiff22+1 ,' دقیقه فاصله زمانی دارید لذا امکان ثبت در این زمان وجود ندارد')
				set @BackStatus=-1   
			end
		end

		--if @BackStatus = 1
		--begin
	
			--select
			--	@message = 'همکار گرامی، بر اساس اطلاعات دریافتی از دستگاه شما و بررسی موقعیت دکل مخابراتی متصل، موقعیت مکانی اعلام‌شده با محل ثبت درخواست مطابقت ندارد. لطفاً پس از خاموش و مجدد روشن نمودن گوشی مجدد ثبت ایستگاه نمایید.',
			--	@BackStatus = -1   
			--from  Lastlatlon t1
			--left outer join tblCellTower t2 on t1.MNC = t2.MNC
			--and t1.TAC = t2.TAC
			--and t1.CellId = t2.CellId
			--and t2.cellId > 0
			--where taxicod = @driverCode 
			--and dbo.DistanceFast(Avglat,AvgLng,lat,lon) > 3500
		--	and accuracy < 500

			--if((select top 1 count(*) from lastLatlon where taxiCod = @driverCode  and cellId > 0 )=0)
			--begin
			--	set	@message = 'همکار گرامی، بر اساس اطلاعات دریافتی از دستگاه شما و بررسی موقعیت دکل مخابراتی متصل، موقعیت مکانی اعلام‌شده با محل ثبت درخواست مطابقت ندارد. لطفاً پس از خاموش و مجدد روشن نمودن گوشی مجدد ثبت ایستگاه نمایید.'
			--	set	@BackStatus = -1  
			--end



		--end

		if @BackStatus=1 
		begin

			declare @allowStRegAfter datetime2(0) = getDate();
			select @allowStRegAfter = allowStRegAfter from tblActiveDriver where driverCode = @driverCode
			set @allowStRegAfter = ISNULL(@allowStRegAfter, getDate())
			declare @lastTripStatusCancel int 
			select top 1 @lastTripStatusCancel = case when status = 6 then 1 else 0 end from  Contacts where taxiCode = @driverCode order by  contid desc

			if (ISNULL(@allowStRegAfter, getDate()) > cast( getDate() as datetime2(0)) and @lastTripStatusCancel = 0)
			begin
				declare @dateDiff int
				set @dateDiff = datediff(minute,getDate(),@allowStRegAfter)
				set @BackStatus=-1    -- khadamat mamno
				set @message = concat('شما به دلیل داشتن سفر فعال تا ', @dateDiff+1 ,' دقیقه دیگر امکان ثبت ایستگاه ندارید')
			end
		end;


		if @BackStatus=1 
		begin
			select @contid=TLId from LockTaxi where TLCode=@driverCode 
			and TLArc=0 and LType=1
			and((TLFromDate<dbo.FN_MiladiToShamsi(GETDATE()) )
			or((TLFromDate=dbo.FN_MiladiToShamsi(GETDATE()) )
			and(TLFromTime<convert(char(8),CONVERT(time,GETDATE())) )))
			and((TLToDate>dbo.FN_MiladiToShamsi(GETDATE()) )
			or((TLToDate=dbo.FN_MiladiToShamsi(GETDATE()) )
			and(TLToTime>convert(char(8),CONVERT(time,GETDATE())) )))
			if ISNULL(@contid,0)<>0 
			begin
				set @BackStatus=-1    -- khadamat mamno
				set @message = 'کد شما از طرف مرکز قفل میباشد'
			end
		end;

		if @BackStatus=1 
		begin
		   declare @lockDesc varchar(100)
			select @contid=lockId,@lockDesc=lockDesc from tblLockTaxiStation where driverCode=@driverCode 
			and stationCode=@StCode
			and isArc=0 and lockType>=1
			and((startDate<dbo.FN_MiladiToShamsi(GETDATE()) )
			or((startDate=dbo.FN_MiladiToShamsi(GETDATE()) )
			and(startTme<convert(char(8),CONVERT(time,GETDATE())) )))
			and((endDate>dbo.FN_MiladiToShamsi(GETDATE()) )
			or((endDate=dbo.FN_MiladiToShamsi(GETDATE()) )
			and(endTime>convert(char(8),CONVERT(time,GETDATE())) )))
			if ISNULL(@contid,0)<>0 
			begin
				set @BackStatus=-1    -- khadamat mamno
				set @message = 'شما مجوز  ثبت  در این ایستگاه را ندارید '
				if isnull(@lockDesc,'')<>''
				  set @message=@lockDesc
			end
		end;


		if(@BackStatus=1)
		begin

			declare @isInSt int = 0

			select @isInSt = dbo.Node_FindSt(@lat,@lng,0,@companyCode)

			if(@onlyRegisterStInAround=1 or @lat = 0)
			begin
				declare @isTrue int = dbo.[Node_isLocationInSt](@stCode,@lat,@lng,10)
				if(@isTrue<>1)
				begin
					set @BackStatus= -1    -- khadamat mamno
					set @message = 'ایستگاه انتخاب شده در محدوده شما نیست'
				end
			end

		end
 
		if @BackStatus=1 
		begin
		  select @contid=StRId from StRegisterTemp 
		  where StrOutDate is null and  TaxiCode=@driverCode and StationCode=@stCode  
		 -- and lineCode=@lineCode
		  if (ISNULL(@contid,0)<>0 )
			begin
		    set @BackStatus=-1    -- sabt dra istgah
			  set @message = 'شما قبلا در همین ایستگاه ثبت شده اید'
			end
		end;

		if @BackStatus=1 
		begin 
				if  dbo.GetDriverCreditPrice(@driverCode,@carcode)*-10<=dbo.GetLimitServiceChargePrice() and dbo.GetLimitServiceCharge()=1
				begin
					set @BackStatus=-1    -- sabt dra istgah
					set @message = 'شما مانده حساب دارید'
				end
		end;

		if @BackStatus=1 
		begin
			--update StRegister set Rezerved=0,StrOutDate=dbo.FN_MiladiToShamsi(GETDATE())
			--,StrOutTime=convert(char(8),CONVERT(time,GETDATE()))
			--,ExitType=1
			--where StrOutDate is null  and TaxiCode=@driverCode  --and lineCode=@lineCode
			
			--update StRegisterTemp set Rezerved=0,StrOutDate=dbo.FN_MiladiToShamsi(GETDATE())
			--,StrOutTime=convert(char(8),CONVERT(time,GETDATE()))
			--,ExitType=1
			--where StrOutDate is null  and TaxiCode=@driverCode  --and lineCode=@lineCode

			  select @contid=StRId from StRegisterTemp 
			  where StrOutDate is null  and TaxiCode=@driverCode and StationCode<>@stCode and StationCode > 0
			  if ISNULL(@contid,0)<>0 
				begin
			    set @BackStatus=-2    -- sabt dra istgah
				  set @message = 'شما در ایستگاه دیگری ثبت هستید لطفا ابتدا از ایستگاه ثبت شده خارج شوید'
				end
		end


		if @BackStatus=1 
		begin
		  declare @MaxRegisterValid int

		  select @MaxRegisterValid=MaxRegister from Stations where StId=@StCode  
		  if (@MaxRegisterValid>=0)
			begin 
			  declare @StRegCount int
			  select @StRegCount=count(StRId) from StRegisterTemp where StrOutDate is null and  StationCode=@stCode  

			  if (ISNULL(@MaxRegisterValid,0)<= ISNULL(@StRegCount,0)) 
			  begin
				set @BackStatus=-1   --zarfiat takmil
				set @message = 'متاسفانه ظرفیت این ایستگاه تکمیل است'
			  end
		  end 
		end

			

		--if @BackStatus=1 
		--begin
			
		--	select * from Savabet 

		--  select @contid=contid from contacts
		--  where status=1 
		--  and taxicode=@driverCode
		--  and hoshCode = dbo.Node_DriverCode2SmartCode(@driverCode)
		--  and isnull(Finished,0)=0
		--  and contdate>'1395/08/25'
		--  if (ISNULL(@contid,0)<>0) 
		--	begin
		--      set @BackStatus=-1    -- bedon mablagh darad
		--	  set @message = 'شما سرویس پایان نیافته دارید لطفا با مراجعه با بخش مدیریت سفر پایان سفر خود را اعلام نمایید'
		--	end
		--end



		if @BackStatus=1 
		begin
		  declare @tripDuration int 
		  declare @tripGeoDuration int 
		  declare @tripCount int 


		  select @tripCount = count(*) from ContactsTemp
		  --@contid=contid,@tripGeoDuration = totalDuration,@tripDuration = dbo.DiffMin(sendTime,dbo.Node_2Time(getDate())) from ContactsTemp
		  where status=1 
		  and taxicode=@driverCode
		  and hoshCode = dbo.Node_DriverCode2SmartCode(@driverCode)
		  and isnull(Finished,0)=0
		  and contdate>'1395/08/25'

		  if (ISNULL(@contid,0)<>0 and @tripCount > 1) 
			begin
		      set @BackStatus=-1    -- bedon mablagh darad
			  set @message = 'شما سرویس پایان نیافته دارید لطفا با مراجعه با بخش مدیریت سفر پایان سفر خود را اعلام نمایید'

--			  set @message = concat('شما به دلیل داشتن سفر فعال تا ', (@tripGeoDuration/60)  - @tripDuration- 8 ,' دقیقه دیگر امکان ثبت ایستگاه ندارید')
			end
		end



		
		if @BackStatus=1 
		begin
			if(@stCode = 0 )
			begin
				set @BackStatus=-1    -- bedon mablagh darad
				set @message = 'عدم تشخیص ایستگاه مناسب لطفا جهت ثبت ایستگاه از لیست ایستگاه ها ثبت نمایید'
			end
		end
	
		if @BackStatus=1 
		begin
				declare @lastserviceTime char(8)
				declare @LastServiceMin int
				declare @difminst int
				declare @laststtaxi int
				declare @lastexittimeDif int
				declare @laststregtime char(10)
				declare @exitType int = 0
				declare @laststregDate char(10)
				declare @lastRegTime datetime2(7)
				set @laststtaxi=0
				set @lastexittimeDif=100

				select top 1 @lastserviceTime=sendtime 
				from contactstemp 
				where contdate=dbo.FN_MiladiToShamsi(GETDATE())
					and status=1
					and taxicode=@driverCode  
				order by contid desc 
			  

				set @lastserviceTime=isnull(@lastserviceTime,'00:00:00')  
				set @difminst=dbo.DiffMin(@lastserviceTime,convert(char(8),CONVERT(time,GETDATE())))
				declare @reasonTurn int
				declare @tripCode int
				declare @isCancel int = 0
			
				if @difminst>10
				begin
					select top 1 
						@laststtaxi=StationCode,
						@lastexittimeDif=dbo.DiffMin(StrOutTime,convert(char(8),CONVERT(time,GETDATE()))),
						@laststregtime=strintime,
						@laststregDate=strindate,
						@exitType = ExitType,
						@reasonTurn=reasonTurn,
						@tripCode = tripCode,
						@lastRegTime = regTime
					from stregister
					where StrOutDate=dbo.FN_MiladiToShamsi(GETDATE()) and TaxiCode =@driverCode and stationCode = @StCode
					order by StRId desc
--					order by strindate desc,strintime desc,StRId desc
				end

				select @isCancel = case when status = 6 then 1 else 0 end from ContactsTemp where contid = @tripCode 

				declare @activeTrip int
				set  @activeTrip = dbo.Node_isDriverInTrip(@driverCode)
				if (isnull(@lastexittimeDif,100)<@timeBackToPriority and (@exitType = 3 or @isCancel = 1 or @exitType = 5) and @activeTrip = 0)
				begin 
					insert into StRegister(TaxiCode,StationCode,StrIndate,StrInTime,companycode,lineCode,carCode,smartCode,reasonTurn,reqTime,regTime)
					values(@driverCode,@stCode,@laststregDate,@laststregtime,@companyCode,@lineCode,@carCode,@smartCode,2,dbo.GetServerTime(),@lastRegTime)
				end
				else
				begin
					declare @timeStr char(8)
					declare @dateStr char(10)
					declare @timeNow datetime2(7) = getDate()
					select 
					@dateStr = dbo.Node_2ShamsiDate(@timeNow),
					@timeStr = dbo.Node_2Time(@timeNow)
		
					insert into StRegister(TaxiCode,StationCode,StrIndate,StrInTime,companycode,lineCode,carCode,smartCode,reasonTurn,reqTime,regTime)
					values(@driverCode,@stCode,@dateStr,@timeStr,@companyCode,@lineCode,@carCode,@smartCode,1,dbo.getServerTime(),@timeNow)
				end
	

				INSERT INTO [dbo].[tblPush]
					([receiver]
					,[msgText]
					,[sendTime]
					,[deliverTime]
					,[ttl]
					,[chanel]
					,[seenTime])
				select @driverCode,dbo.Node_GetPushMessage(contId,@smartCode,@driverCode,@carCode,'1'),getDate(),null,60,'driver',null
				from  ContactsTemp 
				where 
				[status] = 0 
				and stCode = @stCode 
				and FreeService = 1
				and dbo.Node_DriverHaveTripAccessibility(ContId,@driverCode) = 1
				
				and (isnull(gender,-1)=-1 or dbo.[Node_FindGenderBySmartCode](@smartCode)=gender)

		end

	end
	else
	begin
	
		update StRegister set Rezerved=0,StrOutDate=dbo.FN_MiladiToShamsi(GETDATE())
		,StrOutTime=convert(char(8),CONVERT(time,GETDATE()))
		,ExitType=1
		where StrOutDate is null  and TaxiCode=@driverCode
		
		update StRegisterTemp set Rezerved=0,StrOutDate=dbo.FN_MiladiToShamsi(GETDATE())
		,StrOutTime=convert(char(8),CONVERT(time,GETDATE()))
		,ExitType=1
		where StrOutDate is null  and TaxiCode=@driverCode
		set @backStatus = 0  
		set @message = 'با موفقیت خارج شدید'

	end
	
	select @backStatus as [status],@message as [msg]  ,@message as [message]  

END
