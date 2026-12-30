
CREATE TABLE [dbo].[tblAccessibilityOwner](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[ownerCode] [int] NULL,
	[accessibilityCode] [int] NULL,
	[isEnable] [tinyint] NULL,
 CONSTRAINT [PK_tblAccessibilityOwner] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

CREATE INDEX IX_tblAccessibilityOwner_OwnerCode ON [tblAccessibilityOwner] ([ownerCode] desc);

GO

Alter table tblAccessibilityOwner Add saveTime Datetime2(7) null


GO

CREATE TABLE [ebLogs].[dbo].[tblAccessibilityOwner](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[ownerCode] [int] NULL,
	[accessibilityCode] [int] NULL,
	[isEnable] [tinyint] NULL,
	[saveTime] [datetime2](7) NULL,
 CONSTRAINT [PK_tblAccessibilityOwner] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
CREATE INDEX IX_tblAccessibilityOwner_OwnerCode ON [ebLogs].[dbo].[tblAccessibilityOwner] ([ownerCode] desc);
