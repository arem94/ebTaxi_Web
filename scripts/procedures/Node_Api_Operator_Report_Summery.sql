Create proc [dbo].[Node_Api_Operator_Report_Summery] @opCode int
as
begin	
	declare @answerCount int
	declare @changeStCount int 
	declare @balance decimal(18,0)
	declare @feedbackCount int
	declare @message nvarchar(500)
	declare @forceRestart int
	declare @chartData nvarchar(max)
	declare @reportStartDate varchar(10)
	declare @reportEndDate varchar(10)

	select @message=operatorDefMessage,@reportStartDate=startOpWageDate
	,@reportEndDate=endOpWageDate from savabet

	select 
	 dbo.ApiOperatorGetanswerCount(@opCode,@reportStartDate,@reportEndDate) as answerCount
	,dbo.ApiOperatorGetfeedbackCount(@opCode,@reportStartDate,@reportEndDate) as feedbackCount
	,dbo.ApiOperatorGetChangeStCount(@opCode,@reportStartDate,@reportEndDate) as changeStCount
	,dbo.ApiOperatorGetPeriodBalance(@opCode,@reportStartDate,@reportEndDate) as balance
	,isnull(@message,'') as [message]
	,isnull(@forceRestart,0) as forceRestart

end