Create proc [dbo].[Node_Api_Panel_Car_Owner]
@carCode int,
@onlyActive bit = 1
as
begin

	select
	parNo as smartCode,
	[Name] as firstName,
	Family as lastName,
	NatCode as natCode,
	Mobile as mobile,
	dbo.Node_2DateTime( FromDate,'' )as fromDate,
	dbo.Node_2DateTime( Todate,'' )as toDate,
	drvCarAutoId as drvCarCode,
	--dbo.Node_isDriverLock_BySmartCode(parNo) as isLock,
	type 
	from DrvCar 
	left outer join Drivers on DrvCar.DrvCode = Drivers.ParNo
	where Carcode = @carCode
	and (Todate is null 	or toDate = '1   /  /  ' or  @onlyActive = 0)
	
end