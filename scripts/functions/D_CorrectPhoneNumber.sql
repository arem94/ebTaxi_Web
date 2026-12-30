Create FUNCTION [dbo].[CorrectPhoneNumber](@phone varchar(20) )
RETURNS varchar(11)
AS
BEGIN
   return dbo.RemoveFirstZero(@phone) 
END

