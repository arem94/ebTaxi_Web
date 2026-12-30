
Create proc [dbo].[Node_Api_Panel_Shift_Pattern]
@userCode int
as
begin
	select
	tblShiftPattern.id as patternCode,
	shiftCode,
	shiftGroupCode,
	dayNumber,
	shiftName,
	shiftGroupName,
	ISNULL(forceAbsence,0) AS forceAbsence,
	ISNULL(forcePresence,0) AS forcePresence
	from tblShiftPattern
	LEFT OUTER JOIN tblShiftGroups on shiftGroupCode = tblShiftGroups.id
	LEFT OUTER JOIN tblShiftHeader on shiftCode = tblShiftHeader.id
	order by dayNumber 


end
