CREATE TABLE [dbo].[tblPush](
	[msgId] [int] IDENTITY(1,1) NOT NULL,
	[receiver] [varchar](500) NULL,
	[msgText] [varchar](max) NULL,
	[sendTime] [datetime2](7) NULL,
	[deliverTime] [datetime2](7) NULL,
	[ttl] [int] NULL,
	[chanel] [varchar](50) NULL,
	[seenTime] [datetime2](7) NULL,
 CONSTRAINT [PK_tblPush] PRIMARY KEY CLUSTERED 
(
	[msgId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO



CREATE INDEX IX_DeliverTime ON [tblPush] ([deliverTime] desc);

go

CREATE INDEX IX_tblPush_receiver ON [tblPush] ([receiver] desc);
go

CREATE INDEX IX_tblPush_sendTime ON [tblPush] ([sendTime] desc);

GO

Alter table tblPush add policy varchar(10) null
GO
Alter table tblPush add tripCode int null
