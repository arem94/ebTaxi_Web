
alter table contactsTemp add cooler tinyint null
go

alter table contactsTemp add oddEvenPlan tinyint null
go

alter table contactsTemp add offAlarm tinyint null
go



alter table contactsTemp add uuid uniqueidentifier null
go


alter table contactsTemp add arrivedTime datetime2(7) null
go
alter table contactsTemp add agentType tinyint null
go 
alter table contactsTemp add WebPanelStatus tinyint null



CREATE INDEX IX_CTServiceCompany ON contactsTemp (serviceCompany desc);

go

alter table contactsTemp add discountCode int null
go

CREATE INDEX IX_CTdiscountCode ON contactsTemp (discountCode desc);

go


alter table contactsTemp add serviceGroupCode int null
go

CREATE INDEX IX_CTserviceGroupCode ON contactsTemp (serviceGroupCode asc);

go

Alter Table ContactsTemp add isForAnotherPerson tinyint null
go
Alter Table ContactsTemp add otherPersonName varchar(50) null
go
Alter Table ContactsTemp add otherPersonPhoneNumber varchar(11) null
go
alter table ContactsTemp add voipId varchar(25) null
go
alter table contactsTemp add tripTempReqId int null
go
alter table contactsTemp add gender SmallInt null
go
alter table contactsTemp add cancelTypeDrv int null
go
alter table contactsTemp add cancelTypeOp int null
go
alter table contactsTemp add cancellerOpCode int null
go
alter table contactsTemp add didNotPay tinyint null
GO
Alter table contactsTemp add copyTripCode int null

GO
Alter table ContactsTemp add assignDriverBy int null
GO
Alter table contactsTemp add changeStTime datetime2(7)
GO
Alter table contactsTemp add driverPolicyAccept int null
GO
Alter table contactsTemp add driverStationAccept int null
GO
Alter table contactsTemp add accessibilityStr Varchar(500) null
GO
alter table contactsTemp add calcDistance int null
GO
Alter table contactsTemp add cityCode int null
GO
alter table contactsTemp add callTime char(8) null
GO
alter table contactsTemp add callDate char(10) null
GO
alter table contactsTemp add totalDistance int null
GO
alter table contactsTemp add totalDuration int null
GO
alter table contactsTemp add calcPrice int null
GO
alter table contactsTemp add driverTaxiMeterPrice int null
GO
alter table contactsTemp add tempTripCode int null
GO
Alter table ContactsTemp add tripReasonCode int null
GO
Alter table ContactsTemp add seenTime char(8) null
GO
Alter table contactsTemp add custCode int null
GO
Alter table contactsTemp add reviewPrice int null
GO
alter table contactsTemp add mobile varchar(15) null
GO
alter table contactsTemp add priceSms char(8) null
Go
alter table contactsTemp add publishTime datetime2(7) null