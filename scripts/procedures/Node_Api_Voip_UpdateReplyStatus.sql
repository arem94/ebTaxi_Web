
Create proc [dbo].[Node_Api_Voip_UpdateReplyStatus]
	@tripCode int =0
,
	@actionCode varchar(100)
,
	@replyStatus varchar(100)
AS
BEGIN


	if (@tripCode<>0)
	begin
		update CancellVoipHistory set reply=@replyStatus,replyDate=dbo.FN_MiladiToShamsi(GETDATE())
    	,replyTime=convert(char(8),CONVERT(time,GETDATE())) 
	   where ContCode=@tripCode
		if( @replyStatus=1)
	  begin
			update Contacts set 
		  status=6
		  ,CancellVoipStatus=@replyStatus
		  ,finished=1
		  ,dest='سرویس شما از طریق تماس تلفن گویا با مهمان کنسل شد '
		   where ContId=@tripCode

			exec Node_Api_Core_TripAlarm_Cancel @tripCode

		end 
      else
	  begin
			update Contacts set CancellVoipStatus=@replyStatus where ContId=@tripCode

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
			select @s= ContCode
			from CancellVoipHistory
			where actionCode=@actionCode
			update Contacts set 
		status=6
		,CancellVoipStatus=@replyStatus 
	    ,finished=1
		,dest='سرویس شما از طریق تماس تلفن گویا با مهمان کنسل شد '
		where ContId=isnull(@s,0)
			exec Node_Api_Core_TripAlarm_Cancel @tripCode

		end 
      else
      begin
			select @s= ContCode
			from CancellVoipHistory
			where actionCode=@actionCode
			update Contacts set CancellVoipStatus=@replyStatus where ContId=isnull(@s,0)
		end

	end
	select 1 as [status], '' as msg

END
