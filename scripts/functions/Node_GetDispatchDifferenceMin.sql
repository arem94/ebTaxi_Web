Create FUNCTION [dbo].[Node_GetDispatchDifferenceMin] ( @tripCode int)  
RETURNS varchar(max)
AS  
BEGIN 

	
  declare @sendTime datetime2(7)

  select @sendTime=dbo.Node_2DateTime(sendDate ,sendTime) from ContactsTemp where ContId=@tripCode

   Return datediff(MINUTE,@sendTime,getDate())
END