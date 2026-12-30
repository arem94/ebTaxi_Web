CREATE TABLE [dbo].[tblGroups](
	[gId] [int] IDENTITY(1,1) NOT NULL,
	[groupName] [varchar](50) NULL,
	[accessLevel] [varchar](max) NULL,
 CONSTRAINT [PK_tblGroups] PRIMARY KEY CLUSTERED 
(
	[gId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO



alter table tblGroups add companyCode int null


GO 
