CREATE TABLE [dbo].[tblDuplicateAddress](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[zoneName] [varchar](50) NULL,
	[streetName] [varchar](50) NULL,
	[lat] [numeric](18, 6) NULL,
	[lng] [numeric](18, 6) NULL,
	[city] [int] NULL,
 CONSTRAINT [PK_tblDuplicateAddress] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO


CREATE INDEX IX_StreetName ON tblDuplicateAddress (streetName desc);
