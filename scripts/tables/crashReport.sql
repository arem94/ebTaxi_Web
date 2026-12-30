
CREATE TABLE [ebLogs].[dbo].[crashReport](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[usercode] [int] NULL,
	[saveDate] [char](10) NULL,
	[saveTime] [char](8) NULL,
	[type] [char](10) NULL,
	[eventName] [varchar](max) NULL,
	[error] [varchar](max) NULL,
	[appVersion] [int] NULL,
	[osVersion] [int] NULL,
	[brand] [varchar](50) NULL,
	[appStartDate] [varchar](500) NULL,
	[phoneModel] [varchar](500) NULL,
	[appCrashDate] [varchar](500) NULL,
	[product] [nvarchar](50) NULL,
	[packageName] [nvarchar](500) NULL,
 CONSTRAINT [PK_crashReport] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
CREATE INDEX IX_CrashReport_usercode ON [ebLogs].[dbo].[crashReport] ([usercode] desc);
GO
CREATE INDEX IX_CrashReport_saveDate ON [ebLogs].[dbo].[crashReport] ([saveDate] desc);
GO
CREATE INDEX IX_CrashReport_appVersion ON [ebLogs].[dbo].[crashReport] ([appVersion] desc);
