Create proc [dbo].[Node_Api_Operator_Driver_UnLock]
@lockCode int,
@toTime datetime2(7),
@desc varchar(100),
@userCode int,
@archive tinyint
AS
BEGIN
	exec [dbo].[Node_Api_Panel_Driver_UnLock] @lockCode,@toTime,@desc,@userCode,@archive
END








