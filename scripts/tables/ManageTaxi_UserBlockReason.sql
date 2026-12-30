CREATE TABLE [ManageTaxi].[dbo].[UserBlockReason](
	[reasonCode] [int] NOT NULL,
	[blockingReason] [varchar](100) NOT NULL,
 CONSTRAINT [PK_blockingReason] PRIMARY KEY CLUSTERED 
(
	[reasonCode] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
Insert into [ManageTaxi].[dbo].UserBlockReason (reasonCode,blockingReason) values (1,'هشدار امینتی')
Insert into [ManageTaxi].[dbo].UserBlockReason (reasonCode,blockingReason) values (2,'بایگانی')
Insert into [ManageTaxi].[dbo].UserBlockReason (reasonCode,blockingReason) values (3,'تخلف رفتاری')
