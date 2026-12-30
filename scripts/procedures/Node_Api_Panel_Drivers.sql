Create proc [dbo].[Node_Api_Panel_Drivers]
@offset int = 0,
@firstName nvarchar(50),
@lastName nvarchar(50),
@natCode nvarchar(10),
@phoneNumber nvarchar(11),
@smartCode int,
@companyCode int,
@lineCode int,
@userCode int
as
begin

	
	declare @pageSize int = 100
	if(@offset=-1)
	begin
		set @offset = 0
		set @pageSize = 100000
	end


	select 
	parNo as smartCode,
	[Name] as firstName,
	Family as lastName,
	Father as fatherName,
	dbo.Node_2DateTime(BDate,'12:00:00') as birthDate,
	ShNo as birthCert,
	NatCode as natCode,
	BPlace as birthPlace,
	Tahsil as education,
	Mobile as mobile,
	Tel as tel,
	Jensiat as gender,
	Married as married,
	Addr as addr,
	zipCode as zipCode,
	bank as bankName,
	hesabNo as bankAccNum,
	sheba as bankIBAN,
	HesabKart as bankCardNum,
	GovNo as dlNum,
	GovPlace as dlPlace,
	GovYear as dlDuration,
	GovDate as dlIssueDate,
    Samak as dlHearing,
    Einak as dlGlasses,
	KhedStatus as dutyStatus,
    KhedNo as dutyCardNum,
    KhedDate as dutyEndDate,
    Isargari as dutyIsaar,
    Janbazi as  dutyIsaarPercent,
	--dbo.Node_isDriverLock_BySmartCode(parNo) as isLock
  	0 as isLock,
	  RFID

	from Drivers 
	where 
	([Name] LIKE '%'+@firstName+'%'   or isnull(@firstName,'')='') 
	and
	([Family] LIKE '%'+@lastName+'%'  or isnull(@lastName,'')='') 
	and
	([NatCode] LIKE '%'+@natCode+'%' or isnull(@natCode,'')='') 
	and 
	([ParNo] = @smartCode or isnull(@smartCode,-1)=-1) 
	and dbo.Node_IsMemberOfCompany(@userCode, Drivers.companyCode) = 1
	and (@phoneNumber is null or @phoneNumber = Mobile)
	order by parNo desc  OFFSET isnull(@Offset,0) ROWS FETCH NEXT @pageSize ROWS ONLY
end


