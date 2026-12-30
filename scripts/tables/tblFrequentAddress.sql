
CREATE TABLE [dbo].[tblFrequentAddress](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[stCode] [int] NULL,
	[fullAddress] [varchar](500) NULL,
	[title] [varchar](50) NULL,
	[lat] [numeric](18, 6) NULL,
	[lng] [numeric](18, 6) NULL,
	[lineCode] [int] NULL,
	[addedBy] [int] NULL,
 CONSTRAINT [PK_tblFrequentAddress] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO



Alter table tblFrequentAddress alter column stCode varchar(max) null

