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

function Draw-PathSurface([System.Drawing.Graphics]$g, [System.Drawing.RectangleF]$r, [System.Random]$rand) {
	Fill-TextureRect $g $r $corridorTile
	$tint = New-Brush 72 8 26 24
	$g.FillRectangle($tint, $r)
	$tint.Dispose()
}

function Draw-ScaleSafeTiles([System.Drawing.Graphics]$g, [System.Drawing.RectangleF]$r, [System.Random]$rand, [float]$alpha) {
	$tilePen = New-Pen ([int](32 * $alpha)) 126 134 108 1.0
	$crackPen = New-Pen ([int](54 * $alpha)) 15 21 19 1.0
	$mud = New-Brush ([int](36 * $alpha)) 115 89 47
	$water = New-Brush ([int](32 * $alpha)) 45 103 95
	$stoneA = New-Brush ([int](92 * $alpha)) 45 58 50
	$stoneB = New-Brush ([int](82 * $alpha)) 54 48 37
	$stoneC = New-Brush ([int](70 * $alpha)) 35 69 61
	$cell = 44
	$row = 0
	for ($y = $r.Y; $y -lt $r.Bottom; $y += $cell) {
		$offset = if (($row % 2) -eq 0) { 0 } else { -$cell / 2 }
		for ($x = $r.X + $offset; $x -lt $r.Right; $x += $cell) {
			$w = [Math]::Min($cell + $rand.Next(-6, 7), $r.Right - $x)
			$h = [Math]::Min($cell + $rand.Next(-5, 6), $r.Bottom - $y)
			if ($w -le 4 -or $h -le 4) {
				continue
			}
			$tileRect = [System.Drawing.RectangleF]::new($x + 1, $y + 1, $w - 2, $h - 2)
			$brush = $stoneA
			if (($row + [int](($x - $r.X) / $cell)) % 3 -eq 1) { $brush = $stoneB }
			if (($row + [int](($x - $r.X) / $cell)) % 3 -eq 2) { $brush = $stoneC }
			$g.FillRectangle($brush, $tileRect)
			$g.DrawRectangle($tilePen, $tileRect.X, $tileRect.Y, $tileRect.Width, $tileRect.Height)
			if ($rand.NextDouble() -lt 0.16) {
				$cx = $tileRect.X + $rand.Next(8, [Math]::Max(9, [int]$tileRect.Width - 5))
				$cy = $tileRect.Y + $rand.Next(8, [Math]::Max(9, [int]$tileRect.Height - 5))
				$g.DrawLine($crackPen, $cx, $cy, $cx + $rand.Next(-12, 13), $cy + $rand.Next(7, 18))
			}
			if ($rand.NextDouble() -lt 0.08) {
				$g.FillEllipse($mud, $tileRect.X + $rand.Next(2, 15), $tileRect.Y + $rand.Next(2, 15), $rand.Next(8, 22), $rand.Next(4, 12))
			}
		}
		$row += 1
	}
	for ($i = 0; $i -lt [Math]::Max(3, [int](($r.Width * $r.Height) / 45000)); $i++) {
		$g.FillEllipse($water, $r.X + $rand.Next(4, [Math]::Max(5, [int]$r.Width - 16)), $r.Y + $rand.Next(4, [Math]::Max(5, [int]$r.Height - 12)), $rand.Next(18, 54), $rand.Next(5, 18))
	}
	$tilePen.Dispose()
	$crackPen.Dispose()
	$mud.Dispose()
	$water.Dispose()
	$stoneA.Dispose()
	$stoneB.Dispose()
	$stoneC.Dispose()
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

function New-FloorTile([string]$name, [int]$seed, [System.Drawing.Color]$baseColor, [System.Drawing.Color]$altColor, [System.Drawing.Color]$lineColor, [System.Drawing.Color]$mudColor, [System.Drawing.Color]$waterColor, [System.Drawing.Bitmap]$detailTexture) {
	$size = 256
	$tile = [System.Drawing.Bitmap]::new($size, $size, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
	$g = [System.Drawing.Graphics]::FromImage($tile)
	$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
	$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
	$g.Clear($baseColor)
	$rand = [System.Random]::new($seed)
	$linePen = [System.Drawing.Pen]::new($lineColor, 1.0)
	$crackPen = [System.Drawing.Pen]::new([System.Drawing.Color]::FromArgb(76, 9, 14, 13), 1.0)
	$mudBrush = [System.Drawing.SolidBrush]::new($mudColor)
	$waterBrush = [System.Drawing.SolidBrush]::new($waterColor)
	$cellW = 42
	$cellH = 34
	$row = 0
	for ($y = -$cellH; $y -lt $size + $cellH; $y += $cellH) {
		$offset = if (($row % 2) -eq 0) { 0 } else { -$cellW / 2 }
		for ($x = $offset - $cellW; $x -lt $size + $cellW; $x += $cellW) {
			$shade = $rand.Next(-12, 13)
			$c = if ((($row + [int](($x + $cellW) / $cellW)) % 3) -eq 0) { $altColor } else { $baseColor }
			$stone = [System.Drawing.Color]::FromArgb(
				$c.A,
				[Math]::Max(0, [Math]::Min(255, $c.R + $shade)),
				[Math]::Max(0, [Math]::Min(255, $c.G + $shade)),
				[Math]::Max(0, [Math]::Min(255, $c.B + $shade))
			)
			$stoneBrush = [System.Drawing.SolidBrush]::new($stone)
			$rect = [System.Drawing.RectangleF]::new($x + 1, $y + 1, $cellW - 2 + $rand.Next(-4, 5), $cellH - 2 + $rand.Next(-3, 4))
			$g.FillRectangle($stoneBrush, $rect)
			$g.DrawRectangle($linePen, $rect.X, $rect.Y, $rect.Width, $rect.Height)
			if ($rand.NextDouble() -lt 0.18) {
				$cx = $rect.X + $rand.Next(7, [Math]::Max(8, [int]$rect.Width - 5))
				$cy = $rect.Y + $rand.Next(6, [Math]::Max(7, [int]$rect.Height - 5))
				$g.DrawLine($crackPen, $cx, $cy, $cx + $rand.Next(-10, 11), $cy + $rand.Next(5, 14))
			}
			if ($rand.NextDouble() -lt 0.09) {
				$g.FillEllipse($mudBrush, $rect.X + $rand.Next(2, 18), $rect.Y + $rand.Next(2, 14), $rand.Next(7, 20), $rand.Next(3, 10))
			}
			$stoneBrush.Dispose()
		}
		$row += 1
	}
	if ($detailTexture -ne $null) {
		Draw-ImageAlpha $g $detailTexture ([System.Drawing.RectangleF]::new(0, 0, $size, $size)) 0.24
	}
	for ($i = 0; $i -lt 8; $i++) {
		$g.FillEllipse($waterBrush, $rand.Next(0, $size - 26), $rand.Next(0, $size - 12), $rand.Next(16, 48), $rand.Next(4, 14))
	}
	$path = Join-Path $outDir $name
	$tile.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
	$g.Dispose()
	$linePen.Dispose()
	$crackPen.Dispose()
	$mudBrush.Dispose()
	$waterBrush.Dispose()
	Write-Host $path
	return $tile
}

$material = [System.Drawing.Bitmap]::new($materialPath)
$floorWet = New-CropBitmap $material 590 850 240 210
$floorMud = New-CropBitmap $material 285 850 285 210
$floorStone = New-CropBitmap $material 20 850 300 210
$floorBroken = New-CropBitmap $material 20 1080 260 160
$wallStrip = New-CropBitmap $material 813 708 250 120
$wallCarved = New-CropBitmap $material 1110 58 120 320
$debrisTile = New-CropBitmap $material 642 392 280 235
$plankTile = New-CropBitmap $material 1028 754 150 230
$doorTile = New-CropBitmap $material 1030 26 140 140

$corridorTile = New-FloorTile "huanghe_tile_muddy_corridor_v1.png" 9101 (New-Color 255 24 45 39) (New-Color 255 29 55 49) (New-Color 54 96 118 101) (New-Color 42 112 84 43) (New-Color 42 45 112 102) $floorWet
$mudRoomTile = New-FloorTile "huanghe_tile_muddy_room_v1.png" 9102 (New-Color 255 37 45 34) (New-Color 255 50 43 31) (New-Color 55 115 101 72) (New-Color 56 126 91 41) (New-Color 34 40 98 88) $floorMud
$wetRoomTile = New-FloorTile "huanghe_tile_wet_room_v1.png" 9103 (New-Color 255 28 56 51) (New-Color 255 34 68 61) (New-Color 58 93 130 114) (New-Color 36 104 80 40) (New-Color 56 45 132 120) $floorWet
$safeRoomTile = New-FloorTile "huanghe_tile_safe_room_v1.png" 9104 (New-Color 255 30 58 47) (New-Color 255 36 70 56) (New-Color 48 120 134 105) (New-Color 24 96 78 42) (New-Color 24 54 120 105) $floorStone
$lockedRoomTile = New-FloorTile "huanghe_tile_locked_room_v1.png" 9105 (New-Color 255 28 36 55) (New-Color 255 34 43 70) (New-Color 56 116 122 150) (New-Color 30 90 72 42) (New-Color 34 50 112 130) $floorBroken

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

$doorRect = @(500,2050,80,120)
$extractPoint = @(540,3110)
$coreEntry = @(1490,1770)

function Draw-WallFrame([System.Drawing.Graphics]$g, [System.Drawing.RectangleF]$r, [float]$thickness) {
	$shadow = New-Brush 54 0 0 0
	$g.FillRectangle($shadow, [System.Drawing.RectangleF]::new($r.X - 14, $r.Y - 14, $r.Width + 28, $r.Height + 28))
	$shadow.Dispose()

	$top = [System.Drawing.RectangleF]::new($r.X - $thickness, $r.Y - $thickness, $r.Width + $thickness * 2, $thickness)
	$bottom = [System.Drawing.RectangleF]::new($r.X - $thickness, $r.Bottom, $r.Width + $thickness * 2, $thickness)
	$left = [System.Drawing.RectangleF]::new($r.X - $thickness, $r.Y, $thickness, $r.Height)
	$right = [System.Drawing.RectangleF]::new($r.Right, $r.Y, $thickness, $r.Height)
	$baseBrush = New-Brush 156 21 31 28
	$g.FillRectangle($baseBrush, $top)
	$g.FillRectangle($baseBrush, $bottom)
	$g.FillRectangle($baseBrush, $left)
	$g.FillRectangle($baseBrush, $right)
	$baseBrush.Dispose()
	Draw-ImageAlpha $g $wallStrip $top 0.42
	Draw-ImageAlpha $g $wallStrip $bottom 0.38
	Draw-ImageAlpha $g $wallCarved $left 0.34
	Draw-ImageAlpha $g $wallCarved $right 0.34

	$outerPen = New-Pen 125 12 17 15 3.0
	$innerPen = New-Pen 84 147 120 72 1.4
	$highlightPen = New-Pen 52 219 175 88 1.0
	$g.DrawRectangle($outerPen, $r.X - 9, $r.Y - 9, $r.Width + 18, $r.Height + 18)
	$g.DrawRectangle($innerPen, $r.X + 10, $r.Y + 10, $r.Width - 20, $r.Height - 20)
	$g.DrawLine($highlightPen, $r.X + 28, $r.Y + 13, $r.Right - 28, $r.Y + 13)
	$outerPen.Dispose()
	$innerPen.Dispose()
	$highlightPen.Dispose()
}

Save-Layer "huanghe_muddy_corridor_floor_v9.png" {
	param($g)
	$rand = [System.Random]::new(14725)
	foreach ($p in $paths) {
		$r = World-Rect $p[0] $p[1] $p[2] $p[3]
		Draw-PathSurface $g $r $rand
	}
	foreach ($room in $rooms) {
		$rr = $room.rect
		$r = World-Rect $rr[0] $rr[1] $rr[2] $rr[3]
		Fill-TextureRect $g $r $room.texture
		switch ($room.tone) {
			"safe" { $tint = New-Brush 36 24 73 55 }
			"locked" { $tint = New-Brush 50 25 34 68 }
			"gate" { $tint = New-Brush 44 25 45 37 }
			"wet" { $tint = New-Brush 36 18 58 55 }
			default { $tint = New-Brush 46 55 45 30 }
		}
		$g.FillRectangle($tint, $r)
		$tint.Dispose()
	}
	$mudBrush = New-Brush 34 102 83 43
	$waterBrush = New-Brush 36 38 103 94
	for ($i = 0; $i -lt 120; $i++) {
		$x = $rand.Next(80, 1640)
		$y = $rand.Next(70, 1620)
		$w = $rand.Next(10, 60)
		$h = $rand.Next(5, 25)
		$spotBrush = $mudBrush
		if ($i % 4 -eq 0) {
			$spotBrush = $waterBrush
		}
		$g.FillEllipse($spotBrush, $x, $y, $w, $h)
	}
	$mudBrush.Dispose()
	$waterBrush.Dispose()

	$streamPen = New-Pen 38 75 160 145 2.4
	for ($i = 0; $i -lt 8; $i++) {
		$x1 = 620 + $rand.Next(-20, 420)
		$y1 = 140 + $rand.Next(0, 1270)
		$g.DrawLine($streamPen, $x1, $y1, $x1 + $rand.Next(150, 410), $y1 + $rand.Next(-9, 9))
	}
	$streamPen.Dispose()

	$sealBrush = New-Brush 52 57 196 117
	$sealPen = New-Pen 120 89 228 138 2.4
	$cx = $extractPoint[0] - $originX
	$cy = $extractPoint[1] - $originY
	$g.FillEllipse($sealBrush, $cx - 50, $cy - 50, 100, 100)
	$g.DrawEllipse($sealPen, $cx - 50, $cy - 50, 100, 100)
	$sealBrush.Dispose()
	$sealPen.Dispose()

	$corePen = New-Pen 85 90 206 207 3.0
	$g.DrawLine($corePen, $coreEntry[0] - $originX - 70, $coreEntry[1] - $originY, $coreEntry[0] - $originX + 70, $coreEntry[1] - $originY)
	$corePen.Dispose()
}

Save-Layer "huanghe_muddy_corridor_walls_v9.png" {
	param($g)
	$pathPen = New-Pen 42 64 88 72 5.0
	$pathGold = New-Pen 34 140 111 64 1.2
	foreach ($p in $paths) {
		$r = World-Rect $p[0] $p[1] $p[2] $p[3]
		$g.DrawRectangle($pathPen, $r.X, $r.Y, $r.Width, $r.Height)
		$g.DrawLine($pathGold, $r.X + 10, $r.Y + 5, $r.Right - 10, $r.Y + 5)
	}
	$pathPen.Dispose()
	$pathGold.Dispose()

	foreach ($room in $rooms) {
		$rr = $room.rect
		$r = World-Rect $rr[0] $rr[1] $rr[2] $rr[3]
		Draw-WallFrame $g $r 18
	}

}

Save-Layer "huanghe_muddy_corridor_props_v9.png" {
	param($g)
	$rand = [System.Random]::new(31415)
	$crackPen = New-Pen 70 16 24 22 1.5
	for ($i = 0; $i -lt 42; $i++) {
		$x = $rand.Next(170, 1580)
		$y = $rand.Next(120, 1560)
		$g.DrawLine($crackPen, $x, $y, $x + $rand.Next(-22, 40), $y + $rand.Next(12, 45))
	}
	$crackPen.Dispose()

	foreach ($prop in @(
		@(620,1730,132,58,0.34,$plankTile),
		@(720,2040,126,54,0.28,$plankTile),
		@(610,2442,118,52,0.28,$plankTile),
		@(1418,1782,150,62,0.32,$plankTile),
		@(610,1968,150,110,0.24,$debrisTile),
		@(208,2046,130,95,0.24,$debrisTile),
		@(1450,1900,130,90,0.22,$debrisTile)
	)) {
		$r = World-Rect $prop[0] $prop[1] $prop[2] $prop[3]
		Draw-ImageAlpha $g $prop[5] $r $prop[4]
	}

	$door = World-Rect $doorRect[0] $doorRect[1] $doorRect[2] $doorRect[3]
	$chainPen = New-Pen 128 181 151 82 2.2
	$g.DrawLine($chainPen, $door.X + 12, $door.Y + 16, $door.Right - 12, $door.Bottom - 16)
	$g.DrawLine($chainPen, $door.Right - 12, $door.Y + 16, $door.X + 12, $door.Bottom - 16)
	$chainPen.Dispose()

	$ropePen = New-Pen 135 189 162 88 3.0
	$cx = $extractPoint[0] - $originX
	$cy = $extractPoint[1] - $originY
	$g.DrawEllipse($ropePen, $cx - 35, $cy - 35, 70, 70)
	$g.DrawLine($ropePen, $cx - 22, $cy + 18, $cx + 30, $cy - 28)
	$ropePen.Dispose()
}

Save-Layer "huanghe_muddy_corridor_foreground_v9.png" {
	param($g)
	$shadow = New-Brush 38 0 0 0
	$topShadow = New-Brush 46 0 0 0
	foreach ($room in $rooms) {
		$rr = $room.rect
		$r = World-Rect $rr[0] $rr[1] $rr[2] $rr[3]
		$g.FillRectangle($topShadow, [System.Drawing.RectangleF]::new($r.X - 12, $r.Y - 18, $r.Width + 24, 26))
		$g.FillRectangle($shadow, [System.Drawing.RectangleF]::new($r.X - 8, $r.Bottom - 8, $r.Width + 16, 18))
	}
	foreach ($p in $paths) {
		$r = World-Rect $p[0] $p[1] $p[2] $p[3]
		$g.FillRectangle($shadow, [System.Drawing.RectangleF]::new($r.X, $r.Y, $r.Width, 5))
	}
	$shadow.Dispose()
	$topShadow.Dispose()
}

$previewPath = Join-Path $outDir "huanghe_muddy_corridor_preview_v9.png"
$preview = [System.Drawing.Bitmap]::new($canvasWidth, $canvasHeight, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$pg = [System.Drawing.Graphics]::FromImage($preview)
$pg.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$pg.Clear([System.Drawing.Color]::FromArgb(255, 5, 7, 6))
foreach ($name in @(
	"huanghe_muddy_corridor_floor_v9.png",
	"huanghe_muddy_corridor_walls_v9.png",
	"huanghe_muddy_corridor_props_v9.png",
	"huanghe_muddy_corridor_foreground_v9.png"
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

$doorAssetPath = Join-Path $outDir "huanghe_password_door_v1.png"
$doorAsset = [System.Drawing.Bitmap]::new(96, 144, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$dg = [System.Drawing.Graphics]::FromImage($doorAsset)
$dg.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$dg.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$dg.Clear([System.Drawing.Color]::Transparent)
$doorDest = [System.Drawing.RectangleF]::new(8, 8, 80, 128)
Draw-ImageAlpha $dg $doorTile $doorDest 0.36
$doorBase = New-Brush 188 94 72 37
$doorShade = New-Brush 110 22 20 16
$doorEdge = New-Pen 230 178 132 56 3.0
$doorInner = New-Pen 118 218 171 78 1.4
$doorRune = New-Pen 116 206 158 72 1.8
$dg.FillRectangle($doorShade, 3, 3, 90, 138)
$dg.FillRectangle($doorBase, 9, 9, 78, 126)
$dg.DrawRectangle($doorEdge, 8, 8, 80, 128)
$dg.DrawRectangle($doorInner, 17, 19, 62, 104)
$dg.DrawLine($doorRune, 22, 47, 74, 47)
$dg.DrawLine($doorRune, 22, 72, 74, 72)
$dg.DrawLine($doorRune, 22, 97, 74, 97)
$dg.DrawLine($doorRune, 30, 31, 66, 116)
$dg.DrawLine($doorRune, 66, 31, 30, 116)
$doorAsset.Save($doorAssetPath, [System.Drawing.Imaging.ImageFormat]::Png)
$dg.Dispose()
$doorAsset.Dispose()
$doorBase.Dispose()
$doorShade.Dispose()
$doorEdge.Dispose()
$doorInner.Dispose()
$doorRune.Dispose()
Write-Host $doorAssetPath

foreach ($asset in @($floorWet, $floorMud, $floorStone, $floorBroken, $wallStrip, $wallCarved, $debrisTile, $plankTile, $doorTile, $corridorTile, $mudRoomTile, $wetRoomTile, $safeRoomTile, $lockedRoomTile, $material)) {
	$asset.Dispose()
}
