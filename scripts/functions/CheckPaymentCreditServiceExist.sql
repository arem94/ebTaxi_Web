Create   FUNCTION [dbo].[CheckPaymentCreditServiceExist] (@taxiCode int,@tripCode int )
RETURNS int  AS  
BEGIN 
    Declare @Result int
	set @Result=0
	declare @id int
	 
    select top 1  @id=MId from CreditDebit where serviceCode=@tripCode and Mtype=2 and CarCode= @taxiCode 
	if isnull(@id,0)<>0 
	  set @Result=1 
   Return  @Result 
END


