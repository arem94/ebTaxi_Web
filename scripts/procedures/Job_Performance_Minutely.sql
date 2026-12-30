Create PROCEDURE [dbo].[Job_Performance_Minutely]
AS
BEGIN

	SET NOCOUNT ON;

	--ثبت table block ها
	INSERT INTO ebLogs.dbo.BlockingLog
	(
		SessionId,
		BlockingSessionId,
		WaitType,
		WaitTimeMs,
		Status,
		Command,
		DatabaseName,
		HostName,
		ProgramName,
		LoginName,
		CpuTimeMs,
		TotalElapsedMs,
		Reads,
		Writes,
		LogicalReads,
		OpenTransactionCount,
		SqlText
	)

	SELECT

	r.session_id,

	r.blocking_session_id,

	r.wait_type,

	r.wait_time,

	r.status,

	r.command,

	DB_NAME(r.database_id),

	s.host_name,

	s.program_name,

	s.login_name,

	r.cpu_time,

	r.total_elapsed_time,

	r.reads,

	r.writes,

	r.logical_reads,

	s.open_transaction_count,

	t.text

	FROM sys.dm_exec_requests r

	JOIN sys.dm_exec_sessions s
	ON r.session_id=s.session_id

	CROSS APPLY sys.dm_exec_sql_text(r.sql_handle)t

	WHERE

	r.blocking_session_id<>0
	AND r.session_id>50;
	
	exec [dbo].[Node_Api_Core_SMS_Price_MiddleTime]
	exec [dbo].[Node_Api_Core_Driver_AutoExit_NotAccept] 
	exec [dbo].[Node_Api_Core_Driver_AutoExit_NotInStation]
	exec [dbo].[Node_Api_Core_Driver_AutoCancel_NotAccept]
	exec [dbo].[Node_Api_Core_Identifying_Faulty_Conversations]
	exec [dbo].[Node_Api_Core_Driver_Auto_FinishedTrip]



	
declare @7MinLatter char(8) = dbo.Node_2Time(dateadd(minute,5,getDate()))
declare @currentTime char(8) = dbo.Node_2Time(getDate())
declare @tripIds table (tripCode int)

INSERT INTO @tripIds (tripCode)
select contid
from  contacts where status = 2 
and contTime < @7MinLatter
and contTime > @currentTime

DECLARE @Counter INT = 0;
			 			
WHILE @Counter < (select Count(*) from @tripIds)
BEGIN
	SET @Counter += 1;
	declare @_currentTripCode int
	select @_currentTripCode = tripCode from (select ROW_NUMBER() over (order by tripCode desc) as rowId,tripCode as tripCode from @tripIds) as a where @counter = rowId

	declare @stCode int 
	declare @carType int 
	declare @eshterak int 
	declare @custMobile varchar(15)
	select @stCode = stCode,@carType = CarType,@eshterak = EshCode,@custMobile  = mobile from Contacts where contid = @_currentTripCode

	update Contacts set status = 0 where contid = @_currentTripCode
	update ContactsTemp set status = 0 where contid = @_currentTripCode

	exec dbo.Node_Api_Core_TripAlarm_Insert 
					@tripCode = @_currentTripCode,
					@stCode = @stCode,
					@tripType = @carType ,
					@eshCode = @eshterak
	insert into tblOutputCall (ivrName, phoneNumber,driverCode) values ('RES_START',@custMobile,@_currentTripCode)

end

END


