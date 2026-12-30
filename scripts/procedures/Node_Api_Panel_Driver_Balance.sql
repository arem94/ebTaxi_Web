Create proc [dbo].[Node_Api_Panel_Driver_Balance]
@userCode int =0,
@driverCode int
as
begin

	select	
		dbo.getCurrencyUnit()    as currencyUnit,
		dbo.getCurrencyExchangeRate() as exchangeRate, 
		@driverCode as driverCode,
		carId as carCode,
		dbo.Node_GetDriverName(@driverCode)   as driverName,	
		isnull(Ph,0) ph,
		isnull(P2,0) p2,
		isnull(P3,0) p3,
		isnull(Piran, 0) pIran,
		concat(isnull(P2,0),' ',isnull(Ph,0),' ',isnull(P3,0),' - ',isnull(Piran, 0) ) as plaqueStr,
		isnull(dbo.GetDriverCreditPrice(@driverCode,carId),0)*10 as balance
	from carKhat 
	left outer join Khodro on(Khodro.id=CarId)
	where khat2 = @driverCode and CarId = dbo.Node_DriverCode2CarCode(@driverCode)

end


