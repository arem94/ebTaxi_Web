CREATE TABLE [dbo].[tblChat](
	[cId] [int] IDENTITY(1,1) NOT NULL,
	[msg] [nvarchar](500) NULL,
	[saveDate] [datetime2](7) NULL,
	[deliverDate] [datetime2](7) NULL,
	[seenDate] [datetime2](7) NULL,
	[mId] [int] NULL,
	[msgNum] [int] NULL,
	[rId] [int] NULL,
 CONSTRAINT [PK_tblChat] PRIMARY KEY CLUSTERED 
(
	[cId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

