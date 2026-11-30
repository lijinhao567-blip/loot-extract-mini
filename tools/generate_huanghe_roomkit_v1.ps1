Add-Type -AssemblyName System.Drawing

$ErrorActionPreference = "Stop"

$kitDir = Join-Path (Get-Location) "assets\maps\huanghe_roomkit"
$plate1Path = Join-Path $kitDir "huanghe_roomkit_source_plate_v1.png"
$plate2Path = Join-Path $kitDir "huanghe_roomkit_source_plate_v2.png"

foreach ($required in @($plate1Path, $plate2Path)) {
	if (-not (Test-Path -LiteralPath $required)) {
		throw "Missing source plate: $required"
	}
}

function Save-Crop([System.Drawing.Bitmap]$source, [string]$name, [int]$x, [int]$y, [int]$w, [int]$h, [int]$outW = 0, [int]$outH = 0) {
	if ($outW -le 0) { $outW = $w }
	if ($outH -le 0) { $outH = $h }
	$bitmap = [System.Drawing.Bitmap]::new($outW, $outH, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
	$g = [System.Drawing.Graphics]::FromImage($bitmap)
	$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
	$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
	$g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
	$g.Clear([System.Drawing.Color]::Transparent)
	$dest = [System.Drawing.Rectangle]::new(0, 0, $outW, $outH)
	$g.DrawImage($source, $dest, $x, $y, $w, $h, [System.Drawing.GraphicsUnit]::Pixel)
	$path = Join-Path $kitDir $name
	$bitmap.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
	$g.Dispose()
	$bitmap.Dispose()
	Write-Host $path
}

$plate1 = [System.Drawing.Bitmap]::new($plate1Path)
$plate2 = [System.Drawing.Bitmap]::new($plate2Path)

Save-Crop $plate1 "roomkit_floor_dry_slab_v1.png" 20 20 388 388 288 288
Save-Crop $plate1 "roomkit_floor_mud_slab_v1.png" 438 20 382 386 288 288
Save-Crop $plate1 "roomkit_floor_wet_slab_v1.png" 852 20 382 400 288 288
Save-Crop $plate2 "roomkit_floor_silt_slab_v1.png" 14 846 246 224 288 288
Save-Crop $plate2 "roomkit_floor_safe_slab_v1.png" 261 846 236 224 288 288
Save-Crop $plate2 "roomkit_floor_locked_slab_v1.png" 6 1086 248 160 288 192

Save-Crop $plate1 "roomkit_wall_top_trim_v1.png" 22 436 790 82 512 56
Save-Crop $plate1 "roomkit_wall_face_south_v1.png" 20 540 792 278 512 128
Save-Crop $plate1 "roomkit_wall_side_trim_v1.png" 0 540 58 278 56 256
Save-Crop $plate1 "roomkit_wall_corner_block_v1.png" 829 462 94 96 86 86
Save-Crop $plate1 "roomkit_door_frame_v1.png" 955 462 278 374 168 226
Save-Crop $plate1 "roomkit_threshold_v1.png" 198 850 520 104 384 72

Save-Crop $plate2 "roomkit_debris_cluster_v1.png" 760 1052 180 150 180 150
Save-Crop $plate2 "roomkit_planks_v1.png" 1018 760 120 260 120 260
Save-Crop $plate2 "roomkit_small_relic_scatter_v1.png" 700 300 235 260 190 210

$plate1.Dispose()
$plate2.Dispose()
