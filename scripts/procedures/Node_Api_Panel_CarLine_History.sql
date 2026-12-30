Create proc Node_Api_Panel_CarLine_History
@carCode int,
@userCode int
as
begin

	select 
		carId as carCode,
		khatId as lineCode,
		khName as lineName,
		khat2 as driverCode,
		fromDate as fromDateStr,
		toDate as toDateStr, 
		dbo.Node_2DateTime(fromDate,null) as fromDate,
		dbo.Node_2DateTime(toDate,null) as toDate,
		Sharh as [desc] 
	from  CarKhat 
	left outer join Khat on KhatId = Khat.KhCode
	where CarId = @carCode
end

