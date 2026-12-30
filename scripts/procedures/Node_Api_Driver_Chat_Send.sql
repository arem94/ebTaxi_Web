Create procedure [dbo].[Node_Api_Driver_Chat_Send]
@driverCode int,
@roomCode uniqueIdentifier,
@msg nvarchar(500)
AS
BEGIN
	declare @rId int 
	declare @mId int 

	declare @lastMsgNum int
	
	select top 1 @rId = tblChatRoom.rId,@lastMsgNum = msgNum
	from tblChat
	left outer join tblChatRoom on tblChat.rId = tblChatRoom.rId
	where rCode = @roomCode
	order by cId desc

	select @mId = mId from tblChatMember
	left outer join tblChatRoom on tblChatMember.rId = tblChatRoom.rId
	where rCode = @roomCode
	and pChanel = 'driver'
	and mCode = @driverCode
	
	INSERT INTO [dbo].[tblChat]
           ([msg]
           ,[saveDate]
           ,[deliverDate]
           ,[seenDate]
           ,[mId]
           ,[msgNum]
           ,[rId])
     VALUES
           (@msg
           ,getDate()
           ,null
           ,null
           ,@mId
           ,@lastMsgNum+1
           ,@rId)
	
	
	 INSERT INTO [dbo].[tblPush]
           ([receiver]
           ,[msgText]
           ,[sendTime]
           ,[deliverTime]
           ,[ttl]
           ,[chanel]
           ,[seenTime])
	 select mCode,@msg,GETDATE(),null,700,pChanel,null from tblChatMember where rId = @rId 
	 and not (pChanel = 'driver' and mCode = @driverCode)

end

