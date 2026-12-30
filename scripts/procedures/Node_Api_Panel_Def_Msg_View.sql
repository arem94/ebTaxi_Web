Create proc [dbo].[Node_Api_Panel_Def_Msg_View]
@msgType int,
@userCode int = 0
as
begin


	select msg,
	tripStatus,
	id,
	dbo.GetTripStatusStr(tripStatus) as tripStatusStr
	from tblDefMsgs
	where msgType = @msgType
end
