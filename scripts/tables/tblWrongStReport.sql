CREATE TABLE [dbo].[tblWrongStReport](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[tripCode] [int] NULL,
	[driverCode] [int] NULL,
	[smartCode] [int] NULL,
	[suggestStCode] [int] NULL,
	[checked] [datetime2](7) NULL,
	[saveDate] [datetime2](7) NULL,
 CONSTRAINT [PK_Table_1] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO


