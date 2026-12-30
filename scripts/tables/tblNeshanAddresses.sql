CREATE TABLE [dbo].[tblNeshanAddresses](
	[caId] [int] IDENTITY(1,1) NOT NULL,
	[fullAddress] [varchar](200) NULL,
	[areaName] [varchar](50) NULL,
	[lat] [numeric](18, 6) NULL,
	[lng] [numeric](18, 6) NULL,
	[hashFullAddress] [binary](32) NULL,
	[isArchive] [tinyint] NULL,
 CONSTRAINT [PK_tblNeshanAddress] PRIMARY KEY CLUSTERED 
(
	[caId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

CREATE INDEX IX_NeA_FullAddress ON tblNeshanAddresses (fullAddress desc);

