Create proc [dbo].[Node_Api_Panel_Shift_Group]
@userCode int
as
begin

	select 
	id as shiftGroupCode,
	shiftGroupName,
	createDate,
	archiveDate,
	maxMemberCount,
	(select count(*) from  tblShiftGroupDrv where shiftGroupCode = tblShiftGroups.id and archiveDate is null)  as memberCount
	from tblShiftGroups
	where archiveDate is null
end

