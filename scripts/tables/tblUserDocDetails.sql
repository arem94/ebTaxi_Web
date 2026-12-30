
CREATE TABLE [dbo].[tblUserDocDetails](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[Value] [nvarchar](500) NULL,
	[UserDocId] [int] NULL,
	[DocFieldId] [int] NULL,
 CONSTRAINT [PK_tblUserDocDetails] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [dbo].[tblUserDocDetails]  WITH CHECK ADD  CONSTRAINT [FK_tblUserDocDetails_tblDocFields] FOREIGN KEY([DocFieldId])
REFERENCES [dbo].[tblDocFields] ([Id])
GO

ALTER TABLE [dbo].[tblUserDocDetails] CHECK CONSTRAINT [FK_tblUserDocDetails_tblDocFields]
GO

ALTER TABLE [dbo].[tblUserDocDetails]  WITH CHECK ADD  CONSTRAINT [FK_tblUserDocDetails_tblUserDocs] FOREIGN KEY([UserDocId])
REFERENCES [dbo].[tblUserDocs] ([Id])
GO

ALTER TABLE [dbo].[tblUserDocDetails] CHECK CONSTRAINT [FK_tblUserDocDetails_tblUserDocs]
GO


