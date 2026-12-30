Create proc [dbo].[Node_Api_Panel_Shift_Group_Add]
@userCode int,
@shiftGroupName varchar(100),
@maxMemberCount int
as
begin
	insert into tblShiftGroups (shiftGroupName,maxMemberCount,createUser)
	values (@shiftGroupName,@maxMemberCount,@userCode)

	select 1 as status ,'با موفقیت افزوده شد' as msg

end