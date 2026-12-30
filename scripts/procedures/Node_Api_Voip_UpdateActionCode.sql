
Create  proc [dbo].[Node_Api_Voip_UpdateActionCode]
@tripCode int =0
,@actionCode varchar(100)
AS
BEGIN
  
     update CancellVoipHistory set actionCode=@actionCode
	 where ContCode=@tripCode
     select 1 as [status],'' as msg

END