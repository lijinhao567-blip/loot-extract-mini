param(
    [string]$ProjectRoot = (Split-Path -Parent $PSScriptRoot)
)

$ErrorActionPreference = "Stop"

Add-Type -AssemblyName System.Drawing

$outDir = Join-Path $ProjectRoot "assets\maps\huanghe_modular"
if (-not (Test-Path -LiteralPath $outDir)) {
    New-Item -ItemType Directory -Path $outDir -Force | Out-Null
}

$layoutPath = Join-Path $ProjectRoot "data\map_layouts.json"
$jsonText = [System.IO.File]::ReadAllText($layoutPath, [System.Text.Encoding]::UTF8)
$mapLayouts = $jsonText | ConvertFrom-Json
$mapKey = $mapLayouts.PSObject.Properties.Name | Select-Object -First 1
$layout = ($mapLayouts.PSObject.Properties | Where-Object { $_.Name -eq $mapKey }).Value.default

$slice = @{
    X = 40.0
    Y = 1600.0
    W = 1200.0
    H = 1760.0
}

$fontMain = New-Object System.Drawing.Font("Microsoft YaHei UI", 17, [System.Drawing.FontStyle]::Bold)
$fontSmall = New-Object System.Drawing.Font("Microsoft YaHei UI", 12, [System.Drawing.FontStyle]::Regular)
$fontTiny = New-Object System.Drawing.Font("Microsoft YaHei UI", 9, [System.Drawing.FontStyle]::Regular)

function New-Color([int]$a, [int]$r, [int]$g, [int]$b) {
    return [System.Drawing.Color]::FromArgb($a, $r, $g, $b)
}

function New-Brush([int]$a, [int]$r, [int]$g, [int]$b) {
    return New-Object System.Drawing.SolidBrush (New-Color $a $r $g $b)
}

function New-PenColor([int]$a, [int]$r, [int]$g, [int]$b, [float]$width) {
    $pen = New-Object System.Drawing.Pen (New-Color $a $r $g $b), $width
    $pen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
    return $pen
}

function Get-Rect($entry, [string]$field = "rect") {
    if ($null -eq $entry) {
        return $null
    }
    $value = $entry.$field
    if ($null -eq $value -or $value.Count -lt 4) {
        return $null
    }
    return @{
        X = [double]$value[0]
        Y = [double]$value[1]
        W = [double]$value[2]
        H = [double]$value[3]
    }
}

function Test-Intersects($rect, $area) {
    if ($null -eq $rect) {
        return $false
    }
    return (
        $rect.X -lt ($area.X + $area.W) -and
        ($rect.X + $rect.W) -gt $area.X -and
        $rect.Y -lt ($area.Y + $area.H) -and
        ($rect.Y + $rect.H) -gt $area.Y
    )
}

function Convert-LocalRect($rect) {
    return New-Object System.Drawing.RectangleF(
        [single]($rect.X - $slice.X),
        [single]($rect.Y - $slice.Y),
        [single]$rect.W,
        [single]$rect.H
    )
}

function New-LayerBitmap([int]$w, [int]$h, [bool]$transparent = $true) {
    $bitmap = New-Object System.Drawing.Bitmap $w, $h, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    if ($transparent) {
        $graphics.Clear([System.Drawing.Color]::Transparent)
    } else {
        $graphics.Clear((New-Color 255 8 12 12))
    }
    return @{
        Bitmap = $bitmap
        Graphics = $graphics
    }
}

function Save-Layer($layer, [string]$fileName) {
    $path = Join-Path $outDir $fileName
    $layer.Graphics.Flush()
    $layer.Bitmap.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
    $layer.Graphics.Dispose()
    $layer.Bitmap.Dispose()
}

function Draw-LocalRect($graphics, $rect, $brush) {
    $graphics.FillRectangle($brush, (Convert-LocalRect $rect))
}

