
CREATE TABLE [dbo].[tblSockets](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[code] [int] NULL,
	[socketId] [varchar](100) NULL,
	[status] [int] NULL,
	[chanel] [nvarchar](50) NULL,
	[saveDate] [datetime2](7) NULL,
 CONSTRAINT [PK_tblSockets] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
