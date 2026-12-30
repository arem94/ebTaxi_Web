Create  procedure [dbo].[Node_Api_Core_Chat_List]
@roomCode uniqueIdentifier,
@userCode int,
@lastMsgNum int,
@chanel nvarchar(50)
AS
BEGIN
	select cId,msg,saveDate,deliverDate,seenDate,mName as senderName,tblChatMember.mCode as sender,
	case when @userCode = tblChatMember.mCode and pChanel = @chanel then  cast(1 as bit) else cast(0 as bit) end as isSelf ,msgNum
	from tblChat
	left outer join tblChatRoom on tblChat.rId = tblChatRoom.rId
	left outer join tblChatMember on tblChat.mId = tblChatMember.mId
	where rCode = @roomCode
		declare @rId int
	select @rId = rId from tblChatRoom where rCode = @roomCode
	update tblChatMember set notSeen = 0 
	where  mCode = @userCode and rId = @rId
end
