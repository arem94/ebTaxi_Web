declare @hashPassForOldPassword varchar(100)
set @hashPassForOldPassword = case when  ISNUMERIC(@password) = 1 then dbo.hashingPassword(@password) else  dbo.hashingPassword(@userCode) end
	
UPDATE ManageTaxi.dbo.userPassword
SET archiveTime = GETDATE()
WHERE userCode = @userCode
  AND archiveTime IS NULL;

INSERT INTO ManageTaxi.dbo.userPassword
        (userCode, password, saveDate)
VALUES
        (@userCode, dbo.Node_Encrypt(@password), GETDATE());
