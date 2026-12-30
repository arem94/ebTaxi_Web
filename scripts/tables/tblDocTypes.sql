CREATE TABLE [dbo].[tblDocTypes](
	[id] [int] NOT NULL,
	[docTitle] [nvarchar](100) NOT NULL,
	[isOptional] [bit] NOT NULL,
	[isActive] [bit] NULL,
	[orderShow] [int] NULL,
 CONSTRAINT [PK_tblDocTypes] PRIMARY KEY CLUSTERED 
(
	[id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

ALTER TABLE [dbo].[tblDocTypes] ADD  CONSTRAINT [DF_tblDocTypes_isOptional]  DEFAULT ((1)) FOR [isOptional]
GO
