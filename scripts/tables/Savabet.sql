
ALTER TABLE Savabet ADD operatorChangeStChanel int null
go

ALTER TABLE Savabet ADD operatorShowRecentCall int null
go


ALTER TABLE Savabet ADD operatorShowRecentCall tinyint null
go


update savabet set operatorShowRecentCall =0 where operatorShowRecentCall  is null
go


ALTER TABLE Savabet ADD isDocumentsEnable tinyint null
go


update savabet set isDocumentsEnable =0 where isDocumentsEnable  is null
go


ALTER TABLE Savabet ADD customerMapCarsShowing tinyint null
go


update savabet set customerMapCarsShowing =0 where customerMapCarsShowing  is null
go



ALTER TABLE Savabet ADD isShowWalletCustomer tinyint null
go

update savabet set isShowWalletCustomer =1 where isShowWalletCustomer  is null
go

ALTER TABLE Savabet ADD shareAppContentCustomer varchar(1000) null
go

ALTER TABLE Savabet ADD rubikaIdCustomer varchar(500) null
go

ALTER TABLE Savabet ADD eitaaIdCustomer varchar(500) null
go


ALTER TABLE Savabet ADD coolerPrice numeric(18,0) null
go

-- customerCurrentAppVersion
ALTER TABLE Savabet ADD customerCurrentAppVersion  int null
go
update savabet set customerCurrentAppVersion =0 where customerCurrentAppVersion  is null
go

-- customerMinAppVersion
ALTER TABLE Savabet ADD customerMinAppVersion int null
go
update savabet set customerMinAppVersion =0 where customerMinAppVersion  is null
go

-- customerNewChangeContent
ALTER TABLE Savabet ADD customerNewChangeContent varchar(500) null
go
update savabet set customerNewChangeContent ='بهبود عملکرد برنامه در بخش طراحی' where customerNewChangeContent  is null
go

-- customerCurrentAppStyleVersion
ALTER TABLE Savabet ADD customerCurrentAppStyleVersion  int null
go
update savabet set customerCurrentAppStyleVersion =0 where customerCurrentAppStyleVersion  is null
go

-- customerAppStyleContent
ALTER TABLE Savabet ADD customerAppStyleContent varchar(4000) null
go

-- customerDefaultAppStyleContent
ALTER TABLE Savabet ADD customerDefaultAppStyleContent varchar(4000) null
go
update savabet set customerDefaultAppStyleContent ='{"primaryColor":"F5F5F5","darkPrimaryColor":"26353E","lightPrimaryColor":"323E45","onPrimaryColor":"1b2328","onPrimaryDarkColor":"e6e6e6","accentColor":"FFB300","accentFocusColor":"FF6F00","greyColor":"7a7a79","lightGreyColor":"b5b5b3","darkGreyColor":"545452","whiteColor":"FFFFFF","errorColor":"FFFFFF","darkBlueColor":"01579B","blueColor":"03A9F4","greenColor":"00C853","redColor":"DD3170","orangeColor":"FF9800","darkRedColor":"D81B60"}'
go

-- customergMapLightStyleContent
ALTER TABLE Savabet ADD customergMapLightStyleContent varchar(4000) null
go

-- customergMapDarkStyleContent
ALTER TABLE Savabet ADD customergMapDarkStyleContent varchar(4000) null
go
update savabet set customergMapDarkStyleContent ='[{"elementType":"geometry","stylers":[{"color":"#1e2528"}]},{"elementType":"labels.text.fill","stylers":[{"color":"#746855"}]},{"elementType":"labels.text.stroke","stylers":[{"color":"#1e2528"}]},{"featureType":"administrative.locality","elementType":"labels.text.fill","stylers":[{"color":"#d59563"}]},{"featureType":"poi","elementType":"labels.text.fill","stylers":[{"color":"#d59563"}]},{"featureType":"poi.park","elementType":"geometry","stylers":[{"color":"#263c3f"}]},{"featureType":"poi.park","elementType":"labels.text.fill","stylers":[{"color":"#6b9a76"}]},{"featureType":"road","elementType":"geometry","stylers":[{"color":"#38414e"}]},{"featureType":"road","elementType":"geometry.stroke","stylers":[{"color":"#212a37"}]},{"featureType":"road","elementType":"labels.text.fill","stylers":[{"color":"#9ca5b3"}]},{"featureType":"road.highway","elementType":"geometry","stylers":[{"color":"#746855"}]},{"featureType":"road.highway","elementType":"geometry.stroke","stylers":[{"color":"#1f2835"}]},{"featureType":"road.highway","elementType":"labels.text.fill","stylers":[{"color":"#f3d19c"}]},{"featureType":"transit","elementType":"geometry","stylers":[{"color":"#2f3948"}]},{"featureType":"transit.station","elementType":"labels.text.fill","stylers":[{"color":"#d59563"}]},{"featureType":"water","elementType":"geometry","stylers":[{"color":"#17263c"}]},{"featureType":"water","elementType":"labels.text.fill","stylers":[{"color":"#515c6d"}]},{"featureType":"water","elementType":"labels.text.stroke","stylers":[{"color":"#17263c"}]}]'
where customergMapDarkStyleContent  is null
go

