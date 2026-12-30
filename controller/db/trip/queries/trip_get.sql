select 
	contId as tripCode,
	sharh as [desc],
	fareAlternative,
	eshCode as subscriptionCode,
	concat(traffic/60,' دقیقه') as trafficStr ,
	uuid tripUUID,
	--reserveHour,
	--reserveMinute,
	custCode,
	routePath,
	custName,
	callTel as custTel,	
	dbo.Node_DateTime2Timestamp(dbo.Node_2DateTimeUTC(contDate,contTime))*1000 as  createdAt ,
	0 as fareMinimum,
	traffic as trafficTimeSec,
	--pricePublsh,
	payType,
	concat(duration/60,' دقیقه') as durationStr,
	routeSummary,
	voipId,
	staticDesc,
	cityCode,
	agentType,
	taxiCode assignedDriver,
	gender,
	tariffCode as tariffCode,
	concat(distance/1000,'کیلومتر') as distanceStr,
	contacts.mobile as  custMobile,
	extraFare,
	(select STRING_AGG(accessibilityCode,',') from  tblAccessibilityTrip where tripCode = contId) as accessibilities,
	accessibilityStr,
	'OK' as status,
	stopTime*60 as stopTimeSec,
	duration as durationTimeSec,
	duration movingTimeSec,
	distance as distanceMeter
	---serviceSpeed
from  contacts
left outer join tblCustomer on custCode = custId

OUTER APPLY (
	SELECT TOP 1 *
	FROM tblTripPath  
	where tripCode = contId
	and isnull(isArchive,0) = 0
	order by id desc
) tripPath
OUTER APPLY (
	SELECT TOP 1 *
	FROM tblTripPrice ttp 
	where  ttp.tripCode = contId
	order by id desc
) ttp
where contid = @tripCode
or UUID = @tripUUID


