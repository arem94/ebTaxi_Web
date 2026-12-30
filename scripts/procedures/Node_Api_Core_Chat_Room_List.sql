Create procedure [dbo].[Node_Api_Core_Chat_Room_List]
@userCode int,
@chanel varchar(50),
@searchTerm varchar(50)
AS
BEGIN
	select top 100  rName,refrenceCode,notSeen,lastMsgTime,roomType,tblChatRoom.rCode as roomCode
	from tblChatMember 
	left outer join tblChatRoom on tblChatMember.rId = tblChatRoom.rId
	where pChanel = 'panel'
--	and lastMsgTime is not null
	order by lastMsgTime desc
end
