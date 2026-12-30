Create proc [dbo].[Node_Api_Operator_Report_TimeLine]
@driverCode int,
@stCode int,
@toTime datetime2(7),
@fromTime datetime2(7),
@userCode int

AS
BEGIN
	exec [dbo].[Node_Api_Panel_Report_TimeLine] @driverCode,
											@stCode,
											@toTime,
											@fromTime,
											@userCode
END

