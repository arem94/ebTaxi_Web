Create proc [dbo].[Node_Api_Operator_Support_Accept](
    @opCode int
	,@reqCode int
)
as
begin
	declare @countOp int = 0
	select @countOp = count(*) from  tblSupportRequest where opCode = @opCode and finishedTime is null
		
	declare @currentOpCode int
	declare @callerOpCode int

	select @currentOpCode = isnull(t1.opCode,0) ,@callerOpCode = isnull(t2.opCode,0) 
	from  tblSupportRequest  t1
	left outer join tblCallResult t2 on callResultId = id 
	where t1.reqId = @reqCode

	if(@callerOpCode<>@opCode)
	begin
		if(@currentOpCode=0)
		begin

			if(@countOp<=3 )
			begin
				update tblSupportRequest
				set opCode = @opCode ,
					acceptTime = getDate()
				where reqId = @reqCode
				select 1 as  status ,'با موفق دریافت شد' as msg
			end
			else
			begin
				select 0 as  status ,'شما مجاز به دریافت 2 پشتیبانی همزمان بیشتر نمیباشید' as msg
			end
		end
		else
		begin
			select 0 as  status ,'این پشتیبانی توسط اپراتور دیگری سریعتر از شما دریافت شده است' as msg
		end
	end
	else
	begin
		select 0 as  status ,'این پشتیبانی به علت ثبت توسط خود شما قابل دریافت نمیباشد ' as msg
	end

end