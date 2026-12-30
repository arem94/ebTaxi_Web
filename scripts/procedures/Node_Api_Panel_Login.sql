Create proc [dbo].[Node_Api_Panel_Login]
@username varchar(50),
@password varchar(500),
@ipv4 varchar(50) ='',
@userAgent varchar(200) =''
as
begin
	declare @twoStepVerify bit 
	declare @uuid uniqueidentifier 
	declare @userCode int = null
	declare @mobile varchar(11) = null
	declare @status int = 0
	declare @companyCode int = 0
	declare @lineCode int = 0
	declare @ipFilter varchar(500)
	declare @lastUserStatusCode int  
	declare @lastChangePasswordTime datetime2(7)
	declare @isPasswordTrue tinyint = 0
	declare @isLocked tinyint = 0
	declare @isAdmin tinyint = 0
	declare @lockTime datetime2(7)
	select
		@userCode = user01,
		@mobile = user05,
		@isAdmin = isnull(isAdmin,0)

	from ManageTaxi.dbo.users where UPPER(username) = UPPER(@username)
	
	Select top 1 
	@lastUserStatusCode = id,
	@isLocked = case when isnull(lockStatusCode,0) > 0 then 1 else 0 end,
	@lockTime = lockTime
	from ManageTaxi.dbo.UserStatus 
	WHERE userCode = @userCode
	order by id desc


	--بررسی میشود در صورت عدم وجود یوزر دولوپر ایجاد میشود
	declare @isAdminUserExist int = 0
	select @isAdminUserExist = count(*) from  ManageTaxi.dbo.Users where parentUser is null and user01=1 and username = 'developer'
	if @isAdminUserExist = 0
	begin
		select @isAdminUserExist = count(*) from  ManageTaxi.dbo.Users where  user01=1
		if @isAdminUserExist = 0
		begin
			insert into ManageTaxi.dbo.Users (user01,username,password,twoStepVerify,user04,user05,enableManageCompanyAccess,enablePanel) values (1,'developer',dbo.Node_Encrypt('zaq1!QAZ'),1,'شرکت ابتکار','09156193802',1,1)
		end
		else
		begin
			update ManageTaxi.dbo.Users 
			set 
				user02=null,
				user03 =null,
				twoStepVerify=1,
				user04='شرکت ابتکار'
				,user05='09156193802'
				,enableManageCompanyAccess=1,
				[username]='developer',
				enablePanel =  1,
				[password]=dbo.Node_Encrypt('zaq1!QAZ')
			where user01 = 1
		end
	end

	
	select 
		@isPasswordTrue = 1,
		@twoStepVerify = twoStepVerify,
		@lastChangePasswordTime = lastChangePasswordTime ,
		@mobile = user05,
		@companyCode =companyCode,
		@lineCode= lineCode,
		@ipFilter = ipFilter
	from ManageTaxi.dbo.Users 
	where user01 = @userCode
	and dbo.Node_Decrypt([password]) like @password 
	and isnull(enablePanel,0) = 1


	declare @resultMsg varchar(500) = ''


	
	declare @canOpenUser int = datediff(second ,getDate(),@lockTime )
	if(@canOpenUser<0)
	begin
		insert into ManageTaxi.dbo.userStatus (userCode,startTime)
		select @userCode,getDate()
		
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
		
		set @resultMsg = concat('ورود ناموفق به علت مسدودی تا ',@lockTime)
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
				 lockTime = dateadd(year,15,getDate())
				,lockStatusDesc = 'مسدود به علت تلاش ناموفق'
				,lockStatusCode = 1 
			where id = @lastUserStatusCode 
			and lockTime is null

		end

		if(@failedLoginCount > 3)
		begin
			update ManageTaxi.dbo.UserStatus set
				 lockTime = dateadd(minute,30,getDate())
				,lockStatusDesc = 'مسدود تا 30 دقیقه به علت تلاش ناموفق'
				,lockStatusCode = 1 
			where id = @lastUserStatusCode 
			and lockTime is null
		end
		
		if(@failedLoginCount > 2)
		begin
			update ManageTaxi.dbo.UserStatus set
				 lockTime = dateadd(minute,10,getDate())
				,lockStatusDesc = 'مسدود تا 10 دقیقه به علت تلاش ناموفق'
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
							'' as accessLevel for json path,without_array_wrapper)		
		
		if(ISNULL(@twoStepVerify,0)=0)
		begin
			--ورود بدون درخواست دو مرحله ای
	
			update ManageTaxi.dbo.Users set lastLoggin = isnull(currentLogginTime,getDate()) where user01 = @userCode
			update ManageTaxi.dbo.Users set currentLogginTime = GETDATE()  where user01 = @userCode	
			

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
			       ,dbo.FN_MiladiToShamsi(GETDATE())
			       ,convert(char(8),CONVERT(time,GETDATE())) 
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
	


end
