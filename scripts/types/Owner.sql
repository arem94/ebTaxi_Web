CREATE TYPE [dbo].[Owner] AS TABLE(
	[smartCode] [bigint] NULL,
	[firstName] [varchar](50) NULL,
	[lastName] [varchar](50) NULL,
	[natCode] [varchar](10) NULL,
	[mobile] [varchar](11) NULL,
	[fromDate] [datetime2](7) NULL,
	[toDate] [datetime2](7) NULL,
	[drvCarCode] [int] NULL,
	[type] [int] NULL
)