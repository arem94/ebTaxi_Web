CREATE TABLE [dbo].[tblTripAlarmLogs](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[tripCode] [int] NULL,
	[policy] [varchar](10) NULL,
	[processTime] [datetime2](7) NULL,
	[sendTo] [varchar](3000) NULL,
	[saveTime] [datetime2](7) NULL,
	[stCode] [int] NULL,
 CONSTRAINT [PK_tblTripAlarmLogs] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

CREATE INDEX IX_TripCode ON [tblTripAlarmLogs] ( [tripCode]  desc) ;
GO
Alter table [tblTripAlarmLogs] add tripUUID UNIQUEIDENTIFIER null
