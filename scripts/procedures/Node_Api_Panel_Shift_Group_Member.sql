Create proc [dbo].[Node_Api_Panel_Shift_Group_Member]
@userCode int,
@shiftGroupCode int
as
begin
	select shiftGroupCode,driverCode,smartCode from  tblShiftGroupDrv 
	where shiftGroupCode = @shiftGroupCode
	and archiveDate is null

end
