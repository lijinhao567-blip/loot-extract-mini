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

function Fill-TextureRect([System.Drawing.Graphics]$g, [System.Drawing.RectangleF]$rect, [System.Drawing.Bitmap]$texture) {
	$brush = [System.Drawing.TextureBrush]::new($texture, [System.Drawing.Drawing2D.WrapMode]::Tile)
	$brush.TranslateTransform($rect.X, $rect.Y)
	$g.FillRectangle($brush, $rect)
	$brush.Dispose()
}

function Save-Cap([string]$name, [int]$width, [string]$tone) {
	$height = 54
	$bitmap = [System.Drawing.Bitmap]::new($width, $height, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
	$g = [System.Drawing.Graphics]::FromImage($bitmap)
	$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
	$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
	$g.Clear([System.Drawing.Color]::Transparent)

	$body = [System.Drawing.RectangleF]::new(8, 8, $width - 16, 34)
	Fill-TextureRect $g $body $script:wallStrip

	switch ($tone) {
		"locked" {
			$tint = New-Brush 88 25 27 46
			$edge = New-Pen 150 124 118 158 1.2
		}
		"wet" {
			$tint = New-Brush 86 12 48 43
			$edge = New-Pen 145 87 128 112 1.2
		}
		"safe" {
			$tint = New-Brush 76 18 57 43
			$edge = New-Pen 135 100 142 110 1.2
		}
		default {
			$tint = New-Brush 82 38 30 21
			$edge = New-Pen 138 132 98 55 1.2
		}
	}

	$g.FillRectangle($tint, $body)
	$top = New-Pen 150 186 142 70 1.4
	$bottomShadow = New-Brush 120 0 0 0
	$g.DrawLine($top, 18, 10, $width - 18, 10)
	$g.DrawRectangle($edge, $body.X, $body.Y, $body.Width, $body.Height)
	$g.FillRectangle($bottomShadow, 12, 39, $width - 24, 9)

	$path = Join-Path $outDir $name
	$bitmap.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
	$g.Dispose()
	$bitmap.Dispose()
	$tint.Dispose()
	$edge.Dispose()
	$top.Dispose()
	$bottomShadow.Dispose()
	Write-Host $path
}

$material = [System.Drawing.Bitmap]::new($materialPath)
$wallStrip = New-CropBitmap $material 813 708 250 120

Save-Cap "huanghe_depth_cap_safe_v13.png" 410 "safe"
Save-Cap "huanghe_depth_cap_canal_v13.png" 410 "mud"
Save-Cap "huanghe_depth_cap_side_v13.png" 410 "wet"
Save-Cap "huanghe_depth_cap_silt_v13.png" 470 "mud"
Save-Cap "huanghe_depth_cap_gate_v13.png" 470 "wet"
Save-Cap "huanghe_depth_cap_locked_v13.png" 390 "locked"

$wallStrip.Dispose()
$material.Dispose()
