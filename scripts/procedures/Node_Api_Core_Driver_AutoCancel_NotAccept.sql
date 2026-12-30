Create Proc [dbo].[Node_Api_Core_Driver_AutoCancel_NotAccept]
as
begin
	declare @periodTimeCancel int 
	declare @periodTimeCancellVoip int 

	select @periodTimeCancel = periodTimeCancel from  Savabet 

	select @periodTimeCancel = periodTimeCancel, @periodTimeCancellVoip = periodTimeCancellVoip from  Savabet 
	declare @dateAllowed char(10) = dbo.Node_2ShamsiDate(DateAdd(MINUTE,-@periodTimeCancel,getDate()))
	declare @today char(10) = dbo.Node_2ShamsiDate(getDate())
	declare @timeAllowed char(10) = dbo.Node_2Time(DateAdd(MINUTE,-@periodTimeCancel,getDate()))
	declare @timeNow char(10) = dbo.Node_2Time(getDate())

	create table #findConsumingTrip (
		tripCode int
	)

	insert into #findConsumingTrip (tripCode) 
	select contid  from  Contacts
	left outer join Stations on stCode = stid
	where contDate <= @dateAllowed
	and ContTime <= @timeAllowed
	and taxiCode is null
	and status <> 6
	and isnull(finished ,0) = 0
	and enableForCancelAuto = 1
	
	update Contacts set [status] = 6,
	[dest] = 'کنسل خودکار به علت زمان بر شدن',
	[Finished] = 1,
	[Finishdate] = @today,
	[FinishTime] = @timeNow 
	where contid in (select tripCode from #findConsumingTrip)

	insert into tblSms (receiver,msgText)
	select moshzone,'با عرض پوزش سفر شما به دلیل زمان بر شدن لغو گردید' from #findConsumingTrip
	left outer join ContactsTemp on contId = tripCode 
	left outer join Moshtarek on moshCode = moshId 

	update t1 set t1.status = t2.status,t1.finished = t2.finished
	from (select top 1000 * from ContactsTemp order by contid desc) t1
	left outer join Contacts t2 on t1.contid = t2.contid
	where isnull(t1.Finished ,0) <> isnull(t2.Finished ,0) and t1.status <> t2.status

	DROP TABLE #findConsumingTrip;


	
end