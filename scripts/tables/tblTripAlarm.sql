
CREATE TABLE [dbo].[tblTripAlarm](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[policy] [varchar](10) NULL,
	[processTime] [datetime2](7) NULL,
	[sendTo] [varchar](3000) NULL,
	[tripCode] [int] NULL,
	[saveTime] [datetime2](7) NULL,
	[stCode] [int] NULL,
	[eshCode] [int] NULL,
	[tripType] [int] NULL,
	[pushMessage] [varchar](max) NULL,
	[isSend] [bit] NULL,
 CONSTRAINT [PK_tblTripAlarm] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
CREATE INDEX IX_ProcessTime ON [tblTripAlarm] ([processTime] DESC);


GO

CREATE INDEX IX_Policy ON [tblTripAlarm] ([policy] DESC);


GO

Alter table [tblTripAlarm] add tripUUID UNIQUEIDENTIFIER null
