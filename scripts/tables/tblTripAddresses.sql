CREATE TABLE [dbo].[tblTripAddresses](
	[taId] [int] IDENTITY(1,1) NOT NULL,
	[tripCode] [int] NULL,
	[custAddressCode] [int] NULL,
	[distance] [int] NULL,
	[duration] [int] NULL,
	[orderRow] [int] NULL,
 CONSTRAINT [PK_tblTripDetails] PRIMARY KEY CLUSTERED 
(
	[taId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

CREATE INDEX IX_TA_TripCode ON tblTripAddresses (tripCode desc);
GO
ALTER TABLE tblTripAddresses add traffic int null
GO
alter table tblTripAddresses drop COLUMN  tripUUID
GO
Alter table [tblTripAddresses] add isArchive tinyint null
GO
