Add-Type -AssemblyName System.Drawing

$ErrorActionPreference = "Stop"

$originX = 40.0
$originY = 1600.0
$canvasWidth = 2200
$canvasHeight = 1760
$outDir = Join-Path (Get-Location) "assets\maps\huanghe_modular"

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

$rooms = @(
	@{ id="safe"; rect=@(520,3000,360,220); tone="safe" },
	@{ id="canal"; rect=@(580,2660,360,220); tone="mud" },
	@{ id="side"; rect=@(580,2320,360,220); tone="wet" },
	@{ id="silt"; rect=@(580,1980,420,260); tone="mud" },
	@{ id="gate"; rect=@(580,1640,420,260); tone="gate" },
	@{ id="locked"; rect=@(160,2000,340,220); tone="locked" }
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

Save-Layer "huanghe_muddy_corridor_floor_v4.png" {
	param($g)
	$rand = [System.Random]::new(7331)
	$pathBrush = New-Brush 150 28 52 45
	$pathEdge = New-Pen 62 99 84 49 1.0
	foreach ($p in $paths) {
		$r = World-Rect $p[0] $p[1] $p[2] $p[3]
		$g.FillRectangle($pathBrush, $r)
		$g.DrawRectangle($pathEdge, $r.X, $r.Y, $r.Width, $r.Height)
	}
	foreach ($room in $rooms) {
		$rr = $room.rect
		$r = World-Rect $rr[0] $rr[1] $rr[2] $rr[3]
		switch ($room.tone) {
			"safe" { $brush = New-Brush 220 33 66 55 }
			"locked" { $brush = New-Brush 168 32 40 72 }
			"gate" { $brush = New-Brush 168 41 57 47 }
			"wet" { $brush = New-Brush 172 29 62 58 }
			default { $brush = New-Brush 168 33 55 48 }
		}
		$g.FillRectangle($brush, $r)
		$gridPen = New-Pen 20 117 135 105 1.0
		for ($x = $r.X + 96; $x -lt $r.Right - 8; $x += 96) {
			$g.DrawLine($gridPen, $x, $r.Y + 10, $x, $r.Bottom - 10)
		}
		for ($y = $r.Y + 96; $y -lt $r.Bottom - 8; $y += 96) {
			$g.DrawLine($gridPen, $r.X + 10, $y, $r.Right - 10, $y)
		}
	}
	$mudBrush = New-Brush 30 151 128 73
	$waterBrush = New-Brush 46 55 126 116
	for ($i = 0; $i -lt 150; $i++) {
		$x = $rand.Next(120, 1540)
		$y = $rand.Next(70, 1580)
		$w = $rand.Next(8, 38)
		$h = $rand.Next(4, 18)
		$spotBrush = $mudBrush
		if ($i % 3 -eq 0) {
			$spotBrush = $waterBrush
		}
		$g.FillEllipse($spotBrush, $x, $y, $w, $h)
	}
	$streamPen = New-Pen 48 75 157 145 3.0
	for ($i = 0; $i -lt 12; $i++) {
		$x1 = 610 + $rand.Next(-30, 420)
		$y1 = 120 + $rand.Next(0, 1260)
		$g.DrawLine($streamPen, $x1, $y1, $x1 + $rand.Next(110, 360), $y1 + $rand.Next(-12, 12))
	}
	$sealBrush = New-Brush 42 79 202 122
	$sealPen = New-Pen 116 98 238 143 3.0
	$cx = $extractPoint[0] - $originX
	$cy = $extractPoint[1] - $originY
	$g.FillEllipse($sealBrush, $cx - 54, $cy - 54, 108, 108)
	$g.DrawEllipse($sealPen, $cx - 54, $cy - 54, 108, 108)
	$corePen = New-Pen 78 86 204 210 3.0
	$g.DrawLine($corePen, $coreEntry[0] - $originX - 70, $coreEntry[1] - $originY, $coreEntry[0] - $originX + 70, $coreEntry[1] - $originY)
}

Save-Layer "huanghe_muddy_corridor_walls_v4.png" {
	param($g)
	$outerPen = New-Pen 150 24 29 24 12.0
	$innerPen = New-Pen 150 135 116 69 3.0
	$pathPen = New-Pen 104 54 67 53 6.0
	foreach ($p in $paths) {
		$r = World-Rect $p[0] $p[1] $p[2] $p[3]
		$g.DrawRectangle($pathPen, $r.X, $r.Y, $r.Width, $r.Height)
	}
	foreach ($room in $rooms) {
		$rr = $room.rect
		$r = World-Rect $rr[0] $rr[1] $rr[2] $rr[3]
		$g.DrawRectangle($outerPen, $r.X, $r.Y, $r.Width, $r.Height)
		$g.DrawRectangle($innerPen, $r.X + 6, $r.Y + 6, $r.Width - 12, $r.Height - 12)
	}
	$door = World-Rect $doorRect[0] $doorRect[1] $doorRect[2] $doorRect[3]
	$doorBrush = New-Brush 235 162 119 38
	$doorPen = New-Pen 255 230 180 69 4.0
	$g.FillRectangle($doorBrush, $door)
	$g.DrawRectangle($doorPen, $door.X, $door.Y, $door.Width, $door.Height)
	for ($i = 1; $i -le 3; $i++) {
		$y = $door.Y + $i * $door.Height / 4
		$g.DrawLine($doorPen, $door.X + 10, $y, $door.Right - 10, $y)
	}
}

Save-Layer "huanghe_muddy_corridor_props_v4.png" {
	param($g)
	$rand = [System.Random]::new(9204)
	$crackPen = New-Pen 58 23 31 27 1.4
	$plankBrush = New-Brush 98 91 68 41
	for ($i = 0; $i -lt 54; $i++) {
		$x = $rand.Next(180, 1600)
		$y = $rand.Next(100, 1560)
		$g.DrawLine($crackPen, $x, $y, $x + $rand.Next(-28, 44), $y + $rand.Next(10, 46))
	}
	foreach ($plank in @(
		@(650,1745,130,12),
		@(760,2042,112,10),
		@(612,2448,120,10),
		@(1428,1790,145,12)
	)) {
		$r = World-Rect $plank[0] $plank[1] $plank[2] $plank[3]
		$g.FillRectangle($plankBrush, $r)
	}
	$chainPen = New-Pen 128 164 144 82 2.0
	$door = World-Rect $doorRect[0] $doorRect[1] $doorRect[2] $doorRect[3]
	$g.DrawLine($chainPen, $door.X + 12, $door.Y + 12, $door.Right - 12, $door.Bottom - 12)
	$g.DrawLine($chainPen, $door.Right - 12, $door.Y + 12, $door.X + 12, $door.Bottom - 12)
	$ropePen = New-Pen 120 176 150 82 3.0
	$cx = $extractPoint[0] - $originX
	$cy = $extractPoint[1] - $originY
	$g.DrawEllipse($ropePen, $cx - 38, $cy - 38, 76, 76)
	$g.DrawLine($ropePen, $cx - 24, $cy + 20, $cx + 32, $cy - 30)
}

Save-Layer "huanghe_muddy_corridor_foreground_v4.png" {
	param($g)
	$shadow = New-Brush 28 0 0 0
	$topShadow = New-Brush 38 0 0 0
	foreach ($room in $rooms) {
		$rr = $room.rect
		$r = World-Rect $rr[0] $rr[1] $rr[2] $rr[3]
		$g.FillRectangle($topShadow, [System.Drawing.RectangleF]::new($r.X, $r.Y, $r.Width, 12))
		$g.FillRectangle($shadow, [System.Drawing.RectangleF]::new($r.X, $r.Bottom - 10, $r.Width, 10))
	}
	foreach ($p in $paths) {
		$r = World-Rect $p[0] $p[1] $p[2] $p[3]
		$g.FillRectangle($shadow, [System.Drawing.RectangleF]::new($r.X, $r.Y, $r.Width, 4))
	}
}
