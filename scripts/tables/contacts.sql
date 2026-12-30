
alter table contacts add cooler tinyint null
go


alter table contacts add oddEvenPlan tinyint null
go

alter table contacts add offAlarm tinyint null
go

Alter table Contacts add uuid uniqueidentifier null
GO
CREATE INDEX IX_uuid ON Contacts (uuid desc);

GO
alter table contacts add arrivedTime datetime2(7) null

GO

CREATE INDEX IX_ServiceCompany ON Contacts (serviceCompany desc);

go

alter table contacts add discountCode int null
go

CREATE INDEX IX_discountCode ON Contacts (discountCode desc);

go


alter table contacts add serviceGroupCode int null
go

CREATE INDEX IX_serviceGroupCode ON Contacts (serviceGroupCode asc);

go

ALTER TABLE [dbo].[Contacts] ADD  CONSTRAINT [DF_Contacts_serviceGroupCode]  DEFAULT ((1)) FOR [serviceGroupCode]
GO

Alter Table Contacts add isForAnotherPerson tinyint null
go
Alter Table Contacts add otherPersonName varchar(50) null
go
Alter Table Contacts add otherPersonPhoneNumber varchar(11) null

go
CREATE INDEX IX_FreeService ON Contacts (freeService desc);
go
alter table contacts add agentType tinyint null
go
Alter table Contacts add CancellVoipStatus varchar(100) null
go
alter table contacts add routePathStr varchar(500) null
go
alter table contacts add tripTempReqId int null

go
alter table contacts add gender SmallInt null
go

alter table contacts add cancelTypeDrv int null
go
alter table contacts add cancelTypeOp int null
go
alter table contacts add cancellerOpCode int null
go
alter table contacts add didNotPay tinyint null
go
Alter table Contacts add copyTripCode int null
GO
CREATE INDEX IX_CopyTripCode ON Contacts (copyTripCode desc);
GO
Alter table Contacts add assignDriverBy int null
GO
Alter table contacts add changeStTime datetime2(7)
GO
Alter table contacts add driverPolicyAccept int null
GO
Alter table contacts add driverStationAccept int null
GO
Alter table contacts add accessibilityStr Varchar(500) null
GO
alter table contacts add calcDistance int null
GO
Alter table contacts add cityCode int null
GO
alter table contacts add callTime char(8) null
GO
alter table contacts add callDate char(10) null


GO
alter table contacts add totalDistance int null
GO
alter table contacts add totalDuration int null
GO
alter table contacts add calcPrice int null
GO
alter table contacts add driverTaxiMeterPrice int null
GO
alter table contacts add tempTripCode int null
GO
Alter table Contacts add tripReasonCode int null
GO
Alter table contacts add seenTime char(8) null
GO
Alter table contacts add custCode int null
GO
Alter table contacts add reviewPrice int null
GO
alter table contacts add priceSms char(8) null
GO
alter table contacts add mobile varchar(15) null
GO
alter table contacts add finishedBy int null
GO
Alter table contacts add fareAlternative int null
GO
Alter table contacts add stepPriceStage int null
GO
alter table contacts add publishTime datetime2(7) null
