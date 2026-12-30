Create  proc [dbo].[Node_Api_Panel_Def_Msg_Delete]
@id int,
@userCode int
as
begin
	delete from tblDefMsgs where id = @id
	select 'با موفقیت حذف گردید' as msg,1 as status
end