function Draw-LocalOutline($graphics, $rect, $pen) {
    $graphics.DrawRectangle(
        $pen,
        [single]($rect.X - $slice.X),
        [single]($rect.Y - $slice.Y),
        [single]$rect.W,
        [single]$rect.H
    )
}

function Draw-StoneGrid($graphics, $rect, [int]$alpha) {
    $pen = New-PenColor $alpha 151 138 91 1.0
    $startX = $rect.X + 40.0
    while ($startX -lt ($rect.X + $rect.W - 4.0)) {
        $graphics.DrawLine(
            $pen,
            [single]($startX - $slice.X),
            [single]($rect.Y - $slice.Y + 6.0),
            [single]($startX - $slice.X),
            [single]($rect.Y - $slice.Y + $rect.H - 6.0)
        )
        $startX += 40.0
    }
    $startY = $rect.Y + 40.0
    while ($startY -lt ($rect.Y + $rect.H - 4.0)) {
        $graphics.DrawLine(
            $pen,
            [single]($rect.X - $slice.X + 6.0),
            [single]($startY - $slice.Y),
            [single]($rect.X - $slice.X + $rect.W - 6.0),
            [single]($startY - $slice.Y)
        )
        $startY += 40.0
    }
}

function Draw-Noise($graphics, [int]$count, [int]$seed, [int]$alpha, [int]$r, [int]$g, [int]$b) {
    $state = [int64]$seed
    $brush = New-Brush $alpha $r $g $b
    for ($i = 0; $i -lt $count; $i++) {
        $state = (1103515245 * $state + 12345) % 2147483648
        $x = [double]$state / 2147483648.0 * $slice.W
        $state = (1103515245 * $state + 12345) % 2147483648
        $y = [double]$state / 2147483648.0 * $slice.H
        $state = (1103515245 * $state + 12345) % 2147483648
        $s = 1.0 + ([double]$state / 2147483648.0 * 3.0)
        $graphics.FillEllipse($brush, [single]$x, [single]$y, [single]$s, [single]$s)
    }
}

function Draw-RectNoise($graphics, $rect, [int]$count, [int]$seed, [int]$alpha, [int]$r, [int]$g, [int]$b) {
    $state = [int64]$seed
    $brush = New-Brush $alpha $r $g $b
    for ($i = 0; $i -lt $count; $i++) {
        $state = (1103515245 * $state + 12345) % 2147483648
        $x = $rect.X - $slice.X + 6.0 + ([double]$state / 2147483648.0 * [Math]::Max(1.0, $rect.W - 12.0))
        $state = (1103515245 * $state + 12345) % 2147483648
        $y = $rect.Y - $slice.Y + 6.0 + ([double]$state / 2147483648.0 * [Math]::Max(1.0, $rect.H - 12.0))
        $state = (1103515245 * $state + 12345) % 2147483648
        $s = 1.0 + ([double]$state / 2147483648.0 * 2.5)
        $graphics.FillEllipse($brush, [single]$x, [single]$y, [single]$s, [single]$s)
    }
}

function Draw-Rubble($graphics, $rect) {
    $base = Convert-LocalRect $rect
    $shadow = New-Brush 120 8 9 8
    $stone = New-Brush 220 62 58 43
    $edge = New-PenColor 180 132 115 76 2.0
    $graphics.FillRectangle($shadow, $base)
    $cx = $base.X + 8.0
    while ($cx -lt ($base.X + $base.Width - 8.0)) {
        $cy = $base.Y + 8.0
        while ($cy -lt ($base.Y + $base.Height - 8.0)) {
            $w = 16.0 + (($cx + $cy) % 19)
            $h = 12.0 + (($cx * 2 + $cy) % 13)
            $poly = @(
                (New-Object System.Drawing.PointF([single]$cx, [single]($cy + 4))),
                (New-Object System.Drawing.PointF([single]($cx + $w * 0.7), [single]$cy)),
                (New-Object System.Drawing.PointF([single]($cx + $w), [single]($cy + $h * 0.55))),
                (New-Object System.Drawing.PointF([single]($cx + $w * 0.35), [single]($cy + $h)))
            )
            $graphics.FillPolygon($stone, $poly)
            $graphics.DrawPolygon($edge, $poly)
            $cy += 34.0
        }
        $cx += 38.0
    }
}

