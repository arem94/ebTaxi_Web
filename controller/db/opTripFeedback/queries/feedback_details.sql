
declare @last30dayAgo datetime2(7) = dateadd(day,-30,getDate())
declare @lastYearAgo datetime2(7) = dateadd(day,-365,getDate())
declare @driverCode int 
select @driverCode = driverCode from  tblTripFeedback where id = @feedbackCode

declare @drvNFC_Year int
declare @drvNFC_Month int

select @drvNFC_Year = count(*) from tblTripFeedback where driverCode = @driverCode and saveTime > @lastYearAgo
select @drvNFC_Month = count(*)  from tblTripFeedback where driverCode = @driverCode and saveTime > @last30dayAgo

select @drvNFC_Year = count(*) +@drvNFC_Month from ShekayatDr where taxiCode = @driverCode and shekDate > @lastYearAgo
select @drvNFC_Month = count(*) + @drvNFC_Month  from ShekayatDr where taxiCode = @driverCode and shekDate > @last30dayAgo



select 
	t1.id as feedbackCode,
	t1.callerNumber,
	t3.custName,
	t2.mobile as tripCustNumber,
	concat(dbo.Node_2ShamsiDate(t1.saveTime ) ,' ' ,dbo.Node_2time(t1.saveTime )) as saveTime,
	t1.startTime,
	dbo.Node_GetVoiceUrl(t1.voiceId ,1)as feedbackVoiceUrl,
	dbo.Node_GetVoiceUrl(t2.voipId,1) as tripVoiceUrl,
	
	t1.[description],
	t1.tripCode,
	t2.taxiCode as driverCode, 
	contTime as tripTime,
	t1.ratingItems,
	t2.contDate as tripDate,
	dbo.Node_DriverCode2CarMobile(t2.taxiCode) as drvMobile,
	dbo.Node_GetDriverName(t2.taxiCode) as drvName,
	0 as drvScore,
	@drvNFC_Month as drvNFC_Month, --negative feedback count
	@drvNFC_Year as drvNFC_Year

from  tblTripFeedback as t1
left outer join contacts t2 on contid = tripCode
left outer join tblCustomer t3 on custCode = custId
where t1.id = @feedbackCode