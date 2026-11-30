Add-Type -AssemblyName System.Drawing

$ErrorActionPreference = "Stop"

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

function Save-Lip([string]$name, [int]$width, [string]$tone) {
	$height = 28
	$bitmap = [System.Drawing.Bitmap]::new($width, $height, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
	$g = [System.Drawing.Graphics]::FromImage($bitmap)
	$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
	$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
	$g.Clear([System.Drawing.Color]::Transparent)

	$body = [System.Drawing.RectangleF]::new(8, 3, $width - 16, 17)
	Draw-ImageAlpha $g $script:wallStrip $body 0.38

	switch ($tone) {
		"locked" {
			$tint = New-Brush 132 10 13 25
			$edge = New-Pen 80 105 95 125 1.0
		}
		"wet" {
			$tint = New-Brush 128 7 29 28
			$edge = New-Pen 72 58 94 86 1.0
		}
		"safe" {
			$tint = New-Brush 118 9 35 28
			$edge = New-Pen 68 64 96 76 1.0
		}
		default {
			$tint = New-Brush 126 18 16 12
			$edge = New-Pen 72 92 72 44 1.0
		}
	}

	$g.FillRectangle($tint, $body)
	$g.DrawLine($edge, 14, 5, $width - 14, 5)
	$shadow = New-Brush 110 0 0 0
	$g.FillRectangle($shadow, 12, 19, $width - 24, 6)

	$path = Join-Path $outDir $name
	$bitmap.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
	$g.Dispose()
	$bitmap.Dispose()
	$tint.Dispose()
	$edge.Dispose()
	$shadow.Dispose()
	Write-Host $path
}

$material = [System.Drawing.Bitmap]::new($materialPath)
$wallStrip = New-CropBitmap $material 813 708 250 120

Save-Lip "huanghe_depth_lip_safe_v14.png" 340 "safe"
Save-Lip "huanghe_depth_lip_canal_v14.png" 340 "mud"
Save-Lip "huanghe_depth_lip_side_v14.png" 340 "wet"
Save-Lip "huanghe_depth_lip_silt_v14.png" 390 "mud"
Save-Lip "huanghe_depth_lip_gate_v14.png" 390 "wet"
Save-Lip "huanghe_depth_lip_locked_v14.png" 320 "locked"

$wallStrip.Dispose()
$material.Dispose()
