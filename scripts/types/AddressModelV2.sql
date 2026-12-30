CREATE TYPE [dbo].[AddressModelV2] AS TABLE(
	[rowId] [int] NULL,
	[address] [nvarchar](500) NULL,
	[lat] [numeric](18, 6) NULL,
	[lng] [numeric](18, 6) NULL,
	[distance] [int] NULL,
	[duration] [int] NULL,
	[traffic] [int] NULL,
	[isBack2Origin] [int] NULL

)
GO