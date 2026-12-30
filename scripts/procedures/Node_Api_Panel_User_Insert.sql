Create proc [dbo].[Node_Api_Panel_User_Insert]
@firstName nvarchar(50),
@lastName nvarchar(50),
@password nvarchar(50),
@username nvarchar(500),
@relation varchar(50),
@natCode nvarchar(10),
@mobile nvarchar(11),
@tel nvarchar(30),
@address nvarchar(150),
@isArchive tinyint,
@twoStepVerify tinyint,
@companyCode int,
@lineCode int,
@defStCode int,
@userSip int,
@passSip varchar(100),
@sheba varchar(100),
@oldUserCode int,
@userCode int,
@uid int,
@ipFilter varchar(500),
@enablePanel bit
as
begin

		declare @count int
		declare @isTrue int = 0
		select @count = count(*) from ManageTaxi.dbo.Users 
		where user01 = @uid
		or UPPER(username) = UPPER(@username)
		or user02 = dbo.hashingUsername(@uid)

		if(@count=0)
		begin
			begin try
				if(isnull(@uid,0)=0)
				begin
					select @uid = max(user01)+1 from   ManageTaxi.dbo.Users 
				end


				declare @hashUserForOldUser varchar(100)
				declare @hashPassForOldUser varchar(100)

				set @hashUserForOldUser = case when  ISNUMERIC(@username) = 1 then dbo.hashingUsername(@username) else  dbo.hashingUsername(@uid) end
				set @hashPassForOldUser = case when  ISNUMERIC(@password) = 1 then dbo.hashingPassword(@password) else  dbo.hashingPassword(@uid) end
				INSERT INTO ManageTaxi.dbo.Users 

					   (
						[user01]	
						,[user02]
						,[user03]
						,[username]
						,[password]

						,[twoStepVerify]
						,[user04]
						,[user05]

						,[address]
						,[isArchive]
						,[startActivity]


						,[natCode]
						,[relation]
						,companyCode

						,lineCode
						,ipFilter
						,defStCode
						,userSip
						,passSip
						,enablePanel
						,shebaNumber)
				 VALUES
					   (@uid
					   ,@hashUserForOldUser
					   ,@hashPassForOldUser
					   ,@username
					   ,dbo.Node_Encrypt(@password)

					   ,@twoStepVerify
					   ,@firstName
					   ,@mobile

					   ,@address
					   ,@isArchive
					   ,getDate()

					   ,@natCode
					   ,@relation
					   ,@companyCode

					   ,@lineCode
					   ,@ipFilter
					   ,@defStCode
					   ,@userSip
					   ,@passSip
					   ,@enablePanel
					   ,@sheba)
				set @isTrue = @@ROWCOUNT
			end try
			begin catch
			end catch
		end
		else 
		begin
			update ManageTaxi.dbo.Users  set 
			  [username]=@username
			 ,[password]=dbo.Node_Encrypt(@password)
			 ,[twoStepVerify]=@twoStepVerify
			 ,[user04]=@firstName
			 ,[user05]=@mobile
			 ,[address]=@address
			 ,[isArchive]=@isArchive
			 ,[natCode]=@natCode
			 ,[relation]=@relation
			 ,companyCode=@companyCode
			 ,lineCode =@lineCode
			 ,ipFilter=@ipFilter
			 ,defStCode = @defStCode
			 ,userSip = @userSip
			 ,passSip = @passSip
			 ,enablePanel=@enablePanel
			 ,shebaNumber = @sheba
			where user01 = @uid 
			set @isTrue = @@ROWCOUNT
		end

		if(@isTrue>0)
		begin
			select 1 as status,'' as msg
		end
		else
		begin
			if(@count>0)
				select 0 as status,'این نام کاربری مجاز نمیباشد' as msg
			else
				select 0 as status,'شخص وارد شده تکراری است' as msg
		end
	
end