Create proc [dbo].[Job_Performance_2_10_18]
AS
BEGIN
	declare @path varchar(500) 

	SELECT @path = concat([Dore08],'ebTaxi-',CONVERT(BIGINT, FORMAT(GETDATE(), 'yyyyMMddHHmmss')) ,'.bak')
	FROM [ManageTaxi].[dbo].[Doreh] 
	where Dore03 = 'ebTaxi'

	BACKUP DATABASE EbTaxi TO DISK = @path

END