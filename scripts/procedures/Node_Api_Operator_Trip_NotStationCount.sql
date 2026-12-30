Create proc [dbo].[Node_Api_Operator_Trip_NotStationCount]
@opCode int
AS
BEGIN
	declare @changestchanle int
	declare @fromSt1 int
	declare @fromSt2 int
	declare @toSt1 int
	declare @toSt2 int
	declare @24hour datetime2(7) = dateadd(hour,-2,getDate())
	select @changestchanle=isnull(operatorChangeStChanel,-100) from Savabet 

	select @fromSt1=isnull(FromSt,-100),@fromSt2 =isnull(FromSt2,-100),@toSt1=isnull(ToSt,-100),@toSt2=isnull(ToSt2,-100)   from Chanels
	where ChId=@changestchanle

	declare @supportNotAcceptCount int= 0
	select @supportNotAcceptCount = count(*) from tblSupportRequest 
	where opCode is null 
	and reqTime > @24hour

	declare @lastNotStatusCallerId varchar(15)
	declare @lastNotStatusVoiceId varchar(100)

	declare @last20minAgo bigint
	select @last20minAgo = dbo.Node_DateTime2Timestamp(DateAdd(minute,-20,getUtcDate()))
	select top 1 @lastNotStatusCallerId = caller,@lastNotStatusVoiceId = voiceId from tblCallResult
	where 
	opCode = @opCode
	and opResult is null
	and startTime > @last20minAgo
	and queue in (select queueNumber from  tblQueueList
		where queueType = 1)
	order by id desc



	
	declare @last24hour datetime2(7) = dateadd(hour,-24,getDate())
	declare @after5minute datetime2(7) = dateadd(minute,5,getDate())
	
	declare @untrackFeedbackCount int
	SELECT @untrackFeedbackCount = count(*)
	FROM [EbTaxi].[dbo].[tblTripFeedback] as t1
	where
	  saveTime > @last24hour
	  and saveTime < @after5minute
	  and not exists (
	        select 1 from tblTripFeedbackActor where feedbackCode = t1.[id]
	  )
	  and exists (
	        SELECT 1
	        FROM OPENJSON(RatingItems) AS S
	        INNER JOIN dbo.RatingItems AS R
	            ON TRY_CAST(S.[value] AS INT) = R.rid
	        WHERE ISNULL(R.followUpRequire, 0) = 1
	  )



	select @untrackFeedbackCount as serviceCount,
	@supportNotAcceptCount as supportNotAccept,
	@lastNotStatusCallerId as lastNotStatusCallerId,
	@lastNotStatusVoiceId as lastNotStatusVoiceId
     

end
