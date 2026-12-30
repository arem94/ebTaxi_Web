Create proc [dbo].[Node_Api_Panel_Driver_Sign_Out]
@natCode nvarchar(10),
@smartCode int,
@ownerCode int
as
begin
	update DrvCar set deviceId = null where drvCarAutoId = @ownerCode
	declare @driverCode int 
	if(isnull(@smartCode ,0) = 0)
	begin
		select @smartCode = drvCode from drvCar where drvCarAutoId = @ownerCode
	end
	set @driverCode = dbo.Node_Smartcode2DriverCode(@smartCode)

	select 'با موفقیت خارج گردید' as msg,1 as status,@driverCode as driverCode
end


