Create proc [dbo].[Node_Api_Panel_Driver_Return2Turn]
@userCode int
,@tripCode int
AS
BEGIN

	declare @_driverCode int
	select @_driverCode = taxiCode from  Contacts where contId = @tripCode
	exec [dbo].[Node_Api_Core_Driver_Return2FirstTurn] @_driverCode,@tripCode,3,@userCode
	select 1 as status ,'با موفقیت به اولویت بازگشت' as msg

end

