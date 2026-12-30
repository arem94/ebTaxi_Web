Create procedure [dbo].[Node_Api_Customer_MyCity_Verify] (
@GUID VarChar(100),
@deviceId varchar(17)
)
as
begin
	declare @mobile varchar(100)
	declare @fullName varchar(100)
	declare @gender varchar(100)
	declare @nationalCode varchar(100)
	declare @birth varchar(100)
	declare @firstname varchar(100)
	declare @lastName varchar(100)

	select 
	@mobile=phoneNumber,
	@fullName=fullName,
	@lastName = lastName,
	@firstname = firstName,
	@gender=gender,
	@nationalCode=nationalCode,
	@birth=birthDate 
	from regFromMyCity
	where [GUID] = @GUID


	declare @status bit = 0
	declare @custCode int=0
	declare @custName varchar(200)
	declare @custMail varchar(200)
	declare @custAddr varchar(200)
	declare @registered tinyint = 1
	declare @msg varchar(500) 
	if(ltrim(rtrim(@mobile))<>'')
	begin
		declare @mob2 varchar(11) = dbo.RemoveFirstZero(@mobile)
		update Eshterakat
		set EshName = @fullName,
		firstname = @firstname,
		lastName = @lastName,
		natCode = @nationalCode,
		birthDate = @birth
		where MainMob = @mob2
		select 
		 @custCode=EshId
		,@custName=EshName
		,@custMail=Email
		,@custAddr=EshAddr
		from Eshterakat 
		left outer join EshTels on (EshCode=EshId)
		where ((EshTel=@mob2)or(MainMob=@mob2))

		if isnull(@custCode,0)=0
		begin
			set @registered = 0
			select top 1 @custCode = EshId from Eshterakat order by EshId desc
			set @custCode=ISNULL(@custCode,0)+1
			insert into Eshterakat(EshId,EshClass,MainMob,IMEI,EshName,firstname,lastName,birthDate,natCode)
			 values(@custCode,3,@mob2,@deviceId,@fullName,@firstname,@lastName,@birth,@nationalCode)
		end
		set @status = 1
		set @msg = 'خوش آمديد'
	end

	delete from regFromMyCity
	where [GUID] = @GUID
	select 
	@status as [status],-- 1  or  0
	@custCode as custCode,
	@registered as registered,--first time login
	@mobile as phoneNumber,
	@msg as msg

end