CREATE TABLE [ebLogs].[dbo].[tblTaxiMeterPath](
	[tmId] [bigint] NOT NULL,
	[path] [varchar](max) NULL,
	[startLat] [float] NULL,
	[startLng] [float] NULL,
	[endLat] [float] NULL,
	[endLng] [float] NULL,
 CONSTRAINT [PK_ShareTripsPath] PRIMARY KEY CLUSTERED 
(
	[tmId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO