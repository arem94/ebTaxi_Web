declare @userCode int = null
select @userCode = max(user01)+1 from   ManageTaxi.dbo.Users 
set @userCode = isnull(@userCode,1)

declare @hashUserForOldUser varchar(100)
declare @hashPassForOldUser varchar(100)
set @hashUserForOldUser = case when  ISNUMERIC(@username) = 1 then dbo.hashingUsername(@username) else  dbo.hashingUsername(@userCode) end
set @hashPassForOldUser = case when  ISNUMERIC(@password) = 1 then dbo.hashingPassword(@password) else  dbo.hashingPassword(@userCode) end
INSERT INTO ManageTaxi.dbo.Users 

				   (
					[user01]	
					,[user02]
					,[user03]
					,[username]

					,[twoStepVerify]
					,[user04]
					,[user05]

					,[address]
					,[startActivity]


					,[natCode]
					,[relation]
					,companyCode

					,lineCode
					,ipFilter
					,defStCode
					
					,enablePanel
					,shebaNumber
					,enableDirectCall
					,enableTrackingFeedback
					,enableViewStations
					,enableListenCall
					,enableSendServiceToTaxi
					,enableSupport
					,unauthorizedQue
					,mandatoryQue
					,parentUser)
 VALUES
				   (@userCode
				   ,@hashUserForOldUser
				   ,@hashPassForOldUser
				   ,@username

				   ,@twoStepVerify
				   ,@fullName
				   ,@mobile

				   ,@address
				   ,getDate()

				   ,@natCode
				   ,@relation
				   ,@companyCode

				   ,@lineCode
				   ,@ipFilter
				   ,@defStCode
		
				   ,@enablePanel
				   ,@iban
				   ,@enableDirectCall
				   ,@enableTrackingFeedback
				   ,@enableViewStations
				   ,@enableListenCall
				   ,@enableSendServiceToTaxi
				   ,@enableSupport
				   ,@unauthorizedQue
				   ,@mandatoryQue
				   
				   ,@parentUser)


insert into ManageTaxi.dbo.userPassword
(userCode,password,saveDate)
select @userCode,dbo.Node_Encrypt(@password),getDate()


delete from tblUserGroup where userCode = @userCode

insert into tblUserGroup
(userCode,groupCode)
values (@userCode,@userGroupCode)