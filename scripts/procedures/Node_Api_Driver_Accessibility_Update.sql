Create procedure [dbo].[Node_Api_Driver_Accessibility_Update]
@carCode int,
@driverCode int,
@smartCode int,
@accessibilityCode int,
@isEnable tinyint

as
BEGIN
	declare @recordId int
	declare @ownerCode int

	select @ownerCode = drvCarAutoId from DrvCar
	where DrvCode = @smartCode
	and CarCode = @carCode 
	and (Todate is null or toDate = '1   /  /  ')

	select @recordId = id from tblAccessibilityOwner 
	where accessibilityCode = @accessibilityCode
	and  ownerCode = @ownerCode
	
	insert into ebLogs.dbo.tblAccessibilityOwner  
			(ownerCode,
			accessibilityCode,
			isEnable,
			saveTime) 
	values 
			(@ownerCode,
			@accessibilityCode,
			@isEnable,
			getDate())

	if(isnull(@recordId,0)=0)
	begin
		insert into tblAccessibilityOwner 
			(ownerCode,
			accessibilityCode,
			isEnable,
			saveTime) 
		values 
			(@ownerCode,
			@accessibilityCode,
			@isEnable,
			getDate())


		
	end
	else
	begin
							
		update tblAccessibilityOwner 
		set	isEnable = @isEnable,
		saveTime = getDate()
		where ownerCode = @ownerCode
		and accessibilityCode = @accessibilityCode

	end
END


