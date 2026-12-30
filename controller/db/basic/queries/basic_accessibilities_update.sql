update tblAccessibilities set 
	title = @title,
	[description] = @description,
	price = @price,
	withoutDestination = @withoutDestination,
	stopTimeMin = @stopTimeMin,
	fromDistance = @fromDistance,
	toDistance = @toDistance,
	forceStartTime = @forceStartTime,
	forceEndTime = @forceEndTime,	
	classCode = @classCode,
	sortOrder = @sortOrder,
	fromPrice = @fromPrice,
	showOperator = @showOperator,
	showDriver = @showDriver,
	toPrice = @toPrice
where id = @id
