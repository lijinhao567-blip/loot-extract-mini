Add-Type -AssemblyName System.Drawing

$ErrorActionPreference = "Stop"

$originX = 40.0
$originY = 1600.0
$canvasWidth = 2200
$canvasHeight = 1760
$outDir = Join-Path (Get-Location) "assets\maps\huanghe_modular"
$kitDir = Join-Path (Get-Location) "assets\maps\huanghe_roomkit"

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

function Load-Kit([string]$name) {
	$path = Join-Path $kitDir $name
	if (-not (Test-Path -LiteralPath $path)) {
		throw "Missing roomkit asset: $path"
	}
	return [System.Drawing.Bitmap]::new($path)
}

function New-ScaledBitmap([System.Drawing.Bitmap]$source, [int]$width, [int]$height) {
	$bitmap = [System.Drawing.Bitmap]::new($width, $height, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
	$g = [System.Drawing.Graphics]::FromImage($bitmap)
	$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
	$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
	$g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
	$g.DrawImage($source, 0, 0, $width, $height)
	$g.Dispose()
	return $bitmap
}

function New-TonedBitmap([System.Drawing.Bitmap]$source, [int]$width, [int]$height, [int]$tintR, [int]$tintG, [int]$tintB, [float]$tintAlpha, [int]$maxChannel) {
	$bitmap = New-ScaledBitmap $source $width $height
	for ($y = 0; $y -lt $bitmap.Height; $y++) {
		for ($x = 0; $x -lt $bitmap.Width; $x++) {
			$pixel = $bitmap.GetPixel($x, $y)
			if ($pixel.A -eq 0) {
				continue
			}
			$r = [float]$pixel.R
			$g = [float]$pixel.G
			$b = [float]$pixel.B
			$bright = [Math]::Max($r, [Math]::Max($g, $b))
			if ($bright -gt $maxChannel) {
				$scale = [float]$maxChannel / $bright
				$r *= $scale
				$g *= $scale
				$b *= $scale
			}
			$r = $r * (1.0 - $tintAlpha) + $tintR * $tintAlpha
			$g = $g * (1.0 - $tintAlpha) + $tintG * $tintAlpha
			$b = $b * (1.0 - $tintAlpha) + $tintB * $tintAlpha
			$bitmap.SetPixel($x, $y, [System.Drawing.Color]::FromArgb($pixel.A, [int][Math]::Min(255, [Math]::Max(0, $r)), [int][Math]::Min(255, [Math]::Max(0, $g)), [int][Math]::Min(255, [Math]::Max(0, $b))))
		}
	}
	return $bitmap
}

function World-Rect([float]$x, [float]$y, [float]$w, [float]$h) {
	return [System.Drawing.RectangleF]::new($x - $originX, $y - $originY, $w, $h)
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

function Fill-TextureRectAlpha([System.Drawing.Graphics]$g, [System.Drawing.RectangleF]$rect, [System.Drawing.Bitmap]$texture, [float]$alpha) {
	$tile = [System.Drawing.Bitmap]::new([int]$rect.Width, [int]$rect.Height, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
	$tg = [System.Drawing.Graphics]::FromImage($tile)
	$tg.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
	Fill-TextureRect $tg ([System.Drawing.RectangleF]::new(0, 0, $rect.Width, $rect.Height)) $texture
	$tg.Dispose()
	Draw-ImageAlpha $g $tile $rect $alpha
	$tile.Dispose()
}

function Fill-EdgeShade([System.Drawing.Graphics]$g, [System.Drawing.RectangleF]$rect, [int]$alpha) {
	$shade = New-Brush $alpha 0 0 0
	$g.FillRectangle($shade, [System.Drawing.RectangleF]::new($rect.X, $rect.Y, $rect.Width, 10))
	$g.FillRectangle($shade, [System.Drawing.RectangleF]::new($rect.X, $rect.Bottom - 10, $rect.Width, 10))
	$g.FillRectangle($shade, [System.Drawing.RectangleF]::new($rect.X, $rect.Y, 4, $rect.Height))
	$g.FillRectangle($shade, [System.Drawing.RectangleF]::new($rect.Right - 4, $rect.Y, 4, $rect.Height))
	$shade.Dispose()
}

function Draw-Floor([System.Drawing.Graphics]$g, [System.Drawing.RectangleF]$rect, [System.Drawing.Bitmap]$texture, [string]$tone) {
	Fill-TextureRect $g $rect $texture
	switch ($tone) {
		"safe" { $tint = New-Brush 30 8 48 36 }
		"locked" { $tint = New-Brush 38 10 12 30 }
		"wet" { $tint = New-Brush 38 5 37 35 }
		"gate" { $tint = New-Brush 36 13 25 20 }
		default { $tint = New-Brush 34 22 18 12 }
	}
	$g.FillRectangle($tint, $rect)
	$tint.Dispose()
	Fill-EdgeShade $g $rect 14
}

function Draw-RoomWalls([System.Drawing.Graphics]$g, [System.Drawing.RectangleF]$rect, [string]$tone) {
	$horizontalWall = 18
	$sideWall = 18
	$top = [System.Drawing.RectangleF]::new($rect.X - $sideWall, $rect.Y - $horizontalWall, $rect.Width + $sideWall * 2, $horizontalWall)
	$bottom = [System.Drawing.RectangleF]::new($rect.X - $sideWall, $rect.Bottom, $rect.Width + $sideWall * 2, $horizontalWall)
	$left = [System.Drawing.RectangleF]::new($rect.X - $sideWall, $rect.Y, $sideWall, $rect.Height)
	$right = [System.Drawing.RectangleF]::new($rect.Right, $rect.Y, $sideWall, $rect.Height)
	foreach ($piece in @($top, $bottom)) {
		Fill-TextureRectAlpha $g $piece $script:wallTop 0.74
	}
	foreach ($piece in @($left, $right)) {
		Fill-TextureRectAlpha $g $piece $script:wallSide 0.56
	}
	switch ($tone) {
		"locked" {
			$toneBrush = New-Brush 30 9 10 28
			$sideToneBrush = New-Brush 34 9 10 28
			$rim = New-Pen 64 99 91 128 1.0
		}
		"wet" {
			$toneBrush = New-Brush 30 5 34 32
			$sideToneBrush = New-Brush 32 5 34 32
			$rim = New-Pen 60 62 99 90 1.0
		}
		"safe" {
			$toneBrush = New-Brush 26 5 38 28
			$sideToneBrush = New-Brush 30 5 38 28
			$rim = New-Pen 58 68 101 75 1.0
		}
		default {
			$toneBrush = New-Brush 28 15 14 11
			$sideToneBrush = New-Brush 32 15 14 11
			$rim = New-Pen 56 112 82 44 1.0
		}
	}
	foreach ($piece in @($top, $bottom)) {
		$g.FillRectangle($toneBrush, $piece)
	}
	foreach ($piece in @($left, $right)) {
		$g.FillRectangle($sideToneBrush, $piece)
	}
	$toneBrush.Dispose()
	$sideToneBrush.Dispose()
	$dark = New-Pen 76 0 2 2 1.4
	$inner = New-Pen 36 172 139 80 1.0
	$sideEdge = New-Pen 70 0 2 2 1.2
	$g.DrawRectangle($dark, $rect.X - $sideWall, $rect.Y - $horizontalWall, $rect.Width + $sideWall * 2, $rect.Height + $horizontalWall * 2)
	$g.DrawRectangle($rim, $rect.X - 4, $rect.Y - 4, $rect.Width + 8, $rect.Height + 8)
	$g.DrawRectangle($inner, $rect.X + 18, $rect.Y + 16, $rect.Width - 36, $rect.Height - 32)
	$g.DrawLine($sideEdge, $rect.X - 1, $rect.Y + 10, $rect.X - 1, $rect.Bottom - 10)
	$g.DrawLine($sideEdge, $rect.Right + 1, $rect.Y + 10, $rect.Right + 1, $rect.Bottom - 10)
	$sideShadow = New-Brush 34 0 0 0
	$g.FillRectangle($sideShadow, [System.Drawing.RectangleF]::new($rect.X - $sideWall, $rect.Y + 8, 5, $rect.Height - 16))
	$g.FillRectangle($sideShadow, [System.Drawing.RectangleF]::new($rect.Right + $sideWall - 5, $rect.Y + 8, 5, $rect.Height - 16))
	$dark.Dispose()
	$inner.Dispose()
	$sideEdge.Dispose()
	$rim.Dispose()
	$sideShadow.Dispose()
}

function Draw-SouthFace([System.Drawing.Graphics]$g, [System.Drawing.RectangleF]$rect, [string]$tone) {
	$wall = 10
	$face = [System.Drawing.RectangleF]::new($rect.X - $wall, $rect.Bottom + 1, $rect.Width + $wall * 2, 24)
	Draw-ImageAlpha $g $script:wallFace $face 0.56
	switch ($tone) {
		"locked" { $tint = New-Brush 34 7 8 24 }
		"wet" { $tint = New-Brush 30 4 25 24 }
		"safe" { $tint = New-Brush 28 5 28 22 }
		default { $tint = New-Brush 30 12 10 8 }
	}
	$g.FillRectangle($tint, $face)
	$tint.Dispose()
	$shadow = New-Brush 34 0 0 0
	$g.FillRectangle($shadow, [System.Drawing.RectangleF]::new($face.X + 8, $face.Bottom - 5, $face.Width - 16, 5))
	$shadow.Dispose()
}

function Draw-Corridor([System.Drawing.Graphics]$g, [System.Drawing.RectangleF]$rect) {
	$segmentLength = 320
	$variants = $script:corridorVariants
	if ($rect.Width -ge $rect.Height) {
		$x = $rect.X
		$segmentIndex = 0
		while ($x -lt $rect.Right - 0.5) {
			$w = [Math]::Min($segmentLength, $rect.Right - $x)
			$segment = [System.Drawing.RectangleF]::new($x, $rect.Y, $w, $rect.Height)
			Fill-TextureRect $g $segment $variants[$segmentIndex % $variants.Count]
			$segmentIndex += 1
			$x += $w
		}
	} else {
		$y = $rect.Y
		$segmentIndex = 0
		while ($y -lt $rect.Bottom - 0.5) {
			$h = [Math]::Min($segmentLength, $rect.Bottom - $y)
			$segment = [System.Drawing.RectangleF]::new($rect.X, $y, $rect.Width, $h)
			Fill-TextureRect $g $segment $variants[$segmentIndex % $variants.Count]
			$segmentIndex += 1
			$y += $h
		}
	}
	$tint = New-Brush 92 3 22 20
	$g.FillRectangle($tint, $rect)
	$tint.Dispose()
	$edge = New-Pen 38 34 59 52 2.2
	$dark = New-Pen 66 0 3 3 2.0
	$g.DrawRectangle($edge, $rect.X, $rect.Y, $rect.Width, $rect.Height)
	$g.DrawRectangle($dark, $rect.X - 1, $rect.Y - 1, $rect.Width + 2, $rect.Height + 2)
	$edge.Dispose()
	$dark.Dispose()
}

function Draw-CorridorWalls([System.Drawing.Graphics]$g, [System.Drawing.RectangleF]$rect) {
	$cap = 18.0
	$side = 18.0
	$isHorizontal = $rect.Width -gt ($rect.Height * 1.15)
	$isVertical = $rect.Height -gt ($rect.Width * 1.15)
	$topTint = New-Brush 58 8 13 12
	$sideTint = New-Brush 44 5 17 15
	$darkPen = New-Pen 92 0 2 2 1.5
	$rimPen = New-Pen 54 112 92 55 1.0
	$innerShadow = New-Brush 34 0 0 0

	if ($isHorizontal) {
		$top = [System.Drawing.RectangleF]::new($rect.X, $rect.Y - $cap, $rect.Width, $cap)
		$bottom = [System.Drawing.RectangleF]::new($rect.X, $rect.Bottom, $rect.Width, $cap)
		Fill-TextureRectAlpha $g $top $script:wallTop 0.68
		Fill-TextureRectAlpha $g $bottom $script:wallTop 0.62
		$g.FillRectangle($topTint, $top)
		$g.FillRectangle($topTint, $bottom)
		$g.FillRectangle($innerShadow, [System.Drawing.RectangleF]::new($rect.X, $rect.Y - 1, $rect.Width, 7))
		$g.FillRectangle($innerShadow, [System.Drawing.RectangleF]::new($rect.X, $rect.Bottom - 6, $rect.Width, 7))
		$g.DrawLine($darkPen, $rect.X, $top.Y, $rect.Right, $top.Y)
		$g.DrawLine($darkPen, $rect.X, $bottom.Bottom, $rect.Right, $bottom.Bottom)
		$g.DrawLine($rimPen, $rect.X + 8, $rect.Y + 2, $rect.Right - 8, $rect.Y + 2)
		$g.DrawLine($rimPen, $rect.X + 8, $rect.Bottom - 2, $rect.Right - 8, $rect.Bottom - 2)
	} elseif ($isVertical) {
		$left = [System.Drawing.RectangleF]::new($rect.X - $side, $rect.Y, $side, $rect.Height)
		$right = [System.Drawing.RectangleF]::new($rect.Right, $rect.Y, $side, $rect.Height)
		Fill-TextureRectAlpha $g $left $script:wallSide 0.58
		Fill-TextureRectAlpha $g $right $script:wallSide 0.58
		$g.FillRectangle($sideTint, $left)
		$g.FillRectangle($sideTint, $right)
		$g.FillRectangle($innerShadow, [System.Drawing.RectangleF]::new($rect.X - 1, $rect.Y, 7, $rect.Height))
		$g.FillRectangle($innerShadow, [System.Drawing.RectangleF]::new($rect.Right - 6, $rect.Y, 7, $rect.Height))
		$g.DrawLine($darkPen, $left.X, $rect.Y, $left.X, $rect.Bottom)
		$g.DrawLine($darkPen, $right.Right, $rect.Y, $right.Right, $rect.Bottom)
		$g.DrawLine($rimPen, $rect.X + 2, $rect.Y + 8, $rect.X + 2, $rect.Bottom - 8)
		$g.DrawLine($rimPen, $rect.Right - 2, $rect.Y + 8, $rect.Right - 2, $rect.Bottom - 8)
	} else {
		$top = [System.Drawing.RectangleF]::new($rect.X, $rect.Y - 8, $rect.Width, 8)
		$bottom = [System.Drawing.RectangleF]::new($rect.X, $rect.Bottom, $rect.Width, 8)
		$left = [System.Drawing.RectangleF]::new($rect.X - 6, $rect.Y, 6, $rect.Height)
		$right = [System.Drawing.RectangleF]::new($rect.Right, $rect.Y, 6, $rect.Height)
		Fill-TextureRectAlpha $g $top $script:wallTop 0.50
		Fill-TextureRectAlpha $g $bottom $script:wallTop 0.46
		Fill-TextureRectAlpha $g $left $script:wallSide 0.38
		Fill-TextureRectAlpha $g $right $script:wallSide 0.38
		$g.FillRectangle($topTint, $top)
		$g.FillRectangle($topTint, $bottom)
		$g.FillRectangle($sideTint, $left)
		$g.FillRectangle($sideTint, $right)
	}

	$topTint.Dispose()
	$sideTint.Dispose()
	$darkPen.Dispose()
	$rimPen.Dispose()
	$innerShadow.Dispose()
}

function Draw-OuterSubstrate([System.Drawing.Graphics]$g) {
	$rect = [System.Drawing.RectangleF]::new(0, 0, $canvasWidth, $canvasHeight)
	Fill-TextureRect $g $rect $script:outerSubstrate
	$veil = New-Brush 176 0 3 3
	$g.FillRectangle($veil, $rect)
	$veil.Dispose()
	$edgeShade = New-Brush 74 0 0 0
	$g.FillRectangle($edgeShade, [System.Drawing.RectangleF]::new(0, 0, $canvasWidth, 96))
	$g.FillRectangle($edgeShade, [System.Drawing.RectangleF]::new(0, $canvasHeight - 96, $canvasWidth, 96))
	$g.FillRectangle($edgeShade, [System.Drawing.RectangleF]::new(0, 0, 96, $canvasHeight))
	$g.FillRectangle($edgeShade, [System.Drawing.RectangleF]::new($canvasWidth - 96, 0, 96, $canvasHeight))
	$edgeShade.Dispose()
}

function Draw-SealedEnd([System.Drawing.Graphics]$g, [float]$x, [float]$y, [float]$w, [float]$h, [string]$orientation) {
	$r = World-Rect $x $y $w $h
	$back = New-Brush 156 0 0 0
	$g.FillRectangle($back, [System.Drawing.RectangleF]::new($r.X - 8, $r.Y - 8, $r.Width + 16, $r.Height + 16))
	$back.Dispose()
	if ($orientation -eq "vertical") {
		Fill-TextureRectAlpha $g $r $script:wallSide 0.70
	} else {
		Fill-TextureRectAlpha $g $r $script:wallTop 0.70
	}
	$tone = New-Brush 132 6 8 7
	$g.FillRectangle($tone, $r)
	$tone.Dispose()
	$edge = New-Pen 96 78 72 55 1.6
	$inner = New-Pen 32 98 88 64 1.0
	$g.DrawRectangle($edge, $r.X + 1, $r.Y + 1, $r.Width - 2, $r.Height - 2)
	$g.DrawRectangle($inner, $r.X + 10, $r.Y + 10, $r.Width - 20, $r.Height - 20)
	$edge.Dispose()
	$inner.Dispose()
	$debrisRect = [System.Drawing.RectangleF]::new($r.X + 6, $r.Y + [Math]::Max(8, $r.Height * 0.45), $r.Width - 12, [Math]::Max(24, $r.Height * 0.42))
	Draw-ImageAlpha $g $script:debris $debrisRect 0.20
}

function Draw-Threshold([System.Drawing.Graphics]$g, [float]$x, [float]$y, [float]$w, [float]$h, [float]$alpha) {
	$r = World-Rect $x $y $w $h
	Draw-ImageAlpha $g $script:threshold $r $alpha
	$shade = New-Brush 28 0 0 0
	$g.FillRectangle($shade, $r)
	$shade.Dispose()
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

function Save-PasswordDoorV2() {
	$bitmap = [System.Drawing.Bitmap]::new(96, 144, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
	$g = [System.Drawing.Graphics]::FromImage($bitmap)
	$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
	$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
	$g.Clear([System.Drawing.Color]::Transparent)
	Draw-ImageAlpha $g $script:doorFrame ([System.Drawing.RectangleF]::new(0, 0, 96, 144)) 0.82
	$slab = New-Brush 210 93 68 32
	$shade = New-Brush 92 0 0 0
	$edge = New-Pen 210 182 132 56 2.2
	$rune = New-Pen 116 218 166 70 1.5
	$g.FillRectangle($shade, 15, 14, 66, 116)
	$g.FillRectangle($slab, 18, 17, 60, 110)
	$g.DrawRectangle($edge, 17, 16, 62, 112)
	$g.DrawLine($rune, 29, 46, 67, 46)
	$g.DrawLine($rune, 29, 72, 67, 72)
	$g.DrawLine($rune, 29, 98, 67, 98)
	$g.DrawLine($rune, 34, 33, 62, 112)
	$g.DrawLine($rune, 62, 33, 34, 112)
	$path = Join-Path $outDir "huanghe_password_door_v2.png"
	$bitmap.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
	$g.Dispose()
	$bitmap.Dispose()
	$slab.Dispose()
	$shade.Dispose()
	$edge.Dispose()
	$rune.Dispose()
	Write-Host $path
}

$floorDrySource = Load-Kit "roomkit_floor_dry_slab_v1.png"
$floorMudSource = Load-Kit "roomkit_floor_mud_slab_v1.png"
$floorWetSource = Load-Kit "roomkit_floor_wet_slab_v1.png"
$floorSafeSource = Load-Kit "roomkit_floor_safe_slab_v1.png"
$floorLockedSource = Load-Kit "roomkit_floor_locked_slab_v1.png"
$corridorSource = Load-Kit "roomkit_floor_silt_slab_v1.png"
$floorDry = New-TonedBitmap $floorDrySource 192 192 18 18 14 0.10 156
$floorMud = New-TonedBitmap $floorMudSource 192 192 24 18 12 0.12 148
$floorWet = New-TonedBitmap $floorWetSource 192 192 5 32 29 0.18 142
$floorSafe = New-TonedBitmap $floorSafeSource 192 192 5 34 28 0.16 146
$floorLocked = New-TonedBitmap $floorLockedSource 192 144 10 12 28 0.14 150
$outerSubstrate = New-TonedBitmap $floorDrySource 256 256 4 8 8 0.40 78
$corridorFloorA = New-TonedBitmap $corridorSource 176 160 5 26 23 0.22 142
$corridorFloorB = New-TonedBitmap $corridorSource 176 160 8 34 30 0.20 140
$corridorFloorC = New-TonedBitmap $corridorSource 176 160 22 18 12 0.18 142
$corridorFloorD = New-TonedBitmap $corridorSource 176 160 8 24 28 0.22 140
$corridorVariants = @($corridorFloorA, $corridorFloorA, $corridorFloorB, $corridorFloorA, $corridorFloorC, $corridorFloorA, $corridorFloorD)
$wallTop = Load-Kit "roomkit_wall_top_trim_v1.png"
$wallSide = Load-Kit "roomkit_wall_side_trim_v1.png"
$wallFace = Load-Kit "roomkit_wall_face_south_v1.png"
$doorFrame = Load-Kit "roomkit_door_frame_v1.png"
$threshold = Load-Kit "roomkit_threshold_v1.png"
$debris = Load-Kit "roomkit_debris_cluster_v1.png"
$planks = Load-Kit "roomkit_planks_v1.png"
$relics = Load-Kit "roomkit_small_relic_scatter_v1.png"

$rooms = @(
	@{ id="safe"; rect=@(520,3000,360,220); tone="safe"; texture=$floorSafe },
	@{ id="canal"; rect=@(580,2660,360,220); tone="mud"; texture=$floorMud },
	@{ id="side"; rect=@(580,2320,360,220); tone="wet"; texture=$floorWet },
	@{ id="silt"; rect=@(580,1980,420,260); tone="mud"; texture=$floorMud },
	@{ id="gate"; rect=@(580,1640,420,260); tone="gate"; texture=$floorDry },
	@{ id="locked"; rect=@(160,2000,340,220); tone="locked"; texture=$floorLocked }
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

Save-Layer "huanghe_muddy_corridor_floor_v22.png" {
	param($g)
	Draw-OuterSubstrate $g
	foreach ($p in $paths) {
		Draw-Corridor $g (World-Rect $p[0] $p[1] $p[2] $p[3])
	}
	foreach ($room in $rooms) {
		$rr = $room.rect
		Draw-Floor $g (World-Rect $rr[0] $rr[1] $rr[2] $rr[3]) $room.texture $room.tone
	}
	Draw-Threshold $g 666 2874 128 30 0.26
	Draw-Threshold $g 696 2534 128 30 0.24
	Draw-Threshold $g 694 2235 132 26 0.22
	Draw-Threshold $g 728 1894 132 26 0.22
	Draw-Threshold $g 498 2046 86 128 0.24
}

Save-Layer "huanghe_muddy_corridor_walls_v22.png" {
	param($g)
	foreach ($p in $paths) {
		Draw-CorridorWalls $g (World-Rect $p[0] $p[1] $p[2] $p[3])
	}
	foreach ($room in $rooms) {
		$rr = $room.rect
		Draw-RoomWalls $g (World-Rect $rr[0] $rr[1] $rr[2] $rr[3]) $room.tone
	}
	Draw-SealedEnd $g 1940 2050 56 120 "vertical"
	Draw-SealedEnd $g 2180 1770 56 120 "vertical"
}

Save-Layer "huanghe_muddy_corridor_props_v22.png" {
	param($g)
	foreach ($prop in @(
		@(622,1718,132,64,0.34,$planks),
		@(728,2036,126,62,0.28,$planks),
		@(612,2440,112,56,0.24,$planks),
		@(1400,1786,142,70,0.24,$planks),
		@(612,1972,140,92,0.22,$debris),
		@(206,2052,120,82,0.20,$debris),
		@(804,2096,130,76,0.14,$relics)
	)) {
		Draw-ImageAlpha $g $prop[5] (World-Rect $prop[0] $prop[1] $prop[2] $prop[3]) $prop[4]
	}
}

Save-Layer "huanghe_muddy_corridor_foreground_v22.png" {
	param($g)
	foreach ($room in $rooms) {
		$rr = $room.rect
		Draw-SouthFace $g (World-Rect $rr[0] $rr[1] $rr[2] $rr[3]) $room.tone
	}
}

Save-PasswordDoorV2

$previewPath = Join-Path $outDir "huanghe_muddy_corridor_preview_v22.png"
$preview = [System.Drawing.Bitmap]::new($canvasWidth, $canvasHeight, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$pg = [System.Drawing.Graphics]::FromImage($preview)
$pg.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$pg.Clear([System.Drawing.Color]::FromArgb(255, 3, 5, 4))
foreach ($name in @(
	"huanghe_muddy_corridor_floor_v22.png",
	"huanghe_muddy_corridor_walls_v22.png",
	"huanghe_muddy_corridor_props_v22.png",
	"huanghe_muddy_corridor_foreground_v22.png"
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
	$floorDrySource, $floorMudSource, $floorWetSource, $floorSafeSource, $floorLockedSource, $corridorSource,
	$floorDry, $floorMud, $floorWet, $floorSafe, $floorLocked, $outerSubstrate,
	$corridorFloorA, $corridorFloorB, $corridorFloorC, $corridorFloorD,
	$wallTop, $wallSide, $wallFace, $doorFrame, $threshold, $debris, $planks, $relics
)) {
	$asset.Dispose()
}
