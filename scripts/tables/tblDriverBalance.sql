CREATE TABLE [dbo].[tblDriverBalance](
	[bId] [int] IDENTITY(1,1) NOT NULL,
	[carCode] [int] NULL,
	[driverCode] [int] NOT NULL,
	[balance] [numeric](18, 2) NULL,
	[lastUpdateTime] [datetime2](0) NULL,
 CONSTRAINT [PK_tblDriverBalance] PRIMARY KEY CLUSTERED 
(
	[bId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
CREATE INDEX IX_DriverBalance_CarCode ON tblDriverBalance (CarCode asc);
GO
CREATE INDEX IX_DriverBalance_DriverCode ON tblDriverBalance (DriverCode asc);
