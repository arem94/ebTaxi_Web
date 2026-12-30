Create proc [dbo].[Node_Api_Driver_Profile_Birthday_Update]
 @driverCode int
,@smartCode int
,@carCode int
,@birthday varchar(10)
AS
BEGIN
	
	UPDATE Drivers set BDate = @birthday where parNo = @smartCode	
	select 
		1 as [status],
		@birthday as msg
END