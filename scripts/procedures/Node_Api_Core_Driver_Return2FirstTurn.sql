Create proc [dbo].[Node_Api_Core_Driver_Return2FirstTurn](
@driverCode int,
@tripCode int,
@reasonTurn int,
@opCode int)
As
begin
	declare @IdPriority varchar(10)=''
	declare @saveDatePriority varchar(10)=''
	declare @saveTimePriority varchar(10)=''
	declare @saveRegTimePriority datetime2(7) = null
	declare @stRegStation int=0
	declare @firstDate varchar(10)=''
	declare @firstTime varchar(8)=''
	declare @regTime datetime2(7) = null
	declare @firstTimeInt int=0
	declare @stRegid int=0
	declare @stRegTripCode int=0
	declare @nightStaionIsActive int=0
	declare @enableNightStation int=0
	declare @curTime varchar(8)
	declare @nightStStartTime varchar(8)
	declare @nightStEndTime varchar(8)
	declare @tripStation int
	declare @nightStCode int
	declare @nightStCode2 int	

	declare @targetStCode int
	declare @calcDistance int
	declare @internalDistance int

	
	select @internalDistance = internalDistance from Savabet

	--اگر کد سفر داشته باشد کد ایتسگاه سفر بدست میاد
	if isnull(@tripCode,0)<>0 
	begin
	  select @tripStation=StCode ,@calcDistance = calcDistance
	  from Contacts where ContId=@tripCode
    end
	
	--ثبت ایستگاه راننده بابت سفر بدست اورده میشود
	select top 1 @stRegid=StRId,@stRegStation=StationCode from StRegister
	where tripCode = @tripCode  order by StRId desc
		
	--درصورتی که خروج ایستگاه بابت سفر لغو شده باشد
	if (isnull(@stRegid,0)>0) 
	begin
		set @targetStCode = @stRegStation

		--بررسی متفاوت بودن ایستگاه سفر با ثبتی و ایستگاه شب
		if(@stRegStation<>@tripStation)
		begin	
			--در صورت یکی نبودن ایستگاه های ثبتی و سفر راننده به ایستگاه سفر بازمیگردد
			set @targetStCode = @tripStation

		
			--بررسی فعال بودن ایستگاه شب
			select top 1 @enableNightStation= isnull(enableNightStation,0)
			,@nightStStartTime=isnull(nightStStartTime,'00:00:00')
			,@nightStEndTime=isnull(nightStEndTime,'00:00:00')
			 from savabet

			 --در صورت فعال بودن ایستگاه شب به جای ایستگاه سفر به ایستگاه شب سفر برمیگردد
			if (@enableNightStation=1)
			begin
				set @curTime=dbo.GetServerTime()
				if ( (@curTime>@nightStStartTime) and(@curTime<@nightStEndTime) )
				begin
					set @nightStaionIsActive=1
					
					select 
					@nightStCode=isnull(nightStCode,0),
					@nightStCode2=isnull(nightStCode2,0) 
					from Stations 
					where StId=@tripStation

					if isnull(@nightStCode,0)<>0 
					begin
						set @targetStCode=@nightStCode
					end
					else if isnull(@nightStCode2,0)<>0 
					begin
						set @targetStCode=@nightStCode2
					end
				end
			end
		
		end

		select top 1 @IdPriority=StRId,@saveDatePriority=StrIndate,@saveTimePriority=StrInTime,@saveRegTimePriority  = regTime from StRegister
		where StationCode = @targetStCode and StrOutDate is null order by regTime 
		

		--بررسی وجود رکورد ثبت ایستگاه در صورت عدم وجود راننده ساعت کنونی سرور ثبت میشود
		if isnull(@IdPriority,0)<>0 
		begin
			if (@saveTimePriority='00:00:00') 
			begin
				set @firstDate = dbo.DateBeforeNext(-1,@saveDatePriority)
				set @firstTime = '23:59:59'
			end
			else
			begin
				set @firstDate = @saveDatePriority
				set @firstTimeInt = dbo.TimeToSecond(@saveTimePriority)-1
				set @firstTime = dbo.SecondToTime(@firstTimeInt) 
			end  
			set @regTime = dateadd(second,-1,@saveRegTimePriority)

		end
		else
		begin
			set @firstDate=dbo.GetServerDate()
			set @firstTime=dbo.getservertime() 
			set @regTime = getDate()
		end

		declare @isAccessibilityTags int = 0
		select @isAccessibilityTags = count(*) from ContactsTemp where contId = @stRegTripCode and isnull(accessibilityStr,'') <> ''
		--در صورت داشتن تگ خاص راننده به اولویت خودش باز میگردد
		--در صورت سرویس داخلی باشد
		--if(@isAccessibilityTags>0 )
		--begin
			select  
			@firstDate = StrIndate,
			@firstTime = StrInTime,
			@targetStCode = StationCode,
			@regTime = regTime
			from StRegister where StRId=isnull(@stRegid,0) 
		--end

		update StRegister set StrOutTime = dbo.Node_2Time(getDate()),StrOutDate =  dbo.Node_2ShamsiDate(getDate()),ExitType = 0 where taxiCode = @driverCode and StrOutDate is null

		INSERT INTO StRegister(TaxiCode,StationCode,StrIndate,StrInTime,companyCode,lineCode,smartCode,carCode,reasonTurn,opChangeTurn,regTime)
		select  @driverCode,@targetStCode,@firstDate,@firstTime,companyCode,lineCode,smartCode,carCode,@reasonTurn,@opCode,@regTime
		from StRegister where StRId=isnull(@stRegid,0)
	end

end