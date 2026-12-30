
CREATE TABLE [ebLogs].[dbo].[tblTaxiMeter](
	[tmId] [bigint] NOT NULL,
	[smartCode] [bigint] NULL,
	[carCode] [bigint] NULL,
	[natCode] [char](10) NULL,
	[passengerCode] [int] NULL,
	[sex] [tinyint] NULL,
	[startDate] [datetime2](7) NULL,
	[endDate] [datetime2](7) NULL,
	[price] [numeric](18, 0) NULL,
	[distance] [int] NULL,
	[movingTime] [int] NULL,
	[stopTime] [int] NULL,
	[pauseTime] [int] NULL,
	[moreLoading] [tinyint] NULL,
	[uuId] [uniqueidentifier] NULL,
	[id] [int] IDENTITY(1,1) NOT NULL,
	[chairPosition] [int] NULL,
	[tmStatus] [int] NULL,
	[payer] [bigint] NULL,
	[payments] [numeric](18, 0) NULL,
	[tariffCode] [int] NULL,
	[driverCode] [bigint] NULL,
 CONSTRAINT [PK_TripsLog] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
CREATE INDEX IX_TaxiMeter_driverCode ON [ebLogs].[dbo].[tblTaxiMeter] ([driverCode] desc);
GO
CREATE INDEX IX_TaxiMeter_startDate ON [ebLogs].[dbo].[tblTaxiMeter] ([startDate] desc);




GO

Alter table [ebLogs].[dbo].tblTaxiMeter add tripCode int null
