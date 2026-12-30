
Create FUNCTION [dbo].[Node_GetDriverPhoneNumber]  (@driverCode int)
RETURNS varchar(50)  AS  
BEGIN 
	return [dbo].[Node_DriverCode2CarMobile] (@driverCode)

END