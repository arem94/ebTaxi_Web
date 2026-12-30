CREATE TYPE [dbo].[AddressModelV4] AS TABLE(
	[rowId] [int] NULL,
	[fullAddress] [nvarchar](500) NULL,
	[findAddress] [nvarchar](500) NULL,
	[lat] [numeric](18, 6) NULL,
	[lng] [numeric](18, 6) NULL,
	[neighbourhood] [nvarchar](50) NULL,
	[nLat] [numeric](18, 6) NULL,
	[nLng] [numeric](18, 6) NULL,
	[cityName] [nvarchar](50) NULL,
	[h3r9Id] [nvarchar](20) NULL,
	[distance] [int] NULL,
	[duration] [int] NULL,
	[traffic] [int] NULL,
	[phoneNumber] [varchar](11) NULL,
	[addressCode] [int] NULL,
	[description] [varchar](200) NULL
)