function Draw-Lamp($graphics, [double]$worldX, [double]$worldY) {
    $x = [single]($worldX - $slice.X)
    $y = [single]($worldY - $slice.Y)
    $glow = New-Brush 52 233 176 82
    $fire = New-Brush 190 240 187 81
    $stone = New-Brush 220 76 70 48
    $graphics.FillEllipse($glow, $x - 28, $y - 24, 56, 48)
    $graphics.FillEllipse($stone, $x - 15, $y - 12, 30, 24)
    $graphics.FillEllipse($fire, $x - 6, $y - 12, 12, 16)
}

function Draw-WaterStreaks($graphics, $rect) {
    $pen = New-PenColor 70 84 162 151 2.0
    $y = $rect.Y + 34.0
    while ($y -lt ($rect.Y + $rect.H - 20.0)) {
        $graphics.DrawLine(
            $pen,
            [single]($rect.X - $slice.X + 22.0),
            [single]($y - $slice.Y),
            [single]($rect.X - $slice.X + $rect.W - 30.0),
            [single]($y - $slice.Y + 4.0)
        )
        $y += 58.0
    }
}

$allRooms = @($layout.rooms)
$allPaths = @($layout.paths)
$allBlockers = @($layout.blockers)
$allBlueprintRooms = @($layout.room_blueprints)

$doors = @()
foreach ($room in $allBlueprintRooms) {
    foreach ($door in @($room.doors)) {
        $rect = Get-Rect $door
        if ($null -ne $rect) {
            $doors += [pscustomobject]@{
                id = $door.id
                name = $door.name
                rect = $rect
            }
        }
    }
}

$sliceRooms = @()
foreach ($room in $allRooms) {
    $rect = Get-Rect $room
    if (Test-Intersects $rect $slice) {
        $sliceRooms += [pscustomobject]@{
            name = $room.name
            rect = $rect
            color = $room.color
        }
    }
}

$slicePaths = @()
foreach ($path in $allPaths) {
    $rect = Get-Rect $path
    if (Test-Intersects $rect $slice) {
        $slicePaths += [pscustomobject]@{
            name = $path.name
            rect = $rect
        }
    }
}

$sliceBlockers = @()
foreach ($blocker in $allBlockers) {
    $rect = Get-Rect $blocker
    if (Test-Intersects $rect $slice) {
        $sliceBlockers += [pscustomobject]@{
            name = $blocker.name
            rect = $rect
        }
    }
}

$sliceDoors = @($doors | Where-Object { Test-Intersects $_.rect $slice })

# Full-map whitebox reference. This is a clean art-guide image, not a runtime layer.
$refW = 2200
$refH = 1800
$refLayer = New-LayerBitmap $refW $refH $false
$rg = $refLayer.Graphics

$maxX = 1.0
$maxY = 1.0
foreach ($entry in @($allRooms + $allPaths + $allBlockers)) {
    $rect = Get-Rect $entry
    if ($null -eq $rect) {
        continue
    }
    $maxX = [Math]::Max($maxX, $rect.X + $rect.W)
    $maxY = [Math]::Max($maxY, $rect.Y + $rect.H)
}
$scale = [Math]::Min(($refW - 180.0) / $maxX, ($refH - 180.0) / $maxY)
$ox = 90.0
$oy = 80.0

function Draw-RefRect($graphics, $rect, $brush, $pen) {
    $r = New-Object System.Drawing.RectangleF(
        [single]($script:ox + $rect.X * $script:scale),
        [single]($script:oy + $rect.Y * $script:scale),
        [single]($rect.W * $script:scale),
        [single]($rect.H * $script:scale)
    )
    $graphics.FillRectangle($brush, $r)
    if ($null -ne $pen) {
        $graphics.DrawRectangle($pen, $r.X, $r.Y, $r.Width, $r.Height)
    }
    return $r
}

