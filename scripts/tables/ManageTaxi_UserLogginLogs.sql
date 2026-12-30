CREATE TABLE [ManageTaxi].[dbo].[UserLogginLogs](
	[id] [int] NULL,
	[ipAddress] [varchar](50) NULL,
	[userAgent] [varchar](200) NULL,
	[reqTime] [datetime2](7) NULL,
	[status] [int] NULL,
	[statusStr] [varchar](50) NULL,
	[username] [varchar](50) NULL,
	[password] [varchar](500) NULL,
	[userCode] [int] NULL
) ON [PRIMARY]
GO


-- BEGIN TRANSACTION;
-- 	USE ManageTaxi;

-- 	ALTER TABLE ManageTaxi.dbo.UserLogginLogs
-- 	ALTER COLUMN userAgent VARCHAR(500) NULL;

-- 	ALTER TABLE ManageTaxi.dbo.UserLogginLogs
-- 	ALTER COLUMN statusStr VARCHAR(500) NULL;


-- 	ALTER TABLE ManageTaxi.dbo.UserLogginLogs
-- 	ADD [newId] INT IDENTITY(1,1) NOT NULL;

-- 	ALTER TABLE ManageTaxi.dbo.UserLogginLogs
-- 	DROP COLUMN id;
		
-- 	ALTER TABLE ManageTaxi.dbo.UserLogginLogs
-- 	ADD CONSTRAINT PK_UserLogginLogs
-- 	PRIMARY KEY CLUSTERED ([newId] ASC);

-- 	EXEC sys.sp_rename
-- 		@objname = N'dbo.UserLogginLogs.newId',
-- 		@newname = N'Id',
-- 		@objtype = N'COLUMN';

-- COMMIT TRANSACTION;