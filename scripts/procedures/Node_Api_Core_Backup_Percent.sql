Create proc [dbo].[Node_Api_Core_Backup_Percent]
AS
BEGIN
	SELECT percent_complete as [percent] FROM sys.dm_exec_requests where command = 'BACKUP DATABASE'
END


