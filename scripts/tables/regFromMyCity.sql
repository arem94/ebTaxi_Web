CREATE TABLE [dbo].[regFromMyCity](
	[indexId] [int] IDENTITY(1,1) NOT NULL,
	[GUID] [varchar](50) NULL,
	[phoneNumber] [varchar](11) NULL,
	[fullName] [varchar](50) NULL,
	[gender] [varchar](10) NULL,
	[birthDate] [varchar](50) NULL,
	[nationalCode] [varchar](15) NULL,
 CONSTRAINT [PK_regFromMyCity] PRIMARY KEY CLUSTERED 
(
	[indexId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

Alter table [regFromMyCity] add firstName varchar(50) null
GO
Alter table [regFromMyCity] add lastName varchar(50) null