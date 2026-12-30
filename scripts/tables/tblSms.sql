CREATE TABLE [dbo].[tblSms](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[receiver] [varchar](11) NULL,
	[msgText] [varchar](200) NULL,
 CONSTRAINT [PK_tblSms] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
alter table tblSms add tripCode int null