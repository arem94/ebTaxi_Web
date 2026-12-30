Create proc [dbo].[Node_Api_Core_Customer_Message_Send]
@receiver varchar(500),
@msgText varchar(max),
@ttl int
AS
BEGIN

	 INSERT INTO [dbo].[tblPush]
           ([receiver]
           ,[msgText]
           ,[sendTime]
           ,[deliverTime]
           ,[ttl]
           ,[chanel]
           ,[seenTime])
     VALUES
           (@receiver
           ,@msgText
           ,GETDATE()
           ,null
           ,@ttl
           ,'customer'
           ,null)
		
END
