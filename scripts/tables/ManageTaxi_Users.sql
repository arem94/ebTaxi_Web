

ALTER TABLE ManageTaxi.dbo.Users add enableSendServiceToTaxi tinyint  null

go

update ManageTaxi.dbo.Users set enableSendServiceToTaxi =0 where enableSendServiceToTaxi  is null
go


ALTER TABLE ManageTaxi.dbo.Users add enableDirectCall tinyint  null

go

update ManageTaxi.dbo.Users set enableDirectCall =0 where enableDirectCall  is null
go


ALTER TABLE ManageTaxi.dbo.Users add enableListenCall tinyint  null

go

update ManageTaxi.dbo.Users set enableListenCall =0 where enableListenCall  is null
go


ALTER TABLE ManageTaxi.dbo.Users add enableViewStations tinyint  null

go

update ManageTaxi.dbo.Users set enableViewStations =0 where enableViewStations  is null
go


ALTER TABLE ManageTaxi.dbo.Users add companyCode Int  null

go


ALTER TABLE ManageTaxi.dbo.Users add lineCode Int  null

go



ALTER TABLE ManageTaxi.dbo.Users add deviceId varchar(20)  null

go



ALTER TABLE ManageTaxi.dbo.Users add mandatoryQue varchar(30)  null

go



ALTER TABLE ManageTaxi.dbo.Users add unauthorizedQue varchar(30)  null

go
Alter table ManageTaxi.dbo.users add [twoStepVerify] bit NULL
go
Alter table ManageTaxi.dbo.users add [isArchive] bit NULL
GO
Alter table ManageTaxi.dbo.users add [enablePanel] bit NULL
go
Alter table ManageTaxi.dbo.users add [startActivity] datetime2(7) NULL
go
Alter table ManageTaxi.dbo.users add [endActivity] datetime2(7) NULL
go
Alter table ManageTaxi.dbo.users add [lastLoggin] datetime2(7) NULL
go
Alter table ManageTaxi.dbo.users add [currentLogginTime] datetime2(7) NULL
go
Alter table ManageTaxi.dbo.users add [relation] varchar(50) NULL
go
Alter table ManageTaxi.dbo.users add [ipFilter] varchar(500) NULL
go
Alter table ManageTaxi.dbo.users add [defStCode] int NULL
go
Alter table ManageTaxi.dbo.users add [parentUser] int NULL
go
Alter table ManageTaxi.dbo.users add [enableManageCompanyAccess] bit NULL
go
Alter table ManageTaxi.dbo.users add [username] varchar(50) NULL
go
Alter table ManageTaxi.dbo.users add [password] varchar(500) NULL

go
Alter table   ManageTaxi.dbo.Users add natCode varchar(11) null
go
Alter table ManageTaxi.dbo.users add [Enablesupport] int NULL
GO
alter table  ManageTaxi.dbo.users add notifyCallCount int null
GO
alter table  ManageTaxi.dbo.users add lastNotifyCallTime datetime2(0) null
GO
Alter table ManageTaxi.dbo.users add lastChangePasswordTime datetime2(7) null
GO
Alter table ManageTaxi.dbo.users add enableTrackingFeedback tinyint null
GO
Alter table ManageTaxi.dbo.users add isAdmin tinyint null
GO
update  ManageTaxi.dbo.users set username = null where username in
(select username from  (
    select username,count(*) as cnt from  ManageTaxi.dbo.users  group by username
) a where cnt > 1)


CREATE UNIQUE NONCLUSTERED INDEX UQ_USERS
ON ManageTaxi.dbo.users (username)
WHERE username IS NOT NULL;

GO

Alter table ManageTaxi.dbo.users add lastChangePasswordTime datetime2(7) null
GO
Alter table ManageTaxi.dbo.users add isAdmin tinyint null