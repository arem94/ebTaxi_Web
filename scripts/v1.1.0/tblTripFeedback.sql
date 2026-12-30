CREATE TABLE [dbo].[tblTripFeedback](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[ratingItems] [varchar](100) NULL,
	[description] [nvarchar](500) NULL,
	[tripCode] [int] NULL,
	[driverCode] [int] NULL,
	[smartCode] [int] NULL,
	[carCode] [int] NULL,
	[voiceId] [varchar](100) NULL,
	[saveUserId] [int] NULL,
	[saveTime] [datetime2](0) NULL,
	[callerNumber] [varchar](15) NULL,
	[finishedTime] [datetime2](0) NULL,
	[score] [smallint] NULL,
	[retryCount] [smallint] NULL,
 CONSTRAINT [PK_tblComplaintCustomer] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

CREATE INDEX IX_TripFeedback_tripCode ON tblTripFeedback (tripCode desc);

go

CREATE INDEX IX_TripFeedback_driverCode ON tblTripFeedback (driverCode desc);

go
CREATE INDEX IX_TripFeedback_callerNumber ON tblTripFeedback (callerNumber desc);

go
CREATE INDEX IX_TripFeedback_saveTime ON tblTripFeedback (saveTime desc);

go

