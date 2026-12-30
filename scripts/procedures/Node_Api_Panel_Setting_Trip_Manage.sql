Create proc [dbo].[Node_Api_Panel_Setting_Trip_Manage]
@userCode int
as
Begin
	select 
	redStatusPercent ,
	orangeStatusPercent,
	FreeService as autoFreeTripEnable,
	notAcceptPastDays ,
	notAcceptPercentPunish,
	autoExit,
	driverCanAutoAcceptEnable,
	forceDriverAutoAccept,
	startForceAutoAccept,
	endForceAutoAccept
	from savabet

end
