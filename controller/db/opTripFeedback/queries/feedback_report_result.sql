
select
	t1.opCode,
	t2.user04 as opName,
	t2.user05 as opMobile,
	t1.acceptTime ,
	t1.actionType,
	t1.actionTime,
	t1.description,
	case when t1.actionType = 0 then 'راننده مقصر بود' 
		when  t1.actionType = 1 then 'مهمان مقصر بود' 
		when  t1.actionType = 2 then 'بی مورد ' 
		when  t1.actionType = 3 then 'بعدا پیگیری شود' 
		when  t1.actionType = 4 then 'رضایت داشتن' 
		else '' end as actionTypeStr,
	t1.callCount,
	'' as voiceUrl
from  tblTripFeedbackActor t1
left outer join ManageTaxi.dbo.Users t2 on user01 = opCode
where feedbackCode = @feedbackCode