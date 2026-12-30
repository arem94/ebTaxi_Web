CREATE TABLE [dbo].[tblUsers](
	[uId] [int] NOT NULL,
	[username] [varchar](50) NULL,
	[password] [varchar](500) NULL,
	[twoStepVerify] [bit] NULL,
	[firstName] [varchar](50) NULL,
	[lastName] [varchar](50) NULL,
	[mobile] [varchar](11) NULL,
	[address] [varchar](500) NULL,
	[isArchive] [bit] NULL,
	[startActivity] [datetime2](7) NULL,
	[endActivity] [datetime2](7) NULL,
	[lastLoggin] [datetime2](7) NULL,
	[lastStatus] [int] NULL,
	[lastStatusStr] [varchar](500) NULL,
	[uuid] [uniqueidentifier] NULL,
	[natCode] [varchar](10) NULL,
 CONSTRAINT [PK_tblUsers] PRIMARY KEY CLUSTERED 
(
	[uId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO



alter table tblUsers add tel varchar(11)
go
alter table tblUsers add relation varchar(50)

go 
alter table tblUsers add companyCode int null
go
alter table tblUsers add lineCode int null
go
Alter table tblUsers add ipFilter varchar(500) null


GO
alter table tblUsers add defStCode int null
GO 
alter table tblUsers add parentUser int null
GO
alter table tblUsers add userSip varchar(100) null
go
alter table tblUsers add passSip varchar(100) null
go 
alter table tblUsers add oldUserCode int
go
alter table tblUsers add manageCompanyAccess bit DEFAULT 0
go
alter table tblUsers add currentLogginTime Datetime2(7) null

go 
CREATE UNIQUE INDEX IX_UID ON tblUsers (username desc);


