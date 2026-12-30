Create FUNCTION [dbo].[Node_FindStDriverByPolicy] (
@policy varchar(10) ,
@tripCode int,
@stCode int,
@eshCode int,
@classCode int=null,
@ignore varchar(2000)=''
)  
RETURNS varchar(2000)
AS  
BEGIN
 
	declare @lat float
	declare @lng float
	declare @distance int
	declare @companyCode int
	declare @gender int = -1
	
	declare @enableNightStation int=0
	--declare @nightStaionIsActive int=0
	declare @nightStCode int
	declare @nightStCode2 int
	declare @nightStCode3 int
	declare @nightStExtraMinute int
	declare @nightStWaitInQueMinute int

	declare @nightStStartTime varchar(8)
	declare @nightStEndTime varchar(8)
	declare @curTime varchar(8)
	set @curTime=dbo.GetServerTime()

	declare @stationCode int
	declare @stationCode2 int
	declare @copyTripCode int
	declare @moshCode int 
	declare @passengerLat numeric(18,6)
	declare @passengerLng numeric(18,6)
	declare @toDay char(10)
	declare @halfTimeAgo char(8)
	declare @time_now char(8)

	set @stationCode=@stCode
	

	set @toDay = dbo.Node_2ShamsiDate(getDate())
	set @halfTimeAgo = dbo.Node_2Time(getDate())
	set @time_now = dbo.Node_2Time(getDate())

	select 
		@companyCode = serviceCompany,
		@gender = isnull(gender,-1),
		@copyTripCode = copyTripCode,
		@moshCode = moshcode,
		@passengerLat = fromLat,
		@passengerLng = FromLon
	from  Contacts where ContId = @tripCode

	declare @moshZone varchar(11)
	select @moshZone = moshZone from  Moshtarek where MoshId = @moshCode
	
	select @ignore = concat(taxiCode,',',@ignore) from (
		select top 300 contid,contDate,contTime,MoshCode,moshZone,status,taxiCode,cancelTypeDrv from ContactsTemp  
		left outer join Moshtarek on moshCode = moshId
		order by contid desc
	) as t where 
	ContDate = @toDay
	and datediff(MINUTE, contTime,@time_now) < 30
	and MoshZone = @moshZone
	and status = 6
	and cancelTypeDrv in (
		select id from CancelType
		where OperatorAcept = 0 and isnull(wrongSt,0) = 0
	)

	declare @jStCode int
	declare @jStCode3 int

	select @jStCode = secondStation ,@jStCode3 = thirdStation from  Stations where stId = @stCode

	select top 1 @enableNightStation= isnull(enableNightStation,0)
	,@nightStStartTime=isnull(nightStStartTime,'00:00:00')
	,@nightStEndTime=isnull(nightStEndTime,'00:00:00')
	,@nightStExtraMinute=isnull(nightStExtraMinute,0)
	,@nightStWaitInQueMinute=isnull(nightStWaitInQueMinute,0)
    from savabet

	-- درصورت فعال بودن ایستگاه  شبانه
	if (@enableNightStation=1)
	begin
		if ( (@curTime>@nightStStartTime) and(@curTime<@nightStEndTime) )
		begin
		  -- در صورتی که سفر در زمان شبانه باشد
		  -- ایستگاه به شبانه تغییر میکند
		  select @nightStCode=isnull(nightStCode,0),@nightStCode2=isnull(nightStCode2,0),@nightStCode3=isnull(nightStCode3,0) from Stations where StId=@stCode
		  if isnull(@nightStCode,0)<>0 
			 set @stationCode=@nightStCode
		  if isnull(@nightStCode2,0)<>0 
			 set @jStCode=@nightStCode2
		  if isnull(@nightStCode3,0)<>0 
			 set @jStCode3=@nightStCode3
		end
		
		
	end

	declare @result  varchar(2000) 

	--نفر اول شبانه جا مانده
    if isnull(@companyCode,0) <>0 and (@policy = 'AN1') 
	begin
		if (@enableNightStation=1 and (@nightStExtraMinute<>0) and (@curTime>@nightStEndTime) and (@curTime<dbo.TimeNextBefore(@nightStEndTime,@nightStExtraMinute) ) )
		begin
			  --در صورتی که زمان شبانه   تمام شده باشد و در محدوده زمانی فعال شبانه باشد    
			  declare @firstTimeNight datetime2(7)
			  declare @LastStRegTime datetime2(7)
			  set @LastStRegTime = dbo.Node_2Datetime(dbo.Node_2ShamsiDate(getDate()),@nightStEndTime)
			  set @LastStRegTime = dateadd(minute,-@nightStWaitInQueMinute,@LastStRegTime)-- dbo.TimeNextBefore(@nightStEndTime,-@nightStWaitInQueMinute) 
			  
			  select @nightStCode = isnull(nightStCode,0),@nightStCode2=isnull(nightStCode2,0),@nightStCode3=isnull(nightStCode3,0) from Stations where StId=@stCode
			  
			  select top 1 @firstTimeNight=regTime from StRegisterTemp 
			  where StationCode=@nightStCode
			  and StrOutDate is null
			  and dbo.Node_DriverHaveTripAccessibility(@tripCode,taxiCode) = 1
			  and taxiCode not in (select value from String_split(@ignore,','))
			  order by regTime asc

			  if (@firstTimeNight<@LastStRegTime)
			  begin
				  if isnull(@nightStCode,0)<>0 
					 set @stationCode=@nightStCode
				  if isnull(@nightStCode2,0)<>0 
					 set @jStCode=@nightStCode2
				  if isnull(@nightStCode3,0)<>0 
					 set @jStCode3=@nightStCode3
			  end
			  set @result = dbo.Node_FindStFirstPriority(@stationCode,@eshCode,@classCode,@ignore,@gender,@tripCode)
		end
	end
	--ارسال برای نفر اول
	else if isnull(@companyCode,0) <>0 and (@policy = '1') 
	begin
		set @result = dbo.Node_FindStFirstPriority(@stationCode,@eshCode,@classCode,@ignore,@gender,@tripCode)

	end 
	--ارسال برای نفر دوم 
	else if isnull(@companyCode,0) <>0 and (@policy = '2')
	begin 
		select @ignore = concat(cast(sendTo as varchar(200)),',',@ignore)  from tblTripAlarm
		where [policy] = '1' 
		and tripCode = @tripCode
		and sendTo <> 'NOT_FIND'
		set @result = dbo.Node_FindStFirstPriority(@stationCode,@eshCode,@classCode,@ignore,@gender,@tripCode)
		
	end 
	--ارسال برای نفر سوم 
	else if isnull(@companyCode,0) <>0 and (@policy = '3')
	begin 
		select @ignore = concat( STRING_AGG (cast(sendTo as varchar(200)),','),',',@ignore)  from tblTripAlarm
		where ([policy] in ('1','2'))
		and tripCode = @tripCode
		and sendTo <> 'NOT_FIND'
		set @result = dbo.Node_FindStFirstPriority(@stationCode,@eshCode,@classCode,@ignore,@gender,@tripCode)
		
	end 
		--ارسال برای نفر چهارم 
	else if isnull(@companyCode,0) <>0 and (@policy = '4')
	begin 
		select @ignore = concat( STRING_AGG (cast(sendTo as varchar(200)),','),',',@ignore)  from tblTripAlarm
		where ([policy] in ('1','2','3'))
		and tripCode = @tripCode
		and sendTo <> 'NOT_FIND'
		set @result = dbo.Node_FindStFirstPriority(@stationCode,@eshCode,@classCode,@ignore,@gender,@tripCode)
		
	end 
		--ارسال برای نفر پنجم 
	else if isnull(@companyCode,0) <>0 and (@policy = '5')
	begin 
		select @ignore = concat( STRING_AGG (cast(sendTo as varchar(200)),','),',',@ignore)  from tblTripAlarm
		where ([policy] in ('1','2','3','4'))
		and tripCode = @tripCode
		and sendTo <> 'NOT_FIND'
		set @result = dbo.Node_FindStFirstPriority(@stationCode,@eshCode,@classCode,@ignore,@gender,@tripCode)
		
	end 
	--ارسال برای نفر ششم 
	else if isnull(@companyCode,0) <>0 and (@policy = '6')
	begin 
		select @ignore = concat( STRING_AGG (cast(sendTo as varchar(200)),','),',',@ignore)  from tblTripAlarm
		where ([policy] in ('1','2','3','4','5'))
		and tripCode = @tripCode
		and sendTo <> 'NOT_FIND'
		set @result = dbo.Node_FindStFirstPriority(@stationCode,@eshCode,@classCode,@ignore,@gender,@tripCode)
		
	end 
	--ارسال برای نفر هفتم 
	else if isnull(@companyCode,0) <>0 and (@policy = '7')
	begin 
		select @ignore = concat( STRING_AGG (cast(sendTo as varchar(200)),','),',',@ignore)  from tblTripAlarm
		where ([policy] in ('1','2','3','4','5','6'))
		and tripCode = @tripCode
		and sendTo <> 'NOT_FIND'
		set @result = dbo.Node_FindStFirstPriority(@stationCode,@eshCode,@classCode,@ignore,@gender,@tripCode)
		
	end 
		--ارسال برای نفر هشتم 
	else if isnull(@companyCode,0) <>0 and (@policy = '8')
	begin 
		select @ignore = concat( STRING_AGG (cast(sendTo as varchar(200)),','),',',@ignore)  from tblTripAlarm
		where ([policy] in ('1','2','3','4','5','6','7'))
		and tripCode = @tripCode
		and sendTo <> 'NOT_FIND'
		set @result = dbo.Node_FindStFirstPriority(@stationCode,@eshCode,@classCode,@ignore,@gender,@tripCode)
		
	end 
	--ارسال برای کل ایستگاه
	else if isnull(@companyCode,0) <>0 and (@policy = 'A')
	begin
		set @result = dbo.Node_FindAllDriverInSt(@stationCode,@eshCode,@classCode,@ignore,@gender,@tripCode)
	end 
	--ارسال برای نفر اول
	else 
	if isnull(@companyCode,0) <>0 and (@policy = 'J1') and (isnull(@jStCode,0)<>0)
	begin
  		  set @result = dbo.Node_FindStFirstPriority(@jStCode,@eshCode,@classCode,@ignore,@gender,@tripCode)
	end
	--ارسال برای نفر دوم 
	else if isnull(@companyCode,0) <>0 and (@policy = 'J2' ) and (isnull(@jStCode,0)<>0)
	begin 
		select @ignore = cast(sendTo as varchar(200)) from tblTripAlarm
		where [policy] = 'J1' 
		and tripCode = @tripCode
		and sendTo <> 'NOT_FIND'
		set @result = dbo.Node_FindStFirstPriority(@jStCode,@eshCode,@classCode,@ignore,@gender,@tripCode)
	end 
	--ارسال برای نفر سوم جانشین 
	else if isnull(@companyCode,0) <>0 and (@policy = 'J3' ) and (isnull(@jStCode,0)<>0)
	begin 
		select @ignore = STRING_AGG (cast(sendTo as varchar(200)),',') from tblTripAlarm
		where ([policy] = 'J1' or [policy] = 'J2' )
		and tripCode = @tripCode
		and sendTo <> 'NOT_FIND'
		set @result = dbo.Node_FindStFirstPriority(@jStCode,@eshCode,@classCode,@ignore,@gender,@tripCode)
     
	end 
	--ارسال برای نفر چهارم جانشین 
	else if isnull(@companyCode,0) <>0 and (@policy = 'J4' ) and (isnull(@jStCode,0)<>0)
	begin 
		select @ignore = STRING_AGG (cast(sendTo as varchar(200)) ,',')from tblTripAlarm
		where ([policy] = 'J1' or [policy] = 'J2' or [policy] = 'J3' )
		and tripCode = @tripCode
		and sendTo <> 'NOT_FIND'
		set @result = dbo.Node_FindStFirstPriority(@jStCode,@eshCode,@classCode,@ignore,@gender,@tripCode)
	end 
	else if isnull(@companyCode,0) <>0 and (@policy = 'JA' )
	begin
 		set @result = dbo.Node_FindAllDriverInSt(@jStCode,@eshCode,@classCode,@ignore,@gender,@tripCode)
	end 
	--ارسال برای نفر اول
	else 
	if isnull(@companyCode,0) <>0 and (@policy = 'R1') and (isnull(@jStCode3,0)<>0)
	begin
  		  set @result = dbo.Node_FindStFirstPriority(@jStCode3,@eshCode,@classCode,@ignore,@gender,@tripCode)
	end
	--ارسال برای نفر دوم 
	else if isnull(@companyCode,0) <>0 and (@policy = 'R2' ) and (isnull(@jStCode3,0)<>0)
	begin 
		select @ignore = cast(sendTo as varchar(200)) from tblTripAlarm
		where [policy] = 'R1' 
		and tripCode = @tripCode
		and sendTo <> 'NOT_FIND'
		set @result = dbo.Node_FindStFirstPriority(@jStCode3,@eshCode,@classCode,@ignore,@gender,@tripCode)
	end 
	--ارسال برای نفر سوم جانشین 
	else if isnull(@companyCode,0) <>0 and (@policy = 'R3' ) and (isnull(@jStCode3,0)<>0)
	begin 
		select @ignore = STRING_AGG (cast(sendTo as varchar(200)),',') from tblTripAlarm
		where ([policy] = 'R1' or [policy] = 'R2' )
		and tripCode = @tripCode
		and sendTo <> 'NOT_FIND'
		set @result = dbo.Node_FindStFirstPriority(@jStCode3,@eshCode,@classCode,@ignore,@gender,@tripCode)
     
	end 
	--ارسال برای نفر چهارم جانشین 
	else if isnull(@companyCode,0) <>0 and (@policy = 'R4' ) and (isnull(@jStCode3,0)<>0)
	begin 
		select @ignore = STRING_AGG (cast(sendTo as varchar(200)) ,',')from tblTripAlarm
		where ([policy] = 'R1' or [policy] = 'R2' or [policy] = 'R3' )
		and tripCode = @tripCode
		and sendTo <> 'NOT_FIND'
		set @result = dbo.Node_FindStFirstPriority(@jStCode3,@eshCode,@classCode,@ignore,@gender,@tripCode)
	end 
	--ارسال برای کل ایستگاه
	else if isnull(@companyCode,0) <>0 and (@policy = 'RA' )
	begin
 		set @result = dbo.Node_FindAllDriverInSt(@jStCode3,@eshCode,@classCode,@ignore,@gender,@tripCode)
	end 
	else if @policy = 'F1' 
	begin
		set @result = dbo.Node_FindAllDriverInAround(@passengerLat,@passengerLng,1500,@eshCode,@classCode,@ignore,@companyCode,@gender,@tripCode)
	end 
	--ارسال برای نفر دوم 
	else if @policy = 'F2' 
	begin 
		set @result = dbo.Node_FindAllDriverInAround(@passengerLat,@passengerLng,2000,@eshCode,@classCode,@ignore,@companyCode,@gender,@tripCode)
	end 
	--ارسال برای نفر دوم 
	else if @policy = 'F3' 
	begin 
		set @result = dbo.Node_FindAllDriverInAround(@passengerLat,@passengerLng,3000,@eshCode,@classCode,@ignore,@companyCode,@gender,@tripCode)
	end 

	else if @policy = 'F4' 
	begin 
		set @result = dbo.Node_FindAllDriverInAround(@passengerLat,@passengerLng,4000,@eshCode,@classCode,@ignore,@companyCode,@gender,@tripCode)
	end 
	--ارسال برای کل ایستگاه
	else if @policy = 'F' begin
		select @lat = lat,@lng = long,@distance = Dist  from Stations  where StId = @stationCode
		--select @lat = lat,@lng = lng from  tblCustAddresses where caId = (select custAddressCode from tblTripAddresses where tripCode = @tripCode and orderRow = 1)
		--select @distance = FreeSerDistance from Savabet

		set @distance = dbo.Node_GetFreeSerDistance(@stationCode)
		set @result = dbo.Node_FindAllDriverInAround(@lat,@lng,@distance,@eshCode,@classCode,@ignore,@companyCode,@gender,@tripCode)
	end 
	return isnull(@result,'NOT_FIND')
END
