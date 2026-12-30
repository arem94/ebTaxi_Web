Create proc [dbo].[Node_Api_Driver_AccessLevel]
(@driverCode int,@carCode int,@smartCode int)
as
begin
	select
	0 as documentsPart,
	0 as changeTripStation,
	0 as changeNotificationAlarm,
	0 as financialInMain,
	0 as onlinePayment

end