CREATE TABLE [dbo].[tblChatRoom](
	[rId] [int] IDENTITY(1,1) NOT NULL,
	[rName] [nvarchar](50) NULL,
	[createDate] [datetime2](7) NULL,
	[refrenceCode] [int] NULL,
	[rCode] [uniqueidentifier] NOT NULL,
 CONSTRAINT [PK_tblChatRoom] PRIMARY KEY CLUSTERED 
(
	[rId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

alter table tblChatRoom add roomType int null
GO
alter table tblChatRoom add companyCode int null
GO
alter table tblChatRoom add lastMsgTime dateTime2(7) null

