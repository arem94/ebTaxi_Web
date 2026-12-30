Create proc [dbo].[Node_Api_Core_Customer_Message_Get]
AS
BEGIN
		select * from tblPush
		where deliverTime is null 
		and DateAdd(SECOND,ttl,sendTime)>GetDATE()
		and chanel = 'customer'
END


