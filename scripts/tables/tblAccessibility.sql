CREATE TABLE [dbo].[tblAccessibilities](
	[id] [int] NOT NULL,
	[title] [varchar](100) NULL,
	[description] [varchar](200) NULL,
	[price] [int] NULL,
 CONSTRAINT [PK_tblAccessibilities] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

Alter table tblAccessibilities add withoutDestination tinyint null
GO

Alter table tblAccessibilities add stopTimeMin int null
GO

Alter table tblAccessibilities add fromDistance int null
GO
Alter table tblAccessibilities add toDistance int null
GO
Alter table tblAccessibilities add showDriver tinyint null
Go
Alter table tblAccessibilities add showOperator tinyint null

GO

Alter table tblAccessibilities add forceStartTime  int null
GO
Alter table tblAccessibilities add forceEndTime  int null

GO
Alter table [tblAccessibilities] add classCode Varchar(50) null
GO
alter table tblAccessibilities add sortOrder int null
GO
alter table tblAccessibilities add fromPrice numeric(18,2) null
GO
alter table tblAccessibilities add toPrice numeric(18,2) null
GO
alter table tblAccessibilities add smsText varchar(500) null
GO
Alter table [tblAccessibilities] add notImportanceEnable tinyint null


