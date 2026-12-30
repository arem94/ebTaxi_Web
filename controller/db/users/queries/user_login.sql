
declare @twoStepVerify bit 
declare @uuid uniqueidentifier 
declare @userCode int = null
declare @mobile varchar(11) = null
declare @status int = 0
declare @companyCode int = 0
declare @lineCode int = 0
declare @ipFilter varchar(500)
declare @lastUserStatusCode int  
declare @isUserHaveStatus tinyint = 0
declare @lastChangePasswordTime datetime2(7)
declare @isPasswordTrue tinyint = 0
declare @isLocked tinyint = 0
declare @isAdmin tinyint = 0
declare @panelEnable tinyint = 0
declare @lockTime datetime2(7)
declare @timeNow datetime2(7) = getDate()
declare @isPasswordExpire tinyint

select
	@userCode = user01,
	@mobile = user05,
	@isAdmin = isnull(isAdmin,0),
	@twoStepVerify = twoStepVerify,
	@lastChangePasswordTime = lastChangePasswordTime ,
	@companyCode =companyCode,
	@lineCode= lineCode,
	@ipFilter = ipFilter,
	@panelEnable = enablePanel
from ManageTaxi.dbo.users where UPPER(username) = UPPER(@username)

Select top 1 
@isUserHaveStatus = 1,
@lastUserStatusCode = id,
@isLocked = case when isnull(lockStatusCode,0) > 0 then 1 else 0 end,
@lockTime = lockTime
from ManageTaxi.dbo.UserStatus 
WHERE userCode = @userCode
order by id desc


if(@isUserHaveStatus=0)
begin

	insert into ManageTaxi.dbo.UserStatus 
	(userCode,startTime)
	select @userCode,getDate()

	set @lastUserStatusCode = @@identity
	set @isLocked = 0
	set @lockTime = null

end




select 
@isPasswordTrue = 1,
@isPasswordExpire = case when isnull(archiveTime,@timeNow)< @timeNow then 1 else 0 end
from
(
	Select top 1 * from ManageTaxi.dbo.UserPassword 
	WHERE userCode = @userCode
	order by id desc
) a
where dbo.Node_Decrypt([password]) = @password 




declare @anyUserIsInit tinyint = 0
select @anyUserIsInit = 1 from ManageTaxi.dbo.users

if(@anyUserIsInit=0 and UPPER(@username)='ADMIN' and @password = 'admin')
begin
	set @isPasswordTrue = 1
	set @isLocked = 0
	set @isPasswordExpire = 0
	set @twoStepVerify = 0
	set @userCode = 1
end
--بررسی میشود در صورت عدم وجود یوزر دولوپر ایجاد میشود
--declare @isAdminUserExist int = 0
--select @isAdminUserExist = count(*) from  ManageTaxi.dbo.Users where parentUser is null and user01=1 and username = 'developer'
--if @isAdminUserExist = 0
--begin
	
	
--	select @isAdminUserExist = count(*) from  ManageTaxi.dbo.Users where  user01=1
	
	
	
--	if @isAdminUserExist = 0
--	begin
--		insert into ManageTaxi.dbo.Users (user01,username,password,twoStepVerify,user04,user05,enableManageCompanyAccess,enablePanel) values (1,'developer',dbo.Node_Encrypt('zaq1!QAZ'),1,'شرکت ابتکار','09156193802',1,1)
--	end
--	else
--	begin
--		update ManageTaxi.dbo.Users 
--		set 
--			user02=null,
--			user03 =null,
--			twoStepVerify=1,
--			user04='شرکت ابتکار'
--			,user05='09156193802'
--			,enableManageCompanyAccess=1,
--			[username]='developer',
--			enablePanel =  1,
--			[password]=dbo.Node_Encrypt('zaq1!QAZ')
--		where user01 = 1
--	end
--end


declare @resultMsg varchar(500) = ''
declare @canOpenUser int = datediff(second ,@timeNow,@lockTime )

--اگر از زمان قفل گذشته بود رکورد جدید وضعیت باز برای کاربرثبت میشود
if(@canOpenUser<0)
begin
	insert into ManageTaxi.dbo.userStatus (userCode,startTime)
	select @userCode,@timeNow
	
	select top 1 @lastUserStatusCode = id from  ManageTaxi.dbo.userStatus 
	where userCode = @userCode
	order by id desc
end


if(isnull(@userCode,0) = 0) 
begin
	set @resultMsg = 'نام کاربری یا کلمه عبور اشتباه است'
	set @status = -1
end
else if(@isLocked = 1 )
begin
	set @resultMsg = 'ورود ناموفق به علت مسدودی'
	set @status = -2
