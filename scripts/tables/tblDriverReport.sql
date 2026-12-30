
CREATE TABLE [dbo].[tblDriverReport](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[driverCode] [int] NULL,
	[carCode] [int] NULL,
	[smartCode] [int] NULL,
	[acceptShort] [int] NULL,
	[acceptMedium] [int] NULL,
	[acceptLong] [int] NULL,
	[notAcceptShort] [int] NULL,
	[notAcceptMedium] [int] NULL,
	[notAcceptLong] [int] NULL,
	[day] [char](10) NULL,
 CONSTRAINT [PK_tblDriverReport] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO


GO
Alter table tblDriverReport add shortTripSuccess int null
