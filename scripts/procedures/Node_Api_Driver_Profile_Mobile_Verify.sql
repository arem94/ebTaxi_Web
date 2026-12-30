Create proc [dbo].[Node_Api_Driver_Profile_Mobile_Verify]
 @driverCode int
,@smartCode int
,@carCode int
,@verifyCode varchar(6)
,@mobile varchar(11)
AS
BEGIN
	declare @status bit = 1
	declare @custCode int=0
	declare @custName varchar(200)
	declare @custMail varchar(200)
	declare @custAddr varchar(200)
	
	declare @lastN int=0
	declare @registered tinyint = 1
	declare @moreInfo varchar(MAX)
	declare @validationId int 

	select top 1 @lastN = vCode,
	@validationId = vId ,
	@moreInfo = moreInfo
	from tblValidation
	where  phoneNumber=@mobile 
	and datediff(MINUTE,saveDate,getutcdate())<15
	and isnull(isExpire,0)=0
	order by vId desc

		
	if isnull(@lastN,0)<>isnull(@verifyCode ,-1)
	begin
	  set @status=0
	end


	if @status=1 
	begin
   

		select 
		 1 as [status],
		 @mobile as msg
		
		UPDATE Drivers set Mobile = @mobile where parNo = @smartCode
		update tblValidation set isExpire = 1 where vId= @validationId
		
	end
	else
	begin
	   select 0 as [status],
		 'کد احراز هويت اشتباه است' as msg
	end

END