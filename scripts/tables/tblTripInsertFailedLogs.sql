
CREATE TABLE [ebLogs].[dbo].[tblTripInsertFailedLogs](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[tripParams] [varchar](max) NULL,
	[saveTime] [datetime2](0) NULL,
	[opCode] [int] NULL,
 CONSTRAINT [PK_tblTripInsertFailedLogs] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO

