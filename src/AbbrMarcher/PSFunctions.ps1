function Get-WindowsAlias {
    $aliases = [System.Collections.Generic.Dictionary[string, string]]::new([System.StringComparer]::InvariantCultureIgnoreCase)
    $windowsAliases = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'Defaults/Windows.json') -Raw -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop
    foreach ($property in $windowsAliases.PSObject.Properties) {
        $aliases.Add($property.Name, $property.Value)
    }

    return ,$aliases
}

function Get-CurrentAlias {
    $aliases = [System.Collections.Generic.Dictionary[string, string]]::new([System.StringComparer]::InvariantCultureIgnoreCase)
    foreach ($alias in Get-Alias) {
        $aliases[$alias.Name] = $alias.Definition
    }

    return ,$aliases
}
