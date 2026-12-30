
CREATE TABLE [dbo].[tblActiveDriver](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[driverCode] [bigint] NOT NULL,
	[smartCode] [bigint] NULL,
	[carCode] [bigint] NULL,
	[natCode] [nchar](10) NULL,
	[enterTime] [datetime2](7) NULL,
 CONSTRAINT [PK_tblActiveDriver] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO


CREATE INDEX IX_DriverCode ON tblActiveDriver (driverCode desc);

GO

Alter table [dbo].[tblActiveDriver] add isActive tinyint null
GO
alter table tblActiveDriver add score int null
GO
alter table tblActiveDriver add successTripInRowCount int null
GO
alter table tblActiveDriver add allowStRegAfter datetime2(0) null

