Add-Type -AssemblyName System.Drawing

$ErrorActionPreference = "Stop"

$outDir = Join-Path (Get-Location) "assets\maps\huanghe_modular"
$materialPath = Join-Path $outDir "huanghe_muddy_corridor_ai_material_plate_v1.png"

if (-not (Test-Path -LiteralPath $materialPath)) {
	throw "Missing material plate: $materialPath"
}

foreach ($name in @("floor", "walls", "props", "foreground")) {
	$source = Join-Path $outDir "huanghe_muddy_corridor_${name}_v11.png"
	$target = Join-Path $outDir "huanghe_muddy_corridor_${name}_v12.png"
	if (-not (Test-Path -LiteralPath $source)) {
		throw "Missing v11 layer: $source"
	}
	Copy-Item -LiteralPath $source -Destination $target -Force
	Write-Host $target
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

function Save-WallFace([string]$name, [int]$width, [int]$height, [string]$tone) {
	$bitmap = [System.Drawing.Bitmap]::new($width, $height, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
	$g = [System.Drawing.Graphics]::FromImage($bitmap)
	$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
	$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
	$g.Clear([System.Drawing.Color]::Transparent)

	$shadow = New-Brush 82 0 0 0
	$g.FillRectangle($shadow, 7, 15, $width - 14, $height - 10)
	$shadow.Dispose()

	switch ($tone) {
		"locked" {
			$faceTint = New-Brush 96 18 23 42
			$edgePen = New-Pen 138 113 111 158 1.2
		}
		"wet" {
			$faceTint = New-Brush 102 12 45 42
			$edgePen = New-Pen 138 77 121 109 1.2
		}
		"safe" {
			$faceTint = New-Brush 92 16 54 41
			$edgePen = New-Pen 132 92 132 104 1.2
		}
		default {
			$faceTint = New-Brush 104 36 31 22
			$edgePen = New-Pen 132 122 92 52 1.2
		}
	}

	$topRect = [System.Drawing.RectangleF]::new(10, 2, $width - 20, 22)
	$faceRect = [System.Drawing.RectangleF]::new(13, 20, $width - 26, $height - 28)
	Draw-ImageAlpha $g $script:wallStrip $topRect 0.70
	Draw-ImageAlpha $g $script:wallCarved $faceRect 0.36
	$g.FillRectangle($faceTint, $faceRect)
	$g.DrawRectangle($edgePen, $faceRect.X, $faceRect.Y, $faceRect.Width, $faceRect.Height)

	$rimPen = New-Pen 142 176 138 74 1.4
	$darkPen = New-Pen 115 5 7 6 2.0
	$g.DrawLine($rimPen, 20, 9, $width - 20, 9)
	$g.DrawLine($darkPen, 16, $height - 8, $width - 16, $height - 8)
	$g.DrawLine($darkPen, 13, 22, 13, $height - 11)
	$g.DrawLine($darkPen, $width - 13, 22, $width - 13, $height - 11)

	$path = Join-Path $outDir $name
	$bitmap.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
	$g.Dispose()
	$bitmap.Dispose()
	$faceTint.Dispose()
	$edgePen.Dispose()
	$rimPen.Dispose()
	$darkPen.Dispose()
	Write-Host $path
}

$material = [System.Drawing.Bitmap]::new($materialPath)
$wallStrip = New-CropBitmap $material 813 708 250 120
$wallCarved = New-CropBitmap $material 1110 58 120 320

Save-WallFace "huanghe_depth_wall_safe_v12.png" 396 78 "safe"
Save-WallFace "huanghe_depth_wall_canal_v12.png" 396 78 "mud"
Save-WallFace "huanghe_depth_wall_side_v12.png" 396 78 "wet"
Save-WallFace "huanghe_depth_wall_silt_v12.png" 456 82 "mud"
Save-WallFace "huanghe_depth_wall_gate_v12.png" 456 82 "wet"
Save-WallFace "huanghe_depth_wall_locked_v12.png" 376 78 "locked"

$wallStrip.Dispose()
$wallCarved.Dispose()
$material.Dispose()
