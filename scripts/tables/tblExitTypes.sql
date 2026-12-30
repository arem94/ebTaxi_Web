CREATE TABLE [dbo].[tblExitTypes](
	[exitTypeId] [int] NOT NULL,
	[exitTypeDesc] [varchar](70) NULL,
 CONSTRAINT [PK_tblExitTypes] PRIMARY KEY CLUSTERED 
(
	[exitTypeId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
TRUNCATE Table [dbo].[tblExitTypes]
GO
INSERT [dbo].[tblExitTypes] ([exitTypeId], [exitTypeDesc]) VALUES (0, N'دريافت سرويس')
GO
INSERT [dbo].[tblExitTypes] ([exitTypeId], [exitTypeDesc]) VALUES (1, N'انصراف از صف')
GO
INSERT [dbo].[tblExitTypes] ([exitTypeId], [exitTypeDesc]) VALUES (2, N'مسافر حضوري')
GO
INSERT [dbo].[tblExitTypes] ([exitTypeId], [exitTypeDesc]) VALUES (3, N'نبودن موقعیت')
GO
INSERT [dbo].[tblExitTypes] ([exitTypeId], [exitTypeDesc]) VALUES (4, N'جابه جايي اولويت')
GO
INSERT [dbo].[tblExitTypes] ([exitTypeId], [exitTypeDesc]) VALUES (5, N'قطع اینترنت')
GO
INSERT [dbo].[tblExitTypes] ([exitTypeId], [exitTypeDesc]) VALUES (10, N'عدم قبول سفر')
