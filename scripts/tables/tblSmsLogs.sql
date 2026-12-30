CREATE TABLE [dbo].[tblSmsLogs](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[receiver] [varchar](11) NULL,
	[msgText] [varchar](200) NULL,
	[sendDate] [datetime2](7) NULL,
 CONSTRAINT [PK_tblSmsLogs] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO


CREATE INDEX IX_Receiver ON  [dbo].[tblSmsLogs] ([receiver] desc);
