CREATE TABLE [dbo].[tblShiftHeader](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[startTime] [time](0) NULL,
	[endTime] [time](0) NULL,
	[shiftName] [varchar](100) NULL,
	[maxGroupCount] [int] NULL,
	[createUser] [int] NULL,
	[createDate] [datetime2](0) NULL,
	[archiveUser] [int] NULL,
	[archiveDate] [datetime2](0) NULL,
 CONSTRAINT [PK_tblShifts] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO


Alter table tblShiftHeader add lineCode int null
Go
Alter table tblShiftHeader add stCode int null