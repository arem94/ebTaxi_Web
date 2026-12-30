Create Proc [dbo].[Node_Api_Core_Driver_AutoExit_NotAccept]
as
begin
	declare @allowedTripCountNotAccept int 
	select @allowedTripCountNotAccept = isnull(allowedTripCountNotAccept,10) from Savabet

	create table #findFirstPriority (
		RowId int,
		sendTo int)

	insert into #findFirstPriority (RowId,sendTo) 
	SELECT
		ROW_NUMBER() OVER (ORDER BY sendTo) AS RowId,
		sendTo
		FROM tblTripAlarm  
		WHERE policy = '1'
		AND isnull(sendTo,'NOT_FIND') <> 'NOT_FIND';

	declare @drvCodeTemp INT;
	
	-- اجرای حلقه برای هر ردیف
	DECLARE @RowCount INT = (SELECT COUNT(*) FROM #findFirstPriority);
	DECLARE @CurrentRow INT = 1;
	
	WHILE @CurrentRow <= @RowCount
	BEGIN
	    SELECT @drvCodeTemp = sendTo
	    FROM #findFirstPriority
	    WHERE RowId = @CurrentRow;
	
		declare @stCode int
		declare @StrInDate char(10)
		declare @StrInTime char(8)
		declare @strIn datetime2(7)

		declare @notAccept int
		declare @allNotif int

		select @stCode = StationCode,@StrInDate = StrIndate,@StrInTime = StrInTime , @strIn = dbo.Node_2DateTime(StrIndate,StrInTime) from StRegister where taxiCode = @drvCodeTemp and StroutDate is Null 
		select 
			@notAccept = sum(case when isnull(a.taxiCode,0) <> a.sendTo then 1 else 0 end),
			@allNotif = count(*) 
		from (
		select id,taxiCode,sendTo from tblTripAlarmLogs
		left outer join contacts on tripCode = contId 
		where sendTo = concat(@drvCodeTemp,'') and policy = '1'
			and processTime > @strIn
		) as a

		if(isnull(@notAccept,0) >= @allowedTripCountNotAccept )
		begin
			declare @currentTime datetime2(7) = getDate()
			declare @anHourLaterTime datetime2(7) = dateadd(hour,1,getDate())

			INSERT INTO [dbo].[LockTaxi]
				   ([TLCode]
				   ,[TLFromDate]
				   ,[TLFromTime]
				   ,[TLToDate]
				   ,[TLToTime]
				   ,[TLSharh]
				   ,[TLArc]
				   ,[LUser]
				   ,[LType]
				   ,[Tkhat]
				   ,[WebUpdate]
				   ,[carCode]
				   ,[smartCode])
			 select 
					taxiCode
				   ,dbo.Node_2ShamsiDate(@currentTime)
				   ,dbo.Node_2Time(@currentTime)
				   ,dbo.Node_2ShamsiDate(@anHourLaterTime)
				   ,dbo.Node_2Time(@anHourLaterTime)
				   ,'به دلیل عدم قبول سفر تا 1 ساعت قفل شدید'
				   ,0
				   ,0
				   ,1
				   ,lineCode
				   ,1
				   ,carCode
				   ,smartCode
				from StRegister
				where StrOutDate is null and TaxiCode=@drvCodeTemp
			

			update StRegister set Rezerved=0,StrOutDate=dbo.FN_MiladiToShamsi(GETDATE())
				,StrOutTime=convert(char(8),CONVERT(time,GETDATE()))
				,ExitType=10
				where StrOutDate is null  and TaxiCode=@drvCodeTemp
				
			 
			 
			update StRegisterTemp set Rezerved=0,StrOutDate=dbo.FN_MiladiToShamsi(GETDATE())
				,StrOutTime=convert(char(8),CONVERT(time,GETDATE()))
				,ExitType=10
				where StrOutDate is null  and TaxiCode=@drvCodeTemp


		end
	
	    SET @CurrentRow = @CurrentRow + 1;
	END

	DROP TABLE #findFirstPriority;

	update StRegister set 
	StrOutDate = dbo.Node_2ShamsiDate( getDate()),
	StrOutTime = dbo.Node_2Time( getDate()),
	ExitType=10
	where regTime < DATEADD(HOUR,-15,getDate())
	and StrOutDate is null
	
end



