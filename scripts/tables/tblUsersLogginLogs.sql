CREATE TABLE [dbo].[tblUserLogginLogs](
	[id] [int] NULL,
	[ipAddress] [varchar](50) NULL,
	[userAgent] [varchar](200) NULL,
	[reqTime] [datetime2](7) NULL,
	[status] [int] NULL,
	[statusStr] [varchar](50) NULL
) ON [PRIMARY]
GO
Alter table  [dbo].[tblUserLogginLogs] add username varchar(50) null
go
Alter table  [dbo].[tblUserLogginLogs] add password varchar(500) null
go
Alter table  [dbo].[tblUserLogginLogs] add userCode int null