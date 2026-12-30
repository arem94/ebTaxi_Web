CREATE TABLE [ManageTaxi].[dbo].[passwordPolicy](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[minLength] [smallint] NULL,
	[maxLength] [smallint] NULL,
	[requireEnglishLetter] [tinyint] NULL,
	[requireNumber] [tinyint] NULL,
	[requireSpecialChar] [tinyint] NULL,
	[requireUppercase] [tinyint] NULL,
	[requireLowercase] [tinyint] NULL,
	[minStrength] [smallint] NULL,
	[targetApp] [varchar](50) NULL,
 CONSTRAINT [PK_passwordPolicy] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO


