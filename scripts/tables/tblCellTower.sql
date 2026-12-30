CREATE TABLE [dbo].[tblCellTower](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[MCC] [int] NULL,
	[MNC] [int] NULL,
	[TAC] [int] NULL,
	[cellID] [bigint] NULL,
	[AvgLat] [numeric](18, 6) NULL,
	[AvgLng] [numeric](18, 6) NULL,
	[Radius] [int] NULL,
	[SampleCount] [int] NULL,
	[lastUpdate] [datetime2](7) NULL,
 CONSTRAINT [PK_tblCellTower] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO