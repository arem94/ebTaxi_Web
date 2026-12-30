CREATE TABLE [dbo].[tblTripPriceDetails](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[tpCode] [int] NULL,
	[pricePerUnit] [numeric](18, 2) NULL,
	[amount] [int] NULL,
	[priceType] [int] NULL,
	[startValue] [int] NULL,
	[endValue] [int] NULL,
 CONSTRAINT [PK_tblTripPrice] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO


CREATE INDEX IX_TPD_tpCode ON tblTripPriceDetails (tpCode desc);

-- remove below script at 1406/01/01
GO
alter table tblTripPriceDetails alter column startValue numeric(18,2) 
GO
alter table tblTripPriceDetails alter column endValue numeric(18,2) 
GO
alter table tblTripPriceDetails alter column amount numeric(18,2) 