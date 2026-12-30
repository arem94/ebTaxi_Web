CREATE TABLE [dbo].[tblValidation](
	[vId] [int] IDENTITY(1,1) NOT NULL,
	[phoneNumber] [nvarchar](15) NULL,
	[saveDate] [datetime2](7) NULL,
	[vCode] [int] NULL,
	[isExpire] [bit] NULL,
 CONSTRAINT [PK_tblValidation] PRIMARY KEY CLUSTERED 
(
	[vId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO


Alter Table tblValidation add moreInfo nvarchar(MAX) null
GO
Alter Table tblValidation add wrongCount smallInt null


