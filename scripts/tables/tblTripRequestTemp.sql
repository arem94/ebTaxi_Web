
ALTER TABLE tblTripRequestTemp ADD 	disposal bit NULL
GO


ALTER TABLE tblTripRequestTemp ADD 	cooler bit NULL
GO


ALTER TABLE tblTripRequestTemp ADD 	driverSex tinyint NULL
GO

Alter table tblTripRequestTemp add tripCode int NULL

GO 
Alter table [tblTripRequestTemp] add reserveTime datetime2(7) null
GO
Alter table [tblTripRequestTemp] add escortCount int null
GO
Alter table [tblTripRequestTemp] add companyCode int null
GO
Alter table [tblTripRequestTemp] add lineCode int null
GO
Alter table [tblTripRequestTemp] add custName Varchar(100) null
GO
Alter table [tblTripRequestTemp] add oStCode int null
GO
Alter table [tblTripRequestTemp] add d1StCode int null
GO
Alter table [tblTripRequestTemp] add d2StCode int null
GO
alter table tblTripRequestTemp add agentType tinyint null
go
Alter table tblTripRequestTemp add smartCode int null
go
Alter table tblTripRequestTemp add carCode int null
go
Alter table tblTripRequestTemp add driverCode int null
GO
Alter table [tblTripRequestTemp] add calcPriceId int null
