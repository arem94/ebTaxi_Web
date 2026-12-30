CREATE TABLE [dbo].[tblChatMember](
	[mId] [int] IDENTITY(1,1) NOT NULL,
	[mCode] [int] NULL,
	[mName] [nvarchar](50) NULL,
	[rId] [int] NULL,
	[pChanel] [nvarchar](50) NULL,
 CONSTRAINT [PK_tblChatMember] PRIMARY KEY CLUSTERED 
(
	[mId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO




alter table tblChatMember add companyCode int null
GO
alter table tblChatMember add smartCode int null
GO
alter table tblChatMember add lineCode int null
GO
alter table tblChatMember add driverCode int null
GO
alter table tblChatMember add notSeen int null
GO
alter table tblChatMember add lastSeenTime dateTime2(7) null

