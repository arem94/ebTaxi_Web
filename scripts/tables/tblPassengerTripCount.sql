CREATE TABLE [dbo].[tblPassengerTripCount](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[eshCode] [int] NULL,
	[callerId] [varchar](11) NULL,
	[tripCount] [int] NULL,
	[amount] [bigint] NULL,
	[distance] [int] NULL,
	[duration] [int] NULL,
	[passengerName] [varchar](150) NULL,
 CONSTRAINT [PK_tblPassengerTripCount] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO



CREATE unique INDEX IX_CallerId ON [tblPassengerTripCount] ( [callerId]  desc ) ;