Create proc [dbo].[Node_Api_Panel_Shifts]
@userCode int
as
begin

	select 
		id as shiftCode,
		shiftName,
		startTime,
		endTime,
		maxGroupCount,
		tblShiftHeader.lineCode,
		tblShiftHeader.stCode,
		stName,
		khName as lineName
	from tblShiftHeader
	left outer join stations on tblShiftHeader.stCode= stId 
	left outer join khat on tblShiftHeader.lineCode = khCode
	where archiveDate is null
end