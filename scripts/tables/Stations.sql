
alter table Stations add oddEven tinyint null
go

update Stations set oddEven=0 where oddEven is null
go


Alter Table Stations add displayForDriver tinyint not null 
CONSTRAINT displayForDriver_d DEFAULT 1  WITH VALUES;

go
alter table stations add politics varchar(150) null
go

alter table Stations add trafficalStartTime char(8) null
go

alter table Stations add trafficalEndTime char(8) null
go

alter table Stations add oddEvenStartTime char(8) null
go

alter table Stations add oddEvenEndTime char(8) null
go

update  [Stations] set Long=ltrim(rtrim(Long)), Lat=ltrim(rtrim(Lat))

go



alter table Stations add companyCode int null
go

alter table Stations add lineCode int null
go


CREATE INDEX IX_Stations_companyCode ON Stations (companyCode asc);

go


CREATE INDEX IX_Stations_lineCode ON Stations (lineCode desc);

go


ALTER TABLE [dbo].[Stations] ADD  CONSTRAINT [DF_Stations_companyCode]  DEFAULT ((1)) FOR [companyCode]
GO


Alter table [dbo].[Stations] add tag varchar(50) null
go

Alter table Stations add nightStCode  int null

go

Alter table Stations add nightStCode2  int null

go


Alter table Stations add freeServiceDistance  int null

go

Alter table Stations add activeTimeEnable  tinyint null

go


Alter table Stations add activeTimeStart char(8) null

go


Alter table Stations add activeTimeEnd  char(8) null

go

update Stations set activeTimeEnable=0 where activeTimeEnable is null
 
go


Alter table Stations add activeTimeStart2 char(8) null

go


Alter table Stations add activeTimeEnd2  char(8) null

go


ALTER TABLE [dbo].[Stations] ADD  CONSTRAINT [DF_Stations_Traffical]  DEFAULT ((0)) FOR [Traffical]
GO

ALTER TABLE [dbo].[Stations] ADD  CONSTRAINT [DF_Stations_enableForCancelCall]  DEFAULT ((0)) FOR [enableForCancelCall]
GO

ALTER TABLE [dbo].[Stations] ADD  CONSTRAINT [DF_Stations_enableForCancelAuto]  DEFAULT ((0)) FOR [enableForCancelAuto]
GO

ALTER TABLE [dbo].[Stations] ADD  CONSTRAINT [DF_Stations_enableAutoExit]  DEFAULT ((0)) FOR [enableAutoExit]
GO

ALTER TABLE [dbo].[Stations] ADD  CONSTRAINT [DF_Stations_outsideCity]  DEFAULT ((0)) FOR [outsideCity]
GO

ALTER TABLE [dbo].[Stations] ADD  CONSTRAINT [DF_Stations_enableAutoService]  DEFAULT ((1)) FOR [enableAutoService]
GO

ALTER TABLE [dbo].[Stations] ADD  CONSTRAINT [DF_Stations_enableAutoFreeService]  DEFAULT ((1)) FOR [enableAutoFreeService]
GO

ALTER TABLE [dbo].[Stations] ADD  CONSTRAINT [DF_Stations_pushSecond  ]  DEFAULT ((1)) FOR [pushSecond]
GO

ALTER TABLE [dbo].[Stations] ADD  CONSTRAINT [DF_Stations_pushthird]  DEFAULT ((1)) FOR [pushthird]
GO

ALTER TABLE [dbo].[Stations] ADD  CONSTRAINT [displayForDriver_d]  DEFAULT ((1)) FOR [displayForDriver]
GO

ALTER TABLE [dbo].[Stations] ADD  CONSTRAINT [DF_Stations_politics]  DEFAULT ('1-2-A-F') FOR [politics]
GO


ALTER TABLE [dbo].[Stations] ADD  CONSTRAINT [DF_Stations_activeTimeEnable]  DEFAULT ((0)) FOR [activeTimeEnable]
GO

ALTER TABLE [dbo].[Stations] ADD  CONSTRAINT [DF_Stations_activeTimeStart]  DEFAULT ('00:00:00') FOR [activeTimeStart]
GO

ALTER TABLE [dbo].[Stations] ADD  CONSTRAINT [DF_Stations_activeTimeEnd]  DEFAULT ('23:59:59') FOR [activeTimeEnd]
GO

alter table stations add tripFactorDesc  varchar(2000) null 

go

alter table stations add distanceNight int  null 

go

alter table stations add differencePriceInSource numeric(18,0)  null 

go

alter table stations add differencePriceInDestination numeric(18,0)  null 

go


Alter table Stations add nightStCode3  int null

go


Alter table Stations add thirdStation  int null

go


Alter table stations add alternativeAutoAcceptEnable tinyint null


Alter table Stations add nightLat float null

go

Alter table Stations add nightLon float null

go
Alter table stations add dayPolygon geometry null
GO  
Alter table stations add nightPolygon geometry null


