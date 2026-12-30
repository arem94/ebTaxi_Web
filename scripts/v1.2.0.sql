alter table tblTripFeedback add startTime datetime2(7) null
GO
alter table tblTripFeedbackActor add callCount int null 
GO
alter table tblTripFeedback add [status] smallint null


select 
	t1.tripCode,
	case when finishedTime is not null then 'اتمام بررسی'
		when not exists (select 1 from tblTripFeedbackActor where feedbackCode = t1.id) then 'ثبت اولیه شده' 
		else 'در حال بررسی' end as statusStr,
	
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
	concat(t4.p2,'',t4.ph,'',t4.p3) as plaque,
	concat(t3.Name,' ',t3.Family) as drvName,
	t3.NatCode as drvNatCode,
	t3.Mobile as drvMobile,
	t2.mobile as tripCallerNumber,
	t1.CallerNumber as feedbackCallerNumber,
	t1.voiceId as feedbackVoiceUrl,
	t2.voipId as tripVoiceUrl,
	t1.score,
	t1.retryCount
from tblTripFeedback t1
left outer join Contacts t2 on t2.contid = t1.tripCode
left outer join drivers t3 on t3.ParNo = t1.smartCode 
left outer join Khodro t4 on t4.Id = t1.carCode 
where 