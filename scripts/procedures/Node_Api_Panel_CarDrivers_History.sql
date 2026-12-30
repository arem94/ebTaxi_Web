Create proc Node_Api_Panel_CarDrivers_History
@carCode int,
@userCode int
as
begin
	select 
		carCode,
		DrvCode as smartCode,
		name as firstName,
		family as lastName,
		fromDate as fromDateStr,
		ToDate as toDateStr,
		NatCode as natCode,
		Mobile as mobile,
		type,
		drvCarAutoId 

	from  drvCar
	left outer join Drivers on drvCode = Drivers.ParNo
	where carCode = @carCode
	
end