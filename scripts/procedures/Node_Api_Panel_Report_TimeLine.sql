Create proc [dbo].[Node_Api_Panel_Report_TimeLine]
@driverCode int,
@stCode int,
@toTime datetime2(7),
@fromTime datetime2(7),
@userCode int

AS
BEGIN

	declare @fromDateStr char(10) = dbo.Node_2ShamsiDate((DATEADD(MINUTE,DATEDIFF(MINUTE, SYSDATETIMEOFFSET(), SYSDATETIME()),@fromTime))) 
	declare @fromTimeStr char(8) = dbo.Node_2Time((DATEADD(MINUTE,DATEDIFF(MINUTE, SYSDATETIMEOFFSET(), SYSDATETIME()),@fromTime)))
	declare @toDateStr char(10) = dbo.Node_2ShamsiDate((DATEADD(MINUTE,DATEDIFF(MINUTE, SYSDATETIMEOFFSET(), SYSDATETIME()),@toTime))) 
	declare @toTimeStr char(8) =  dbo.Node_2Time((DATEADD(MINUTE,DATEDIFF(MINUTE, SYSDATETIMEOFFSET(), SYSDATETIME()),@toTime))) 
	
	

			  
	Create Table #allRecord(
	stRId int,
	stationCode int,
	exitType int,
	tripCode int,
	strInDate char(10), 
	strInTime char(8),
	strOutDate char(10),
	strOutTime char(8),
	taxiCode int)
	
	
	Create Table #findRecord(
	stRId int,
	stationCode int,
	exitType int,
	tripCode int,
	strInDate char(10), 
	strInTime char(8),
	strOutDate char(10),
	strOutTime char(8),
	taxiCode int)
	
		
	insert into #allRecord 
	select 
			StRId,
			StationCode,
			ExitType,
			tripCode,
			strInDate,StrInTime,
			StrOutDate,StrOutTime,
			taxiCode
			from  StRegister
			where 
			((strInDate >= @fromDateStr  and strInTime >= @fromTimeStr
			and strInDate <= @toDateStr  and strInTime <= @toTimeStr)
			or
			(strOutDate >= @fromDateStr  and strOutTime >= @fromTimeStr
			and strOutDate <= @toDateStr  and strOutTime <= @toTimeStr))
	

	
		insert into #findRecord 
		select 
				StRId,
				StationCode,
				ExitType,
				tripCode,
				strInDate,StrInTime,
				StrOutDate,StrOutTime,
				taxiCode
				from  #allRecord
				where taxiCode = @driverCode
	
		Create Table #findTrip(
			tripCode int,
			stationCode int,
			driverCode int,
			saveTime dateTime2(7), 
			sendTime dateTime2(7), 
			endTime dateTime2(7), 
			agentType int,
			agentTypeStr varchar(100),
			acceptType int,
			acceptTypeStr varchar(100),
			originAddr varchar(100),
			originSt int,
			destAddr varchar(100),
			destSt int,
			voipId varchar(500),
			status int,
			custName varchar(100),
			custTel varchar(15)
			)
		insert into #findTrip
		select contId as tripCode,
		StCode,
		taxicode,
		dbo.Node_2DateTime(contDate,contTime) saveTime,
		dbo.Node_2DateTime(sendDate,sendTime) sendTime,
		dbo.Node_2DateTime(finishDate,finishTime) endTime,
		agentType,
		dbo.Node_GetAgentTypeStr(agentType),
		case when isnull(userChId,0) <> 0 then 0
			 when Presence = 1 then -1
			 when FreeService = 1 then 2
			 else 1 end,
		case when isnull(userChId,0) <> 0 then concat('ارسال مستقیم توسط ',dbo.Node_GetOperatorName(userChId))
			 when Presence = 1 then 'سفر حضوری'
			 when FreeService = 1 then 'دریافت آزاد'
			 else 'دریافت اولویت' end,
		MoshAddr,
		StCode,
		maghsad,
		stcode2,
		voipId,
		status,
		moshName,
		moshTel
		from (select stationCode from #findRecord group by stationCode) as t1 
		left outer join Contacts
		on stCode = stationCode and
		((contDate >= @fromDateStr  and ContTime >= @fromTimeStr
		and contDate <= @toDateStr  and ContTime <= @toTimeStr) or
		(sendDate >= @fromDateStr  and sendTime >= @fromTimeStr
		and sendDate <= @toDateStr  and sendTime <= @toTimeStr) or
		(Finishdate >= @fromDateStr  and FinishTime >= @fromTimeStr
		and Finishdate <= @toDateStr  and FinishTime <= @toTimeStr))
		left outer join Moshtarek on moshId = MoshCode

		
		select 
		concat(t2.taxiCode,'') as driverCode,
			--t2.stationCode,
			--isnull(t2.exitType,0) as exitType,
			--t2.tripCode,
			dbo.Node_2DateTime(t2.strInDate,t2.StrInTime) as [time],
						t2.stRID as trackingCode, 

			--t2.taxiCode,
			--1 as typeIO
			--,[dbo].[Node_TurnOrderAtTime](t2.strInDate,t2.StrInTime,t2.stationCode) as turnOver,
			'I' as actionType,
			
			concat('کد ' ,t2.taxiCode,' وارد صف ایستگاه ',t2.stationCode,' شد.') as content,
			t2.stationCode as stCode
		from #findRecord as t1
		left outer join #allRecord as t2 
				on t2.strInDate>=t1.strInDate and t2.strInTime>=t1.strInTime
				and t1.StationCode = t2.StationCode 
				and t2.strInDate<=t1.strOutDate and t2.strInTime<=t1.strOutTime
		group by t2.taxiCode,t2.strInDate,t2.StrInTime,t2.stationCode,	t2.stRID

		union all 
	
		select 
			concat(t2.taxiCode,'') as driverCode,

			--case when t1.taxiCode = t2.taxiCode then 1 else 0 end as isSelfDriver,
			--t2.stationCode,
			--isnull(t2.exitType,0)as exitType,
			--t2.tripCode,
			dbo.Node_2DateTime(t2.StrOutDate,t2.StrOutTime) as [time],
			t2.stRID as trackingCode,
			'O' as actionType,
			--t2.taxiCode, 
			--0 as typeIO
			--,[dbo].[Node_TurnOrderAtTime](t2.StrOutDate, CONVERT(CHAR(8), DATEADD(SECOND, 1, CAST(t2.StrOutTime AS TIME)), 108),t2.stationCode) as turnOver
			concat('کد ' ,t2.taxiCode,' به علت ',case when isnull(t2.exitType,0) = 0 then concat('دریافت سفر ',t2.tripCode)
				 when isnull(t2.exitType,0) = 1 then 'خروج از صف'
				 when isnull(t2.exitType,0) = 2 then 'مسافر حضوری'
				 else 'جابجایی' end,' از ایستگاه ',t2.stationCode,' خارج شد') as content,
			t2.stationCode as stCode
		from #findRecord as t1
		left outer join #allRecord as t2 
				on t2.strOutDate>=t1.strInDate and t2.strOutTime>=t1.strInTime
				and t1.StationCode = t2.StationCode 
				and  t2.strOutDate<=t1.strOutDate and t2.strOutTime<=t1.strOutTime
		group by t2.taxiCode,t2.StrOutDate,t2.StrOutTime,t2.stRID,t2.stationCode,t2.exitType,t2.tripCode
		union all 
		
		select
		concat(driverCode,'') as driverCode,
		saveTime as [time],
		tripCode as trackingCode,
		'N' as actionType,
		CONCAT('سفر جدید به شماره ',tripCode,' در ایستگاه ',stationCode,' ثبت شد.' ) as content,
		stationCode as stCode
		from #findTrip
		where saveTime >= (DATEADD(MINUTE,DATEDIFF(MINUTE, SYSDATETIMEOFFSET(), SYSDATETIME()),@fromTime)) 
			and saveTime <= (DATEADD(MINUTE,DATEDIFF(MINUTE, SYSDATETIMEOFFSET(), SYSDATETIME()),@toTime))
		
		union all 
		
		select
		concat(driverCode,'') as driverCode,
		sendTime as [time],
		tripCode as trackingCode,
		'S' as actionType,
		CONCAT('سفر شماره ',tripCode,' به صورت ',acceptTypeStr,' برای راننده ',driverCode,' ثبت شد.' ) as content,		
		stationCode as stCode

		from #findTrip
		where sendTime >= (DATEADD(MINUTE,DATEDIFF(MINUTE, SYSDATETIMEOFFSET(), SYSDATETIME()),@fromTime)) 
			and sendTime <= (DATEADD(MINUTE,DATEDIFF(MINUTE, SYSDATETIMEOFFSET(), SYSDATETIME()),@toTime))
		
		union all 

		select 
		concat(driverCode,'') as driverCode,
		sendTime as [time],
		tripCode as trackingCode,
		'C' as actionType,
		CONCAT('سفر شماره ',tripCode,' لغو شد ') as content,		
		stationCode as stCode
		from #findTrip
		where sendTime >= @fromTime 
			and sendTime <= @toTime
			and status = 6
		
		union all 

		select 
		sendTo as driverCode,
		processTime as [time],
		tripCode as trackingCode,
		[policy] as actionType,
		CONCAT('هشدار',case when [policy] = 'F' then ' آزاد '  else ' اولویت  ' end,' سفر ',tripCode,' به ',
		case when policy = '1' then concat(' نفر اول کد ', sendTo)
			when policy = '2' then concat(' نفر دوم کد ', sendTo)
			when policy = 'A' then ' کل '
			when policy = 'F' then '' end, ' محدوده ایستگاه ',stCode,' ارسال شد') content,		
		stCode as stCode
							    
		from tblTripAlarmLogs  
		where tripCode in (select tripCode from #findTrip)
		and sendTo is not null
		and sendTo <> 'NOT_FIND'
		order by [time] asc,actionType desc

	 
	drop table #findRecord
	drop table #allRecord



END


