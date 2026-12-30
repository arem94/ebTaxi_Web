Create proc [dbo].[Node_Api_Core_Driver_Message_Send]
@receiver varchar(500),-- taxicode
@msgText varchar(max), 
@ttl int  -- expire time in secend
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
      select [value]
           ,@msgText
           ,GETDATE()
           ,null
           ,@ttl
           ,'driver'
           ,null
	from string_split(@receiver,',')
	
		
END

