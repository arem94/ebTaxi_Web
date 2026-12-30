Create procedure [dbo].[Node_Api_Customer_Trip_PaymentType_Edit](
@tripCode int,
@paymentType int)
as
BEGIN
	declare @tripPrice decimal(18,2)
	declare @balance decimal(18,2)
	declare @tripUserCode decimal(18,2)
	declare @msg varchar(500)
	declare @status bit = 0

	select @tripPrice = Mabdef , @balance = dbo.GetBalance(EshCode) / dbo.GetCurrencyExchangeRate() from Contacts  where contId = @tripCode




	if(@paymentType = 1)
	begin
		set @msg = 'موجودی حساب شما کمتر از مبلغ سفر میباشد'
		set @status = 0

		declare @priceActive numeric(18,0)
		declare @eshcode int

		select @eshcode=isnull(eshcode,0) from Contacts where ContId=@tripCode

		select @priceActive=sum(ISNULL(mabdef,0)) from Contacts where EshCode=@eshcode 
		and Status=1 and ISNULL(Finished,0)=0 and payType=1 and ContId<>@tripCode


--		if(@balance>=@tripPrice)
		if(@balance>=isnull(@priceActive,0)+@tripPrice)
		begin
			update Contacts set payType = 1 where contId = @tripCode
			set @msg = 'هزینه سفر از اعتبار شما محاسبه خواهد شد'
			set @status = 1
		end
	end
	else
	begin 
		update Contacts set payType = 0 where contId = @tripCode
		set @status = 1
		set @msg = 'هزینه سفر باید به صورت نقدی پرداخت شود'
	end
	
	select cast( @status as bit) as [status] ,@msg as content
end

