
CREATE TABLE [dbo].[tblCallResult](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[opCode] [int] NULL,
	[opWaitTime] [int] NULL,
	[opSipCode] [int] NULL,
	[voiceId] [varchar](100) NULL,
	[queue] [varchar](50) NULL,
	[caller] [varchar](20) NULL,
	[did] [varchar](20) NULL,
	[callerPriority] [int] NULL,
	[startTime] [numeric](18, 0) NULL,
	[endTime] [numeric](18, 0) NULL,
	[answerTime] [numeric](18, 0) NULL,
	[status] [varchar](50) NULL,
	[reason] [varchar](50) NULL,
	[holdTime] [int] NULL,
	[talkTime] [int] NULL,
	[nonAnswered] [varchar](max) NULL,
	[canceledOperators] [varchar](max) NULL,
 CONSTRAINT [PK_tblCallInfo] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO


Alter table tblCallResult Add tripCode int null
Go
Alter table tblCallResult Add opResult int null
GO
Alter table tblCallResult add addResultTime datetime2(7) null