end
else if(@isPasswordTrue = 0) 
begin
	set @resultMsg = 'نام کاربری یا کلمه عبور اشتباه است'
	set @status = -1

	declare @failedLoginCount int = 0
	SELECT @failedLoginCount = COUNT(*) 
	FROM manageTaxi.dbo.userLogginLogs
	WHERE userCode = @userCode
	  AND status = -1
	  AND Id > (
	      SELECT ISNULL(MAX(Id), 0)
	      FROM manageTaxi.dbo.userLogginLogs
	      WHERE userCode = @userCode
	        AND status = 1
	  );


	if(@isAdmin = 1)
	begin
		update ManageTaxi.dbo.Users set twoStepVerify = 1 ,lastChangePasswordTime = null where user01 = @userCode
	end

	insert into tblSms (receiver,msgText) values (@mobile,concat('تلاش ناموفق ورود به پنل تاکسی با کاربری شما IP : ',@ipv4))
	
	
	if(@failedLoginCount > 4 and @isAdmin = 0)
	begin
		update ManageTaxi.dbo.Users set twoStepVerify = 1 ,lastChangePasswordTime = null  where user01 = @userCode
		update ManageTaxi.dbo.UserStatus set
			 lockTime = dateadd(year,15,@timeNow)
			,lockStatusDesc = 'مسدود به علت تلاش ناموفق'
			,lockStatusCode = 1 
		where id = @lastUserStatusCode 
		and lockTime is null

	end

	if(@failedLoginCount > 3)
	begin
		declare @d datetime2(7) = dateadd(minute,30,@timeNow)
		update ManageTaxi.dbo.UserStatus set
			 lockTime = @d
			,lockStatusDesc = concat('مسدود تا ',dbo.Node_2ShamsiDate(@d), ' ',dbo.Node_2Time(@d),' دقیقه به علت تلاش ناموفق')
			,lockStatusCode = 1 
		where id = @lastUserStatusCode 
		and lockTime is null
	end
	
	if(@failedLoginCount > 2)
	begin
		declare @d2 datetime2(7) = dateadd(minute,10,@timeNow)
		update ManageTaxi.dbo.UserStatus set
			 lockTime = @d2
			,lockStatusDesc = concat('مسدود تا ',dbo.Node_2ShamsiDate(@d2), ' ',dbo.Node_2Time(@d2),' دقیقه به علت تلاش ناموفق')
			,lockStatusCode = 1 
		where id = @lastUserStatusCode 
		and lockTime is null
	end

end
else if(@ipv4 not like '%'+isnull(@ipFilter,@ipv4)+'%') 
begin
	set @resultMsg = 'شما مجاز به ورود از این آدرس نیستید'
	set @status = -4
end
else
begin
	declare @moreInfo varchar(max)
	set @moreInfo = (select @userCode as userCode,
						@lineCode as lineCode,
						@companyCode  as companyCode,
						@mobile as mobile,
						@isPasswordExpire  as isPasswordExpire
						for json path,without_array_wrapper)		
	
	if(ISNULL(@twoStepVerify,0)=0)
	begin
		--ورود بدون درخواست دو مرحله ای

		update ManageTaxi.dbo.Users set lastLoggin = isnull(currentLogginTime,@timeNow) where user01 = @userCode
		update ManageTaxi.dbo.Users set currentLogginTime = @timeNow  where user01 = @userCode	
		

		set @status = 1
		set @resultMsg = 'ورود موفق'

		select @moreInfo as moreInfo,
		@status as status,
		@resultMsg as msg
		return
	end
	else
	begin
		
		declare @saveDate datetime2(7)

		declare @allowReqAfterSecound int = 60
		if(	datediff(SECOND,@saveDate,getutcdate())<@allowReqAfterSecound  )
		begin 
			--درخواست مجدد کمتر از زمان مجاز
			set @resultMsg = 'مجاز به ارسال پیامک تایید پس از 60 ثانیه' 
			set @status = -6

		end
		else
		begin
			--ورود با درخواست دو مرحله ای
			declare @code int
			set @code = cast(RAND()*(10000-1000)+1000 as int)

			declare @tempCode nvarchar(10)
	
			select top 1 @tempCode=vCode,
			@saveDate = saveDate
			from [tblValidation]
			where phoneNumber = @mobile 
			and isnull(isExpire,0)=0
			order by vId desc
			
			if(datediff(MINUTE,@saveDate,getutcdate())<15  )
			begin 
				set @code = @tempCode
			end 
			else
			begin
				INSERT INTO [dbo].[tblValidation]
				   ([phoneNumber]
				   ,[saveDate]
				   ,[vCode]
				   ,[moreInfo])
				VALUES
				       (@mobile
				       ,GETUTCDATE()
				       ,@code
					   ,@moreInfo
					   )
			end
			INSERT INTO [dbo].[SmsIrancel]
		       ([SmsTaxi]
		       ,[SmsmMob]
		       ,[SaveDate]
		       ,[SaveTime]
		       ,[SmsText])
			VALUES
		       (0
		       ,@mobile
		       ,dbo.FN_MiladiToShamsi(@timeNow)
		       ,convert(char(8),CONVERT(time,@timeNow)) 
		       ,@Code
		         )
			set @status = 2
			set @resultMsg = concat('کد تایید برای شمراه ',STUFF(@mobile,7,3, '***'), ' ارسال گردید')

			select @mobile as mobile,
			STUFF(@mobile,7,3, '***') as mobileHashed,
			@allowReqAfterSecound as allowReqAfterSec,
			@code as verifyCode,
			@status as status,
			@resultMsg as msg
			return
		end
	end
end


INSERT INTO [ManageTaxi].[dbo].[UserLogginLogs]
	(ipAddress,userAgent,reqTime,status,statusStr,userCode,username,password)
	values
	(@ipv4,@userAgent,GETDATE(),@status,@resultMsg,@userCode,@username,@password)
			

select case when @status < 0 then -1 else @status end as [status],@resultMsg as msg
