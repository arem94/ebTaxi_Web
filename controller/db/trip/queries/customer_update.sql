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
	  staticDesc = @permanentDesc
	  where custId = @custCode
	end
	else
	begin

	  declare @subscriptionCode int = 0
	  select @subscriptionCode = eshId from  Eshterakat where mainMob = dbo.RemoveFirstZero(@mobile)
	  
	  if(@subscriptionCode = 0)
	  begin
		
		select @subscriptionCode = max(eshId)+1 from Eshterakat
		insert into Eshterakat (eshId,eshName,EshClass,MainMob)
		values (@subscriptionCode,@custName,3,@mobile)


	  end
	  
	  insert into tblCustomer (custName,callTel,mobile,subscriptionCode,staticDesc)
	  values (
		@custName,
		@normalizedTel,
		dbo.Node_NormalizePhone(@mobile),
		@subscriptionCode,
		@permanentDesc
	  )
	  set @custCode = @@IDENTITY
	end
	select  @custCode as custCode
						
commit transaction;