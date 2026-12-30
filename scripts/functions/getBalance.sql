Create FUNCTION [dbo].[GetBalance](@customerId int)
RETURNS numeric(18,0)
AS
BEGIN
   declare @price numeric(18,0)
   select @price=(sum(isnull(CreditPrice,0)) -sum(isnull(DebitPrice,0)))/10 
   from CreditDebitCustomer  
   where  custcode=@customerId and ISNULL(Expired,0)=0
   RETURN  isnull(@price,0)

END
