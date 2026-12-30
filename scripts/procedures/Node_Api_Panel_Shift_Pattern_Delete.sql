Create proc [dbo].[Node_Api_Panel_Shift_Pattern_Delete]
@userCode int,
@patternCode int
as
begin
	delete from tblShiftPattern where id = @patternCode
		select 1 as status ,'با موفقیت حذف گردید شد' as msg
end
