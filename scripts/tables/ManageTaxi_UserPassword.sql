CREATE TABLE [ManageTaxi].[dbo].[UserPassword](
	[id] [int] IDENTITY(1,1) NOT NULL,
	[userCode] [int] NOT NULL,
	[password] [varchar](500) NOT NULL,
	[saveDate] [datetime2](7) NOT NULL,
	[archiveTime] [datetime2](7) NULL,
 CONSTRAINT [PK_UserPassword] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO


if(not exists (select 1 from  [ManageTaxi].[dbo].[UserPassword]  ))
begin
	insert into [ManageTaxi].[dbo].[UserPassword] 
	select user01,password,getDate(),null from [ManageTaxi].[dbo].[Users] 
	where password is not null
end

