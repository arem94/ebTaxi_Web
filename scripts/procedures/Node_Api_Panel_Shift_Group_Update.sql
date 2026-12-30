
Create proc [dbo].[Node_Api_Panel_Shift_Group_Update]
@userCode int,
@shiftGroupName varchar(100),
@maxMemberCount int,
@shiftGroupCode int
as
begin
	update tblShiftGroups set 
		shiftGroupName = @shiftGroupName,
		maxMemberCount = @maxMemberCount
		where id = @shiftGroupCode

	select 1 as status ,'با موفقیت به روز شد' as msg

end