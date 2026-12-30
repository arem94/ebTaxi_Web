
CREATE TABLE [dbo].[tblVoipOutCallDetails](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[voipId] [varchar](100) NULL,
	[metadata] [varchar](max) NULL,
	[opCode] [int] NULL,
	[duration] [int] NULL,
	[status] [varchar](50) NULL,
	[endDate] [datetime2](7) NULL,
	[dst] [varchar](50) NULL,
	[opSip] [int] NULL,
	[refNum] [varchar](50) NULL,
	[type] [varchar](50) NULL,
 CONSTRAINT [PK_tblVoipOutCallDetails] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO


