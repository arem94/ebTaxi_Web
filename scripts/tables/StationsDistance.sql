CREATE TABLE [dbo].[StationsDistance](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[fromStation] [int] NOT NULL,
	[toStation] [int] NOT NULL,
	[normalDistance] [int] NOT NULL,
	[trafficallDistance] [int] NULL,
	[normalDurationTime] [int] NULL,
	[trafficallDurationTime] [int] NULL,
	[insertDate] [char](10) NULL,
	[insertTime] [char](8) NULL,
	[editDate] [char](10) NULL,
	[editTime] [char](8) NULL,
	[lastDistance] [int] NULL,
	[lastDurationTime] [int] NULL,
 CONSTRAINT [PK_StationsDistance] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO


alter table StationsDistance add normalDistance tinyint null
go


alter table StationsDistance add normalDurationTime tinyint null
go


alter table StationsDistance add normalDurationTime tinyint null
go


alter table StationsDistance add trafficallDurationTime tinyint null
go

Alter table StationsDistance add estimateDistance int null
go
Alter table StationsDistance add estimateDuration int null