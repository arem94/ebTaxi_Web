Create proc [dbo].[Node_Api_Panel_Shift_Group_Delete]
@userCode int,
@shiftGroupCode int
as
begin
	update tblShiftGroups set 
		archiveDate = getDate(),
		archiveUser = @userCode 
		where id = @shiftGroupCode

	select 1 as status ,'با موفقیت آرشیو شد' as msg

end
