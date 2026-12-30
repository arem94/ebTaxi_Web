Create proc [dbo].[Node_Api_Core_Set_Message_Deliver]
@msgId int
AS
BEGIN


	declare @now datetime2(7) = GetDATE()

	DELETE FROM [dbo].tblPush   WITH (ROWLOCK, READPAST) 
	OUTPUT 
		deleted.receiver
		,deleted.msgText
		,deleted.sendTime
		,case when deleted.msgId = @msgId then @now else null end
		,deleted.ttl
		,deleted.chanel
		,deleted.seenTime
		,deleted.[policy]
		,deleted.tripCode
	INTO [EbLogs].[dbo].[tblPush]
	where msgId = @msgId
	or DateAdd(SECOND,ttl,sendTime)<@now
	or receiver is null	 
		

END