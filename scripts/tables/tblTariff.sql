CREATE TABLE [dbo].[tblTariff](
	[tid] [int] IDENTITY(1,1) NOT NULL,
	[tariffName] [varchar](50) NULL,
	[companyCode] [int] NULL,
	[lineCode] [int] NULL,
	[classCode] [int] NULL,
	[degree] [int] NULL,
	[fromSt] [int] NULL,
	[toSt] [int] NULL,
	[roundNumber] [int] NULL,
	[maxStopSpeed] [int] NULL,
	[startTime] [datetime2](0) NULL,
	[endTime] [datetime2](0) NULL,
	[useInCustomer] [tinyint] NULL,
	[useInOperator] [tinyint] NULL,
	[useInTaximeter] [tinyint] NULL,
	[incomePrice] [numeric](18, 2) NULL,
	[pricePerKM] [numeric](18, 2) NULL,
	[pricePerMovingMin] [numeric](18, 2) NULL,
	[pricePerStoppingMin] [numeric](18, 2) NULL,
	[pricePerTrafficMin] [numeric](18, 2) NULL,
	[specialPercent] [int] NULL,
	[addedBy] [int] NULL,
	[saveTime] [datetime2](7) NULL,
	[archiveTime] [datetime2](7) NULL,
 CONSTRAINT [PK_tblTariff] PRIMARY KEY CLUSTERED 
(
	[tid] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

GO
alter table tblTariff add tariffIconUrl varchar(500) null
GO
alter table tblTariff add isDefault tinyint null
GO
alter table tblTariff add tariffDesc varchar(250) null
GO
alter table tblTariff add stepPrice int null
Go
alter table tblTariff add stepCount int null

