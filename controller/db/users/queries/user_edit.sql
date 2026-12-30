declare @hashUserForOldUser varchar(100)
declare @hashPassForOldUser varchar(100)
set @hashUserForOldUser = case when  ISNUMERIC(@username) = 1 then dbo.hashingUsername(@username) else  dbo.hashingUsername(@userCode) end
set @hashPassForOldUser = case when  ISNUMERIC(@password) = 1 then dbo.hashingPassword(@password) else  dbo.hashingPassword(@userCode) end
	
update ManageTaxi.dbo.Users  set 
	[user02]= @hashUserForOldUser,
	[user03]= @hashPassForOldUser,
	[username]= @username,
	[twoStepVerify]= @twoStepVerify,
	[user04]= @fullName,
	[user05]= @mobile,
	[address]= @address,
	[natCode]= @natCode,
	[relation]= @relation,
	companyCode= @companyCode,
	lineCode= @lineCode,
	ipFilter= @ipFilter,
	defStCode= @defStCode,
	enablePanel= @enablePanel,
	shebaNumber= @iban,
	enableDirectCall= @enableDirectCall,
	enableViewStations= @enableViewStations,
	enableListenCall= @enableListenCall,
	enableSendServiceToTaxi= @enableSendServiceToTaxi,
	enableSupport= @enableSupport,
	unauthorizedQue= @unauthorizedQue,
	mandatoryQue= @mandatoryQue,
	enableTrackingFeedback = @enableTrackingFeedback
where user01 = @userCode 


IF NOT EXISTS (
    SELECT 1
    FROM (
        SELECT TOP 1 password
        FROM ManageTaxi.dbo.userPassword
        WHERE userCode = @userCode
        ORDER BY saveDate DESC
    ) AS LastPassword
    WHERE dbo.Node_Decrypt(password) = @password
)
BEGIN
    UPDATE ManageTaxi.dbo.userPassword
    SET archiveTime = GETDATE()
    WHERE userCode = @userCode
      AND archiveTime IS NULL;

    INSERT INTO ManageTaxi.dbo.userPassword
        (userCode, password, saveDate)
    VALUES
        (@userCode, dbo.Node_Encrypt(@password), GETDATE());
END


delete from tblUserGroup where userCode = @userCode

insert into tblUserGroup
(userCode,groupCode)
values (@userCode,@userGroupCode)