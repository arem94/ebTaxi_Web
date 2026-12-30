CREATE TABLE [dbo].[tblShiftPattern](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[shiftCode] [int] NOT NULL,
	[shiftGroupCode] [int] NOT NULL,
	[dayNumber] [int] NOT NULL,
	[forcePresence] [bit] NULL,
	[forceAbsence] [bit] NULL,
	[forceAbsenceAtOtherTimes] [bit] NULL,
 CONSTRAINT [PK_tblShiftPattern] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO


