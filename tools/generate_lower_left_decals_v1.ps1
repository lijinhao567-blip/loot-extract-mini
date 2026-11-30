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
	return [System.Drawing.Pen]::new((New-Color $a $r $g $b), $width)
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

function Draw-RotatedEllipse([System.Drawing.Graphics]$g, [float]$cx, [float]$cy, [float]$w, [float]$h, [float]$angle, [System.Drawing.Brush]$brush) {
	$state = $g.Save()
	$g.TranslateTransform($cx, $cy)
	$g.RotateTransform($angle)
	$g.FillEllipse($brush, -$w * 0.5, -$h * 0.5, $w, $h)
	$g.Restore($state)
}

function Draw-Footprints([System.Drawing.Graphics]$g, [float]$x, [float]$y, [float]$dx, [float]$dy, [int]$count, [float]$angle) {
	$mud = New-Brush 58 72 54 30
	for ($i = 0; $i -lt $count; $i++) {
		$px = $x + $dx * $i
		$py = $y + $dy * $i
		$side = if (($i % 2) -eq 0) { -8 } else { 8 }
		Draw-RotatedEllipse $g ($px + $side) $py 9 17 $angle $mud
	}
	$mud.Dispose()
}

function Draw-Puddle([System.Drawing.Graphics]$g, [float]$x, [float]$y, [float]$w, [float]$h) {
	$water = New-Brush 26 38 104 96
	$shine = New-Pen 24 84 154 142 1.4
	$g.FillEllipse($water, $x, $y, $w, $h)
	$g.DrawLine($shine, $x + $w * 0.18, $y + $h * 0.42, $x + $w * 0.82, $y + $h * 0.34)
	$water.Dispose()
	$shine.Dispose()
}

function Draw-Shards([System.Drawing.Graphics]$g, [float]$x, [float]$y, [int]$count, [System.Random]$rand) {
	$bronze = New-Brush 48 126 97 45
	$pottery = New-Brush 54 112 62 39
	$stone = New-Brush 48 94 92 70
	$edge = New-Pen 42 28 24 18 1.0
	for ($i = 0; $i -lt $count; $i++) {
		$cx = $x + $rand.Next(-42, 43)
		$cy = $y + $rand.Next(-26, 27)
		$brush = $stone
		if ($i % 3 -eq 0) { $brush = $bronze }
		if ($i % 3 -eq 1) { $brush = $pottery }
		$points = [System.Drawing.PointF[]]@(
			[System.Drawing.PointF]::new($cx, $cy - $rand.Next(4, 11)),
			[System.Drawing.PointF]::new($cx + $rand.Next(8, 19), $cy + $rand.Next(-2, 9)),
			[System.Drawing.PointF]::new($cx - $rand.Next(5, 16), $cy + $rand.Next(4, 14))
		)
		$g.FillPolygon($brush, $points)
		$g.DrawPolygon($edge, $points)
	}
	$bronze.Dispose()
	$pottery.Dispose()
	$stone.Dispose()
	$edge.Dispose()
}

function Draw-WallStain([System.Drawing.Graphics]$g, [float]$x, [float]$y, [float]$w, [float]$h, [float]$angle) {
	$stain = New-Brush 46 8 21 18
	$mineral = New-Pen 36 83 151 133 2.0
	Draw-RotatedEllipse $g ($x + $w * 0.5) ($y + $h * 0.5) $w $h $angle $stain
	$g.DrawLine($mineral, $x + $w * 0.18, $y + $h * 0.35, $x + $w * 0.84, $y + $h * 0.42)
	$stain.Dispose()
	$mineral.Dispose()
}

function Draw-SealMarks([System.Drawing.Graphics]$g, [float]$x, [float]$y) {
	$gold = New-Pen 56 206 165 74 1.5
	$dark = New-Pen 50 38 28 14 2.2
	for ($i = 0; $i -lt 3; $i++) {
		$yy = $y + $i * 30
		$g.DrawLine($dark, $x - 34, $yy + 2, $x + 34, $yy + 2)
		$g.DrawLine($gold, $x - 30, $yy, $x + 30, $yy)
	}
	$g.DrawEllipse($gold, $x - 24, $y - 12, 48, 76)
	$gold.Dispose()
	$dark.Dispose()
}

