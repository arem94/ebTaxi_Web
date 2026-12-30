CREATE TABLE [dbo].[tblTripPriorityAlarms](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[tripCode] [int] NULL,
	[driverCode] [int] NULL,
	[policy] [varchar](10) NULL,
 CONSTRAINT [PK_tblTripPeriorityAlarms] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO


CREATE INDEX IX_TPA_TRIP_ALARM ON [tblTripPriorityAlarms] ([tripCode] DESC);
