CREATE TYPE [dbo].[AddressModel] AS TABLE(
	[rowId] [int] NULL,
	[address] [nvarchar](500) NULL,
	[lat] [numeric](18, 6) NULL,
	[lng] [numeric](18, 6) NULL,
	[distance] [int] NULL,
	[duration] [int] NULL
)
GO
