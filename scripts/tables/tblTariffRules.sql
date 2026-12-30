CREATE TABLE [dbo].[tblTariffRules](
	[trId] [int] IDENTITY(1,1) NOT NULL,
	[tId] [int] NULL,
	[conditionCode] [int] NULL,
	[fromValue] [int] NULL,
	[toValue] [int] NULL,
	[priceType] [int] NULL,
	[price] [int] NULL,
	[fromLat] [numeric](18, 6) NULL,
	[fromLng] [numeric](18, 6) NULL,
	[toLat] [numeric](18, 6) NULL,
	[toLng] [numeric](18, 6) NULL,
	[userCode] [int] NULL,
 CONSTRAINT [PK_tblTariffDetails] PRIMARY KEY CLUSTERED 
(
	[trId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

Alter table [tblTariffRules] add orderNumber int null

GO
update t1 set orderNumber = rn from (
select
	ROW_NUMBER() OVER (
			PARTITION BY tid
			ORDER BY orderNumber
	) AS rn
,* from  tblTariffRules ) t1



GO
alter table tblTariffRules alter column fromValue numeric(18,6)
GO
alter table tblTariffRules alter column toValue numeric(18,6)
GO
alter table tblTariffRules drop column fromLat
GO
alter table tblTariffRules drop column fromLng
GO
alter table tblTariffRules drop column toLat
GO
alter table tblTariffRules drop column toLng


