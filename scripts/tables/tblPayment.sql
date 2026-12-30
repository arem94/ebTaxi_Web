CREATE TABLE [dbo].[tblPayment](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[amount] [numeric](18, 0) NULL,
	[trackingCode] [varchar](100) NULL,
	[refrenceNum] [varchar](100) NULL,
	[merchantCode] [varchar](100) NULL,
	[status] [int] NULL,
	[statusStr] [varchar](100) NULL,
	[requestTime] [datetime2](7) NULL,
	[acceptTime] [datetime2](7) NULL,
	[payerType] [varchar](100) NULL,
	[payerId] [varchar](100) NULL,
	[reciverType] [varchar](100) NULL,
	[reciverId] [varchar](100) NULL,
	[gatewayType] [varchar](100) NULL,
	[doubleCheck] [datetime2](7) NULL,
	[tripUUID] [uniqueidentifier] NULL,
	[uuid] [uniqueidentifier] NULL,
 CONSTRAINT [PK_tblPayment] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO



alter table tblPayment add finishedTime datetime2(7) null
go
alter table tblPayment add isDone bit null