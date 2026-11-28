$ErrorActionPreference = "Stop"

$workspace = "c:\Users\Bodega\Documents\estudio"
$testImagePath = "$workspace\Logo_DuocUC.jpg"

if (-not (Test-Path $testImagePath)) {
    # Fallback si no existe la imagen
    Add-Type -AssemblyName System.Drawing
    $bmp = New-Object System.Drawing.Bitmap 100, 100
    $graphics = [System.Drawing.Graphics]::FromImage($bmp)
    $graphics.Clear([System.Drawing.Color]::Blue)
    $brush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::White)
    $font = New-Object System.Drawing.Font("Arial", 10)
    $graphics.DrawString("AWS Test", $font, $brush, 10, 40)
    $graphics.Dispose()
    $bmp.Save($testImagePath, [System.Drawing.Imaging.ImageFormat]::Jpeg)
    $bmp.Dispose()
}

Write-Host "Usando imagen de prueba: $testImagePath"

# 1. Enviar solicitud POST /upload
$uploadUrl = "https://oixu8nzmi7.execute-api.us-east-1.amazonaws.com/prod/upload"
Write-Host "Enviando POST a $uploadUrl..."

$imageBytes = [System.IO.File]::ReadAllBytes($testImagePath)
$imageText = [System.Convert]::ToBase64String($imageBytes)

# Probar envio directo de la imagen
$response = Invoke-RestMethod -Uri $uploadUrl -Method Post -Body $imageText -ContentType "application/octet-stream"
Write-Host "Respuesta de Upload:"
$response | ConvertTo-Json

# Extraer el image_id de la URL retornada
$imageUrl = $response.url
$fileName = $imageUrl.Substring($imageUrl.LastIndexOf('/') + 1)
$imageId = $fileName.Replace(".jpg", "")

Write-Host "`n>>> Image ID obtenido: $imageId"

# 2. Enviar solicitud GET /metadata/{image_id}
$metadataUrl = "https://oixu8nzmi7.execute-api.us-east-1.amazonaws.com/prod/metadata/$imageId"
Write-Host "Enviando GET a $metadataUrl..."

$metadataResponse = Invoke-RestMethod -Uri $metadataUrl -Method Get
Write-Host "Respuesta de Metadata:"
$metadataResponse | ConvertTo-Json
