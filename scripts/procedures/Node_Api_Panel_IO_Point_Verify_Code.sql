
Create proc [dbo].[Node_Api_Panel_IO_Point_Verify_Code]
@phoneNumber varchar(11)
,@verifyCode varchar(6)
AS
BEGIN
  declare @status bit = 1

  declare @mob2 varchar(11) = dbo.RemoveFirstZero(@phoneNumber)
  declare @lastN int=0
  declare @msg varchar(500) 
  declare @validationId int 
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
	set @status = 1
	set @msg = 'خوش آمديد'
	update tblValidation set isExpire = 1 where vId= @validationId
  end

  select 
   @status as [status],-- 1  or  0
   @msg as msg


END