$script:scale = $scale
$script:ox = $ox
$script:oy = $oy
$refPathBrush = New-Brush 255 34 45 40
$refRoomBrush = New-Brush 255 43 63 53
$refSafeBrush = New-Brush 255 35 85 72
$refLockedBrush = New-Brush 255 44 49 88
$refBossBrush = New-Brush 255 93 43 38
$refEliteBrush = New-Brush 255 82 57 36
$refPen = New-PenColor 180 155 130 72 2.0
$refText = New-Brush 235 228 224 198
$titleBrush = New-Brush 255 245 236 204

foreach ($path in $allPaths) {
    $rect = Get-Rect $path
    if ($null -ne $rect) {
        [void](Draw-RefRect $rg $rect $refPathBrush $null)
    }
}

foreach ($room in $allBlueprintRooms) {
    $rect = Get-Rect $room "bounds"
    if ($null -eq $rect) {
        continue
    }
    $brush = $refRoomBrush
    switch ($room.role) {
        "safe" { $brush = $refSafeBrush }
        "locked" { $brush = $refLockedBrush }
        "elite" { $brush = $refEliteBrush }
        "boss" { $brush = $refBossBrush }
    }
    $rr = Draw-RefRect $rg $rect $brush $refPen
    $label = if ($room.id) { "$($room.id) $($room.name)" } else { "$($room.name)" }
    $rg.DrawString($label, $fontTiny, $refText, $rr.X + 4, $rr.Y + 3)
}

foreach ($door in $doors) {
    $rect = $door.rect
    $rr = Draw-RefRect $rg $rect (New-Brush 255 171 125 35) $null
}

$rg.DrawString("Huanghe Tomb Five-Zone Whitebox Reference", $fontMain, $titleBrush, 70, 28)
$rg.DrawString("Blueprint-coordinate art guide. The left-bottom muddy corridor slice is the first modular art test.", $fontSmall, $refText, 70, 58)
Save-Layer $refLayer "huanghe_whitebox_reference.png"

# Runtime art slice layers.
$layerW = [int]$slice.W
$layerH = [int]$slice.H

$floor = New-LayerBitmap $layerW $layerH $true
$fg = $floor.Graphics
$mudFloor = New-Brush 238 39 52 42
$wetFloor = New-Brush 230 30 62 58
$safeFloor = New-Brush 238 48 58 47
$lockedFloor = New-Brush 234 38 45 70
$pathFloor = New-Brush 220 28 42 38
$waterWash = New-Brush 58 28 103 96

foreach ($path in $slicePaths) {
    Draw-LocalRect $fg $path.rect $pathFloor
    Draw-StoneGrid $fg $path.rect 22
    Draw-WaterStreaks $fg $path.rect
    Draw-RectNoise $fg $path.rect 34 (3100 + [int]$path.rect.X + [int]$path.rect.Y) 20 177 150 94
    Draw-RectNoise $fg $path.rect 22 (6400 + [int]$path.rect.X + [int]$path.rect.Y) 20 74 135 121
}

foreach ($room in $sliceRooms) {
    $brush = $mudFloor
    if ($room.color -eq "1d2826") {
        $brush = $safeFloor
    } elseif ($room.color -eq "252944") {
        $brush = $lockedFloor
    } else {
        $brush = $wetFloor
    }
    Draw-LocalRect $fg $room.rect $brush
    Draw-StoneGrid $fg $room.rect 28
    if ($room.color -ne "1d2826" -and $room.color -ne "252944") {
        $local = Convert-LocalRect $room.rect
        $fg.FillRectangle($waterWash, $local.X + 18, $local.Y + $local.Height * 0.58, $local.Width - 36, $local.Height * 0.18)
        Draw-WaterStreaks $fg $room.rect
    }
    Draw-RectNoise $fg $room.rect 70 (7300 + [int]$room.rect.X + [int]$room.rect.Y) 20 177 150 94
    Draw-RectNoise $fg $room.rect 44 (9900 + [int]$room.rect.X + [int]$room.rect.Y) 20 74 135 121
}
Save-Layer $floor "huanghe_muddy_corridor_floor.png"

