CREATE TABLE [dbo].[tblTripPriceDetailsV2](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[rangePrice] [numeric](18, 2) NULL,
	[pricePerUnit] [numeric](18, 2) NULL,
	[conditionCode] [int] NULL,
	[priceType] [int] NULL,
	[ruleId] [int] NULL,
	[startValue] [numeric](18, 4) NULL,
	[endValue] [numeric](18, 4) NULL,
	[desc] [varchar](100) NULL,
	[tripPriceCode] [int] NULL,
 CONSTRAINT [PK_tblTripPriceDetailsV2] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

CREATE INDEX IX_TPDV2_tpCode ON tblTripPriceDetailsV2 ([tripPriceCode] desc);