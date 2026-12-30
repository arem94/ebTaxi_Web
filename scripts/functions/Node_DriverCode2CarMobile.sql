Create FUNCTION [dbo].[Node_DriverCode2CarMobile] (@driverCode int)
RETURNS Varchar(11)  AS  
BEGIN 
	Declare @Result varchar(11)

	if(isnull(@driverCode,0) > 0)
	begin
		select @Result = mobile from Drivers where parNo = dbo.Node_DriverCode2SmartCode(@driverCode)
		set @Result = dbo.Node_NormalizePhone(@Result)
    end

	Return @Result
END