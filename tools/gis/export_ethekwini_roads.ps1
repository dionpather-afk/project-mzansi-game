# Project Mzansi – eThekwini Roads GIS research export
# Requires Windows PowerShell 5.1+ or PowerShell 7+. No paid software or API key.
# Downloads public road features for LOCAL RESEARCH ONLY. Check reuse terms before shipping
# any source or derived geometry in a commercial game.

[CmdletBinding()]
param(
    [string]$OutputDirectory = (Join-Path $PSScriptRoot "..\..\data\gis\ethekwini"),
    [int]$PageSize = 500
)

$ErrorActionPreference = "Stop"
$service = "https://gis.durban.gov.za/server/rest/services/WebViewers/EXT_Cadastral_Services_Publisher/MapServer"
$roadsLayer = "$service/3"
$accessedAt = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")

$regions = @(
    @{
        Name = "CBD_Cato_Manor"
        Where = "SUBURB IN ('CBD','NORTH BEACH','SOUTH BEACH','POINT','DURBAN BEACH FRONT','WARWICK','CATO MANOR','BONELA','WIGGINS')"
        Purpose = "Selected municipal suburb records covering the CBD, beachfront, Point and initial Cato Manor localities."
    },
    @{
        Name = "KwaMashu_Bridge_City"
        Where = "DISTRICT = 'KWAMASHU'"
        Purpose = "All road features assigned to the municipal KwaMashu district, including Bridge City."
    },
    @{
        Name = "Umlazi"
        Where = "DISTRICT = 'UMLAZI'"
        Purpose = "All road features assigned to the municipal Umlazi district."
    }
)

if ($PageSize -lt 1 -or $PageSize -gt 1000) {
    throw "PageSize must be between 1 and 1000."
}

New-Item -ItemType Directory -Force -Path $OutputDirectory | Out-Null

function Invoke-ArcGisGet {
    param([string]$Uri)
    Invoke-RestMethod -Method Get -Uri $Uri -TimeoutSec 120
}

function Get-RoadCount {
    param([string]$WhereClause)
    $uri = "$roadsLayer/query?where=$([uri]::EscapeDataString($WhereClause))&returnCountOnly=true&f=pjson"
    $response = Invoke-ArcGisGet -Uri $uri
    if ($null -eq $response.count) {
        throw "The GIS service did not return a feature count. Response: $($response | ConvertTo-Json -Depth 10)"
    }
    return [int]$response.count
}

foreach ($region in $regions) {
    Write-Host ""
    Write-Host "Region: $($region.Name)"
    Write-Host "Filter: $($region.Where)"

    $expectedCount = Get-RoadCount -WhereClause $region.Where
    Write-Host "Municipal service reports $expectedCount matching road features."

    $features = [System.Collections.Generic.List[object]]::new()
    $offset = 0

    while ($offset -lt $expectedCount) {
        $body = @{
            where = $region.Where
            outFields = "OBJECTID,ROAD_ID,ROAD_NAME,ROAD_TYPE,ROAD_LABEL,ALT_NAME,SUBURB,DISTRICT,PLAN_UNIT,PU_CLUSTER,ROAD_STAT,LENGTH_M,GlobalID"
            returnGeometry = "true"
            outSR = "4326"
            resultOffset = "$offset"
            resultRecordCount = "$PageSize"
            orderByFields = "OBJECTID ASC"
            f = "geojson"
        }

        $page = Invoke-RestMethod -Method Post -Uri "$roadsLayer/query" -Body $body -ContentType "application/x-www-form-urlencoded" -TimeoutSec 180

        if ($null -eq $page.features -or $page.features.Count -eq 0) {
            break
        }

        foreach ($feature in $page.features) {
            if ($null -eq $feature.geometry) {
                throw "A returned feature has no geometry. Region: $($region.Name), offset: $offset"
            }
            if ($feature.geometry.type -notin @("LineString", "MultiLineString")) {
                throw "Unexpected geometry type '$($feature.geometry.type)' in $($region.Name)."
            }
            if ($null -eq $feature.geometry.coordinates -or $feature.geometry.coordinates.Count -eq 0) {
                throw "A returned road feature has empty coordinates. Region: $($region.Name), offset: $offset"
            }
            $features.Add($feature)
        }

        $received = $page.features.Count
        Write-Host "Downloaded $($features.Count) of $expectedCount features..."
        $offset += $received

        if ($received -lt $PageSize) {
            break
        }
    }

    if ($features.Count -ne $expectedCount) {
        throw "Count mismatch for $($region.Name): service count $expectedCount, downloaded $($features.Count). Do not treat this export as complete."
    }

    $collection = [ordered]@{
        type = "FeatureCollection"
        name = $region.Name
        features = @($features.ToArray())
    }

    $geoJsonPath = Join-Path $OutputDirectory "$($region.Name).geojson"
    $collection | ConvertTo-Json -Depth 100 | Set-Content -Path $geoJsonPath -Encoding UTF8

    $metadata = [ordered]@{
        dataset = $region.Name
        source = $roadsLayer
        sourceLayer = "Roads (layer 3)"
        sourceGeometry = "esriGeometryPolyline"
        sourceSpatialReference = "WG31 / Hartebeesthoek 1994 (as declared in the layer WKT; confirm EPSG mapping before production conversion)"
        requestedOutputSpatialReference = "EPSG:4326"
        whereClause = $region.Where
        purpose = $region.Purpose
        serviceFeatureCount = $expectedCount
        downloadedFeatureCount = $features.Count
        geometryTypes = @($features | ForEach-Object { $_.geometry.type } | Sort-Object -Unique)
        accessedAtUtc = $accessedAt
        exportStatus = "Count matched; geometry presence and type checked. Geographic connectivity and positional accuracy still require GIS review."
        licenceStatus = "UNCONFIRMED – internal research only; obtain written reuse permission or establish a compliant alternative before commercial distribution."
    }

    $metadataPath = Join-Path $OutputDirectory "$($region.Name).metadata.json"
    $metadata | ConvertTo-Json -Depth 20 | Set-Content -Path $metadataPath -Encoding UTF8

    Write-Host "Saved: $geoJsonPath"
    Write-Host "Saved: $metadataPath"
    Write-Host "Count and basic geometry checks passed for $($region.Name)."
}

Write-Host ""
Write-Host "GIS research export finished. These files are NOT approved for commercial redistribution."
Write-Host "Review geometry, locality, junction continuity, CRS transformation and licensing before use."
