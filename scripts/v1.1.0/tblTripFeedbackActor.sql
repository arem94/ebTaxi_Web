CREATE TABLE [dbo].[tblTripFeedbackActor](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[feedbackCode] [int] NULL,
	[opCode] [int] NULL,
	[acceptTime] [datetime2](7) NULL,
	[actionType] [int] NULL,
	[actionTime] [datetime2](7) NULL,
	[description] [varchar](500) NULL,
 CONSTRAINT [PK_tblComplaintC_Actor] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

CREATE INDEX IX_TripFeedbackActor_opCode ON tblTripFeedbackActor (opCode desc);
go

CREATE INDEX IX_TripFeedbackActor_acceptTime ON tblTripFeedbackActor (acceptTime desc);
go

