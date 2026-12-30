

CREATE TABLE [dbo].[tblUserDocs](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[CarCode] [int] NOT NULL,
	[DriverCode] [int] NULL,
	[SmartCode] [int] NULL,
	[InsertDate] [datetime2](7) NOT NULL,
	[Note] [nvarchar](500) NULL,
	[StatusId] [int] NULL,
	[DocTypeId] [int] NULL,
 CONSTRAINT [PK_tblUserDocs] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [dbo].[tblUserDocs]  WITH CHECK ADD  CONSTRAINT [FK_tblUserDocs_tblDocTypes] FOREIGN KEY([DocTypeId])
REFERENCES [dbo].[tblDocTypes] ([id])
GO

ALTER TABLE [dbo].[tblUserDocs] CHECK CONSTRAINT [FK_tblUserDocs_tblDocTypes]
GO


