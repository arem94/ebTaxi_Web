Create proc [dbo].[Job_Performance_Weekly]
AS
BEGIN
	delete from tblSocketLogs where saveDate < DATEADD(day,-5,getDate())
	delete from tblTripAlarmLogs where saveTime < DATEADD(day,-5,getDate())
END

