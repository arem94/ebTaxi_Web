Create proc [dbo].[Node_Api_Panel_Car_Line]
@CarCode int
as
begin

	select 
	khatId as lineCode,
	khName as lineName,
	khat2 as driverCode,
	dbo.Node_2DateTime(fromDate,null) as fromDate,
	dbo.Node_2DateTime(toDate,null) as toDate,
	sharh as description,
	CarId as carCode
	from CarKhat left outer join Khat on khCode = khatId where CarId = @CarCode

end