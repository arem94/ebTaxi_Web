Create proc [dbo].[Node_Api_Driver_Sync]
 @driverCode int =0
,@carCode int 
,@smartCode int = 0
,@lat numeric(9,6) =0
,@lng numeric(9,6) =0
,@speed numeric(18,2)
,@bearing float=0
,@isMock tinyint = 0
,@accuracy float = 0
,@companyCode int=1
,@fakeLat numeric(9,6) = 0
,@fakeLng numeric(9,6) = 0
,@fakeActive tinyint = 0
,@cellID BigInt = null
,@MCC Varchar(100) = null
,@MNC Varchar(100)  = null
,@TAC int = null
,@h3r9Id varchar(100) = null
AS
BEGIN

	declare @_latOrginal numeric(18,6) = @lat
	declare @_lngOrginal numeric(18,6) = @lng

	declare @_latFake numeric(18,6) = @fakeLat
	declare @_lngFake numeric(18,6) = @fakeLng

	if(@fakeActive = 0)
	begin
		set @_latFake = null
		set @_lngFake = null
	end

	declare @latF float
	declare @lngF float
	declare @tripCode int = 0
	
	select top 1 @tripCode = contId from ContactsTemp
	where TaxiCode = @driverCode
	and status = 1
	and isnull(Finished,0)=0

	--موقعیت راننده در هر صورتی که باشد در جدول 
	--latlng
	--ذخیره میشود
	INSERT INTO EbLatLon.dbo.latlon
		([taxicod]
		,[lat]
		,[lon]
		,[r_date]
		,[r_time]
		,[Speed]
		,[tripCode]
		,[bearing]
		,cellID
		,MCC
		,MNC
		,TAC
		,h3r9Id)
	VALUES
		(@driverCode
		,concat(@lat,'')
		,concat(@lng,'')
		,dbo.FN_MiladiToShamsi(GETDATE())
		,convert(char(8),CONVERT(time,GETDATE()))
		,floor(@speed*3.6)
		,isnull(@tripCode,0)
		,@bearing
		,@cellID
		,@MCC
		,@MNC
		,@TAC
		,@h3r9Id)
	
	
	IF EXISTS (
    SELECT 1
    FROM tblCellTower
    WHERE MCC = @MCC
      AND MNC = @MNC
      AND TAC = @TAC
      AND CellId = @CellId
	)

	BEGIN
		update tblCellTower set 
		AvgLat = ((AvgLat*SampleCount) + @lat)/(SampleCount+1.0) ,
		AvgLng = ((AvgLng*SampleCount) + @lng)/(SampleCount+1.0) ,
		Radius = ((isnull(Radius,0)*SampleCount) + dbo.DistanceFast(AvgLat, AvgLng, @lat, @lng))/(SampleCount+1.0) ,
		SampleCount = SampleCount + 1
		where
			isnull(@accuracy ,0) < 40
			and floor(@speed*3.6) < 120
			AND (
				SampleCount < 10
				OR dbo.DistanceFast(AvgLat, AvgLng, @lat, @lng) < 4000
			)	
			and MCC = @MCC
			and MNC = @MNC
			and TAC = @TAC
			and CellId = @cellID
	END
	ELSE
	BEGIN
		if(@MNC>0)
			INSERT INTO tblCellTower
			(
				MCC,
				MNC,
				TAC,
				CellId,
				AvgLat,
				AvgLng,
				SampleCount
			)
			VALUES
			(
				@MCC,
				@MNC,
				@TAC,
				@CellId,
				@lat,
				@lng,
				1
			);
	END



	declare @findNearSt int = dbo.Node_FindSt(@lat,@lng,0,1)

	if(@fakeActive = 1 and @findNearSt = 0)
	begin
		set @lat = @fakeLat
		set @lng = @fakeLng
	end
	--بعضا به دلیل ارسال داده اشتباه توسط دستگاه رانند
	set @latF=0
	set @lngF=0

	if ((isnumeric(@lat))=1)
	   set @latF=cast(@lat as float)
	if ((isnumeric(@lng))=1)
	   set @lngF=cast(@lng as float)

	--اگر موقعیت ارسالی تقلبی باشد یک ذخیره میشود
	--if isnull(@isMock,0)<>0
	--begin
		  --update khodro set IMEI='FakeGps' where id=dbo.GetLastKhodId(@driverCode)
		  --set @lat = '1'
		  --set @lng = '1'
	--end

	--ابتدا موقعیت قبلی حذف و سپس موقعیت جدید وارد میشود

	declare @blat float 
	declare @blng float 
	select @blat=LatFloat,@blng = LonFloat from LastlatlonBefore  where taxicod=@driverCode

	begin try
		update LastlatlonBefore 
		set
		LastlatlonBefore.[lat] = Lastlatlon.[lat]
		,LastlatlonBefore.[lon] = Lastlatlon.[lon]
		,LastlatlonBefore.[r_date] = Lastlatlon.[r_date]
		,LastlatlonBefore.[r_time] = Lastlatlon.[r_time]
		,LastlatlonBefore.LatFloat = Lastlatlon.LatFloat
		,LastlatlonBefore.LonFloat = Lastlatlon.LonFloat
		,LastlatlonBefore.Speed	   = Lastlatlon.Speed
		,LastlatlonBefore.bearing  = Lastlatlon.bearing 
		,LastlatlonBefore.accuracy = Lastlatlon.accuracy
		,LastlatlonBefore.isMock   = Lastlatlon.isMock
		,LastlatlonBefore.latFake   = Lastlatlon.latFake
		,LastlatlonBefore.lngFake   = Lastlatlon.lngFake
		,LastlatlonBefore.latOrginal   = Lastlatlon.latOrginal
		,LastlatlonBefore.lngOrginal   = Lastlatlon.lngOrginal
		from Lastlatlon  
		where Lastlatlon.taxicod=@driverCode
		and LastlatlonBefore.taxicod = @driverCode
	end Try
	begin catch
	end catch
	declare @lllbCount int = 0 
	select @lllbCount=count(*) from  LastlatlonBefore where taxicod = @driverCode
	if(@lllbCount=0) 
	begin
	--delete from LastlatlonBefore where taxicod=@driverCode
	begin try
		INSERT INTO [dbo].[LastlatlonBefore]
			([taxicod]
			,[lat]
			,[lon]
			,[r_date]
			,[r_time]
			,LatFloat
			,LonFloat
			,[Speed]
			,bearing
			,accuracy
			,isMock
			,DsitWithBefore
			,smartCode
			,carCode
			,latFake
			,lngFake
			,latOrginal
			,lngOrginal
			)
		select 
			 a.taxicod
			,a.lat
			,a.lon
			,a.[r_date]
			,a.[r_time]
			,a.LatFloat
			,a.LonFloat
			,a.Speed
			,a.bearing  
			,a.accuracy
			,a.isMock
			,0--dbo.Distance(isnull(a.lat,0),isnull(a.lon,0),isnull(@blat,0),isnull(@bLng,0))
			,a.smartCode
			,a.carCode
			,a.latFake
			,a.lngFake
			,a.latOrginal
			,a.lngOrginal

			from Lastlatlon a
			where a.taxicod=@driverCode
		end Try
		begin catch
		end catch
	end
	begin try
		--ابتدا موقعیت قبلی حذف و سپس موقعیت جدید وارد میشود
		declare @haverecord int  	
	     select @haverecord=taxicod from Lastlatlon where taxicod= @driverCode
         
		 if isnull(@haverecord,0)<>0 
		 begin
		   update Lastlatlon
		  set lat=@lat
			,[lon]=@lng
			,[r_date]=dbo.FN_MiladiToShamsi(GETDATE())
			,[r_time]=convert(char(8),CONVERT(time,GETDATE()))
			,LatFloat=@latF
			,LonFloat=@lngF
			,[Speed]=floor(@speed*3.6)
			,bearing=@bearing
			,isMock=@isMock
			,accuracy=@accuracy
			,serviceCode=@tripCode
			,smartCode=@smartCode
			,carCode=@carCode
			,latFake = @_latFake
			,lngFake = @_lngFake
			,latOrginal = @_latOrginal
			,lngOrginal = @_lngOrginal
			,MCC = @MCC
			,MNC = @MNC
			,TAC = @TAC
			,CellId = @CellId
			where taxicod=@driverCode

		 end
         else	     		
		 begin
		--delete from Lastlatlon where taxicod=@driverCode



		INSERT INTO [dbo].[Lastlatlon]
			([taxicod]
			,[lat]
			,[lon]
			,[r_date]
			,[r_time]
			,LatFloat
			,LonFloat
			,[Speed]
			,bearing
			,isMock
			,accuracy
			,serviceCode
			,smartCode
			,carCode
			,latFake
			,lngFake
			,latOrginal
			,lngOrginal
			,MCC
			,MNC
			,TAC
			,CellId)
		VALUES
			(@driverCode
			,@lat
			,@lng
			,dbo.FN_MiladiToShamsi(GETDATE())
			,convert(char(8),CONVERT(time,GETDATE()))
			,@latF
			,@lngF
			,floor(@speed*3.6)
			,@bearing
			,@isMock
			,0
			,@tripCode
			,@smartCode
			,@carCode
			,@_latFake
			,@_lngFake
			,@_latOrginal
			,@_lngOrginal
			,@MCC
			,@MNC
			,@TAC
			,@CellId)
      
		end
	end Try
	begin catch
	end catch



	declare @resetGps int 
	set  @resetGps=0
	--declare @lastgpsTime varchar(8)
	
	--select @lastgpsTime=isnull(r_time,'0') from Lastlatlon where taxicod=@driverCode and r_date=dbo.FN_MiladiToShamsi(GETDATE()) 
	
	--if (isnull(@lastgpsTime,'0')='0')
	--begin  
	--  set  @resetGps=1
	--end
	--else
	--begin
	--   if ( dbo.DiffMin(@lastgpsTime,convert(char(8),CONVERT(time,GETDATE())))>2 ) 
	-- set  @resetGps=1
	--end     
	
	

	
	declare @gpsAccuracy int
	declare @activeservice int
	declare @periodNewTripAlarm tinyint
	declare @manualStRegister tinyint=0
	select 
	@periodNewTripAlarm=isnull(periodNewTripAlarm,0),
	@gpsAccuracy =isnull(gpsAccuracy,1000),
	@manualStRegister=isnull(manualStRegister,0) 
	from savabet

	if (@periodNewTripAlarm<>0)
	begin
	  select top 1 @activeService=contid 
	  from ContactsTemp 
	  where taxicode=@driverCode 
	  and hoshCode = @smartCode
	  and khodroCode = @carCode
	  and Status=1
	  and Finished<>1 
	  and seenTime is null and isnull(offAlarm,0)=0
	  if isnull(@activeservice,0)=0 
	    set @periodNewTripAlarm=0
	end
	


	--select @periodNewTripAlarm = 1 from  tblTripAlarm where policy in ('1','2','3','4','5') and sendTo = cast(@driverCode as varchar(10)




	declare @lockStatus int 
    declare @lockdescription varchar(100) 
	set @lockdescription = dbo.Node_isDriverLock(@driverCode)
	set @lockStatus = case when @lockdescription is Null then 0 else 1 end
	declare @turn int =	dbo.Node_getDriverTurn(@driverCode)
	declare @isOnline int =	dbo.Node_isDriverOnline(@driverCode)
	declare @driverStation int = dbo.Node_GetDriverStation(@driverCode)
	declare @isInTrip int = dbo.Node_isDriverInTrip(@driverCode)
	declare @statusStr varchar(100)


	--declare @shiftStatus int = -1
	--set @shiftStatus = [dbo].[Node_isDriverShift](@driverCode,@smartCode,getDate())

	--if(@shiftStatus=0)
	--begin
	--	set @lockStatus = 1
	--	set @lockdescription = 'شما در این شیفت زمانی مجاز به دریافت سفر نمیباشید'
	--end

	if(@isOnline=0)
	begin
		set @statusStr = 'شما غیر فعال هستید'
	end
	else
	begin
		if(@driverStation=0)
		begin
			set @statusStr = 'شما فعال هستید'
		end
		else
		begin
			set @statusStr = concat('شما نفر ',@turn, ' در ایستگاه ' ,@driverStation,' هستید')
		end

		if(@isInTrip<>0)
		begin
			set @statusStr = 'شما در حال سفر هستید'
		end
	end

	declare @socketStatus int 
	select @socketStatus= [status] from  tblSockets where code = @driverCode 

	
	declare @currentTime char(10) = dbo.FN_MiladiToShamsi(GETDATE()) 


	DECLARE	@balance int
	exec @balance = [dbo].[Node_Api_Core_Driver_Balance] @driverCode = @driverCode,@carCode = @carCode


	select 
	@turn as turn,
	@isOnline as isOnline,
	dbo.Node_CheckAutoAcceptByDriverCode(@driverCode) as autoAcceptTrip,
	@driverStation as stationCode,
	@isInTrip as activeTripCode,
	dbo.Node_GetDriverOrderPriority(@driverCode) as driverInStation, 
	@statusStr as statusStr,
 	@gpsAccuracy			 as gpsAccuracy,
	isnull(sum(dbo.DiffMin(StartTime,isnull(endtime,convert(char(8),CONVERT(time,GETDATE()))))),0)  as activeTime,
	isnull(@resetGps,0) as resetGps,
	@periodNewTripAlarm as periodNewTripAlarm,  -- 1 alarm on       0 alarm off
	@manualStRegister as manualStRegister,
	@lockStatus as lockStatus,
	@lockdescription as lockDescription,
	@socketStatus as socketStatus,
	@balance as balance

	from EXDriver 
	where DrCode=@driverCode and exdate=@currentTime
end