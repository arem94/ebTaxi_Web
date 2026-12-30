
Create FUNCTION [dbo].[Node_DriverMobile2DriverCode] (@driverMobile varchar(11))
RETURNS int  AS  
BEGIN 

  declare @smartCode int
  declare @driverCode int = 0

  select @smartCode = parNo from  drivers where dbo.Node_NormalizePhone(Mobile) = dbo.Node_NormalizePhone(@driverMobile)
  select top 1 @driverCode = driverCode from tblActiveDriver where smartCode = @smartCode 
  order by enterTime desc

  Return  @driverCode

END

