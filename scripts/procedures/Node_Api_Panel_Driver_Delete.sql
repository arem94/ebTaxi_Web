Create  proc [dbo].[Node_Api_Panel_Driver_Delete]
@smartCode int
as
begin
		delete from Drivers where ParNo = @smartCode
end