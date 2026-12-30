CREATE TABLE [dbo].[tblQueueList](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[queueNumber] [int] NULL,
	[queueName] [varchar](50) NULL,
	[queueType] [int] NULL,
 CONSTRAINT [PK_tblQueueList]]] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO


