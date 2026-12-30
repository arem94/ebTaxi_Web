
CREATE TABLE [dbo].[tblTripPrice](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[tripCode] [int] NULL,
	[distancePrice] [numeric](18, 2) NULL,
	[movingPrice] [numeric](18, 2) NULL,
	[trafficPrice] [numeric](18, 2) NULL,
	[stopTimePrice] [numeric](18, 2) NULL,
	[increasePrice] [numeric](18, 2) NULL,
	[staticPrice] [numeric](18, 2) NULL,
	[minPrice] [numeric](18, 2) NULL,
	[finalPrice] [numeric](18, 2) NULL,
	[saveTime] [datetime2](7) NULL,
	[tariffCode] [int] NULL,
 CONSTRAINT [PK_tblTripPriceDetails] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

CREATE INDEX IX_TP_tripCode ON tblTripPrice (tripCode desc);
GO
Alter table [tblTripPrice] add tripUUID UNIQUEIDENTIFIER null
GO
alter table tblTripPrice drop COLUMN  tripUUID
GO
Alter table tblTripPrice add tripUID BigInt null
GO
CREATE INDEX IX_tblTripPrice_TripUID ON tblTripPrice (tripUID desc);
