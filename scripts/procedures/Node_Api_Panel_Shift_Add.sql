Create proc [dbo].[Node_Api_Panel_Shift_Add]
@userCode int,
@shiftName varchar(50),
@maxGroupCount int,
@startTime time,
@endTime time,
@lineCode int,
@stCode int
as
begin

	insert into tblShiftHeader (shiftName,maxGroupCount,startTime,endTime,createUser,createDate,lineCode,stCode)
	values (@shiftName,@maxGroupCount,@startTime,@endTime,@userCode,getDate(),@lineCode,@stCode) 
	
	select 1 as status ,'با موفقیت افزوده شد' as msg

end
