CREATE TABLE [dbo].[tblRFIDLogs](
	[rId] [int] IDENTITY(1,1) NOT NULL,
	[RFID] [varchar](20) NULL,
	[stCode] [int] NULL,
	[saveTime] [datetime2](7) NULL,
 CONSTRAINT [PK_tblRFIDLogs] PRIMARY KEY CLUSTERED 
(
	[rId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO



Alter table tblRFIDLogs Add actionTime DateTime2(7) null