Create proc [dbo].[Node_Api_Operator_Driver_Lock]
@smartCode int,
@fromTime datetime2(7),
@toTime datetime2(7),
@desc varchar(100),
@userCode int
AS
BEGIN
	exec [dbo].[Node_Api_Panel_Driver_Lock] @smartCode,@fromTime,@toTime,@desc,@userCode
END


