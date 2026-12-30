Create proc [dbo].[Node_Api_Operator_QueueList]
    @opCode int=0
AS
BEGIN

	declare @mandatoryQue varchar(30)
	declare @unauthorizedQue varchar(30)

	select @mandatoryQue = mandatoryQue , @unauthorizedQue = unauthorizedQue from ManageTaxi.dbo.users where user01 = @opCode
    select * from tblQueueList where
	queueNumber not in(
	select [value] from  STRING_SPLIT(@mandatoryQue,','))
	and
	queueNumber not in(
	select [value] from  STRING_SPLIT(@unauthorizedQue,','))
END
