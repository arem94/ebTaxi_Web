Create proc [dbo].[Node_Api_Driver_AutoAccept_ChangeStatus]
 @driverCode int =0
,@carCode int 
,@smartCode int = 0
,@autoAcceptStatus int = 0

AS
BEGIN
	declare @tommaro char(10) = dbo.Node_2ShamsiDate(dateAdd(Day,1, getDate()))
	
	update Drivers  set isAutoAcceptEnable=isnull(@autoAcceptStatus,0) where parNo = @smartCode 
	select @autoAcceptStatus as status,'' as msg
	select 1 as status,'' as msg
end


