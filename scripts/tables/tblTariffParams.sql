CREATE TABLE [dbo].[tblTariffParams](
	[tpId] [int] NOT NULL,
	[tpName] [varchar](50) NULL,
 CONSTRAINT [PK_tblTariffParams] PRIMARY KEY CLUSTERED 
(
	[tpId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

INSERT [dbo].[tblTariffParams] ([tpId], [tpName]) VALUES (1, N'قيمت از ابتدا')
GO
INSERT [dbo].[tblTariffParams] ([tpId], [tpName]) VALUES (2, N'قيمت فقط در بازه')
GO
INSERT [dbo].[tblTariffParams] ([tpId], [tpName]) VALUES (3, N'ثابت جايگزين قيمت کل')
GO
INSERT [dbo].[tblTariffParams] ([tpId], [tpName]) VALUES (4, N'افزايش يا کاهش قيمت کل')
GO
INSERT [dbo].[tblTariffParams] ([tpId], [tpName]) VALUES (5, N'حداقل قيمت کل')
GO
INSERT [dbo].[tblTariffParams] ([tpId], [tpName]) VALUES (6, N'افزايش يا کاهش قيمت به ازای هر واحد')
GO
