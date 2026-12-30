Create proc [dbo].[Node_Api_Customer_Check_User_V2]
	@phoneNumber varchar(11),
	@userCode int,

	@deviceId nvarchar(17)
AS
BEGIN
	declare @neshanKey nvarchar(500) = '';
	declare @pushToken nvarchar(500) = '';
	declare @pushAddress nvarchar(500) = '';
	declare @pushPID int = 2;
	declare @lastActiveTripCode uniqueIdentifier ;
	declare @lastActiveTripStatus int = 0;
	declare @isUserActive bit = 1;
	declare @onlinePayment bit = 1;
	declare @shareAppContentCustomer varchar(1000);
	declare @isShowWalletCustomer bit=0;

	select
		@onlinePayment					=isnull(onlinePayCustomer,0),
		@pushAddress					=isnull(pushServerUrl,''),
		@shareAppContentCustomer		=ISNULL(shareAppContentCustomer,''),
		@isShowWalletCustomer 			=ISNULL(isShowWalletCustomer, 0)
	from savabet

	declare @nonZeroPhoneNumber varchar(11)
	set @nonZeroPhoneNumber = dbo.RemoveFirstZero(@phoneNumber)

	Select top 1
		@lastActiveTripCode= uuid , @lastActiveTripStatus = dbo.GetTripStatus(contid)
	from Contacts left join Moshtarek on moshcode=MoshId
	where isnull(finished,0)=0 and (Status in (0,1))and moshzone=@nonZeroPhoneNumber
	order by contid desc

	declare @custCode int=0
	declare @custName varchar(200)
	declare @custMail varchar(200)
	declare @custAddr varchar(200)

	select
		@custCode=EshId
		 , @custName=EshName
		 , @custMail=Email
		 , @custAddr=EshAddr
	from Eshterakat
	where EshId = @userCode

	select
		@pushToken		 			as pushToken,
		@pushAddress 				as pushAddress ,
		@pushPID 		 			as pushPID ,
		@lastActiveTripCode 		as lastTripUUID,
		@lastActiveTripStatus		as lastTripStatus,
		@isUserActive 		 		as isUserActive ,
		@onlinePayment 				as onlinePayment,
		@isShowWalletCustomer 		as isShowWallet,
		@custCode 					as custCode,
		cast(case when isnull(@custName,'')='' then 0 else 1 end as bit) as isUserInfoCompelete,
		dbo.GetBalance(@userCode) 	as balance,
		isnull(@custName,'') 		as custFirstName,
		'' 							as custLastName,
		isnull(@custMail,'') 		as custMail,
		isnull(@custAddr,'') 		as custAddr,
		isnull(@neshanKey,'') 		as neshanKey,
		@shareAppContentCustomer 	as shareAppContent,
		@phoneNumber				as phoneNumber
END




