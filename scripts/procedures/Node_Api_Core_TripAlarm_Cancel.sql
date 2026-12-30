Create proc [dbo].[Node_Api_Core_TripAlarm_Cancel]
@tripCode int
AS
BEGIN
	
		INSERT INTO [dbo].[tblTripAlarmLogs]
           ([tripCode]
           ,[policy]
           ,[processTime]
           ,[sendTo]
           ,[saveTime]
           ,[stCode])
		SELECT
			tripCode 
			,policy
			,processTime
			,sendTo
			,saveTime
			,stCode
			FROM tblTripAlarm  
			where 
			tripCode = @tripCode

		delete FROM tblTripAlarm  
		where tripCode = @tripCode

		INSERT INTO [dbo].[tblPush]
           ([receiver]
           ,[msgText]
           ,[sendTime]
           ,[ttl]
           ,[chanel]
            )

		select [value] as sendTo,
		concat('{"type":4,"result":',@tripCode,'}') as msg,
		GETDATE() as saveTime,
		10 as ttl,
		'driver' as chanel
		from tblTripAlarmLogs 
		CROSS APPLY STRING_SPLIT(sendTo, ',')

		where sendTo is not null
		and sendTo <> 'NOT_FIND'
		and tripCode = @tripCode


    declare @taxicode int
    declare @maghsad varchar(70)

	select 
	@taxicode=isnull(taxicode,0),
	@maghsad=maghsad
	from Contacts 
	where contId =@tripCode
	and status = 6

	INSERT INTO [dbo].[tblPush]
           ([receiver]
           ,[msgText]
           ,[sendTime]
           ,[deliverTime]
           ,[ttl]
           ,[chanel]
           ,[seenTime])
     VALUES
           (@Taxicode
           ,(select 3 as type ,'سرويس شما به مقصد '+@maghsad+' کنسل شد ' as msg for json path,without_array_wrapper)
           ,GETDATE()
           ,NULL
           ,500
           ,'driver'
           ,NULL)

END
