Create proc [dbo].[Node_Api_Voip_Verify]
@phoneNumber varchar(15),
 @driverCode  int
AS
BEGIN
	declare @mobile varchar(11)= dbo.Node_NormalizePhone(@phoneNumber)
	
	declare @natCode varchar(11) = dbo.Node_GetDriverNationalCode(@driverCode)
   	 

	declare @status bit = 0
	declare @custCode int=0
	declare @custName varchar(200)
	declare @custMail varchar(200)
	declare @custAddr varchar(200)


	set @natCode = [dbo].[NormalizedNationalCode](@natCode)
	
	declare @lastN int=0
	declare @registered tinyint = 1
	select top 1 @lastN =vCode,@status = 1
	from tblValidation
	where  (phoneNumber=@natCode or phoneNumber = @mobile)
	and datediff(MINUTE,saveDate,getutcdate())<15
	and isnull(isExpire,0)=0
	order by vId desc




	select @lastN as verifyCode,@status as status
END
