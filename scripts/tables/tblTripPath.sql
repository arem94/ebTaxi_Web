CREATE TABLE [dbo].[tblTripPath](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[routePath] [varchar](5000) NULL,
	[distance] [int] NULL,
	[duration] [int] NULL,
	[traffic] [int] NULL,
	[tripCode] [int] NULL,
 CONSTRAINT [PK_tblTripPath] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

CREATE INDEX IX_TripPath_TripCode ON tblTripPath (tripCode desc);

GO

alter table tblTripPath add routeSummary varchar(500) null
GO

alter table tblTripPath add isArchive tinyint null

GO
Alter table [tblTripPath] drop column tripUUID 
GO
Alter table [tblTripPath] add tripUID BigInt null
GO
CREATE INDEX IX_TripPath_TripUID ON [tblTripPath] ([tripUID] desc);

Go
Alter table tblTripPath Alter column tripCode INT null