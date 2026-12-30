Create proc [dbo].[Node_Api_Driver_Feedback]
@driverCode int,
@smartCode int,
@carCode int
AS
BEGIN
	select 
		 @driverCode as driverCode,
		 @smartCode as smartCode,
		 @carCode as carCode,
		'https://mashhad133s.efspco.ir/driver-panel/feedback' as redirectUrl	
END