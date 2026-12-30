
CREATE TABLE [dbo].[tblReserve](
	[reserveId] [int] IDENTITY(1,1) NOT NULL,
	[saveTime] [datetime2](7) NULL,
	[reqId] [int] NULL,
	[uuid] [uniqueidentifier] NULL,
	[tripCode] [int] NULL,
	[acceptTime] [datetime2](7) NULL,
	[cancelTime] [datetime2](7) NULL,
	[deleted] [bit] NULL,
	
 CONSTRAINT [PK_tblReserve] PRIMARY KEY CLUSTERED 
(
	[reserveId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

Alter table tblReserve add [description] varchar(500) null

go 

Alter table tblReserve add tripReasonCode int null
