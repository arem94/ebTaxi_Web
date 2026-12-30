
CREATE TABLE [dbo].[tblLockTaxiStation](
	[lockId] [int] IDENTITY(1,1) NOT NULL,
	[lineCode] [int] NULL,
	[stationCode] [int] NOT NULL,
	[driverCode] [int] NOT NULL,
	[startDate] [char](10) NOT NULL,
	[startTme] [char](8) NOT NULL,
	[endDate] [char](10) NOT NULL,
	[endTime] [char](8) NOT NULL,
	[lockDesc] [varchar](100) NOT NULL,
	[isArc] [tinyint] NOT NULL,
	[ArcDate] [char](10) NULL,
	[ArcTime] [char](8) NULL,
	[lockUser] [int] NOT NULL,
	[UnLockUser] [int] NULL,
	[lockType] [tinyint] NOT NULL,
	[unLockDesc] [varchar](100) NULL,
	[CompanyCode] [int] NULL,
 CONSTRAINT [PK_lLockTaxiStation] PRIMARY KEY CLUSTERED 
(
	[lockId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [dbo].[tblLockTaxiStation] ADD  CONSTRAINT [DF_tblLockTaxiStation_lockType]  DEFAULT ((1)) FOR [lockType]
GO

ALTER TABLE [dbo].[tblLockTaxiStation] ADD  CONSTRAINT [DF_tblLockTaxiStation_CompanyCode]  DEFAULT ((1)) FOR [CompanyCode]
GO

EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'1 stationReg  2 service reg' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'tblLockTaxiStation', @level2type=N'COLUMN',@level2name=N'lockType'
GO


