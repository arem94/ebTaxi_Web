Create proc [dbo].[Node_Api_Operator_Support_Get_V2](
    @opCode int=0
)
as
begin

	declare @24hour datetime2(7)  = dateadd(hour,-2,getDate())
	if @opCode<>1
	begin
		select 
		reqId,
		reqTime,
		tripCode as tripCode,
		callResultId,
		smartCode,
		driverCode,
		carCode,
		case when isnull(callResultId,0) > 0 then 'پشتیبانی تماس' 
			 when isnull(tripCode,0) = 0 then 'پشتیبانی راننده'
			else 'پشتیبانی سفر' end as title
		from  tblSupportRequest
		where opCode is null
		and reqTime > @24hour 
		order by tripCode desc,reqTime asc


		select 
		reqId,
		reqTime,
		tripCode as tripCode,
		callResultId,
		driverCode,
		smartCode,
		carCode,
		case when isnull(callResultId,0) > 0 then 'پشتیبانی تماس' 
			 when isnull(tripCode,0) = 0 then 'پشتیبانی راننده'
			else 'پشتیبانی سفر' end as title
		from  tblSupportRequest
		where
		opCode = @opCode 
		and finishedTime is Null
		order by tripCode desc,reqTime asc
   end
   else
   begin

		select 
		reqId,
		reqTime,
		tripCode as tripCode,
		callResultId,
		smartCode,
		driverCode,
		carCode,
		case when isnull(callResultId,0) > 0 then 'پشتیبانی تماس' 
			 when isnull(tripCode,0) = 0 then 'پشتیبانی راننده'
			else 'پشتیبانی سفر' end as title
		from  tblSupportRequest
		where opCode is null
		and reqTime > @24hour 
		order by tripCode desc,reqTime asc


		select 
		reqId,
		reqTime,
		tripCode as tripCode,
		callResultId,
		smartCode,
		driverCode,
		carCode,
		case when isnull(callResultId,0) > 0 then 'پشتیبانی تماس' 
			 when isnull(tripCode,0) = 0 then 'پشتیبانی راننده'
			else 'پشتیبانی سفر' end as title
		from  tblSupportRequest
		where
		 finishedTime is Null
		order by tripCode desc,reqTime asc
		
   end

end