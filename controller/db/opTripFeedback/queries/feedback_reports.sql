select 
	t1.id as feedbackCode,
	t1.tripCode,
	case when t1.[status] = 10 then 'اتمام بررسی'
		when t1.[status] = 0 then 'ثبت اولیه شده' 
		else 'در حال بررسی' end as statusStr,
	t1.[status],

	(
		SELECT STRING_AGG(rName,',')
		FROM OPENJSON(t1.RatingItems) AS S
		INNER JOIN dbo.RatingItems AS R
			ON TRY_CAST(S.[value] AS INT) = R.rid
		WHERE ISNULL(R.followUpRequire, 0) = 1 
	) as ratingItemsStr,
	t1.ratingItems,
	t1.saveTime,
	t1.startTime,
	t1.finishedTime,
	t1.driverCode,
	t1.[description],
	datediff(minute,saveTime,finishedTime) as duration,

	concat(t4.p2,'',t4.ph,'',t4.p3) as plaque,
	concat(t3.Name,' ',t3.Family) as drvName,
	t3.NatCode as drvNatCode,
	t3.Mobile as drvMobile,
	t2.mobile as tripCallerNumber,
	case when t1.score = 1 then 1 else 0 end as isSatisfied,
	(select count(*) from tblTripFeedbackActor where feedbackCode = t1.id) as actorCount,
	t1.CallerNumber as feedbackCallerNumber,
	dbo.Node_GetVoiceUrl(t1.voiceId,1)  as feedbackVoiceUrl,
	dbo.Node_GetVoiceUrl(t2.voipId,1) as tripVoiceUrl,
	t1.score,
	t1.retryCount
from tblTripFeedback t1
left outer join Contacts t2 on t2.contid = t1.tripCode
left outer join drivers t3 on t3.ParNo = t1.smartCode 
left outer join Khodro t4 on t4.Id = t1.carCode 

order by startTime desc OFFSET isnull(@offset,0) ROWS FETCH NEXT  @pageSize  ROWS ONLY

