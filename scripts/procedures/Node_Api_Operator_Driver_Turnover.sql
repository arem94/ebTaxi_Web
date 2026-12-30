Create proc [dbo].[Node_Api_Operator_Driver_Turnover] 
@driverCode bigInt ,
@carCode bigInt ,
@smartCode bigInt
as
begin
	exec dbo.[Node_Api_Driver_Turnover]  @driverCode,@carCode,@smartCode,@natCode = null
 end