$walls = New-LayerBitmap $layerW $layerH $true
$wg = $walls.Graphics
$wallFill = New-Brush 235 20 25 22
$wallTop = New-Brush 255 57 57 43
$wallEdge = New-PenColor 210 150 126 77 5.0
$pathEdge = New-PenColor 125 105 95 65 3.0

foreach ($path in $slicePaths) {
    Draw-LocalOutline $wg $path.rect $pathEdge
}
foreach ($room in $sliceRooms) {
    Draw-LocalOutline $wg $room.rect (New-PenColor 240 31 34 28 16.0)
    Draw-LocalOutline $wg $room.rect $wallEdge
    $top = @{
        X = $room.rect.X
        Y = $room.rect.Y
        W = $room.rect.W
        H = 18.0
    }
    Draw-LocalRect $wg $top $wallTop
}
foreach ($door in $sliceDoors) {
    $doorBrush = New-Brush 250 66 76 91
    $sealBrush = New-Brush 230 190 142 45
    Draw-LocalRect $wg $door.rect $doorBrush
    $r = $door.rect
    $seal = @{
        X = $r.X + $r.W * 0.36
        Y = $r.Y + 6.0
        W = $r.W * 0.28
        H = $r.H - 12.0
    }
    Draw-LocalRect $wg $seal $sealBrush
    Draw-LocalOutline $wg $door.rect (New-PenColor 235 199 157 67 3.0)
}
Save-Layer $walls "huanghe_muddy_corridor_walls.png"

$props = New-LayerBitmap $layerW $layerH $true
$pg = $props.Graphics
foreach ($blocker in $sliceBlockers) {
    Draw-Rubble $pg $blocker.rect
}
Draw-Lamp $pg 620 2830
Draw-Lamp $pg 900 2430
Draw-Lamp $pg 930 1748
Draw-Lamp $pg 300 2110

$potBrush = New-Brush 225 116 77 42
$potPen = New-PenColor 180 180 130 78 2.0
foreach ($point in @(
    @{X=850.0;Y=2150.0}, @{X=830.0;Y=2195.0}, @{X=885.0;Y=2190.0},
    @{X=720.0;Y=2475.0}, @{X=770.0;Y=2485.0}, @{X=845.0;Y=2765.0}
)) {
    $x = [single]($point.X - $slice.X)
    $y = [single]($point.Y - $slice.Y)
    $pg.FillEllipse($potBrush, $x - 13, $y - 15, 26, 30)
    $pg.DrawEllipse($potPen, $x - 13, $y - 15, 26, 30)
}
Save-Layer $props "huanghe_muddy_corridor_props.png"

$front = New-LayerBitmap $layerW $layerH $true
$og = $front.Graphics
$lintel = New-Brush 150 5 6 5
$thinLight = New-Brush 105 154 129 74
foreach ($room in $sliceRooms) {
    $r = $room.rect
    $edge = @{
        X = $r.X
        Y = $r.Y - 4.0
        W = $r.W
        H = 22.0
    }
    Draw-LocalRect $og $edge $lintel
    $highlight = @{
        X = $r.X + 10.0
        Y = $r.Y + 16.0
        W = $r.W - 20.0
        H = 2.0
    }
    Draw-LocalRect $og $highlight $thinLight
}
foreach ($door in $sliceDoors) {
    $r = $door.rect
    $cap = @{
        X = $r.X - 10.0
        Y = $r.Y - 10.0
        W = $r.W + 20.0
        H = 20.0
    }
    Draw-LocalRect $og $cap $lintel
}
Save-Layer $front "huanghe_muddy_corridor_foreground.png"

Write-Host "Generated Huanghe modular art assets in $outDir"
