Create procedure [dbo].[Node_Api_Operator_ComplaintInsert]
@tripCode int ,
@opCode int,
@complaintDesc nvarchar(500),
@complaintType int
as
BEGIN

declare @opName nvarchar(100)
select @opName = User04 from manageTaxi.dbo.users where user01 = @opCode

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
	@opName,
	moshzone,
	dest,
	Contacts.CarType,
	@opCode,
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

    declare @operatorAutoCalcCahrge int
    select @operatorAutoCalcCahrge=operatorAutoCalcCahrge from Savabet
	if( isnull(@operatorAutoCalcCahrge,0)=1) 
	begin
       exec OperatorSetCreditDEbitService @opCode,@opCode,5,@tripCode,0,0,'',0
    end

	select 'با موفقیت ثبت شد' as msg


END