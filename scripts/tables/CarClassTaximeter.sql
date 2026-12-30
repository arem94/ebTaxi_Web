
alter table CarClassTaximeter add startStation int null
go


alter table CarClassTaximeter add endStation int null
go



alter table CarClassTaximeter add percentSecondPathFromStartPrice int null
go


alter table CarClassTaximeter add extraKmMaXDriver int null
go


alter table CarClassTaximeter add distanceCity int null
go


alter table CarClassTaximeter add outCityPrice Numeric(18,0) null
go

alter table CarClassTaximeter add returnServicePerc int null
go





	alter table CarClassTaximeter add nightFrom int null
	go
	alter table CarClassTaximeter add nightTo int null
	go
	alter table CarClassTaximeter add isExpire tinyint null
	go
	alter table CarClassTaximeter add tariffName varchar(100) null
	go
	alter table CarClassTaximeter add isSharedTrip tinyint null

	go
	alter table CarClassTaximeter add coolerPrice numeric(18,0) null
	go
	alter table CarClassTaximeter add insurancePrice numeric(18,0) null
	go
	alter table CarClassTaximeter add extraLoad numeric(18,0) null
	go
	alter table CarClassTaximeter add extraPassenger numeric(18,0) null

    go
	Alter table CarClassTaximeter drop CONSTRAINT PK_CarClassTaximeter
	go
	alter table CarClassTaximeter add [tId] [int] IDENTITY(1,1) NOT NULL
	go
	alter table CarClassTaximeter add CONSTRAINT [PK_CarClassTaximeter] PRIMARY KEY CLUSTERED 
	(
		[tId] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]

	
go
Alter table CarClassTaximeter add saveDate dateTime2(7) null
go
Alter table CarClassTaximeter add archiveDate dateTime2(7) null
go
Alter table CarClassTaximeter add useInTaximeter tinyint null
go
Alter table CarClassTaximeter add useInAppSevice tinyint null
go
Alter table CarClassTaximeter add useInCallSevice tinyint null
go

Alter table CarClassTaximeter add weatherConditionCode int null
go

Alter table CarClassTaximeter add parkingPrice numeric(18, 0) null
go

alter table CarClassTaximeter add staticPrice numeric(18, 0) null
go
Alter table carClassTaxiMeter add companyCode int null
go
Alter table carClassTaxiMeter add lineCode int null

GO
Alter table CarClassTaxiMeter add carDegree int null
GO
Alter table CarClassTaxiMeter add toArea int null
GO
Alter table CarClassTaxiMeter add carType int null

go

Alter table CarClassTaxiMeter add toAreaType tinyint null

go

ALTER TABLE [dbo].[CarClassTaximeter] ADD  CONSTRAINT [DF_CarClassTaximeter_toAreaType]  DEFAULT ((0)) FOR [toAreaType]
GO

EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'0  both  1 source   2 destination' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'CarClassTaximeter', @level2type=N'COLUMN',@level2name=N'toAreaType'
GO






