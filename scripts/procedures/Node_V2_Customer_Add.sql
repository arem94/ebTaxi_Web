Create proc [dbo].[Node_V2_Customer_Add]
@tel varchar(11),			
@mobile varchar(11),			
@custName varchar(100)='',
@subscriptionCode int,
@opCode int
as
begin
	begin transaction

		declare @custCode int = 0
		set @tel = dbo.RemoveFirstZero(@tel)
		set @mobile = dbo.RemoveFirstZero(@mobile)
		declare @normalizedTel varchar(11) = dbo.Node_NormalizePhone(@tel)
		
		select @custCode = custId from tblCustomer where callTel =  @normalizedTel
	
		if(@custCode>0)
		begin
		  update tblCustomer set  
		  custName = @custName,
		  subscriptionCode = @subscriptionCode
		  where custId = @custCode

		end
		else
		begin
	
		  insert into tblCustomer (custName,callTel,mobile,subscriptionCode)
		  values (
			@custName,
			@normalizedTel,
			dbo.Node_NormalizePhone(@mobile),
			@subscriptionCode   
		  )

		  set @custCode = @@IDENTITY
		end

		select  @custCode as custCode
							
	commit transaction;
end