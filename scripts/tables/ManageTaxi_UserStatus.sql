CREATE TABLE [ManageTaxi].[dbo].[UserStatus](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[userCode] [int] NULL,
	[startTime] [datetime2](7) NULL,
	[lockTime] [datetime2](7) NULL,
	[lockStatusCode] [int] NULL,
	[lockStatusDesc] [varchar](300) NULL,
	[blockedBy] [int] NULL,
	[unblockedBy] [int] NULL
) ON [PRIMARY]
GO