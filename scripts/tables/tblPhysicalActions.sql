drop table tblPysicalActions
go
CREATE TABLE [dbo].[tblPhysicalActions](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[title] [varchar](100) NULL,
	[desc] [varchar](500) NULL,
	[actionUrl] [varchar](500) NULL,
	[stCode] [int] NULL,
 CONSTRAINT [PK_tblPhysicalActions] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [dbo].[tblPhysicalActions]  WITH CHECK ADD  CONSTRAINT [FK_tblPhysicalActions_tblPhysicalActions] FOREIGN KEY([id])
REFERENCES [dbo].[tblPhysicalActions] ([id])
GO

ALTER TABLE [dbo].[tblPhysicalActions] CHECK CONSTRAINT [FK_tblPhysicalActions_tblPhysicalActions]
GO


