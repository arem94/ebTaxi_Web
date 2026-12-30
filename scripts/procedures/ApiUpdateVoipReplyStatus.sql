Create proc [dbo].[ApiUpdateVoipReplyStatus]
@serviceCode int =0
,@actionCode varchar(100)
,@replyStatus varchar(100)
,@BackStatus int OUTPUT
AS
BEGIN
  set @BackStatus=0

  if @BackStatus=0 
  begin
    if (@serviceCode<>0)
	begin
      update CancellVoipHistory set reply=@replyStatus,replyDate=dbo.FN_MiladiToShamsi(GETDATE())
    	,replyTime=convert(char(8),CONVERT(time,GETDATE())) 
	   where ContCode=@serviceCode
      if( @replyStatus=1)
	  begin
          update Contacts set 
		  status=6
		  ,CancellVoipStatus=@replyStatus
		  ,finished=1
		  ,dest='سرویس شما از طریق تماس تلفن گویا با مهمان کنسل شد '
		   where ContId=@serviceCode

		  exec Node_Api_Core_TripAlarm_Cancel @serviceCode

      end 
      else
	  begin
          update Contacts set CancellVoipStatus=@replyStatus where ContId=@serviceCode

      end 
	end
	else
	begin
      update CancellVoipHistory set reply=@replyStatus,replyDate=dbo.FN_MiladiToShamsi(GETDATE())
      ,replyTime=convert(char(8),CONVERT(time,GETDATE())) 
	  where actionCode=@actionCode
     
      if( @replyStatus=1)
      begin
	    declare @s int
	    select @s= ContCode from CancellVoipHistory where actionCode=@actionCode
        update Contacts set 
		status=6
		,CancellVoipStatus=@replyStatus 
	    ,finished=1
		,dest='سرویس شما از طریق تماس تلفن گویا با مهمان کنسل شد '
		where ContId=isnull(@s,0)
		exec Node_Api_Core_TripAlarm_Cancel @serviceCode

      end 
      else
      begin
	    select @s= ContCode from CancellVoipHistory where actionCode=@actionCode
        update Contacts set CancellVoipStatus=@replyStatus where ContId=isnull(@s,0)
      end 

	end
    set @BackStatus=1
  end
   return  
END
