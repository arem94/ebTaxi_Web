Create procedure [dbo].[Node_Api_Customer_ComplaintInsert]
@tripUUID UniqueIdentifier ,
@phoneNumber varchar(11),
@userCode int,
@complaintDesc nvarchar(500),
@complaintType int
as
BEGIN
declare @tripCode int
select @tripCode = contid from Contacts where uuid = @tripUUID

INSERT INTO Shekayat (
		TaxiCode,
		DrvName,
		TaxiPlak,
		ShekCode,
		Sheksharh,
		ShekDate,
		ShekTime,
		LMoshCode,
		LMoshName,
		LMoshTel,
		Addr,
		Peygirikonande,
		ShMob,
		Maghsad,
		CarType,
		UserInsert,
		Result,
		ResidegiDate,
		ResTozih,
		ShekDateMain,
		tripCode
	)
	select 
	taxicode,
	concat (drivers.name,' ',drivers.family),
	concat(p2,ph,p3 ,'-',piran),
	@complaintType,
	@complaintDesc,
	dbo.getserverdate(),
	dbo.getServerTime(),
	moshCode,
	moshName,
	moshTel,
	moshAddr,
	'توسط برنامه',
	moshzone,
	dest,
	Contacts.CarType,
	-1,
	1,
	null,
	null,
	dbo.FN_MiladiToShamsi(GETDATE()),
	@tripCode
   from 
	Contacts 
	left join Khodro on (Contacts.khodroCode = Khodro.id) 
	left join Drivers on (Contacts.hoshcode = Drivers.ParNo) 
	left join Moshtarek on (Contacts.MoshCode = Moshtarek.MoshId)
	where contId = @tripCode

	select 'با موفقیت ثبت شد' as msg


END