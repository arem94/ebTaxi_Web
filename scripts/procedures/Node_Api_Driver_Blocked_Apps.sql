Create proc [dbo].[Node_Api_Driver_Blocked_Apps]
AS
BEGIN
    select packageName,appName from CloseApp where isnull(forDrivers,0)=1
END