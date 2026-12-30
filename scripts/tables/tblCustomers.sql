CREATE TABLE [dbo].[tblCustomer](
	[custId] [int] IDENTITY(1,1) NOT NULL,
	[custName] [varchar](50) NULL,
	[callTel] [varchar](11) NULL,
	[mobile] [varchar](11) NULL,
	[totalTripCount] [int] NULL,
	[shortDistCount] [int] NULL,
	[mediumDistCount] [int] NULL,
	[longDistCount] [int] NULL,
	[defCity] [int] NULL,
	[staticDesc] [varchar](500) NULL,
	[avgDistance] [int] NULL,
	[avgDuration] [int] NULL,
	[avgAmount] [int] NULL,
	[rejectCount] [int] NULL,
 CONSTRAINT [PK_tblCustomer] PRIMARY KEY CLUSTERED 
(
	[custId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

CREATE INDEX IX_tblCustomer ON tblCustomer (callTel desc);


GO
Alter table tblCustomer add subscriptionCode int null
GO
Alter table tblCustomer drop column parentCode 
