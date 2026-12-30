Create proc [dbo].[Node_Api_Panel_Setting_Trip_Manage_Update]
@redStatusPercent int,
@orangeStatusPercent int,
@companyCode int,
@autoFreeTripEnable int,
@userCode int,
@notAcceptPastDays int,
@notAcceptPercentPunish int,
@autoExit int,
@driverCanAutoAcceptEnable int,
@forceDriverAutoAccept int,
@startForceAutoAccept int,
@endForceAutoAccept int
as
Begin
	update Savabet set  
    redStatusPercent = @redStatusPercent,
    orangeStatusPercent =  @orangeStatusPercent,
	FreeService = @autoFreeTripEnable,
	notAcceptPastDays = @notAcceptPastDays,
	notAcceptPercentPunish = @notAcceptPercentPunish,
	autoExit = @autoExit,
	driverCanAutoAcceptEnable = @driverCanAutoAcceptEnable,
	forceDriverAutoAccept = @forceDriverAutoAccept,
	startForceAutoAccept = @startForceAutoAccept,
	endForceAutoAccept = @endForceAutoAccept
	select ' به روز رسانی با موفقیت انجام شد' as msg ,1 as status
end