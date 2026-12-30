Create proc [dbo].[Job_Performance_Daily]
AS
BEGIN
	truncate table tblpush
	truncate table tblSocketLogs 
	truncate table androidmes 
	delete from tblTripAlarmLogs where saveTime < DATEADD(day,-3,getDate())
	truncate table tblTripPriorityAlarms

	declare @today char(10) = dbo.Node_2ShamsiDate(getDate())
	declare @yesterday char(10) = dbo.Node_2ShamsiDate(DateAdd(Day,-1,getDate()))
	declare @timeNow char(8) = dbo.Node_2Time(getDate())

	update Contacts set Finished = 1 ,Finishdate = @today, FinishTime = @timeNow ,MabSer = 1000000
	where isnull(Finished,0) = 0 and ContDate < @yesterday and status = 1 
END