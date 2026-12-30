
CREATE TABLE [dbo].[tblLineType](
	[typeId] [int] NOT NULL,
	[typeName] [varchar](100) NULL,
 CONSTRAINT [PK_tblLineType] PRIMARY KEY CLUSTERED 
(
	[typeId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
INSERT [dbo].[tblLineType] ([typeId], [typeName]) VALUES (1, N'بيسيم')
GO
INSERT [dbo].[tblLineType] ([typeId], [typeName]) VALUES (2, N'گردشي')
GO
INSERT [dbo].[tblLineType] ([typeId], [typeName]) VALUES (3, N'مبادي')
GO
INSERT [dbo].[tblLineType] ([typeId], [typeName]) VALUES (4, N'خطي')
GO
ALTER TABLE [dbo].[tblLineType]  WITH CHECK ADD  CONSTRAINT [FK_tblLineType_tblLineType] FOREIGN KEY([typeId])
REFERENCES [dbo].[tblLineType] ([typeId])
GO
ALTER TABLE [dbo].[tblLineType] CHECK CONSTRAINT [FK_tblLineType_tblLineType]
GO
