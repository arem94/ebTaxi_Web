Create proc [dbo].[Node_Api_Customer_Verify_Code]
@phoneNumber varchar(11)
,@verifyCode varchar(6)
,@deviceId varchar(17)
AS
BEGIN
  declare @status bit = 1
  declare @custCode int=0
  declare @custName varchar(200)
  declare @custMail varchar(200)
  declare @custAddr varchar(200)

  declare @mob2 varchar(11) = dbo.RemoveFirstZero(@phoneNumber)
  declare @lastN int=0
  declare @registered tinyint = 1
  declare @msg varchar(500) 
  declare @validationId int 
--  select @v1 =count(MvId)  from MobileValidity where  Mob=@mobile and Vnum=@NumV and SaveDate=dbo.FN_MiladiToShamsi(GETDATE())
	select top 1 @lastN =vCode,@validationId =vId  from tblValidation
	where  phoneNumber=@phoneNumber 
	and datediff(MINUTE,saveDate,getutcdate())<15
	and isnull(isExpire,0)=0
	order by vId desc

		
  if isnull(@lastN,0)<>isnull(@verifyCode ,-1)
  begin
    set @status=0
	set @msg = 'کد احراز هويت اشتباه است'
  end


  if @status=1 
  begin
   
    --set @mob2=@phoneNumber--=substring(@mobile,2,len(@mobile)-1)
    select 
	@custCode=EshId
	,@custName=EshName
	,@custMail=Email
	,@custAddr=EshAddr
	 from Eshterakat left outer join EshTels on (EshCode=EshId) where ((EshTel=@mob2)or(MainMob=@mob2))

	if isnull(@custCode,0)=0
	begin
	 set @registered = 0
	 select top 1 @custCode = EshId from Eshterakat order by EshId desc
	 set @custCode=ISNULL(@custCode,0)+1
     insert into Eshterakat(EshId,EshClass,MainMob,IMEI,EshName)
      values(@custCode,3,@mob2,@deviceId,'')
	end;
	else
	begin
        update Eshterakat set IMEI=@deviceId where  EshId=@custCode
	end
	set @status = 1
	set @msg = 'خوش آمديد'

	update tblValidation set isExpire = 1 where vId= @validationId
  end

  select 
   @status as [status],-- 1  or  0
   @custCode as custCode,
   @registered as registered,--first time login
   @msg as msg



END


