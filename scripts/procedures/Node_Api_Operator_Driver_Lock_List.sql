Create proc [dbo].[Node_Api_Operator_Driver_Lock_List]
@smartCode bigInt,
@driverCode bigInt,
@desc varchar(100)
AS
BEGIN
	exec  [dbo].[Node_Api_Panel_Driver_Lock_List] @smartCode,@driverCode,@desc
END










