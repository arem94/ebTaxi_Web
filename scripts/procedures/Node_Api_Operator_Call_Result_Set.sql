Create proc [dbo].[Node_Api_Operator_Call_Result_Set]
@opCode int=-1,
@resultCode int,
@voipId varchar(100)
As
Begin
	declare @callResultId int
	declare @opResult int
	declare @caller varchar(50)

	select top 1 @callResultId = id,@opResult = opResult,@caller =caller from tblCallResult 
	where opCode = @opCode and voiceId = @voipId and opResult is null
	order by id desc
	
	if(@opResult=10)
	begin
		select @callResultId = id from tblCallResult where opCode = @opCode and caller = @caller and opResult is null and startTime =answerTime order by id desc
	end
	
	update tblCallResult set opResult = @resultCode,addResultTime = getDate() 
	where id = @callResultId

	select 1 as status ,'' as msg
	
	if(@resultCode=9 and isnull(@callResultId,0)>0)
	begin
		insert into tblSupportRequest (reqTime,callResultId)
		select 
		getDate(),@callResultId
	end

end
