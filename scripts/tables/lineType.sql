


alter table [dbo].[Khat] add lineType int null
go

CREATE TABLE [dbo].[tblLineType](
	[typeId] [int] NOT NULL,
	[typeName] [varchar](100) NULL,
 CONSTRAINT [PK_tblLineType] PRIMARY KEY CLUSTERED 
(
	[typeId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [dbo].[tblLineType]  WITH CHECK ADD  CONSTRAINT [FK_tblLineType_tblLineType] FOREIGN KEY([typeId])
REFERENCES [dbo].[tblLineType] ([typeId])
GO

ALTER TABLE [dbo].[tblLineType] CHECK CONSTRAINT [FK_tblLineType_tblLineType]
GO





ALTER TABLE [dbo].[Khat]  WITH CHECK ADD  CONSTRAINT [FK_Khat_tblLineType] FOREIGN KEY([lineType])
REFERENCES [dbo].[tblLineType] ([typeId])
GO

ALTER TABLE [dbo].[Khat] CHECK CONSTRAINT [FK_Khat_tblLineType]
GO


INSERT INTO [dbo].[tblLineType]
           ([typeId]
           ,[typeName])
     VALUES
           (1,'بیسیم')
GO

INSERT INTO [dbo].[tblLineType]
           ([typeId]
           ,[typeName])
     VALUES
           (2,'گردشی')

Go
INSERT INTO [dbo].[tblLineType]
           ([typeId]
           ,[typeName])
     VALUES
           (3,'مبادی')

Go
INSERT INTO [dbo].[tblLineType]
           ([typeId]
           ,[typeName])
     VALUES
           (4,'خطی')


		   
