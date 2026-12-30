CREATE TABLE [dbo].[CarClassCalcPrices](
	[classCode] [int] NOT NULL,
	[basePrice] [numeric](18, 0) NULL,
	[stopTimePrice] [numeric](18, 0) NULL,
	[freeKM] [int] NULL,
	[inCityPrice] [numeric](18, 0) NULL,
	[returnServicePerc] [int] NULL,
	[insurancePrice] [numeric](18, 0) NULL,
	[distanceCity] [int] NULL,
	[outCityPrice] [numeric](18, 0) NULL,
	[percentSecondPathFromStartPrice] [int] NULL,
	[extraKmMaXDriver] [int] NULL,
	[extraLoadPrice] [numeric](18, 0) NULL,
	[extraPassengerPrice] [numeric](18, 0) NULL,
	[coolerPrice] [numeric](18, 0) NULL,
	[weatherAddedPercentCustomer] [int] NULL,
 CONSTRAINT [PK_CarClassCalcPrices_1] PRIMARY KEY CLUSTERED 
(
	[classCode] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

alter table CarClassCalcPrices add startStation int null
go


alter table CarClassCalcPrices add endStation int null
go

