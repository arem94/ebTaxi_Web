Create proc [dbo].[Node_Api_Operator_Trip_Voice]
  @tripCode int ,
  @opCode int
As
Begin

	declare @opVoiceUrl varchar(500) =null
	declare @enableListenCall tinyint = 0

	select @enableListenCall = enableListenCall from ManageTaxi.dbo.Users where user01 = @opCode

	if @enableListenCall= 1
	begin
		select @opVoiceUrl= opVoiceUrl from Savabet
	end

	declare @before30min numeric(18,0)
	declare @after30min numeric(18,0)
	declare @before30minDate datetime2(7)
	declare @after30minDate datetime2(7)
	declare @telNo varchar(11)
	declare @mobile varchar(11)

	declare @tripDate datetime2(7)
	declare @tripDateUtc datetime2(7)
	
	select
		@telNo = MoshTel
		,@mobile = MoshTel
		,@tripDateUtc = dbo.Node_2DateTimeUTC(contDate,contTime)
		,@tripDate = dbo.Node_2DateTime(contDate,contTime)
	from  Contacts 
	left outer join Moshtarek on moshId = moshCode
	where contId = @tripCode
	
	set @before30min  = dbo.Node_DateTime2Timestamp( DateAdd(MINUTE,-30,@tripDateUtc))
	set @after30min  = dbo.Node_DateTime2Timestamp( DateAdd(MINUTE,30,@tripDateUtc))
	
	select top 100 
	@telNo as telNo,
	voiceId as voipId,
	case when isnull(voiceId,'') = '' then '' else concat( @opVoiceUrl,voiceId) end as voipUrl,
	dbo.Node_2ShamsiDate(dbo.Node_TimestampUTC2DateTime(startTime)) as saveDate,
	dbo.Node_2Time(dbo.Node_TimestampUTC2DateTime(startTime)) as saveTime,
	opCode,
	a.user04 as opName
	from tblCallResult 
	left outer join ManageTaxi.dbo.Users as a on opCode= user01
	where ((caller = @telNo
	or caller = @mobile)
	and startTime > @before30min
	and startTime < @after30min) or tripCode = @tripCode
	
	union all 

	select top 100
	@telNo as telNo,
	voipId,
	case when isnull(voipId,'') = '' then '' else concat( @opVoiceUrl,voipId) end as voipUrl,
	saveDate,
	saveTime,
	userId as opCode,
	a.user04 as opName
	from UsersCallerId
	left outer join ManageTaxi.dbo.Users as a on userId= user01
	where (telNo = @telNo
	or telNo = @mobile)
	and dbo.Node_2DateTime(saveDate,saveTime) > @before30minDate
	and dbo.Node_2DateTime(saveDate,saveTime) < @after30minDate
	
	union All
	
	select top 100
	@telNo as telNo,
	voipId,
	case when isnull(voipId,'') = '' then '' else concat( @opVoiceUrl,voipId) end as voipUrl,
	dbo.Node_2ShamsiDate(endDate) as saveDate,
	dbo.Node_2Time(endDate) as saveTime,
	opCode as opCode,
	a.user04 as opName

	from  tblVoipOutCallDetails
	left outer join ManageTaxi.dbo.Users as a on opCode= user01
	where refNum = @tripCode

end
