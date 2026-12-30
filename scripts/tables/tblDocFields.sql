CREATE TABLE [dbo].[tblDocFields](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[FieldName] [nvarchar](100) NOT NULL,
	[FieldTypeId] [int] NOT NULL,
	[IdentityRegex] [nvarchar](500) NULL,
	[DocTypeId] [int] NOT NULL,
	[ShowOrder] [int] NULL,
 CONSTRAINT [PK_tblDocFields] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [dbo].[tblDocFields]  WITH CHECK ADD  CONSTRAINT [FK_tblDocFields_tblFieldTypes] FOREIGN KEY([FieldTypeId])
REFERENCES [dbo].[tblFieldTypes] ([Id])
GO

ALTER TABLE [dbo].[tblDocFields] CHECK CONSTRAINT [FK_tblDocFields_tblFieldTypes]
GO


