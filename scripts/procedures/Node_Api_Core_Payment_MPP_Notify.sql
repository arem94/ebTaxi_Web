Create PROCEDURE [dbo].[Node_Api_Core_Payment_MPP_Notify](
								  @resNum varchar(100),
								  @refNum varchar(100),
								  @status int,
								  @statusStr varchar(100),
								  @terminalId varchar(100) = null,
								  @amount int
)as
begin

	declare @id int
	declare @_amount int
	declare @_status int


	select @id = id ,
	@_amount = amount,
	@_status = [status]
	from  tblPayment 
	where replace(uuid,'-','') = @resNum 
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
			trackingCode = @refNum,
            isDone = 1,
            finishedTime = getDate()
			where id = @id
			set @_status =  1
		end
	end
	select @_amount as amount,@_status as [status]
end