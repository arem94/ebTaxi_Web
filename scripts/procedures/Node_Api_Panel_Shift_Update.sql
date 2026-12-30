Create proc [dbo].[Node_Api_Panel_Shift_Update]
@userCode int,
@shiftCode int,
@shiftName varchar(50),
@maxGroupCount int,
@startTime time,
@endTime time,
@stCode int,
@lineCode int
as
begin

	update tblShiftHeader set 
	shiftName = @shiftName,
	maxGroupCount = @maxGroupCount,
	startTime = @startTime,
	endTime = @endTime,
	stCode = @stCode,
	lineCode = @lineCode
	where id = @shiftCode
	
	select 1 as status ,'با موفقیت ویرایش شد' as msg

end
