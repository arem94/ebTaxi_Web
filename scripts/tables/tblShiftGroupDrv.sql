CREATE TABLE [dbo].[tblShiftGroupDrv](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[shiftGroupCode] [int] NULL,
	[driverCode] [int] NULL,
	[smartCode] [int] NULL,
	[insertDate] [datetime2](0) NULL,
	[archiveDate] [datetime2](0) NULL,
	[insertUser] [int] NULL,
	[archiveUser] [int] NULL,
 CONSTRAINT [PK_tblDrvGroupMember] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

