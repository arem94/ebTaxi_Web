Create proc [dbo].[Node_Api_Driver_ShortcutApps]
@driverCode int
AS
BEGIN
	  select 
	  isnull(packageDescription,'') as apkName
	  ,isnull(packageName,'') as packageName
 	  FROM packageList
END






