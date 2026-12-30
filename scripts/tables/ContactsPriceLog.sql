
CREATE TABLE [dbo].[ContactsPriceLog](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[tripCode] [int] NULL,
	[saveDate] [char](10) NULL,
	[saveTime] [char](8) NULL,
	[userId] [int] NULL,
	[userType] [tinyint] NULL,
	[stoptime] [int] NULL,
	[servicePrice] [numeric](18, 0) NULL,
	[backToOrigin] [tinyint] NULL,
	[extraLoad] [tinyint] NULL,
	[extraPassenger] [tinyint] NULL,
	[extraFare] [numeric](18, 0) NULL,
	[extraKm] [tinyint] NULL,
	[extraDistance] [tinyint] NULL,
 CONSTRAINT [PK_ContactsPriceLog] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [dbo].[ContactsPriceLog] ADD  CONSTRAINT [DF_ContactsPriceLog_userType]  DEFAULT ((1)) FOR [userType]
GO

ALTER TABLE [dbo].[ContactsPriceLog] ADD  CONSTRAINT [DF_ContactsPriceLog_extraKm]  DEFAULT ((0)) FOR [extraKm]
GO

ALTER TABLE [dbo].[ContactsPriceLog] ADD  CONSTRAINT [DF_ContactsPriceLog_extraDistance]  DEFAULT ((0)) FOR [extraDistance]
GO

EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'1 driver  2 customer  3 operator' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'ContactsPriceLog', @level2type=N'COLUMN',@level2name=N'userType'
GO


