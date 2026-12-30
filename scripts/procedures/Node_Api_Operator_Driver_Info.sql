Create  proc [dbo].[Node_Api_Operator_Driver_Info]
@driverCode int,
@carCode int,
@smartCode int
AS
BEGIN
	
	
	select dbo.Node_GetDriverName(@driverCode) as driverName,
	dbo.Node_DriverCode2CarMobile(@driverCode) as driverMobile,
	dbo.Node_GetDriverPlaqueStr(@driverCode) as plaque,
	dbo.Node_GetDriverCarTypeStr(@driverCode) as carType,
    concat(dbo.AddSeperator(isnull(dbo.GetDriverCreditPrice(@driverCode,@carCode),0)) ,'تومان') as balanceStr,
	isnull(dbo.GetDriverCreditPrice(@driverCode,@carCode),0)  as balance,

	concat('جهت دانلود برنامه روی لینک کلیک کنید ',driverAppUrl) as driverAppLink,
	case when dbo.Node_isDriverLock(@driverCode) is null then 0 else 1 end as isDriverLock,
	@driverCode as driverCode from Savabet
end     
