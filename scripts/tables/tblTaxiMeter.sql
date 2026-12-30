
CREATE TABLE [dbo].[tblTaxiMeter](
	[tmId] [bigint] IDENTITY(1,1) NOT NULL,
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
	[chairPosition] [int] NULL,
 CONSTRAINT [PK_TblTaxiMeter] PRIMARY KEY CLUSTERED 
(
	[tmId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [dbo].[tblTaxiMeter] ADD  CONSTRAINT [DF_Trips_sex]  DEFAULT ((1)) FOR [sex]
GO

EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'1 man  0 woman' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'tblTaxiMeter', @level2type=N'COLUMN',@level2name=N'sex'
GO



Alter table tblTaxiMeter add tariffCode int null
go

Alter table [dbo].[tblTaxiMeter] add driverCode bigInt null

GO

Alter table tblTaxiMeter add tripCode int null
