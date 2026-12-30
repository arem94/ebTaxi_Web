CREATE TABLE [dbo].[MapCityArea](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[mCityCode] [int] NULL,
	[lat] [numeric](18, 6) NULL,
	[lng] [numeric](18, 6) NULL,
	[orderNo] [int] NULL,
 CONSTRAINT [PK_MapCityAround] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [dbo].[MapCityArea]  WITH CHECK ADD  CONSTRAINT [FK_MapCityArea_MapCities] FOREIGN KEY([mCityCode])
REFERENCES [dbo].[MapCities] ([mCityId])
GO

ALTER TABLE [dbo].[MapCityArea] CHECK CONSTRAINT [FK_MapCityArea_MapCities]
GO


