CREATE TABLE [dbo].[tblCustAddresses](
	[caId] [int] IDENTITY(1,1) NOT NULL,
	[fullAddress] [varchar](200) NULL,
	[areaName] [varchar](50) NULL,
	[lat] [numeric](18, 6) NULL,
	[lng] [numeric](18, 6) NULL,
	[addressTel] [varchar](11) NULL,
	[stCode] [int] NULL,
	[custCode] [int] NULL,
	[hashFullAddress] [binary](32) NULL,
	[isArchive] [tinyint] NULL,
 CONSTRAINT [PK_tblTripAddress] PRIMARY KEY CLUSTERED 
(
	[caId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO


CREATE INDEX IX_CA_HashAddress ON tblCustAddresses (custCode desc,hashFullAddress desc);
GO
CREATE INDEX IX_CA_CustCode ON tblCustAddresses (CustCode desc);
GO
Alter table tblCustAddresses add opCode int null
GO
Alter table tblCustAddresses add insertTime datetime2(7) null
