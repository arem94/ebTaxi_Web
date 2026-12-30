Create procedure [dbo].[Node_Api_Core_Chat_Send]
@userCode int,
@roomCode uniqueIdentifier,
@msg nvarchar(500),
@chanel nvarchar(50)
AS
BEGIN
	declare @rId int 
	declare @mId int 
	declare @mCode int 
	declare @mName varchar(50 )

	declare @lastMsgNum int
	
		
	select @rId = rId
	from tblChatRoom
	where rCode = @roomCode

	select top 1 @lastMsgNum = msgNum
	from tblChat
	where rId = @rId
	order by cId desc

	select @mId = mId,@mName = mName,@mCode = mCode from tblChatMember
	where rId = @rId
	and pChanel = @chanel
	and mCode = @userCode
	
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
           ,isnull(@lastMsgNum,0)+1
           ,@rId)

	update tblChatMember set notSeen  = isnull(notSeen,0)+1,lastSeenTime = GetDate() where rId = @rId and mCode <> @mId 
	update tblChatRoom set lastMsgTime = getDate() where rId = @rId
	declare @cId int = @@identity

	declare @message varchar(max) 
	set @message = (select  cId,msg,saveDate,deliverDate,seenDate,@mName as senderName,@mCode as sender,
	cast (0 as bit) as isSelf ,msgNum,@roomCode as roomCode
	from tblChat where cId =  @cId for json path,without_array_wrapper)

	set @message =  (select 1 as type ,JSON_QUERY(@message) as result for json path,without_array_wrapper)

	 INSERT INTO [dbo].[tblPush]
           ([receiver]
           ,[msgText]
           ,[sendTime]
           ,[deliverTime]
           ,[ttl]
           ,[chanel]
           ,[seenTime])
	select mCode,@message,GETDATE(),null,700,pChanel,null from tblChatMember where rId = @rId
	and not (pChanel = @chanel and mCode = @userCode)
	
	
	select mCode,@msg,GETDATE(),null,700,pChanel,null from tblChatMember where rId = @rId
	and not (pChanel = @chanel and mCode = @userCode)

	select  cId,msg,saveDate,deliverDate,seenDate,@mName as senderName,@mCode as sender,
	cast (1 as bit) as isSelf ,msgNum
	from tblChat where cId =  @cId

end

