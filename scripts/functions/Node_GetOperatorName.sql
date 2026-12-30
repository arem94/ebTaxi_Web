Create  FUNCTION [dbo].[Node_GetOperatorName]  (@opCode int)
RETURNS varchar(50)  AS  
BEGIN 
	declare @opName varchar(50) = null

	select @opName = User04 from  ManageTaxi.dbo.users where User01 = @opCode

	return @opName
END
