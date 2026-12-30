Create proc [dbo].[Node_Api_Driver_CancelTypes](
    @tripCode int,
    @driverCode int
)
as
begin
	select [type],[id] from  CancelType order by Priority asc
end