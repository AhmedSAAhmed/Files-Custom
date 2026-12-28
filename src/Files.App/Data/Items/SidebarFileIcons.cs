// Copyright (c) Files Community
// SPDX-License-Identifier: MPL-2.0

using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Controls;
using Microsoft.UI.Xaml.Media;
using Microsoft.UI.Xaml.Media.Imaging;
using System.IO;

namespace Files.App.Data.Items
{
	internal static class SidebarFileIcons
	{
		// Reuse only the fixed packaged sources on the UI thread. Never cache paths or controls.
		[ThreadStatic]
		private static Dictionary<string, SvgImageSource>? sources;

		public static FrameworkElement Create(string name)
		{
			var extension = Path.GetExtension(name).TrimStart('.').ToLowerInvariant();
			var key = extension switch
			{
				"js" or "mjs" or "cjs" => "javascript",
				"ts" or "mts" or "cts" => "typescript",
				"py" or "pyi" or "pyw" or "pyc" => "python",
				"md" or "mdx" or "markdown" => "markdown",
				"json" or "jsonl" or "jsonc" or "ipynb" => "json",
				"htm" or "html" or "xhtml" or "vue" => "html",
				"css" or "less" or "scss" or "sass" => "css",
				"tsx" or "jsx" => "react",
				"sh" or "bash" or "bat" or "cmd" or "ps1" or "psm1" or "zsh" => "terminal",
				"gitignore" or "gitattributes" or "gitmodules" => "git",
				"ini" or "env" or "cfg" or "conf" or "toml" or "yaml" or "yml" or "properties" or "editorconfig" => "settings",
				"png" or "jpg" or "jpeg" or "gif" or "webp" or "avif" or "bmp" or "heic" or "ico" or "tif" or "tiff" or "psd" => "photo",
				"mp4" or "webm" or "mov" or "avi" or "mkv" or "m4v" or "wmv" => "video",
				"mp3" or "wav" or "flac" or "ogg" or "m4a" or "aac" or "opus" => "sound",
				"zip" or "7z" or "rar" or "tar" or "gz" or "bz2" or "xz" => "archive",
				"sql" or "db" or "sqlite" or "sqlite3" or "mdb" => "database",
				"pdf" => "pdf",
				"doc" or "docx" or "rtf" or "odt" => "word",
				"xls" or "xlsx" or "ods" or "csv" or "tsv" => "sheet",
				"ppt" or "pptx" or "odp" => "slides",
				"txt" or "log" => "text",
				"svg" or "svgz" => "svg",
				_ => null,
			};

			if (key is null)
				return Badge(extension);

			sources ??= new();
			if (!sources.TryGetValue(key, out var image))
			{
				image = new SvgImageSource(new Uri($"ms-appx:///Assets/Sidebar/Formats/{key}.svg"))
				{
					RasterizePixelWidth = 48,
				};
				sources.Add(key, image);
			}

			return new Image { Source = image, Width = 16, Height = 16 };
		}

		private static FrameworkElement Badge(string extension)
		{
			var label = extension switch
			{
				"cs" => "C#",
				"cpp" or "cxx" => "C++",
				"" => "-",
				_ => extension[..Math.Min(extension.Length, 3)].ToUpperInvariant(),
			};
			var color = extension switch
			{
				"cs" or "csproj" or "sln" or "slnx" => 0x8051AF,
				"rs" or "java" or "kt" or "rb" => 0xB55132,
				"go" or "dart" or "c" or "cpp" or "h" or "hpp" => 0x087CA1,
				"exe" or "msix" or "msi" => 0x3066AF,
				_ => 0x52677D,
			};
			return new Border
			{
				Width = 16,
				Height = 16,
				CornerRadius = new CornerRadius(3),
				Background = new SolidColorBrush(Windows.UI.Color.FromArgb(255, (byte)(color >> 16), (byte)(color >> 8), (byte)color)),
				Child = new Viewbox
				{
					Margin = new Thickness(1),
					Child = new TextBlock
					{
						Text = label,
						FontWeight = Microsoft.UI.Text.FontWeights.Bold,
						Foreground = new SolidColorBrush(Microsoft.UI.Colors.White),
					},
				},
			};
		}
	}
}
