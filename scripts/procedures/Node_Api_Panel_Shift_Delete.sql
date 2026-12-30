Create proc [dbo].[Node_Api_Panel_Shift_Delete]
@userCode int,
@shiftCode int
as
begin
	update tblShiftHeader set 
	archiveDate = getDate(),
	archiveUser = @userCode
	where id = @shiftCode
	
	select 1 as status ,'با موفقیت آرشیو شد' as msg

end

