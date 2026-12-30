CREATE TABLE [dbo].[tblSocketLogs](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[socketId] [varchar](100) NULL,
	[code] [int] NULL,
	[chanel] [varchar](50) NULL,
	[status] [int] NULL,
	[saveDate] [datetime2](7) NULL,
 CONSTRAINT [PK_tblSocketLogs] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
