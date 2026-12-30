CREATE TABLE [dbo].[tblTripOpActions](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[opCode] [int] NULL,
	[actionTime] [datetime2](7) NULL,
	[actionType] [int] NULL,
	[tripCode] [int] NULL,
 CONSTRAINT [PK_tblTripOpActions] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

CREATE INDEX IX_TTOA_OpCode ON tblTripOpActions (opCode desc);
GO
CREATE INDEX IX_TTOA_tripCode ON tblTripOpActions (tripCode desc);
GO
alter table tblTripOpActions drop COLUMN  tripUUID
GO
Alter table [tblTripOpActions] add tripUID BigInt null
GO
CREATE INDEX IX_TTOA_TripUID ON tblTripOpActions (tripUID desc);
