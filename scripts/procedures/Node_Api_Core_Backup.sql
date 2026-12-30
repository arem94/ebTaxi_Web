Create proc [dbo].[Node_Api_Core_Backup]
AS
BEGIN

	declare @path varchar(500) 

	SELECT @path = concat([Dore08],'ebTaxi-',CONVERT(BIGINT, FORMAT(GETDATE(), 'yyyyMMddHHmmss')) ,'.bak')
	FROM [ManageTaxi].[dbo].[Doreh] 
	where Dore03 = 'ebTaxi'

	BACKUP DATABASE EbTaxi TO DISK = @path

END
