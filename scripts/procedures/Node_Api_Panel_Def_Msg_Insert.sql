Create proc [dbo].[Node_Api_Panel_Def_Msg_Insert]
@msg varchar(100),
@tripStatus int,
@msgType int,
@userCode int
as
begin
	insert into tblDefMsgs
	(msg,msgType,tripStatus)
	values 
	(@msg,@msgType,@tripStatus)
	select 'با موفقیت افزوده گردید' as msg,1 as status

end
