Create proc [dbo].[WeeklyPerformance]
AS
BEGIN
	delete from tblSocketLogs where saveDate < DATEADD(day,-15,getDate())
	delete from tblTripAlarmLogs where saveTime < DATEADD(day,-15,getDate())
END

