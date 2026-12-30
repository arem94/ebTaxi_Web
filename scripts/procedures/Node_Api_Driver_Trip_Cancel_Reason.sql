Create proc [dbo].[Node_Api_Driver_Trip_Cancel_Reason]
@tripCode int,
@driverCode int
AS
BEGIN
  declare @sendTime datetime2(7)
  	declare @cancelTypeDrv int = 0
	declare @isTripEdit int = 0
	declare @currentTime time = getDate()

	declare @distance int
	declare @smartCode int 
	select @distance = calcDistance,@smartCode = hoshCode from  Contacts
	where contid  = @tripCode
	declare @isPresence int = 0
	declare @isInPerson int = 0
	select
		@isPresence = isnull(Presence,0),
		@sendTime=dbo.Node_2DateTime(sendDate ,sendTime),
		@cancelTypeDrv = cancelTypeDrv
	from  contactsTemp where contid =@tripCode

	select @isInPerson = 1
	from  tblAccessibilityTrip
	left outer join tblAccessibilities on accessibilityCode = tblAccessibilities.id
	where tripCode = @tripCode and isnull(price,0) >= 0

	select
	id as code,
	type as title,
	isnull(limitShow,0) as limitShow,
	case when limitCount = 0 then 
	dbo.[Node_GetDriverScore](@driverCode,@smartCode)
	else (limitCount-dbo.[Node_SumDriverCancelPerMonth](@driverCode,id)) end
	as cancelCountRemaining,
	[description] 

	from CancelType 
	where 
	 ((isnull(minuteAbleView,0)=0)or(datediff(MINUTE,@sendTime,getDate())<=isnull(minuteAbleView,0)))
	 and @isPresence = 0
	 and (
			isnull(limitShow,0) = 0
			or
			limitCount is null
			or
			([dbo].[Node_GetDriverScore](@driverCode,@smartCode) > 0 and isnull(limitShow,0) = 1 and isnull(limitCount,0) = 0 ) 
			or 
			(dbo.[Node_SumDriverCancelPerMonth](@driverCode,id)<isnull(limitCount,0) and isnull(limitShow,0) = 1 and isnull(limitCount,0) > 0) 
		) 
     and (activeFromTime is null or activeFromTime < @currentTime )		
	 and  (activeToTime is null or activeToTime > @currentTime )
	 and ((editTrip = 1 and  [dbo].[Node_GetDriverEditTripPersent](@driverCode,10) < 40) or isnull(editTrip,0) <> 1)
	 and (isnull(@distance,0) <= isnull(minTripDistance,0) or isnull(@distance,0) >= isnull(maxTripDistance,0))
	 and datediff(MINUTE,@sendTime,getDate())>=isnull(afterMin,0)
	order by Priority

	
	select 'پشتیبانی سفر' as title,'برای درخواست یکی از گزینه های زیر را انتخاب نمایید' as content
end