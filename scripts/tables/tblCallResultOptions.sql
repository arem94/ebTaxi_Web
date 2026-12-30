
CREATE TABLE [dbo].[tblCallResultOptions](
	[optionId] [int] NOT NULL,
	[optionStr] [varchar](100) NULL,
	[isActive] [tinyint] NULL,
 CONSTRAINT [PK_tblCallResultOptions] PRIMARY KEY CLUSTERED 
(
	[optionId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

GO
INSERT [dbo].[tblCallResultOptions] ([optionId], [optionStr], [isActive]) VALUES (1, N'مکالمه براي درخواست سفر نبود', 1)
GO
INSERT [dbo].[tblCallResultOptions] ([optionId], [optionStr], [isActive]) VALUES (2, N'هنگام مکالمه تماس قطع شد', 1)
GO
INSERT [dbo].[tblCallResultOptions] ([optionId], [optionStr], [isActive]) VALUES (3, N'صداي تماس واضح نبود', 1)
GO
INSERT [dbo].[tblCallResultOptions] ([optionId], [optionStr], [isActive]) VALUES (4, N'پيگيري سفر ', 1)
GO
INSERT [dbo].[tblCallResultOptions] ([optionId], [optionStr], [isActive]) VALUES (5, N'سفر به مقصد شهرستان ', 1)
GO
INSERT [dbo].[tblCallResultOptions] ([optionId], [optionStr], [isActive]) VALUES (6, N'استعلام قيمت', 1)
GO
INSERT [dbo].[tblCallResultOptions] ([optionId], [optionStr], [isActive]) VALUES (7, N'ثبت سفر', 0)
GO
INSERT [dbo].[tblCallResultOptions] ([optionId], [optionStr], [isActive]) VALUES (8, N'لغو سفر', 0)
GO
insert [dbo].[tblCallResultOptions] ([optionId], [optionStr], [isActive]) values (9,'من نميتوانم سفر را ثبت کنم لطفا پشتيباني ثبت نمايد',0)
GO
insert [dbo].[tblCallResultOptions] ([optionId], [optionStr], [isActive]) values (10,'تماس مجدد گرفته شده',0)
GO
insert [dbo].[tblCallResultOptions] ([optionId], [optionStr], [isActive]) values (11,'شکایت',0)


