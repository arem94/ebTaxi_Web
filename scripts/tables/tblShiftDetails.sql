
CREATE TABLE [dbo].[tblShiftDetails](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[shiftCode] [int] NOT NULL,
	[shiftGroupCode] [int] NOT NULL,
	[shiftDate] [date] NOT NULL,
	[forcePresence] [bit] NULL,
	[forceAbsence] [bit] NULL,
	[archiveDate] [datetime2](0) NULL,
	[archiveUser] [int] NULL,
	[createUser] [int] NULL,
	[createDate] [datetime2](0) NULL,
 CONSTRAINT [PK_tblShiftGroups] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO


