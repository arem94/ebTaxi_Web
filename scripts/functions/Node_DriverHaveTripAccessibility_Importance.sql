
Create FUNCTION [dbo].[Node_DriverHaveTripAccessibility_Importance] (@tripCode int,@driverCode int)  
RETURNS Varchar(100)
AS  
BEGIN 

	declare @smartCode int
	declare @carCode int
	declare @carDrvId int

	select
	@smartCode=smartCode,
	@carCode = carCode
	from tblActiveDriver 
	where driverCode= @driverCode
	and isActive = 1


	select @carDrvId = drvCarAutoId from  drvCar 
	where DrvCode = @smartCode
	and carCode = @carCode
	and isnull(toDate,'1   /  /  ') ='1   /  /  '


	declare @count int = 0

	select @count = count(*) from tblAccessibilityTrip
	left outer join tblAccessibilityOwner on tblAccessibilityOwner.accessibilityCode = tblAccessibilityTrip.accessibilityCode
	and ownerCode = @carDrvId
	left outer join tblAccessibilities on tblAccessibilityTrip.accessibilityCode = tblAccessibilities.id 
	where tripCode = @tripCode
	and
	(
		isnull(isEnable,0) = 0
	)
	and isnull(notImportanceEnable,0) = 1 
	


	declare @status int

	if(@count=0)
		set @status = 1
	else
		set @status = 0

	Return @status

END
