<#
    ORQUESTADOR PACO - Generador de datos de ejemplo
    --------------------------------------------------------------------------
    Escribe data/powerbi-ejemplo.json con la misma estructura que
    data-real/powerbi.json (ver tools/actualizar-powerbi.ps1), pero con cifras
    FICTICIAS generadas con una semilla fija. No se conecta a nada.

    Sirve para probar los modulos sin acceso a Power BI:
        http://localhost:8080/?ejemplo=1

    Uso:
        powershell -ExecutionPolicy Bypass -File tools\generar-ejemplo.ps1

    Este archivo va solo en ASCII a proposito (Windows PowerShell 5.1).
#>

param(
    [string]$Salida = (Join-Path $PSScriptRoot '..\data\powerbi-ejemplo.json')
)

$ErrorActionPreference = 'Stop'
$inv   = [Globalization.CultureInfo]::InvariantCulture
$rnd   = New-Object System.Random 20261015
$corte = [datetime]::ParseExact('2026-10-15', 'yyyy-MM-dd', $inv)
$desde = [datetime]::ParseExact('2024-10-01', 'yyyy-MM-dd', $inv)

function Iso([datetime]$d) { $d.ToString('yyyy-MM-dd', $inv) }
function Ruido([double]$lo, [double]$hi) { $lo + ($hi - $lo) * $rnd.NextDouble() }
function Estacion([datetime]$d) { 1 + 0.10 * [Math]::Sin(2 * [Math]::PI * $d.DayOfYear / 365) }
function Crecimiento([datetime]$d) { 1 + 0.08 * ($d.Year - 2024) }
function Texto([string]$s) { '"' + $s.Replace('\', '\\').Replace('"', '\"') + '"' }
function Entero([double]$n) { ([long][Math]::Round($n)).ToString($inv) }

# Sociedades de ejemplo. Una queda sin datos recientes para probar ese aviso.
$empresas = @(
    @{ n = 'Minera TX';        base = 40e6;  mg = 0.30; rel = 0.60; hasta = $corte; dim = 'Planta'
       items = @('Planta Norte', 'Planta Sur', 'Planta Costa') },
    @{ n = 'Cementos TX';      base = 60e6;  mg = 0.25; rel = 0.20; hasta = $corte; dim = 'Segmento'
       items = @('Segmento A', 'Segmento B', 'Segmento C', 'Segmento D') },
    @{ n = 'Hormigones TX';    base = 250e6; mg = 0.22; rel = 0.05; hasta = $corte; dim = 'Planta'
       items = @('Planta Uno', 'Planta Dos', 'Planta Tres', 'Planta Cuatro', 'Planta sin costo cargado') },
    @{ n = 'Distribuidora TX'; base = 30e6;  mg = 0.15; rel = 0.00; dim = 'Familia'
       hasta = [datetime]::ParseExact('2026-08-31', 'yyyy-MM-dd', $inv)
       items = @('Familia A', 'Familia B', 'Familia C', 'Familia D', 'Familia E', 'Familia F') },
    @{ n = 'Morteros TX';      base = 120e6; mg = 0.35; rel = 0.10; hasta = $corte; dim = 'Planta'
       items = @('Planta A', 'Planta B', 'Planta C', 'Planta D') }
)

# ---- Filas diarias: [fecha, empresa, venta, costo, ventaRelacionadas] ----
$filas = New-Object System.Collections.Generic.List[string]
$acum  = @{}
for ($i = 0; $i -lt $empresas.Count; $i++) { $acum[$i] = @{ v = 0.0; c = 0.0; vp = 0.0; cp = 0.0; mes = 0.0 } }

for ($d = $desde; $d -le $corte; $d = $d.AddDays(1)) {
    if ($d.DayOfWeek -eq 'Sunday') { continue }
    $dia = if ($d.DayOfWeek -eq 'Saturday') { 0.3 } else { 1.0 }
    for ($i = 0; $i -lt $empresas.Count; $i++) {
        $e = $empresas[$i]
        if ($d -gt $e.hasta) { continue }
        $v = [Math]::Round($e.base * $dia * (Estacion $d) * (Crecimiento $d) * (Ruido 0.8 1.2))
        $c = [Math]::Round($v * (1 - $e.mg * (Ruido 0.9 1.1)))
        $r = [Math]::Round($v * $e.rel)
        $filas.Add('["' + (Iso $d) + '",' + $i + ',' + (Entero $v) + ',' + (Entero $c) + ',' + (Entero $r) + ']')

        $a = $acum[$i]; $h = $e.hasta
        if ($d.Year -eq $h.Year) { $a.v += $v; $a.c += $c }
        if ($d.Year -eq $h.Year - 1 -and $d -le $h.AddYears(-1)) { $a.vp += $v; $a.cp += $c }
        if ($d.Year -eq $corte.Year -and $d.Month -eq $corte.Month) { $a.mes += $v }
    }
}

# ---- Proyeccion de cierre del mes (solo sociedades al dia) ----
$diasMes = [datetime]::DaysInMonth($corte.Year, $corte.Month)
$proy = @()
for ($i = 0; $i -lt $empresas.Count; $i++) {
    if ($empresas[$i].hasta -eq $corte) {
        $proy += (Texto $empresas[$i].n) + ':' + (Entero ($acum[$i].mes * $diasMes / $corte.Day))
    }
}

# ---- Detalle por sociedad: desglose y clientes [nombre, venta, costo, ventaAnt, costoAnt] ----
function Reparto([string[]]$nombres, [double[]]$pesos, [double]$parte, $a, [string]$sinCosto) {
    $total = ($pesos | Measure-Object -Sum).Sum
    $out = @()
    for ($k = 0; $k -lt $nombres.Count; $k++) {
        $w  = $parte * $pesos[$k] / $total
        $fv = Ruido 0.9 1.1; $fc = Ruido 0.95 1.05
        $v  = $a.v * $w;  $c  = $a.c * $w * $fc
        $vp = $a.vp * $w * $fv; $cp = $a.cp * $w * $fv
        if ($nombres[$k] -eq $sinCosto) { $c = $v * 0.01; $vp = 0; $cp = 0 }
        $out += '[' + (Texto $nombres[$k]) + ',' + (Entero $v) + ',' + (Entero $c) + ',' + (Entero $vp) + ',' + (Entero $cp) + ']'
    }
    return ($out -join ',')
}

$soc = @()
for ($i = 0; $i -lt $empresas.Count; $i++) {
    $e = $empresas[$i]; $a = $acum[$i]
    $pesos = @(); for ($k = 0; $k -lt $e.items.Count; $k++) { $pesos += ($e.items.Count - $k) }
    $cli = @(); $pc = @()
    for ($k = 1; $k -le 15; $k++) { $cli += ('Cliente de ejemplo ' + $k.ToString('00')); $pc += (1.0 / $k) }
    $soc += (Texto $e.n) + ':{"corte":"' + (Iso $e.hasta) + '","dimension":"' + $e.dim + '",' +
            '"desglose":[' + (Reparto $e.items $pesos 1.0 $a 'Planta sin costo cargado') + '],' +
            '"clientes":[' + (Reparto $cli $pc 0.7 $a '') + ']}'
}

# ---- Linea Adhesivos: filas diarias [fecha, venta, costo] y familias ----
$adhFilas = New-Object System.Collections.Generic.List[string]
$ad = @{ v = 0.0; c = 0.0; vp = 0.0; cp = 0.0 }
$adhDesde = [datetime]::ParseExact('2024-10-01', 'yyyy-MM-dd', $inv)
for ($d = $adhDesde; $d -le $corte; $d = $d.AddDays(1)) {
    if ($d.DayOfWeek -eq 'Sunday' -or $d.DayOfWeek -eq 'Saturday') { continue }
    $mg = if ($d.Year -ge 2026) { 0.33 } else { 0.37 }
    $v = [Math]::Round(6e6 * (Estacion $d) * (Crecimiento $d) * (Ruido 0.7 1.3))
    $c = [Math]::Round($v * (1 - $mg * (Ruido 0.9 1.1)))
    $adhFilas.Add('["' + (Iso $d) + '",' + (Entero $v) + ',' + (Entero $c) + ']')
    if ($d.Year -eq $corte.Year) { $ad.v += $v; $ad.c += $c }
    if ($d.Year -eq $corte.Year - 1 -and $d -le $corte.AddYears(-1)) { $ad.vp += $v; $ad.cp += $c }
}
$adhGrupos = Reparto @('Familia de ejemplo 1', 'Familia de ejemplo 2', 'Familia de ejemplo 3', 'Familia de ejemplo 4', 'Familia de ejemplo 5') `
                     @(5, 4, 3, 2, 1) 1.0 $ad ''

# ---- Produccion de Hormigones: mensual [anio, mes, m3, presupuesto] y plantas [planta, zona, anio, mes, m3] ----
$plantas = @( @('Planta Uno', 'Zona Norte', 0.4), @('Planta Dos', 'Zona Centro', 0.3),
              @('Planta Tres', 'Zona Centro', 0.2), @('Planta Cuatro', 'Zona Sur', 0.1) )
$mensual = @(); $porPlanta = @(); $mismosDias = 0
foreach ($anio in 2025, 2026) {
    for ($mes = 1; $mes -le 12; $mes++) {
        if ($anio -eq $corte.Year -and $mes -gt $corte.Month) { break }
        $ref = New-Object datetime $anio, $mes, 15
        $pres = [Math]::Round(48000 * (Crecimiento $ref) * (Estacion $ref))
        $m3 = 0
        foreach ($p in $plantas) {
            $x = [Math]::Round(50000 * $p[2] * (Crecimiento $ref) * (Estacion $ref) * (Ruido 0.85 1.15))
            if ($anio -eq $corte.Year -and $mes -eq $corte.Month) { $x = [Math]::Round($x * $corte.Day / $diasMes) }
            $m3 += $x
            $porPlanta += '[' + (Texto $p[0]) + ',' + (Texto $p[1]) + ',' + $anio + ',' + $mes + ',' + (Entero $x) + ']'
        }
        if ($anio -eq $corte.Year - 1 -and $mes -eq $corte.Month) { $mismosDias = [Math]::Round($m3 * $corte.Day / $diasMes) }
        $mensual += '[' + $anio + ',' + $mes + ',' + (Entero $m3) + ',' + (Entero $pres) + ']'
    }
}

# ---- Metas de Morteros: metas y ventas [anio, mes, planta, valor] ----
$pm = @( @('Planta A', 500e6, $true), @('Planta B', 300e6, $true), @('Planta C', 150e6, $true), @('Planta D', 80e6, $false) )
$metas = @(); $ventas = @()
foreach ($anio in 2025, 2026) {
    for ($mes = 1; $mes -le 12; $mes++) {
        $ref = New-Object datetime $anio, $mes, 15
        foreach ($p in $pm) {
            $meta = [Math]::Round($p[1] * (Crecimiento $ref) * (Estacion $ref))
            if ($p[2]) { $metas += '[' + $anio + ',' + $mes + ',' + (Texto $p[0]) + ',' + (Entero $meta) + ']' }
            if ($anio -eq $corte.Year -and $mes -gt $corte.Month) { continue }
            $lo = if ($p[0] -eq 'Planta C') { 0.70 } else { 0.90 }
            $v = $meta * (Ruido $lo ($lo + 0.3))
            if ($anio -eq $corte.Year -and $mes -eq $corte.Month) { $v = $v * $corte.Day / $diasMes }
            $ventas += '[' + $anio + ',' + $mes + ',' + (Texto $p[0]) + ',' + (Entero $v) + ']'
        }
    }
}

# ---- Salida ----
$c = Iso $corte
$nl = "`n"
$json = '{' + $nl +
  '"meta":{"ejemplo":true,"aviso":"Cifras ficticias generadas por tools/generar-ejemplo.ps1. No corresponden a ninguna empresa.",' +
    '"fuente":"Datos de ejemplo","areaTrabajo":"(ninguna)","modelo":"Datos de ejemplo",' +
    '"extraido":"' + $c + 'T00:00:00","corte":"' + $c + '","moneda":"CLP","unidad":"pesos",' +
    '"medidas":{"venta":"Venta de ejemplo","costo":"Costo de ejemplo","relacionadas":"Venta a relacionadas de ejemplo","proyeccion":"Proyeccion de ejemplo"},' +
    '"columnas":["fecha","empresa","venta","costo","ventaRelacionadas"]},' + $nl +
  '"empresas":[' + (($empresas | ForEach-Object { Texto $_.n }) -join ',') + '],' + $nl +
  '"proyeccionMes":{' + ($proy -join ',') + '},' + $nl +
  '"sociedades":{' + $nl + ($soc -join (',' + $nl)) + $nl + '},' + $nl +
  '"produccionHormigones":{"fuente":"Datos de ejemplo","corte":"' + $c + '","unidad":"m3","medidaPresupuesto":"Presupuesto de ejemplo",' +
    '"mesAnteriorMismosDias":' + (Entero $mismosDias) + ',' +
    '"columnasMensual":["anio","mes","m3","presupuesto"],"mensual":[' + ($mensual -join ',') + '],' + $nl +
    '"columnasPlantas":["planta","zona","anio","mes","m3"],"plantas":[' + ($porPlanta -join ',') + ']},' + $nl +
  '"metasMorteros":{"fuente":"Datos de ejemplo","corte":"' + $c + '",' +
    '"columnasMetas":["anio","mes","planta","meta"],"metas":[' + ($metas -join ',') + '],' + $nl +
    '"columnasVentas":["anio","mes","planta","venta"],"ventas":[' + ($ventas -join ',') + ']},' + $nl +
  '"adhesivos":{"definicion":"linea de ejemplo con cifras ficticias","corte":"' + $c + '",' +
    '"columnasFilas":["fecha","venta","costo"],"columnasGrupos":["familia","ventaAcum","costoAcum","ventaAcumAnterior","costoAcumAnterior"],' +
    '"grupos":[' + $adhGrupos + '],' + $nl +
    '"filas":[' + ($adhFilas -join ',') + ']},' + $nl +
  '"filas":[' + $nl + ($filas -join (',' + $nl)) + $nl + ']' + $nl + '}' + $nl

$ruta = [IO.Path]::GetFullPath($Salida)
[IO.File]::WriteAllText($ruta, $json, (New-Object System.Text.UTF8Encoding $false))
Write-Host ('Datos de ejemplo escritos en ' + $ruta + ' (' + $filas.Count + ' filas, corte ' + $c + ')')