$material = [System.Drawing.Bitmap]::new($materialPath)
$debrisTile = New-CropBitmap $material 642 392 280 235
$plankTile = New-CropBitmap $material 1028 754 150 230

$decalsPath = Join-Path $outDir "huanghe_muddy_corridor_decals_v1.png"
$bitmap = [System.Drawing.Bitmap]::new($canvasWidth, $canvasHeight, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($bitmap)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$rand = [System.Random]::new(20260518)

# Safe room and extraction: disturbed dust, rope scuffs, recent footprints.
Draw-Footprints $g 528 1496 18 -40 7 -20
Draw-Puddle $g 470 1472 86 28
Draw-WallStain $g 640 1428 160 30 2

# Muddy main corridor: repeated travel traces and water streaks.
Draw-Footprints $g 705 1335 8 -54 6 4
Draw-Footprints $g 832 1100 58 -8 9 86
Draw-Puddle $g 725 1110 120 26
Draw-Puddle $g 1025 1090 96 22
Draw-WallStain $g 760 1172 180 34 -5
Draw-Shards $g 968 1152 8 $rand

# Silt storage room: broken boards and pottery fragments around likely loot.
Draw-ImageAlpha $g $plankTile (World-Rect 645 2030 150 65) 0.34
Draw-ImageAlpha $g $debrisTile (World-Rect 806 2040 135 95) 0.28
Draw-Shards $g 702 470 10 $rand
Draw-Shards $g 888 530 9 $rand
Draw-Puddle $g 910 548 105 22

# Password-room entrance: non-interactive seal residue around the independent door sprite.
Draw-SealMarks $g 502 494
Draw-WallStain $g 474 438 74 172 88
Draw-Shards $g 506 566 7 $rand

# Locked side room: colder dust, fallen jar fragments, old wall seepage.
Draw-ImageAlpha $g $debrisTile (World-Rect 236 2048 150 96) 0.30
Draw-Puddle $g 180 482 110 30
Draw-WallStain $g 292 392 120 42 -3
Draw-Shards $g 330 530 10 $rand

# Wet side room and canal rooms: water and damp corners.
Draw-WallStain $g 590 820 190 38 2
Draw-Puddle $g 616 836 120 25
Draw-Shards $g 860 878 8 $rand
Draw-Puddle $g 642 1214 104 25
Draw-WallStain $g 666 1252 180 28 0

# Long corridors: keep sparse so readability stays clean.
foreach ($spot in @(
	@(900,500,96,18), @(1180,506,70,14), @(1470,500,92,18), @(1770,500,72,16),
	@(1020,164,64,14), @(1340,166,82,17), @(1680,164,68,14)
)) {
	Draw-Puddle $g $spot[0] $spot[1] $spot[2] $spot[3]
}
Draw-Footprints $g 870 497 58 0 8 84
Draw-Footprints $g 1450 164 64 0 7 86

$bitmap.Save($decalsPath, [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose()
$bitmap.Dispose()
Write-Host $decalsPath

$previewPath = Join-Path $outDir "huanghe_muddy_corridor_preview_v10_details_v1.png"
$preview = [System.Drawing.Bitmap]::new($canvasWidth, $canvasHeight, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$pg = [System.Drawing.Graphics]::FromImage($preview)
$pg.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$pg.Clear([System.Drawing.Color]::FromArgb(255, 5, 7, 6))
foreach ($name in @(
	"huanghe_muddy_corridor_floor_v10.png",
	"huanghe_muddy_corridor_walls_v10.png",
	"huanghe_muddy_corridor_decals_v1.png",
	"huanghe_muddy_corridor_props_v10.png",
	"huanghe_muddy_corridor_foreground_v10.png"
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

$debrisTile.Dispose()
$plankTile.Dispose()
$material.Dispose()
