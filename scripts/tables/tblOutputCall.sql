CREATE TABLE [dbo].[tblOutputCall](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[ivrName] [varchar](100) NULL,
	[phoneNumber] [varchar](11) NULL,
	[driverCode] [int] NULL
 CONSTRAINT [PK_tblOutputCall] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO




CREATE TABLE [ebLogs].[dbo].[tblOutputCall](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[ivrName] [varchar](100) NULL,
	[phoneNumber] [varchar](11) NULL,
	[driverCode] [int] NULL,
	[saveTime] [datetime2](7) NULL
 CONSTRAINT [PK_tblOutputCall] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO


