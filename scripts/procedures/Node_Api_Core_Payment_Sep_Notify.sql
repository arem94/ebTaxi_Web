
Create  PROCEDURE [dbo].[Node_Api_Core_Payment_Sep_Notify](
								  @resNum UniqueIdentifier,
								  @refNum varchar(100),
								  @status int,
								  @statusStr varchar(100)
								  )
as
begin

	declare @id int
	declare @amount int
	declare @_status int

	select @id = id ,
	@amount = amount
	from  tblPayment 
	where uuid = @resNum 
	and status = 0 

	if(isnull(@id,0) = 0)
	begin
		--تراکنش نامعتبر
		set @_status =  0
	end
	else
	begin
		if(isnull(@status,0) = 0 ) 
		begin
			update tblPayment 
			set refrenceNum = @refNum,
			[status] = @status,
			statusStr = @statusStr,
			acceptTime = GETDATE()
			where id = @id
			set @_status =  1
		end
		else
		begin
			--تراکنش قبلا تعیین وضعیت شده است
			set @_status = @status
		end
	end
	select @amount as amount,@_status as [status]
end

