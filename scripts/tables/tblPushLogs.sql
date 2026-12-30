CREATE TABLE [ebLogs].[dbo].[tblPush](
	[msgId] [int] IDENTITY(1,1) NOT NULL,
	[receiver] [varchar](500) NULL,
	[msgText] [varchar](max) NULL,
	[sendTime] [datetime2](7) NULL,
	[deliverTime] [datetime2](7) NULL,
	[ttl] [int] NULL,
	[chanel] [varchar](50) NULL,
	[seenTime] [datetime2](7) NULL,
	[policy] [varchar](10) NULL,
	[tripCode] [int] NULL,
 CONSTRAINT [PK_tblPush] PRIMARY KEY CLUSTERED 
(
	[msgId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
CREATE INDEX IX_tblPush_receiver ON [ebLogs].[dbo].[tblPush] ([receiver] desc);
go
CREATE INDEX IX_tblPush_sendTime ON [ebLogs].[dbo].[tblPush] ([sendTime] desc);
