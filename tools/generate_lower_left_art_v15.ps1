Add-Type -AssemblyName System.Drawing

$ErrorActionPreference = "Stop"

$originX = 40.0
$originY = 1600.0
$canvasWidth = 2200
$canvasHeight = 1760
$outDir = Join-Path (Get-Location) "assets\maps\huanghe_modular"
$materialPath = Join-Path $outDir "huanghe_muddy_corridor_ai_material_plate_v1.png"

if (-not (Test-Path -LiteralPath $materialPath)) {
	throw "Missing material plate: $materialPath"
}

function New-Color([int]$a, [int]$r, [int]$g, [int]$b) {
	return [System.Drawing.Color]::FromArgb($a, $r, $g, $b)
}

function New-Brush([int]$a, [int]$r, [int]$g, [int]$b) {
	return [System.Drawing.SolidBrush]::new((New-Color $a $r $g $b))
}

function New-Pen([int]$a, [int]$r, [int]$g, [int]$b, [float]$width) {
	$pen = [System.Drawing.Pen]::new((New-Color $a $r $g $b), $width)
	$pen.Alignment = [System.Drawing.Drawing2D.PenAlignment]::Center
	return $pen
}

function World-Rect([float]$x, [float]$y, [float]$w, [float]$h) {
	return [System.Drawing.RectangleF]::new($x - $originX, $y - $originY, $w, $h)
}

