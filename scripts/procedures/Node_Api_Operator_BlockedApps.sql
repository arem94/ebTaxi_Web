Create proc [dbo].[Node_Api_Operator_BlockedApps]
@packageName nvarchar(200) = null,
@userName varchar(50) = null
AS
BEGIN
  select packageName,appName from CloseApp where isnull(forOperators,0)=1 
END
