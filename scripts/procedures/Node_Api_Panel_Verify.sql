Create proc [dbo].[Node_Api_Panel_Verify]
 @username varchar(50)
,@password varchar(500)
,@verifyCode varchar(6)
,@ipv4 varchar(50) =''
,@userAgent varchar(200) =''

AS
BEGIN
	declare @status bit = 1
	declare @mobile varchar(11)
	declare @uid int

  	select 
	@mobile = user05,
	@uid = user01
	from ManageTaxi.dbo.users
	where UPPER(username) = UPPER(@username)
	and  dbo.Node_Decrypt([password]) like @password
	and isnull(isArchive,0) = 0

	declare @lastN int=0
	declare @registered tinyint = 1
	declare @moreInfo varchar(MAX)
	declare @validationId int 
	declare @wrongCount int 
	
	select top 1 @lastN =vCode,
	@validationId =vId ,
	@moreInfo = moreInfo,
	@wrongCount = isnull(wrongCount,0)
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
		@moreInfo as moreInfo
		INSERT INTO [ManageTaxi].[dbo].[UserLogginLogs]
				(ipAddress,userAgent,reqTime,status,statusStr,userCode,username,password)
				values
				(@ipv4,@userAgent,GETDATE(),1,'2FA ورود موفق',@uid,@username,@password)
		
		update ManageTaxi.dbo.users set lastLoggin = isnull(currentLogginTime,getDate()) where user01 = @uid
		update ManageTaxi.dbo.users set currentLogginTime = GETDATE()  where user01 = @uid	
			
		update tblValidation set isExpire = 1 where vId= @validationId
	end
	else
	begin
			--اینجا وقتی تعداد wrongCount بالا بره کد منقضی میشود
		   update tblValidation 
		   set wrongCount = @wrongCount + 1,
			isExpire = case when @wrongCount>10 then 1 else 0 end
		   where vId = @validationId

		   select 
			0 as [status],
			'کد احراز هويت اشتباه است' as msg
	end

END