function New-CropBitmap([System.Drawing.Bitmap]$source, [int]$x, [int]$y, [int]$w, [int]$h) {
	$crop = [System.Drawing.Bitmap]::new($w, $h, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
	$g = [System.Drawing.Graphics]::FromImage($crop)
	$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
	$g.DrawImage($source, [System.Drawing.Rectangle]::new(0, 0, $w, $h), $x, $y, $w, $h, [System.Drawing.GraphicsUnit]::Pixel)
	$g.Dispose()
	return $crop
}

function Draw-ImageAlpha([System.Drawing.Graphics]$g, [System.Drawing.Image]$image, [System.Drawing.RectangleF]$dest, [float]$alpha) {
	$matrix = [System.Drawing.Imaging.ColorMatrix]::new()
	$matrix.Matrix00 = 1.0
	$matrix.Matrix11 = 1.0
	$matrix.Matrix22 = 1.0
	$matrix.Matrix33 = $alpha
	$matrix.Matrix44 = 1.0
	$attributes = [System.Drawing.Imaging.ImageAttributes]::new()
	$attributes.SetColorMatrix($matrix, [System.Drawing.Imaging.ColorMatrixFlag]::Default, [System.Drawing.Imaging.ColorAdjustType]::Bitmap)
	$g.DrawImage($image, [System.Drawing.Rectangle]::new([int]$dest.X, [int]$dest.Y, [int]$dest.Width, [int]$dest.Height), 0, 0, $image.Width, $image.Height, [System.Drawing.GraphicsUnit]::Pixel, $attributes)
	$attributes.Dispose()
}

function Fill-TextureRect([System.Drawing.Graphics]$g, [System.Drawing.RectangleF]$rect, [System.Drawing.Bitmap]$texture) {
	$brush = [System.Drawing.TextureBrush]::new($texture, [System.Drawing.Drawing2D.WrapMode]::Tile)
	$brush.TranslateTransform($rect.X, $rect.Y)
	$g.FillRectangle($brush, $rect)
	$brush.Dispose()
}

function Fill-EdgeShadow([System.Drawing.Graphics]$g, [System.Drawing.RectangleF]$rect, [float]$thickness, [int]$alpha) {
	$shadow = New-Brush $alpha 0 0 0
	$g.FillRectangle($shadow, [System.Drawing.RectangleF]::new($rect.X, $rect.Y, $rect.Width, $thickness))
	$g.FillRectangle($shadow, [System.Drawing.RectangleF]::new($rect.X, $rect.Bottom - $thickness, $rect.Width, $thickness))
	$g.FillRectangle($shadow, [System.Drawing.RectangleF]::new($rect.X, $rect.Y, $thickness, $rect.Height))
	$g.FillRectangle($shadow, [System.Drawing.RectangleF]::new($rect.Right - $thickness, $rect.Y, $thickness, $rect.Height))
	$shadow.Dispose()
}

function New-MaterialTile([string]$name, [int]$seed, [System.Drawing.Color]$baseColor, [System.Drawing.Color]$lineColor, [System.Drawing.Bitmap[]]$detailTextures) {
	$size = 288
	$tile = [System.Drawing.Bitmap]::new($size, $size, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
	$g = [System.Drawing.Graphics]::FromImage($tile)
	$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
	$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
	$g.Clear($baseColor)
	$rand = [System.Random]::new($seed)
	$cell = 96
	$seamPen = [System.Drawing.Pen]::new($lineColor, 1.0)
	$darkPen = [System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(44, 4, 7, 7), 1.0)
	for ($row = 0; $row -lt 3; $row++) {
		for ($col = 0; $col -lt 3; $col++) {
			$x = $col * $cell
			$y = $row * $cell
			$detail = $detailTextures[($row * 3 + $col + $rand.Next(0, $detailTextures.Count)) % $detailTextures.Count]
			$dest = [System.Drawing.RectangleF]::new($x, $y, $cell, $cell)
			Draw-ImageAlpha $g $detail $dest 0.52
			$tone = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(42, [Math]::Min(255, $baseColor.R + $rand.Next(-8, 9)), [Math]::Min(255, $baseColor.G + $rand.Next(-8, 9)), [Math]::Min(255, $baseColor.B + $rand.Next(-8, 9))))
			$g.FillRectangle($tone, $dest)
			$tone.Dispose()
		}
	}
	for ($i = 1; $i -lt 3; $i++) {
		$offset = $i * $cell
		$g.DrawLine($seamPen, $offset, 0, $offset, $size)
		$g.DrawLine($seamPen, 0, $offset, $size, $offset)
		$g.DrawLine($darkPen, $offset + 1, 0, $offset + 1, $size)
		$g.DrawLine($darkPen, 0, $offset + 1, $size, $offset + 1)
	}
	$patina = [System.Drawing.SolidBrush]::new([System.Drawing.Color]::FromArgb(30, 8, 28, 24))
	$g.FillRectangle($patina, 0, 0, $size, $size)
	$patina.Dispose()
	$path = Join-Path $outDir $name
	$tile.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
	$g.Dispose()
	$seamPen.Dispose()
	$darkPen.Dispose()
	Write-Host $path
	return $tile
}

function Draw-FloorSurface([System.Drawing.Graphics]$g, [System.Drawing.RectangleF]$rect, [System.Drawing.Bitmap]$texture, [string]$tone) {
	Fill-TextureRect $g $rect $texture
	switch ($tone) {
		"safe" { $tint = New-Brush 42 11 55 43 }
		"locked" { $tint = New-Brush 54 12 17 38 }
		"wet" { $tint = New-Brush 48 6 45 42 }
		"gate" { $tint = New-Brush 48 19 33 27 }
		default { $tint = New-Brush 48 33 27 18 }
	}
	$g.FillRectangle($tint, $rect)
	$tint.Dispose()
	Fill-EdgeShadow $g $rect 10 34
}

function Draw-PathSurface([System.Drawing.Graphics]$g, [System.Drawing.RectangleF]$rect) {
	Fill-TextureRect $g $rect $script:corridorTile
	$tint = New-Brush 54 6 30 27
	$g.FillRectangle($tint, $rect)
	$tint.Dispose()
	Fill-EdgeShadow $g $rect 8 30
}

function Draw-WallFrame([System.Drawing.Graphics]$g, [System.Drawing.RectangleF]$rect, [float]$thickness, [string]$tone) {
	$outerShadow = New-Brush 92 0 0 0
	$g.FillRectangle($outerShadow, [System.Drawing.RectangleF]::new($rect.X - $thickness - 12, $rect.Y - $thickness - 12, $rect.Width + ($thickness + 12) * 2, $rect.Height + ($thickness + 12) * 2))
	$outerShadow.Dispose()

	$top = [System.Drawing.RectangleF]::new($rect.X - $thickness, $rect.Y - $thickness, $rect.Width + $thickness * 2, $thickness)
	$bottom = [System.Drawing.RectangleF]::new($rect.X - $thickness, $rect.Bottom, $rect.Width + $thickness * 2, $thickness)
	$left = [System.Drawing.RectangleF]::new($rect.X - $thickness, $rect.Y, $thickness, $rect.Height)
	$right = [System.Drawing.RectangleF]::new($rect.Right, $rect.Y, $thickness, $rect.Height)
	foreach ($piece in @($top, $bottom, $left, $right)) {
		Fill-TextureRect $g $piece $script:wallTopTile
	}

	switch ($tone) {
		"locked" { $body = New-Brush 146 10 12 25; $rim = New-Pen 94 94 88 118 1.0 }
		"wet" { $body = New-Brush 138 6 31 29; $rim = New-Pen 88 55 91 84 1.0 }
		"safe" { $body = New-Brush 128 7 37 30; $rim = New-Pen 82 58 92 72 1.0 }
		"gate" { $body = New-Brush 142 17 29 22; $rim = New-Pen 82 108 84 48 1.0 }
		default { $body = New-Brush 142 18 16 13; $rim = New-Pen 82 100 78 44 1.0 }
	}
	foreach ($piece in @($top, $bottom, $left, $right)) {
		$g.FillRectangle($body, $piece)
	}
	$body.Dispose()

	$inside = New-Pen 76 185 152 91 1.0
	$dark = New-Pen 130 2 4 4 2.0
	$g.DrawRectangle($dark, $rect.X - $thickness, $rect.Y - $thickness, $rect.Width + $thickness * 2, $rect.Height + $thickness * 2)
	$g.DrawRectangle($rim, $rect.X - 5, $rect.Y - 5, $rect.Width + 10, $rect.Height + 10)
	$g.DrawRectangle($inside, $rect.X + 16, $rect.Y + 14, $rect.Width - 32, $rect.Height - 28)
	$inside.Dispose()
	$dark.Dispose()
	$rim.Dispose()
}

function Save-Layer([string]$name, [scriptblock]$drawBlock) {
	$bitmap = [System.Drawing.Bitmap]::new($canvasWidth, $canvasHeight, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
	$graphics = [System.Drawing.Graphics]::FromImage($bitmap)
	$graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
	$graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
	$graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
	& $drawBlock $graphics
	$path = Join-Path $outDir $name
	$bitmap.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
	$graphics.Dispose()
	$bitmap.Dispose()
	Write-Host $path
}

function Save-DepthPier([string]$name, [string]$tone) {
	$width = 46
	$height = 86
	$bitmap = [System.Drawing.Bitmap]::new($width, $height, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
	$g = [System.Drawing.Graphics]::FromImage($bitmap)
	$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
	$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
	$g.Clear([System.Drawing.Color]::Transparent)
	$bodyRect = [System.Drawing.RectangleF]::new(7, 6, 32, 72)
	Draw-ImageAlpha $g $script:wallVerticalTile $bodyRect 0.58
	switch ($tone) {
		"locked" { $body = New-Brush 158 11 13 27; $edge = New-Pen 100 102 96 126 1.0 }
		"wet" { $body = New-Brush 150 7 32 30; $edge = New-Pen 92 54 91 84 1.0 }
		"safe" { $body = New-Brush 142 7 38 30; $edge = New-Pen 86 62 94 74 1.0 }
		default { $body = New-Brush 150 18 16 13; $edge = New-Pen 88 104 80 45 1.0 }
	}
	$g.FillRectangle($body, $bodyRect)
	$shadow = New-Brush 120 0 0 0
	$g.FillRectangle($shadow, 11, 72, 24, 8)
	$g.DrawRectangle($edge, $bodyRect.X, $bodyRect.Y, $bodyRect.Width, $bodyRect.Height)
	$edgeTop = New-Pen 68 192 151 86 1.0
	$g.DrawLine($edgeTop, 11, 13, 35, 13)
	$edgeTop.Dispose()
	$body.Dispose()
	$edge.Dispose()
	$shadow.Dispose()
	$path = Join-Path $outDir $name
	$bitmap.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
	$g.Dispose()
	$bitmap.Dispose()
	Write-Host $path
}

$material = [System.Drawing.Bitmap]::new($materialPath)
$floorWet = New-CropBitmap $material 590 850 160 160
$floorMud = New-CropBitmap $material 285 850 180 180
$floorStone = New-CropBitmap $material 20 850 180 180
$floorBroken = New-CropBitmap $material 20 1080 170 150
$wallTopTile = New-CropBitmap $material 813 708 180 88
$wallVerticalTile = New-CropBitmap $material 1110 58 120 260
$debrisTile = New-CropBitmap $material 642 392 280 235
$plankTile = New-CropBitmap $material 1028 754 150 230

$corridorTile = New-MaterialTile "huanghe_tile_muddy_corridor_v4.png" 15101 (New-Color 255 19 38 34) (New-Color 36 79 100 85) @($floorWet, $floorBroken, $floorStone, $floorMud)
$mudRoomTile = New-MaterialTile "huanghe_tile_muddy_room_v4.png" 15102 (New-Color 255 35 36 28) (New-Color 36 106 92 62) @($floorMud, $floorStone, $floorBroken, $floorWet)
$wetRoomTile = New-MaterialTile "huanghe_tile_wet_room_v4.png" 15103 (New-Color 255 22 50 46) (New-Color 38 73 118 104) @($floorWet, $floorStone, $floorBroken, $floorWet)
$safeRoomTile = New-MaterialTile "huanghe_tile_safe_room_v4.png" 15104 (New-Color 255 25 52 43) (New-Color 34 91 119 95) @($floorStone, $floorWet, $floorMud, $floorStone)
$lockedRoomTile = New-MaterialTile "huanghe_tile_locked_room_v4.png" 15105 (New-Color 255 24 30 46) (New-Color 38 92 96 128) @($floorBroken, $floorWet, $floorStone, $floorMud)

$rooms = @(
	@{ id="safe"; rect=@(520,3000,360,220); tone="safe"; texture=$safeRoomTile },
	@{ id="canal"; rect=@(580,2660,360,220); tone="mud"; texture=$mudRoomTile },
	@{ id="side"; rect=@(580,2320,360,220); tone="wet"; texture=$wetRoomTile },
	@{ id="silt"; rect=@(580,1980,420,260); tone="mud"; texture=$mudRoomTile },
	@{ id="gate"; rect=@(580,1640,420,260); tone="gate"; texture=$wetRoomTile },
	@{ id="locked"; rect=@(160,2000,340,220); tone="locked"; texture=$lockedRoomTile }
)

$paths = @(
	@(670,2880,120,120),
	@(700,2540,120,120),
	@(700,2240,120,80),
	@(730,1900,120,80),
	@(500,2050,80,120),
	@(460,1710,390,120),
	@(730,2050,1250,120),
	@(730,1710,810,120),
	@(1420,1710,120,180),
	@(1420,1770,800,120)
)

Save-Layer "huanghe_muddy_corridor_floor_v15.png" {
	param($g)
	foreach ($p in $paths) {
		Draw-PathSurface $g (World-Rect $p[0] $p[1] $p[2] $p[3])
	}
	foreach ($room in $rooms) {
		$rr = $room.rect
		Draw-FloorSurface $g (World-Rect $rr[0] $rr[1] $rr[2] $rr[3]) $room.texture $room.tone
	}
}

Save-Layer "huanghe_muddy_corridor_walls_v15.png" {
	param($g)
	$pathEdge = New-Pen 46 44 66 57 4.0
	$pathDark = New-Pen 76 2 6 5 2.0
	foreach ($p in $paths) {
		$r = World-Rect $p[0] $p[1] $p[2] $p[3]
		$g.DrawRectangle($pathEdge, $r.X, $r.Y, $r.Width, $r.Height)
		$g.DrawRectangle($pathDark, $r.X - 1, $r.Y - 1, $r.Width + 2, $r.Height + 2)
	}
	$pathEdge.Dispose()
	$pathDark.Dispose()
	foreach ($room in $rooms) {
		$rr = $room.rect
		Draw-WallFrame $g (World-Rect $rr[0] $rr[1] $rr[2] $rr[3]) 20 $room.tone
	}
}

Save-Layer "huanghe_muddy_corridor_props_v15.png" {
	param($g)
	foreach ($prop in @(
		@(628,1735,128,52,0.30,$plankTile),
		@(720,2044,118,48,0.24,$plankTile),
		@(614,2445,108,44,0.22,$plankTile),
		@(1420,1785,142,54,0.25,$plankTile),
		@(612,1976,132,92,0.18,$debrisTile),
		@(206,2050,116,82,0.18,$debrisTile)
	)) {
		Draw-ImageAlpha $g $prop[5] (World-Rect $prop[0] $prop[1] $prop[2] $prop[3]) $prop[4]
	}
}

Save-Layer "huanghe_muddy_corridor_foreground_v15.png" {
	param($g)
	$topShadow = New-Brush 42 0 0 0
	$bottomShadow = New-Brush 54 0 0 0
	foreach ($room in $rooms) {
		$rr = $room.rect
		$r = World-Rect $rr[0] $rr[1] $rr[2] $rr[3]
		$g.FillRectangle($topShadow, [System.Drawing.RectangleF]::new($r.X - 10, $r.Y - 22, $r.Width + 20, 18))
		$g.FillRectangle($bottomShadow, [System.Drawing.RectangleF]::new($r.X - 6, $r.Bottom + 5, $r.Width + 12, 14))
	}
	$topShadow.Dispose()
	$bottomShadow.Dispose()
}

Save-DepthPier "huanghe_depth_pier_mud_v15.png" "mud"
Save-DepthPier "huanghe_depth_pier_wet_v15.png" "wet"
Save-DepthPier "huanghe_depth_pier_safe_v15.png" "safe"
Save-DepthPier "huanghe_depth_pier_locked_v15.png" "locked"

$previewPath = Join-Path $outDir "huanghe_muddy_corridor_preview_v15.png"
$preview = [System.Drawing.Bitmap]::new($canvasWidth, $canvasHeight, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$pg = [System.Drawing.Graphics]::FromImage($preview)
$pg.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$pg.Clear([System.Drawing.Color]::FromArgb(255, 3, 5, 4))
foreach ($name in @(
	"huanghe_muddy_corridor_floor_v15.png",
	"huanghe_muddy_corridor_walls_v15.png",
	"huanghe_muddy_corridor_props_v15.png",
	"huanghe_muddy_corridor_foreground_v15.png"
)) {
	$layerPath = Join-Path $outDir $name
	$layer = [System.Drawing.Bitmap]::new($layerPath)
	$pg.DrawImage($layer, 0, 0, $canvasWidth, $canvasHeight)
	$layer.Dispose()
}
$preview.Save($previewPath, [System.Drawing.Imaging.ImageFormat]::Png)
$pg.Dispose()
$preview.Dispose()
Write-Host $previewPath

foreach ($asset in @(
	$floorWet, $floorMud, $floorStone, $floorBroken,
	$wallTopTile, $wallVerticalTile, $debrisTile, $plankTile,
	$corridorTile, $mudRoomTile, $wetRoomTile, $safeRoomTile, $lockedRoomTile, $material
)) {
	$asset.Dispose()
}
