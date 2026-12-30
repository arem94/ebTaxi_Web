Create proc [dbo].[Node_Api_Driver_IBAN_Verify]
 @nationalCode varchar(10)
,@verifyCode varchar(6)
AS
BEGIN
  declare @status bit = 1
  declare @custCode int=0
  declare @custName varchar(200)
  declare @custMail varchar(200)
  declare @custAddr varchar(200)

  set @nationalCode = [dbo].[NormalizedNationalCode](@nationalCode)
  declare @lastN int=0
  declare @registered tinyint = 1
  declare @moreInfo varchar(MAX)
 
  declare @validationId int 
	select top 1 @lastN =vCode,
	@validationId =vId ,
	@moreInfo = moreInfo
	from tblValidation
	where  phoneNumber=@nationalCode 
	and datediff(MINUTE,saveDate,getutcdate())<15
	and isnull(isExpire,0)=0
	order by vId desc

		
  if isnull(@lastN,0)<>isnull(@verifyCode ,-1)
  begin
    set @status=0
  end


  if @status=1 
  begin
   
	declare @_nationalCode varchar(20) 
	declare @iban varchar(26) 

	select    
		@_nationalCode = JSON_VALUE(@moreInfo,'$.nationalCode') ,
		@iban = JSON_VALUE(@moreInfo,'$.iban')

	update drivers set sheba = @iban where NatCode  = @_nationalCode
	update tblValidation set isExpire = 1 where vId= @validationId	
	select 1 as status ,'با موفقت ویرایش شد' as msg,@_nationalCode,@nationalCode

  end
  else
  begin
	   select 
		0 as [status],
		 'کد احراز هويت اشتباه است' as msg
  end

END


