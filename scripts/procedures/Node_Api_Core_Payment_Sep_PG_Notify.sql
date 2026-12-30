Create PROCEDURE [dbo].[Node_Api_Core_Payment_Sep_PG_Notify](
								  @resNum UniqueIdentifier,
								  @refNum varchar(100),
								  @status int,
								  @statusStr varchar(100),
								  @traceNo varchar(100) = null,
								  @securePan varchar(100) = null,
								  @amount int,
								  @hashedCardNumber varchar(100) = null)
as
begin


	declare @id int
	declare @_amount int
	declare @_status int


	select @id = id ,
	@_amount = amount,
	@_status = [status]
	from  tblPayment 
	where uuid = @resNum 
	and amount = @amount
	and status = 0 

	if(isnull(@id,0) = 0)
	begin
		--تراکنش نامعتبر
		set @_status =  0
	end
	else
	begin
		if(@_status = 0 ) 
		begin
			update tblPayment 
			set refrenceNum = @refNum,
			[status] = @status,
			statusStr = @statusStr,
			acceptTime = GETDATE(),
			trackingCode = @traceNo
			where id = @id
			set @_status =  1
		end
		--else
		--begin
			--تراکنش قبلا تعیین وضعیت شده است
			--set @_status = @status
		--end
	end
	select @_amount as amount,@_status as [status]
end