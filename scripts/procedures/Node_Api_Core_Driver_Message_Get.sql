Create proc [dbo].[Node_Api_Core_Driver_Message_Get]
AS
BEGIN
		exec dbo.Node_Api_Core_TripAlarm_Check

		select top 1000 
			msgId,
			receiver,
			case when msgText is null then dbo.Node_GetPushMessage(tripcode,null,receiver,null,[policy]) else msgText end as msgText,
			sendTime,
			deliverTime,
			ttl,
			chanel,
			seenTime 
		from tblPush
		where deliverTime is null 
		and DateAdd(SECOND,ttl,sendTime)>GetDATE()
		and chanel = 'driver'
		order by msgId 
END


