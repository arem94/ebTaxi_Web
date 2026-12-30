
CREATE TABLE [dbo].[ServiceGroup](
	[serviceGroupId] [int] NOT NULL,
	[serviceGroupName] [varchar](50) NULL,
 CONSTRAINT [PK_ServiceGroup] PRIMARY KEY CLUSTERED 
(
	[serviceGroupId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
INSERT [dbo].[ServiceGroup] ([serviceGroupId], [serviceGroupName]) VALUES (1, N'تلفني')
GO
INSERT [dbo].[ServiceGroup] ([serviceGroupId], [serviceGroupName]) VALUES (2, N'اينترنتي')
GO
INSERT [dbo].[ServiceGroup] ([serviceGroupId], [serviceGroupName]) VALUES (3, N'سرویس مبادي')
GO

