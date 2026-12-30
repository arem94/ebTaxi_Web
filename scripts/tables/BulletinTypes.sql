CREATE TABLE [dbo].[BulletinTypes]
(
	[bulletinTypeId] [int] NOT NULL,
	[bulletinTypeName] [varchar](70) NULL,
	CONSTRAINT [PK_BulletinTypes] PRIMARY KEY CLUSTERED 
(
	[bulletinTypeId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

INSERT INTO [dbo].[BulletinTypes]
	([bulletinTypeId]
	,[bulletinTypeName])
VALUES
	(0, 'پیام عمومی')
GO

INSERT INTO [dbo].[BulletinTypes]
	([bulletinTypeId]
	,[bulletinTypeName])
VALUES
	(1, 'پرسش های متداول')
GO

INSERT INTO [dbo].[BulletinTypes]
	([bulletinTypeId]
	,[bulletinTypeName])
VALUES
	(2, 'پیام تبلیغاتی')
GO

INSERT INTO [dbo].[BulletinTypes]
	([bulletinTypeId]
	,[bulletinTypeName])
VALUES
	(3, 'پیام در صفحه کیف پول')
GO

INSERT INTO [dbo].[BulletinTypes]
	([bulletinTypeId]
	,[bulletinTypeName])
VALUES
	(4, 'پیام در منو')
GO