-- isMaintenanceMode
ALTER TABLE Savabet ADD customerMaintenanceModeActive bit null
go
update savabet set customerMaintenanceModeActive =0 where customerMaintenanceModeActive  is null
go

-- maintenanceModeMessage
ALTER TABLE Savabet ADD customerMaintenanceModeMessage varchar(500) null
go
update savabet set customerMaintenanceModeMessage ='با عرض پوزش به دلیل انجام عملیات بروز رسانی و تعمیرات، برنامه موقتا در دسترس نمی باشد' where customerMaintenanceModeMessage  is null
go

-- customerprivacyPolicyUrl
ALTER TABLE Savabet ADD customerprivacyPolicyUrl varchar(500) null
go

ALTER TABLE Savabet ADD	directCallUrl varchar(300) NULL
GO

ALTER TABLE Savabet ADD	maxStopSpeed int NULL
GO

update Savabet set maxStopSpeed=12 where isnull(maxStopSpeed,0)=0

go


ALTER TABLE Savabet ADD	weatherAddedPercent int NULL
GO


ALTER TABLE Savabet ADD	weatherAddedPercentCustomer int NULL
GO

CREATE TABLE [dbo].[CarClassTaximeter]
(
	[classCode] [int] NOT NULL,
	[minPriceDay] [numeric](18, 0) NULL,
	[minPriceNight] [numeric](18, 0) NULL,
	[incomePrice] [numeric](18, 0) NULL,
	[pricePerKM] [numeric](18, 0) NULL,
	[pricePerStopingMin] [numeric](18, 0) NULL,
	[pricePerMovingMin] [numeric](18, 0) NULL,
	[firstKm] [int] NULL,
	[priceFirstKm] [numeric](18, 0) NULL,
	[freeDistance] [int] NULL,
	[freeStopTime] [int] NULL,
	[freeMoveTime] [int] NULL,
	[roundNumber] [int] NULL,
	[refreshNumber] [int] NULL,
	[increasePersentDay] [int] NULL,
	[increasePersentNight] [int] NULL,
	[maxStopSpeed] [int] NULL,
	[weatherAddedPercent] [int] NULL,
	CONSTRAINT [PK_CarClassTaximeter] PRIMARY KEY CLUSTERED 
(
	[classCode] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

alter table Savabet add trafficalCheck tinyint null
go


update Savabet set trafficalCheck=0 where trafficalCheck is null
go


alter table Savabet add trafficalStartTime varchar(8)  null
go

alter table Savabet add trafficalEndTime varchar(8)  null
go

alter table Savabet add oddEvenCheck tinyint null
go


update Savabet set oddEvenCheck=0 where oddEvenCheck is null
go

alter table Savabet add oddEvenStartTime varchar(8)  null
go

alter table Savabet add oddEvenEndTime varchar(8)  null
go


alter table savabet add driverRegisterLink varchar(500) null
GO

alter table savabet add customerDirectAppLink varchar(500) null


GO
alter table savabet add  pwaAddress nvarchar(500) null
go


alter table Savabet add priorityAlarmPeriodic tinyint null
go

alter table Savabet add requireDestAddr tinyint null
go


alter table Savabet add ViewLast10StService tinyint null

go

alter table Mashhad_lines add activeLogin tinyint null

go


alter table Savabet add MultyLineService tinyint null
go

alter table Savabet add codeGenfirstNumber tinyint null
go

alter table Savabet add codeGenLineLen tinyint null
go

alter table Savabet add codeGenCodeLen tinyint null
go


ALTER TABLE [dbo].[Savabet] ADD  CONSTRAINT [DF_Savabet_MultyLineService]  DEFAULT ((0)) FOR [MultyLineService]
GO

-- customerDirectPayEnable
ALTER TABLE Savabet ADD customerDirectPayEnable  bit null
go
update savabet set customerDirectPayEnable =0 where customerDirectPayEnable  is null
go

-- customerChatEnable
ALTER TABLE Savabet ADD customerChatEnable  bit null
go
update savabet set customerChatEnable =0 where customerChatEnable  is null
go

-- showPassangerNameInFreeService
ALTER TABLE Savabet ADD showPassangerNameInFreeService  bit null
go
update savabet set showPassangerNameInFreeService =1 where showPassangerNameInFreeService  is null
go

-- customerCheckStatusApiTime
ALTER TABLE Savabet ADD customerCheckStatusApiTime  int null
go
update savabet set customerCheckStatusApiTime =15 where customerCheckStatusApiTime  is null
go
-- customerSmsAutofill
ALTER TABLE Savabet ADD customerSmsAutofill  int null
go
update savabet set customerSmsAutofill =0 where customerSmsAutofill  is null
go
alter table Savabet add surveyPaymentUrl varchar(200) null
go
alter table savabet add shareTripEnable tinyint null
go
alter table savabet add closeTripEnable tinyint null
go
alter table savabet add workInStation tinyint null
go
alter table savabet add inPersonEnable tinyint null
go
alter table savabet add viewDistInLast10Trip tinyint null
go
alter table savabet add opAppLastVersion int null
go
alter table savabet add opAppLastActiveVersion int null
go
alter table savabet add opAppDownloadLink Varchar(500) null
GO
-- توضیحات پایین نظر سنجی
alter table Savabet add redSurveyDesc varchar(8000) null
go
alter table Savabet add greenSurveyDesc varchar(8000) null
go
alter table Savabet add blackSurveyDesc varchar(8000) null
go
alter table savabet add allowFinishTripAfterMin int null
go
alter table savabet add mapType Varchar(10) null
go
alter table savabet add mapTypeForce bit null
go
alter table savabet add osmTileSource Varchar(500) null
go
alter table savabet add driverCanAddReceipt tinyint null
go
alter table savabet add driverCanCard2card tinyint null
go
alter table savabet add driverCanAddIBAN tinyint null
go
alter table savabet add driverCarRequestSOS tinyint null
go
alter table savabet add driverTripInPersonEnable tinyint null
go
alter table savabet add driverTripAcceptLongClick tinyint null
go
alter table savabet add voipPathLocal varchar(500) null
go
alter table savabet alter column queNumbers varchar(100)
go
alter table savabet add opAppCheckDeviceId int
go
alter table savabet add orangeStatusPercent int null
go
alter table savabet add redStatusPercent int null
GO
Alter Table Savabet add showDriverCommissionTurnOver tinyint null
GO
Alter Table Savabet add showPassengerCountForDriver tinyint null
GO
Alter Table Savabet add dontShowDriverTripPrice tinyint null

GO
Alter Table Savabet add enableNightStation tinyint null
GO
Alter Table Savabet add nightStStartTime 	char(8) null
GO
Alter Table Savabet add nightStEndTime	char(8)  null
go
Alter Table Savabet add nightFreeDistanceInc int null
go
Alter table savabet add  allowedTripCountNotAccept int null


go
Alter table savabet add  enableNightStaion tinyint null

GO
Alter table savabet add driverCanAutoAcceptEnable tinyint null
GO
Alter table savabet add canEditOriginStWithCode tinyint null
GO
Alter table savabet add supportEnable tinyint null
GO
Alter table savabet add showDriverTurnsEnable tinyint null
GO
Alter table savabet add currentTripShowEnable tinyint null

GO
Alter table savabet add notAcceptPercentPunish int null
GO
Alter table savabet add notAcceptPastDays int null
GO
Alter table savabet add performanceReportEnable tinyint null
GO
Alter table savabet add onlyRegisterStInAround tinyint null
GO
Alter table Savabet add forceDriverAutoAccept tinyint null
Go
Alter Table Savabet Add startForceAutoAccept int null
GO
Alter Table Savabet Add endForceAutoAccept int null
GO
Alter table Savabet add driverLongTimeWaiting int null
GO
Alter table Savabet add internalDistance int null

GO
Alter table savabet add canCopyForm tinyint null 
CONSTRAINT DF_savabet_canCopyForm DEFAULT 1;

GO
alter table savabet add callCustomerNotifyEnable tinyint null
GO
alter table savabet add accessibilityEnable bit null
GO
alter table savabet add internalTripCount4Score int null
GO

-- customerMapConfig
ALTER TABLE Savabet ADD customerMapConfig  varchar(200) null
go
update savabet set customerMapConfig ='{"url":"https://tile.thunderforest.com/atlas/{z}/{x}/{y}.png"}' where customerMapConfig  is null
go
alter table savabet add allowChangeDeviceDriver tinyint null

go

alter table savabet add nightStExtraMinute int null

go

alter table savabet add nightStExtraMinute int null

go

alter table savabet add nightStWaitInQueMinute int null

go
alter table savabet add betweenTwoRequestStIO int null

go
alter table savabet add fakeGpsEnable tinyint null

go

alter table savabet add opSearchAddressType int null

GO

alter table savabet add tripAssignDriverNotify tinyint null

go

alter table savabet add webApiTariffPath varchar(200) null

go

alter table savabet add webApiaccessibilityList varchar(200) null

go

alter table savabet add webApiTripAvailable varchar(200) null

go

alter table savabet add webApiTripPublish varchar(200) null

go

