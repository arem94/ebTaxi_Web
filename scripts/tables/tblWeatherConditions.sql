CREATE TABLE [dbo].[tblWeatherConditions](
	[wId] [int] IDENTITY(1,1) NOT NULL,
	[companyCode] [int] NULL,
	[fromStCode] [int] NULL,
	[toStCode] [int] NULL,
	[startTime] [datetime2](7) NULL,
	[archiveTime] [datetime2](7) NULL,
	[grade] [smallint] NULL,
	[startedBy] [int] NULL,
	[archivedBy] [int] NULL,
	[desc] [varchar](100) NULL,
 CONSTRAINT [PK_tblWeatherConditions] PRIMARY KEY CLUSTERED 
(
	[wId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

