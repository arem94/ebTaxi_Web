CREATE TABLE [dbo].[tblAccessibilityTrip](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[accessibilityCode] [int] NULL,
	[tripCode] [int] NULL,
 CONSTRAINT [PK_tblAccessibilityTrip] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

Alter table [tblAccessibilityTrip] drop column tripUUID 
GO
CREATE INDEX IX_tblAccessibilityTrip_TripCode ON [tblAccessibilityTrip] ([tripCode] desc);
GO
Alter table [tblAccessibilityTrip] add tripUID BigInt null
GO
CREATE INDEX IX_tblAccessibilityTrip_TripUID ON [tblAccessibilityTrip] ([tripUID] desc);
