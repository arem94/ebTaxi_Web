
CREATE TABLE [dbo].[tblCategories](
	[id] [int] NOT NULL,
	[name] [nvarchar](50) NULL,
	[description] [nvarchar](100) NULL,
	[image] [nvarchar](500) NULL,
	[isActive] [nchar](10) NULL,
 CONSTRAINT [PK_tblCategories] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

Alter table tblCategories add forAnotherPersonOption bit null
go
Alter table tblCategories add disposalOption bit null
go
Alter table tblCategories add maxDestinationsCount int null



