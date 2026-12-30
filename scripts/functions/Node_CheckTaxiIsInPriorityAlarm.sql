Create FUNCTION [dbo].[Node_CheckTaxiIsInPriorityAlarm] (@taxi int,@tirpCode int )
RETURNS int  AS  
BEGIN 
    Declare @Result int=0
	set @Result=0

	select @Result=id from  tblTripAlarmLogs
	where tripCode= @tirpCode 
	and [policy] in('1','2')
	and isnumeric(sendTo)=1
	and @taxi =(case when isnumeric(sendTo)=0 then 0 else cast(sendTo as int) end) 

	if isnull(@Result,0)<>0
	  set @Result=1
    else
	  set @Result=0
   Return  @Result 

END
