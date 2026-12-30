Create proc [dbo].[Node_Api_Voip_SaveOutboundCall]
@duration int
,@opCode int
,@opSip int

,@voipId varchar(100)
,@status  varchar(100)

,@endDate numeric(18,0)
,@dst VarChar(50)

,@metadata varchar(MAX) = ''
AS
BEGIN	
	declare @refNum  Varchar(50) 
  	declare @type Varchar(50)
	begin try
	
		IF (ISJSON(@metadata) > 0)  
		BEGIN  
			set @refNum = JSON_VALUE(@metadata,'$.refNum') 
			set @type = JSON_VALUE(@metadata,'$.type') 

		     -- Do something with the valid JSON value of @param.  
		END
	
	end try
	begin catch
		set @refNum = null
		set @type = null

	end catch

	declare @cont int 
	declare @numberNonZero varchar(10)
	set  @numberNonZero = dbo.RemoveFirstZero(@dst)
	declare @before numeric(18,0)
	set @before = dbo.Node_DateTime2Timestamp(dateAdd(minute,-15,getUTCDate()))
	select @cont = count(*) from  tblCallResult where opCode =@opCode and caller = @numberNonZero and opResult = 10 and startTime > @before
		
	if(@cont>0)
	begin
		insert into tblCallResult
				([opCode],
				 [opWaitTime],
				 [opSipCode],
				 [voiceId],
				 [queue],
				 [caller],
				 [did],
				 [callerPriority] ,
				 [startTime] ,
				 [answerTime] ,
				 [endTime] ,
				 [status] ,
				 [reason] ,
				 [holdTime] ,
				 [talkTime] ,
				 [nonAnswered] ,
				 [canceledOperators] )
			values
				(@opCode,
				0,
				@opSip,
				@voipId,
				'0',
				@numberNonZero,
				'0',
				null ,
				@endDate+@duration,
				@endDate+@duration ,
				@endDate ,
				@status ,
				@status ,
				0 ,
				@duration ,
				null ,
				null )
	end
			
    INSERT INTO tblVoipOutCallDetails (
		voipId ,
		metadata,
		opCode,
		duration,
		status,
		endDate,
		dst,
		opSip,
		refNum,
		[type]
	) values(
		@voipId,
		@metadata,
		@opCode,
		@duration,
		@status,
		dbo.Node_TimestampUTC2DateTime(@endDate),
		@dst,
		@opSip,
		@refNum,
		@type
    )

	
	if(@type ='SUPPORT-DRIVER' and @duration > 10)	
		exec OperatorSetCreditDebitService @opCode,@opCode,9,null,0,0,'',0


	select 1 as [status],'' as msg

END


