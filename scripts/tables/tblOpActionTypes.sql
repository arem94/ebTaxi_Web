
CREATE TABLE [dbo].[tblOpActionTypes](
	[actionCode] [int] NOT NULL,
	[actionTitle] [varchar](50) NOT NULL,
 CONSTRAINT [PK_tblOpActionTypes] PRIMARY KEY CLUSTERED 
(
	[actionCode] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO


insert into tblOpActionTypes (actionCode,actionTitle) values (1,'ثبت سفر')
insert into tblOpActionTypes (actionCode,actionTitle) values (2,'ویرایش سفر')
insert into tblOpActionTypes (actionCode,actionTitle) values (3,'لغو سفر')
insert into tblOpActionTypes (actionCode,actionTitle) values (4,'انتساب سفر')
insert into tblOpActionTypes (actionCode,actionTitle) values (5,'پیگیری سفر')