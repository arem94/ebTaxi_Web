Create proc [dbo].[Node_Api_Panel_Setting_Driver]
@userCode int
as
Begin
	select 
	versionDriver as driverAppVersion,
	updateversionDriver as lastActiveDriverAppVersion,
	driverAppUrl,
	cardBankName,
	cardNumber as cardBankNumber,
	ownerName as cardOwnerName,
	accountBankName,
	accountNumber as accountBankNumber,
	accountOwnerName,
	isnull(shareTripEnable,0) as shareTripEnable,
	isnull(closeTripEnable,0) as closeTripEnable,
	isnull(workInStation,0) as workInStation,
	manualStRegister ,
	isnull(inPersonEnable,0) as inPersonEnable,
	viewLast10StService,
	isnull(viewDistInLast10Trip,0) as viewDistInLast10Trip,
	periodNewTripAlarm,
	tripCancelable,
	balanceInMainPage,
	CustTripCount as showTripCount,
	reviewPriceEnable,
	reviewPriceLessAllow,

	maxPriceNotFilled,
	limitServiceCharge,
	limitServiceChargePrice,
	timeForExitStation,
	timeBackToPriority,
	timeStopSendService,
	freeSerDistance,
	supportNumber,

	minimumCharge,
	maximumCharge,
	onlinePay,
	debtBalanceEnableOnPayment,
	paymentPrice1,
	paymentPrice2,
	paymentPrice3,



	changeVoiceEnable as changeRingtoneEnable,
    driverTripInPersonEnable as driverTripInPersonEnable, 
	driverCarRequestSOS as driverCarRequestSOS ,
    driverCanAddIBAN as driverCanAddIBAN ,
    driverCanCard2card as driverCanCard2card ,
    driverCanAddReceipt as driverCanAddReceipt ,
    osmTileSource as osmTileSource ,
    mapTypeForce as mapTypeForce ,
    mapType as mapType ,
    allowFinishTripAfterMin as allowFinishTripAfterMin,
    driverTripAcceptLongClick as driverTripAcceptLongClick,
	showDriverCommissionTurnOver ,
	showPassengerCountForDriver,
	dontShowDriverTripPrice,
	currentTripShowEnable,
	onlyRegisterStInAround,
	showDriverTurnsEnable

	from savabet

end