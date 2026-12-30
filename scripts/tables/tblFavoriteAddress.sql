CREATE TABLE [dbo].[tblFavoriteAddress](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[userCode] [int] NOT NULL,
	[lat] [numeric](18, 6) NULL,
	[lng] [numeric](18, 6) NULL,
	[address] [varchar](500) NULL,
	[exactAddress] [varchar](500) NULL,
	[title] [varchar](20) NULL,
	[orgCount] [int] NULL,
	[dstCount] [int] NULL,
 CONSTRAINT [PK_tblFavoriteAddress] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO


CREATE INDEX IX_UserCode ON tblFavoriteAddress (userCode desc);

