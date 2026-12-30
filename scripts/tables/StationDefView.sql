
CREATE TABLE [dbo].[StationDefView](
	[stDefViewId] [int] IDENTITY(1,1) NOT NULL,
	[stType] [tinyint] NULL,
	[fromStation] [int] NULL,
	[toStation] [int] NULL,
	[viewStPeriorityAddrTel] [tinyint] NULL,
	[viewStPeriorityAddrInt] [tinyint] NULL,
	[viewStFreeAddrTel] [tinyint] NULL,
	[viewStFreeAddrInt] [tinyint] NULL,
 CONSTRAINT [PK_StationAddrView] PRIMARY KEY CLUSTERED 
(
	[stDefViewId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [dbo].[StationDefView] ADD  CONSTRAINT [DF_StationDefView_stType]  DEFAULT ((1)) FOR [stType]
GO

ALTER TABLE [dbo].[StationDefView] ADD  CONSTRAINT [DF_StationDefView_viewStPeriorityAddrTel]  DEFAULT ((6)) FOR [viewStPeriorityAddrTel]
GO

ALTER TABLE [dbo].[StationDefView] ADD  CONSTRAINT [DF_StationDefView_viewStPeriorityAddrInt]  DEFAULT ((6)) FOR [viewStPeriorityAddrInt]
GO

ALTER TABLE [dbo].[StationDefView] ADD  CONSTRAINT [DF_StationDefView_viewStFreeAddrTel]  DEFAULT ((6)) FOR [viewStFreeAddrTel]
GO

ALTER TABLE [dbo].[StationDefView] ADD  CONSTRAINT [DF_StationDefView_viewStFreeAddrInt]  DEFAULT ((6)) FOR [viewStFreeAddrInt]
GO

EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'1 both    2 source     3  destination' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'StationDefView', @level2type=N'COLUMN',@level2name=N'stType'
GO


