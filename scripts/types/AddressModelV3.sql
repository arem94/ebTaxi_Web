CREATE TYPE [dbo].[AddressModelV3] AS TABLE(
	[rowId] [int] NULL,
	[address] [nvarchar](500) NULL,
	[lat] [numeric](18, 6) NULL,
	[lng] [numeric](18, 6) NULL,

	[distance] [int] NULL,
	[duration] [int] NULL,
	[traffic] [int] NULL,
	[isBack2Origin] [tinyint] NULL,

	[areaName] [NVarchar](50) NULL,
	[areaLat] [numeric](18, 6) NULL,
	[areaLng] [numeric](18, 6) NULL,
	[stCode] [int] NULL
)
GO