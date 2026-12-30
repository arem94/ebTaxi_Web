Create proc [dbo].[Node_Api_Driver_Verify]
 @nationalCode varchar(10)
,@verifyCode varchar(6)
,@deviceId varchar(17)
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
   
   select 
    1 as [status],
	JSON_VALUE(@moreInfo,'$.driverCode') as driverCode,
    JSON_VALUE(@moreInfo,'$.carCode') as carCode,
    JSON_VALUE(@moreInfo,'$.smartCode') as smartCode,
	JSON_VALUE(@moreInfo,'$.mobile') as mobile,
	JSON_VALUE(@moreInfo,'$.companyCode') as companyCode,
	@nationalCode as nationalCode

	update tblValidation set isExpire = 1 where vId= @validationId
	
	declare @driverId int
  set @nationalCode = [dbo].[NormalizedNationalCode](@nationalCode)
  select @driverId=ParNo from Drivers where NatCode=@nationalCode
	
	declare @ownerCode int
	select top 1 @ownerCode = drvCarAutoId from drvCar
	where DrvCode= @driverId 
		   and len(isnull(ToDate,''))<>10
		   and carCode = JSON_VALUE(@moreInfo,'$.carCode')
  order by FromDate desc

	update drvCar set deviceId = @deviceId where drvCarAutoId = @ownerCode

	

  end
  else
  begin
	   select 
		0 as [status],
		 'کد احراز هويت اشتباه است' as msg
  end

END


