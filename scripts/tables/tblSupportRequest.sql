
CREATE TABLE [dbo].[tblSupportRequest](
	[reqId] [int] IDENTITY(1,1) NOT NULL,
	[reqTime] [datetime2](7) NULL,
	[acceptTime] [datetime2](7) NULL,
	[driverCode] [int] NULL,
	[carCode] [int] NULL,
	[smartCode] [int] NULL,
	[tripCode] [int] NULL,
	[opCode] [int] NULL,
	[resultStatus] [int] NULL,
	[drvCallTime] [datetime2](7) NULL,
	[custCallTime] [datetime2](7) NULL,
	[finishedTime] [datetime2](7) NULL,
	[voipId] [varchar](100) NULL,
	[driverVoipId] [varchar](100) NULL,
	[custVoipId] [varchar](100) NULL,
 CONSTRAINT [PK_tblSupportRequest] PRIMARY KEY CLUSTERED 
(
	[reqId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
alter table tblSupportRequest add callResultId int null
GO
alter table tblSupportRequest add callCount int null
GO
alter table tblSupportRequest add callDuration int null