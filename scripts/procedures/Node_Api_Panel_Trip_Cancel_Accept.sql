Create proc [dbo].[Node_Api_Panel_Trip_Cancel_Accept]
@userCode int =0 ,
@tripCode int = 0
as
begin
 	update tblSupportRequest set finishedTime = getDate(),resultStatus = 2,opCode =@userCode,acceptTime =getDate() where tripCode = @tripCode

	exec [dbo].[Node_Api_Operator_Trip_Cancel] @opCode = @userCode,
	@tripCode = @tripCode ,
	@voipId  = null


end