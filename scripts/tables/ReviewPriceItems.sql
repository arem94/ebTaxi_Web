CREATE TABLE [dbo].[ReviewPriceItems]
(
    [rPId] [int] NOT NULL,
    [rpDesc] [varchar](70) NULL,
    [rPErrorDesc] [varchar](100) NULL,
    CONSTRAINT [PK_CustomerchangeSerOptions] PRIMARY KEY CLUSTERED 
(
	[rPId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO


TRUNCATE TABLE [dbo].[ReviewPriceItems]
GO

INSERT [dbo].[ReviewPriceItems]
    ([rPId], [rpDesc], [rPErrorDesc])
VALUES
    (0, N'امکان تغيير نباشد', N'گزينه هاي انتخاب شده در هنگام سفر قابل حذف نمي باشند')
GO
INSERT [dbo].[ReviewPriceItems]
    ([rPId], [rpDesc], [rPErrorDesc])
VALUES
    (1, N'امکان تغيير باشد', N'')
GO
INSERT [dbo].[ReviewPriceItems]
    ([rPId], [rpDesc], [rPErrorDesc])
VALUES
    (2, N'امکان تعيير فقط اضافه ', N'تغيير گزينه هاي سفر در هنگام سفر در صورتي امکان پذير مي باشد که هزينه جديد از مبلغ قبلي کم تر نباشد')
GO
INSERT [dbo].[ReviewPriceItems]
    ([rPId], [rpDesc], [rPErrorDesc])
VALUES
    (3, N'امکان تعيير فقط کم', N'تغيير گزينه هاي سفر در هنگام سفر در صورتي امکان پذير است که هزينه جديد از مبلغ قبلي بيشتر نباشد')
GO



