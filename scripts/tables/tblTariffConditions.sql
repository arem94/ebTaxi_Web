
INSERT [dbo].[tblTariffConditions] ([tcId], [tcName], [tcType], [tcUnitStr]) VALUES (5, N'به مقصد', 1, N'ایستگاه')

CREATE TABLE [dbo].[tblTariffConditions](
	[tcId] [int] NOT NULL,
	[tcName] [varchar](50) NOT NULL,
	[tcType] [int] NULL,
	[tcUnitStr] [varchar](10) NULL,
 CONSTRAINT [PK_tblTariffConditions] PRIMARY KEY CLUSTERED 
(
	[tcId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

INSERT [dbo].[tblTariffConditions] ([tcId], [tcName], [tcType], [tcUnitStr]) VALUES (1, N'مسافت طي شده', 1, N'کیلومتر')
GO
INSERT [dbo].[tblTariffConditions] ([tcId], [tcName], [tcType], [tcUnitStr]) VALUES (2, N'زمان حرکت', 1, N'دقيقه')
GO
INSERT [dbo].[tblTariffConditions] ([tcId], [tcName], [tcType], [tcUnitStr]) VALUES (3, N'زمان توقف', 1, N'دقيقه')
GO
INSERT [dbo].[tblTariffConditions] ([tcId], [tcName], [tcType], [tcUnitStr]) VALUES (4, N'زمان ترافيک', 1, N'دقيقه')
GO
INSERT [dbo].[tblTariffConditions] ([tcId], [tcName], [tcType], [tcUnitStr]) VALUES (5, N'به مقصد', 1, N'ایستگاه')
GO
INSERT [dbo].[tblTariffConditions] ([tcId], [tcName], [tcType], [tcUnitStr]) VALUES (6, N'بازه زماني', 1, N'ساعت')
GO
INSERT [dbo].[tblTariffConditions] ([tcId], [tcName], [tcType], [tcUnitStr]) VALUES (7, N'به ازای هر مقصد', 1, N'مقصد')
