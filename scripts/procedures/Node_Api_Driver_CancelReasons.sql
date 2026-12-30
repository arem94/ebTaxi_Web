Create proc [dbo].[Node_Api_Driver_CancelReasons]
as
begin
	select id,[type] from CancelType
end