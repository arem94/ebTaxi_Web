
CREATE TABLE [dbo].[tblDriverLeave](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[startTime] [datetime2](7) NULL,
	[endTime] [datetime2](7) NULL,
	[driverCode] [int] NULL,
	[smartCode] [int] NULL,
	[carCode] [int] NULL,
	[leaveDesc] [varchar](50) NULL,
 CONSTRAINT [PK_tblDriverLeave] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO


CREATE INDEX IX_DriverLeave_DriverCode ON tblDriverLeave (DriverCode asc);
GO
CREATE INDEX IX_DriverLeave_StartTime ON tblDriverLeave (startTime asc);
