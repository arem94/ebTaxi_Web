
CREATE TABLE [dbo].[tblTripsLost](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[formData] [varchar](max) NULL,
	[checkTime] [datetime2](7) NULL,
	[actionTime] [datetime2](7) NULL,
	[opCode] [int] NULL,
 CONSTRAINT [PK_Table_1_1] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO






CREATE TABLE [ebLogs].[dbo].[tblTripsLost](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[formData] [varchar](max) NULL,
	[checkTime] [datetime2](7) NULL,
	[actionTime] [datetime2](7) NULL,
	[opCode] [int] NULL,
 CONSTRAINT [PK_Table_1_1] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO


Alter table  ebLogs.dbo.tblTripsLost  add custTel varchar(11) null
GO
Alter table  ebLogs.dbo.tblTripsLost  add custMobile varchar(11) null