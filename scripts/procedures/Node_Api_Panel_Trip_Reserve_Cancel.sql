Create proc [dbo].[Node_Api_Panel_Trip_Reserve_Cancel]
	@uuid uniqueidentifier

AS
BEGIN
	update tblReserve set cancelTime = getDate() where uuid = @uuid
	
	select 
	MobGPS as drvMob,
	tblTripRequestTemp.mobile as custMob,
	'سفر رزور شما لغو گردید' as custMsg,
	'همکار محترم سفر رزرو شما لغو گردید' as drvMsg
	from tblReserve
	left outer join Contacts on tblReserve.tripCode = Contacts.ContId
	left outer join Khodro on Contacts.KhodroCode = Khodro.id
	left outer join CarKhat on CarKhat.CarId = Khodro.id
	left outer join tblTripRequestTemp on tblReserve.reqId = tblTripRequestTemp.id
	where tblReserve.uuid = @uuid

	
END

