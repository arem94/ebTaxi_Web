declare @_searchDay date = @searchDay
declare @searchDayStm bigInt = dbo.Node_datetime2Timestamp(@_searchDay)
declare @searchDayStr char(10) = dbo.Node_2shamsiDate(@_searchDay)
declare @startTimeStm bigint = @searchDayStm-210*60
declare @endTimeStm bigint =  @searchDayStm+86400-210*60
declare @5minagoTime char(8) = dbo.Node_2Time(dateadd(minute,-5,getDate()))
declare @5minagoDate char(10) = dbo.Node_2ShamsiDate(dateadd(minute,-5,getDate()))
declare @nonZeroPhone varchar(15) = dbo.RemoveFirstZero(@phone) 
declare @normalizedPhone varchar(15) = dbo.Node_NormalizePhone(@phone) 

select 
	opCode,
	voipId,
	dbo.Node_GetVoiceUrl(voipId,1) as voiceURL,
	queue,
	src,
	dst,
	dbo.Node_2Time(startTime)as startTime,
	dbo.Node_2Time(answerTime)as answerTime,
	dbo.Node_2Time(endTime)as endTime,
	case when [status] = -1 then 'عدم مکالمه' else  statusStr end as statusStr, 
	status,
	holdTime,
	callType,
	concat(talkTime,' ثانیه') as talkTimeStr,
	talkTime,
	tripCode,
	ROW_NUMBER() over (order by startTime desc) as rowNumber,
	t2.user04 as opName
 from (
	-- select 
	-- 	userId as opCode,
	-- 	voipId,
	-- 	queueNum as queue,
	-- 	cast(case when isnull([type],'') = 'outbound' then null else telNo end  as varchar(100)) as src ,
	-- 	cast(case when isnull([type],'') = 'outbound' then telNo else null end  as varchar(100)) dst,
	-- 	dbo.Node_2Datetime(saveDate,saveTime) as startTime,
	-- 	null as endTime,
	-- 	null as answerTime,
	-- 	case when isnull([type],'') = 'outbound' then 'شروع تماس خروجی' else 'تماس ورودی در حال مکالمه' end statusStr,
	-- 	0 as status,
	-- 	0 as holdTime,
	-- 	case when isnull([type],'') = 'outbound' then 2 else 1 end callType,
	-- 	0 as talkTime,
	-- 	null as tripCode
	-- from  UsersCallerId
	-- where @5minagoDate = @searchDayStr
	-- and saveDate = @5minagoDate
	-- and saveTime > @5minagoTime

	-- union All

	select  
		opCode,
		voiceId as voipId,
		queue,
		cast(caller as varchar(100)) src,
		cast(did  as varchar(100)) as dst,
		dbo.Node_TimestampUTC2DateTime( startTime) as startTime,
		dbo.Node_TimestampUTC2DateTime( endTime) as endTime,
		dbo.Node_TimestampUTC2DateTime(answerTime) as answerTime,
		concat('خاتمه مکالمه : ',optionStr) as statusStr,
		case when status ='success' then 1 else -1 end as status,
		holdTime,
		1 as callType, 
		talkTime,
		tripCode
	from  tblCallResult 
	left outer join tblCallResultOptions on opResult = optionId
	where startTime >= @startTimeStm and startTime <= @endTimeStm

	union All

	select 
		opCode,
		voipId,
		'' as queue,
		cast(opSip as varchar(100)) as src ,
		dst,
		dateadd(second,-duration,endDate) as startTime,
		endDate as endTime,
		null as answerTime,
		'خاتمه مکالمه' as statusStr,
		case when status ='ANSWERED' then 1 else -1 end as status,
		0 as holdTime,
		2 as callType, 
		duration as talkTime,
		cast(case when type = 'TRIP' then refNum else null end as int) as tripCode
	from  tblVoipOutCallDetails
	where cast(endDate as date) = @_searchDay
	and endDate is not null

) as t1
left outer join ManageTaxi.dbo.users t2 on user01 = opCode
where ((isnull(@phone,'')='')or(src=@normalizedPhone)or(dst=@normalizedPhone)or(src=@nonZeroPhone)or(dst=@nonZeroPhone))
and ((isnull(@opCode,0)=0)or(opCode=@opCode))
and (isnull(@searchTerm,'') = '' or statusStr like '%'+@searchTerm+'%')

order by startTime desc OFFSET isnull(@offset,0) ROWS FETCH NEXT  @pageSize  ROWS ONLY


