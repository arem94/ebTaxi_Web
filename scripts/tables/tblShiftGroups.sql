CREATE TABLE [dbo].[tblShiftGroups](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[shiftGroupName] [varchar](50) NULL,
	[createDate] [datetime2](0) NULL,
	[archiveDate] [datetime2](0) NULL,
	[maxMemberCount] [int] NULL,
	[createUser] [int] NULL,
	[archiveUser] [int] NULL,
 CONSTRAINT [PK_tblDrvGroup] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO


