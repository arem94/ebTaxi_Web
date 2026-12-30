-- Create proc [dbo].[Node_Api_Driver_Performance]
-- @driverCode int,
-- @smartCode int,
-- @carCode int
-- AS
-- BEGIN
-- 	declare @firstDayMonth char(10) 

-- 	set @firstDayMonth = dbo.Node_2ShamsiDate(GetDate())
-- 	set @firstDayMonth = concat(substring(@firstDayMonth,1,8),'01')


-- 	declare @notAcceptPriorityCount int = 0
-- 	declare @allTripSendPriority int = 0
-- 	declare @driverRank int = 0
-- 	declare @shortTripCount int = 0
-- 	select 	@allTripSendPriority = notAcceptMediumCount
-- 	,@notAcceptPriorityCount = notAcceptMediumCount-acceptMediumCount
-- 	,@driverRank =driverRank
-- 	,@shortTripCount = shortTripSuccess
-- 	from (
-- 		select 
-- 		sum(acceptMedium) as acceptMediumCount
-- 		,sum(notAcceptMedium) as notAcceptMediumCount
-- 		,sum(isnull(shortTripSuccess,0)) as shortTripSuccess
-- 		,driverCode 
-- 		,carCode
-- 		,smartCode
-- 		,row_number() over (order by  sum(acceptMedium) desc) as driverRank
-- 		from  tblDriverReport  
-- 		where day >= @firstDayMonth
-- 		group by driverCode ,carCode,smartCode
-- 	) as a
-- 	where driverCode = @driverCode
-- 	and carCode= @carCode 
-- 	and smartCode = @smartCode



-- 	declare @driver1Code int ,
-- 	@smart1Code int ,
-- 	@driver2Code int , 
-- 	@smart2Code int,
-- 	@driver3Code int ,
-- 	@smart3Code int



-- 	declare @driver1Count int ,
-- 	@driver2Count int,
-- 	@driver3Count int


-- 	;WITH RankedDrivers AS (
-- 		select taxiCode driverCode,
-- 		KhodroCode as carCode,
-- 		hoshCode as smartCode,
-- 		count(*) as acceptMediumCount,
-- 		count(*) as notAcceptMediumCount,
-- 		ROW_NUMBER() OVER (ORDER BY count(*) DESC) as driverRank
-- 		from Contacts where contDate >= @firstDayMonth
-- 		and taxiCode is not null group by taxiCode,KhodroCode,hoshCode
-- 	)
-- 	SELECT 
-- 		@driver1Code = MAX(CASE WHEN driverRank = 1 THEN driverCode END),
-- 		@driver1Count = MAX(CASE WHEN driverRank = 1 THEN acceptMediumCount END),
-- 		@smart1Code = MAX(CASE WHEN driverRank = 1 THEN smartCode END),
		
-- 		@driver2Code = MAX(CASE WHEN driverRank = 2 THEN driverCode END),
-- 		@driver2Count = MAX(CASE WHEN driverRank = 2 THEN acceptMediumCount END),
-- 		@smart2Code = MAX(CASE WHEN driverRank = 2 THEN smartCode END),
	
-- 		@driver3Code = MAX(CASE WHEN driverRank = 3 THEN driverCode END),
-- 		@driver3Count = MAX(CASE WHEN driverRank = 3 THEN acceptMediumCount END),
-- 		@smart3Code = MAX(CASE WHEN driverRank = 3 THEN smartCode END)
-- 	FROM RankedDrivers;

-- 		declare @driver1Name varchar(100) ,
-- 	@driver2Name varchar(100) ,
-- 	@driver3Name varchar(100) 
	

-- 	select @driver1Name=concat([name],' ',family) from Drivers
-- 	where parno = @smart1Code 

-- 	select @driver2Name=concat([name],' ',family) from Drivers
-- 	where parno = @smart2Code 
	
-- 	select @driver3Name=concat([name],' ',family) from Drivers
-- 	where parno = @smart3Code
	



-- 	if(@notAcceptPriorityCount<0)
-- 		set @notAcceptPriorityCount = 0

-- 	declare @complaintCount int = 0 
-- 	select @complaintCount = count(*) from Shekayat 
-- 	where taxiCode = @driverCode
-- 	and ShekDate >= @firstDayMonth
-- 	group by taxiCode

-- 	declare @tripCount int
-- 	declare @inPersonCount int
-- 	declare @cancelCount int
	
-- 	declare @driverSupport int 
-- 	declare @tripSupport int 
-- 	declare @drvCancelIDont int 
-- 	declare @score int 
-- 	select @score = score from  tblActiveDriver where driverCode =@driverCode and smartCode = @smartCode

-- 	select @tripCount = count(*),@inPersonCount = sum(isnull(presence,0)),@cancelCount = sum(case when status = 6 then 1 else 0 end)
-- 	,@drvCancelIDont = sum(case when cancelTypeDrv = 1 then 1 else 0 end)
-- 	from Contacts 
-- 	where contDate >= @firstDayMonth
-- 	and taxiCode = @driverCode
-- 	group by taxiCode



-- 	select @driverSupport = sum(case when resultStatus = 10 then 1 else 0 end)
-- 	,	@tripSupport = sum(case when resultStatus <> 10 then 1 else 0 end)
-- 	from  tblSupportRequest
-- 	where driverCode = @driverCode and smartCode = @smartCode and carCode = @carCode
-- 	and dbo.Node_2ShamsiDate(reqTime) > @firstDayMonth
-- 	group by driverCode,carCode,smartCode
	 
	
-- 	declare @persent int = @cancelCount*100 /@tripCount
-- 	declare @cancelStatus varchar(100) =  case when @persent <10 then 'عالی'
-- 	when @persent <20 then 'خوب'
-- 	when @persent <30 then 'متوسط'
-- 	else 'ضعیف' end
-- 	select 
-- 		@complaintCount as complaintsCount,
-- 		'به زودی'as delayedTrips,
-- 		@driverSupport as supportDriver,
-- 		@tripSupport as supportTrip,
-- 		@notAcceptPriorityCount  as priorityTripSend,
-- 		@allTripSendPriority as priorityTripAccept,
-- 		@driverRank as driverRank,
-- 		@tripCount as totalTripCount,
-- 		@inPersonCount as inPersonTripCount,
-- 		@cancelCount as cancelTripCount,
-- 		@cancelStatus as cancelStatus,
-- 		@shortTripCount as shortTripCount,
-- 		@driver1Name as firstRankName,
-- 		@driver2Name as secondRankName,
-- 		@driver3Name as thirdRankName,
-- 		@drvCancelIDont as drvCancelIDont,
-- 		@driverCode as driverCode,
-- 		@smartCode as smartCode,
-- 		@carCode as carCode ,
-- 		0 as driverLeaveEnable,
-- 		concat('نفر اول : ',@driver1Code,' با ',@driver1Count,' سفر') as firstRankDesc,
-- 		concat('نفر دوم : ',@driver2Code,' با ',@driver2Count,' سفر') as secondRankDesc,
-- 		concat('نفر سوم : ',@driver3Code,' با ',@driver3Count,' سفر') as thirdRankDesc,
-- 		@score as driverScore,
-- 		'https://mashhad133s.efspco.ir/driver-panel/performance' as redirectUrl

	
-- END
