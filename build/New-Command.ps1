<#
.NOTES
    Copyright 1990-2027 Celerium

    NAME: New-Command.ps1
    Type: PowerShell

        AUTHOR:  David Schulte
        DATE:    2026-11-21
        EMAIL:   celerium@Celerium.org

    TODO:

.SYNOPSIS
    Generates the public functions from the Datto BCDR OpenAPI spec

.DESCRIPTION
    The New-Command.ps1 script reads the Datto BCDR OpenAPI 3 json file (docs\DattoBCDR-<version>.json)
    and generates a public function for every endpoint in the spec

    - GET endpoints are generated as Get- functions
    - POST endpoints are generated as New- functions
    - PUT & PATCH endpoints are generated as Set- functions
    - DELETE endpoints are generated as Remove- functions
      (a PUT & PATCH of the same path get the method added to the name)
    - An endpoint & its single item endpoint (/device & /device/{serialNumber}) with the same method
      are combined into one function that uses the parameter sets 'List' & 'ById'
    - The $FunctionNameMap table defines the function name (& parameter set) of an endpoint. It keeps the
      function names of the hand written 1.x versions of the module & combines endpoints that do not share
      a path, such as /v1/bcdr/agent & /v1/bcdr/device/{serialNumber}/asset/agent
    - The properties of a flat JSON request body are generated as parameters (-SeatType, -ActionType, etc.)
    - Endpoints that return binary data (screenshots) get an -OutFile parameter
    - Every function gets a -Raw parameter that returns the full response (pagination & data) and paged
      endpoints (_page) get an -AllResults parameter

    Every function that is not a read-only GET function is a "write" function. Write functions support
    -WhatIf & -Confirm (ConfirmImpact High)

    The script never deletes a file. Files in the Public folder that are no longer generated are moved to
    the archive folder (build\Archive\<date>) so nothing is lost

    The script also keeps the following files in sync with the generated functions:
        - Celerium.DattoBCDR.psd1 (NestedModules, FunctionsToExport, & AliasesToExport)
        - docs\endpoints.csv (every endpoint in the spec, regardless of method)

.PARAMETER ModuleName
    The name of the module to generate functions for

    Example: Celerium.DattoBCDR

.PARAMETER JsonSpec
    Path to the Datto BCDR OpenAPI json file

    By default the file in the docs folder is the newest (highest version) DattoBCDR-<version>.json file

.PARAMETER GithubPageUri
    Base uri of the GitHub pages site which is used for the help .LINK values

.EXAMPLE
    .\New-Command.ps1

    Regenerates every public function, the module manifest entries, & the endpoints.csv file

.EXAMPLE
    .\New-Command.ps1 -WhatIf

    Shows what would be generated without writing any files

.INPUTS
    N/A

.OUTPUTS
    N/A

.LINK
    https://celerium.org

#>

<############################################################################################
                                        Code
############################################################################################>
#Requires -Version 7.0

#Region     [ Parameters ]

[CmdletBinding(SupportsShouldProcess = $true)]
    param (
        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$ModuleName = 'Celerium.DattoBCDR',

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$JsonSpec,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$GithubPageUri = 'https://celerium.github.io/Celerium.DattoBCDR'
    )

#EndRegion  [ Parameters ]

Write-Verbose ''
Write-Verbose "START - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
Write-Verbose ''

$StartDate = Get-Date

#Region     [ Prerequisites ]

$RootPath       = Split-Path -Path $PSScriptRoot -Parent
$ModulePath     = Join-Path -Path $RootPath -ChildPath $ModuleName
$PublicPath     = Join-Path -Path $ModulePath -ChildPath 'Public'
$PrivatePath    = Join-Path -Path $ModulePath -ChildPath 'Private'
$ManifestPath   = Join-Path -Path $ModulePath -ChildPath "$ModuleName.psd1"
$CsvPath        = Join-Path -Path (Join-Path -Path $RootPath -ChildPath 'docs') -ChildPath 'endpoints.csv'
$ArchivePath    = Join-Path -Path (Join-Path -Path (Join-Path -Path $RootPath -ChildPath 'build') -ChildPath 'Archive') -ChildPath (Get-Date -Format 'yyyyMMdd-HHmmss')

if (-not $JsonSpec) {

    # The newest (highest version) DattoBCDR-<version>.json file in the docs folder is used
    $SpecFiles = @(Get-ChildItem -Path (Join-Path -Path $RootPath -ChildPath 'docs') -Filter 'DattoBCDR-*.json' -File -ErrorAction SilentlyContinue | ForEach-Object {
        $Text = $_.BaseName -replace '^DattoBCDR-v?', ''
        if ($Text -match '^\d+$') { $Text += '.0' }
        $Parsed = $null
        [PSCustomObject]@{ File = $_; Version = if ([System.Version]::TryParse($Text, [ref]$Parsed)) { $Parsed } else { [System.Version]'0.0' } }
    })

    if ($SpecFiles.Count) { $JsonSpec = ($SpecFiles | Sort-Object -Property Version, @{ Expression = { $_.File.LastWriteTime } } -Descending | Select-Object -First 1).File.FullName }
    else { $JsonSpec = Join-Path -Path (Join-Path -Path $RootPath -ChildPath 'docs') -ChildPath 'DattoBCDR-v1.json' }

}
if (-not (Test-Path -Path $JsonSpec -PathType Leaf)) { throw "The OpenAPI spec was not found at [ $JsonSpec ]" }

$Prefix = 'DattoBCDR'

# The function name (& parameter set) of an endpoint, endpoints that use the same function name are combined into one function
# Keeps the function names of the hand written 1.x versions of the module
$FunctionNameMap = @{
    'GET /v1/bcdr/agent'                                                    = @{ Name = 'Get-DattoBCDRAgent';               Set = 'List' }
    'GET /v1/bcdr/device/{serialNumber}/asset/agent'                        = @{ Name = 'Get-DattoBCDRAgent';               Set = 'BySerialNumber' }
    'GET /v1/bcdr/device'                                                   = @{ Name = 'Get-DattoBCDRDevice';              Set = 'List' }
    'GET /v1/bcdr/device/{serialNumber}'                                    = @{ Name = 'Get-DattoBCDRDevice';              Set = 'ById' }
    'GET /v1/bcdr/device/{serialNumber}/asset'                              = @{ Name = 'Get-DattoBCDRAsset';               Set = 'List' }
    'GET /v1/bcdr/device/{serialNumber}/asset/{volumeName}'                 = @{ Name = 'Get-DattoBCDRAsset';               Set = 'ById' }
    'GET /v1/bcdr/device/{serialNumber}/asset/{volumeName}/screenshot/latest' = @{ Name = 'Get-DattoBCDRAssetScreenshot';   Set = $null }
    'GET /v1/bcdr/device/{serialNumber}/asset/share'                        = @{ Name = 'Get-DattoBCDRShare';               Set = $null }
    'GET /v1/bcdr/device/{serialNumber}/alert'                              = @{ Name = 'Get-DattoBCDRAlert';               Set = $null }
    'GET /v1/bcdr/device/{serialNumber}/vm-restores'                        = @{ Name = 'Get-DattoBCDRVMRestore';           Set = $null }
    'GET /v1/report/activity-log'                                           = @{ Name = 'Get-DattoBCDRActivityLog';         Set = $null }
    'GET /v1/saas/domains'                                                  = @{ Name = 'Get-DattoBCDRSaaSDomain';          Set = $null }
    'GET /v1/saas/{saasCustomerId}/seats'                                   = @{ Name = 'Get-DattoBCDRSaaSSeat';            Set = $null }
    'GET /v1/saas/{saasCustomerId}/applications'                            = @{ Name = 'Get-DattoBCDRSaaSApplication';     Set = $null }
    'PUT /v1/saas/{saasCustomerId}/{externalSubscriptionId}/bulkSeatChange' = @{ Name = 'Set-DattoBCDRSaaSBulkSeatChange';  Set = $null }
    'GET /v1/dtc/assets'                                                    = @{ Name = 'Get-DattoBCDRDTCAsset';            Set = 'List' }
    'GET /v1/dtc/{clientId}/assets/{assetUuid}'                             = @{ Name = 'Get-DattoBCDRDTCAsset';            Set = 'ById' }
    'GET /v1/dtc/{clientId}/assets'                                         = @{ Name = 'Get-DattoBCDRDTCClientAsset';      Set = $null }
    'GET /v1/dtc/{clientId}/assets/{assetUuid}/screenshot/latest'           = @{ Name = 'Get-DattoBCDRDTCAssetScreenshot';  Set = $null }
    'PUT /v1/dtc/agent/{agentUuid}/bandwidth'                               = @{ Name = 'Set-DattoBCDRDTCBandwidth';        Set = $null }
    'GET /v1/dtc/rmm-templates'                                             = @{ Name = 'Get-DattoBCDRDTCRMMTemplate';      Set = $null }
    'GET /v1/dtc/storage-pool'                                              = @{ Name = 'Get-DattoBCDRDTCStoragePool';      Set = $null }
}

# Function aliases that keep the names of older functions working
$FunctionAliasMap = @{
    'Get-DattoBCDRAsset'    = @('Get-DattoBCDRVolume')
}

# Parameter aliases that keep the parameter names of older functions working, key = function|parameter
$ParameterAliasMap = @{
    'Set-DattoBCDRSaaSBulkSeatChange|Ids'   = @('RemoteId')
}

# Descriptions for parameters that the spec does not describe, key = api name
$ParameterHelpMap = @{
    'pauseWhileMetered'                 = 'Whether the backups of the agent are paused while the agent uses a metered connection'
    'maximumBandwidthInBits'            = 'The maximum bandwidth the agent can use in bits per second, $null removes the limit'
    'maximumThrottledBandwidthInBits'   = 'The maximum bandwidth the agent can use while it is throttled in bits per second, $null removes the limit'
    'seat_type'                         = 'The type of seat to change'
    'action_type'                       = 'The action to apply to the seats'
    'ids'                               = 'The remote IDs of the seats to change'
}

# Public functions that are used by the example scripts
$ExampleMap = @{
    'Get-DattoBCDRAgent'        = 'Get-DattoBCDRAgentReport'
    'Get-DattoBCDRDevice'       = 'Get-DattoBCDRDeviceReport'
    'Get-DattoBCDRAlert'        = 'Invoke-DeviceInventoryExample'
    'Get-DattoBCDRAsset'        = 'Invoke-DeviceInventoryExample'
}

# The page size that is used by -AllResults when -PerPage is not defined
$AllResultsPageSize = 500

$CommonParameters = 'Verbose','Debug','ErrorAction','WarningAction','InformationAction','ErrorVariable','WarningVariable','InformationVariable','OutVariable','OutBuffer','PipelineVariable','ProgressAction','WhatIf','Confirm','AllResults','Raw','OutFile'
$AutomaticVariables = 'Input','Args','This','Error','Host','Home','Pid','Pwd','Event','Sender','Matches','Profile','ForEach','Switch','PSItem','Null','True','False','Headers','Data'

$Utf8NoBom = [System.Text.UTF8Encoding]::new($false)

#EndRegion  [ Prerequisites ]

#Region     [ Helper Functions ]

function ConvertTo-PascalCase {
    param ([string]$Text)
    $Parts = $Text -split '[^A-Za-z0-9]+' | Where-Object { $_ }
    -join ($Parts | ForEach-Object { $_.Substring(0,1).ToUpper() + $_.Substring(1) })
}

function ConvertTo-HelpText {
    param ([string]$Text)

    if (-not $Text) { return '' }

    $Text = $Text -replace '(?i)<br\s*/?>', "`n"
    $Text = $Text -replace '(?i)</?(p|li|ul|ol|div|h\d|pre|table|tr|thead|tbody)(\s[^>]*)?/?>', "`n"
    $Text = $Text -replace '(?i)</?(b|i|u|a|span|code|strong|em|td|th)(\s[^>]*)?/?>', ''
    $Text = $Text -replace '&nbsp;', ' ' -replace '&lt;', '<' -replace '&gt;', '>' -replace '&quot;', '"' -replace '&#39;', "'" -replace '&amp;', '&'
    $Text = $Text -replace "[\u2018\u2019]", "'" -replace '[\u201C\u201D]', '"' -replace '[\u2013\u2014]', '-' -replace '\u2026', '...'
    $Text = $Text -replace '[^\x00-\x7F]', '?'
    $Text = $Text -replace '#>', '# >' -replace '<#', '< #'
    $Text = $Text -replace '`', "'"
    $Text = $Text -replace "`r", ''

    $Lines = foreach ($Line in ($Text -split "`n")) {
        $Line = $Line.Trim() -replace '\s{2,}', ' '
        # A leading .WORD would be read as a help keyword
        $Line -replace '^\.(?=[A-Za-z])', 'Note: .'
    }

    $Result = New-Object System.Collections.Generic.List[string]
    foreach ($Line in $Lines) {
        if ($Line -eq '' -and ($Result.Count -eq 0 -or $Result[$Result.Count - 1] -eq '')) { continue }
        $Result.Add($Line)
    }
    while ($Result.Count -gt 0 -and $Result[$Result.Count - 1] -eq '') { $Result.RemoveAt($Result.Count - 1) }

    return ($Result -join "`n")
}

function Format-HelpBlock {
    param ([string]$Text, [int]$Indent = 8)
    $Pad = ' ' * $Indent
    (($Text -split "`n") | ForEach-Object { if ($_ -eq '') { '' } else { $Pad + $_ } }) -join "`n"
}

function ConvertTo-CategoryName {
    param ([string]$Tag)

    $Map = @(
        @('^BCDR$',             'BCDR'),
        @('^Reporting$',        'Reporting'),
        @('^SaaS Protection$',  'SaaS'),
        @('^Direct-to-Cloud$',  'DTC')
    )

    foreach ($Entry in $Map) { if ($Tag -match $Entry[0]) { return $Entry[1] } }
    return (ConvertTo-PascalCase -Text $Tag)
}

function ConvertTo-FunctionNoun {
    param (
        [string]$Path,
        [bool]$InlineParameters
    )

    $Segments = $Path.Trim('/') -split '/'

    $Parts  = [System.Collections.Generic.List[string]]::new()

    $Last   = $Segments.Count - 1
    $Index  = 0
    $Previous = ''

    foreach ($Segment in $Segments) {

        if ($Segment -match '^\{(.+)\}$') {

            $ParamName = $Matches[1]
            if ($Index -eq $Last -or $InlineParameters) {
                if ($ParamName -match '(?i)^(.*[_-])?(id|fk)$' -and $Index -eq $Last) { $Parts.Add('ById') }
                else { $Parts.Add('By' + (ConvertTo-PascalCase -Text $ParamName)) }
            }

        }
        elseif ($Segment -match '^v\d+$' -and $Index -eq 0) { }
        else {

            $Pascal = ConvertTo-PascalCase -Text ($Segment -creplace '^get(?=[A-Z])', '')
            if ($Pascal -and $Pascal -ne $Previous) { $Parts.Add($Pascal) }
            $Previous = $Pascal

        }

        $Index++

    }

    return ($Parts -join '')
}

function Get-SampleValue {
    param ($Parameter)

    if ($Parameter.Enum) { return "'$($Parameter.Enum[0])'" }

    switch -Regex ($Parameter.PsType) {
        '^\[bool'       { return '$true' }
        '^\[(System\.Nullable\[)?int64'      { return '12345' }
        '^\[double'     { return '1' }
        '^\[datetime'   { return "'2026-01-01T00:00:00Z'" }
        '^\[hashtable'  { return '@{}' }
        '^\[object'     { return '@{}' }
    }

    if ($Parameter.ApiName -match '(?i)uuid') { return "'00000000-0000-0000-0000-000000000000'" }
    if ($Parameter.ApiName -match '(?i)serial') { return "'ABC123ABC1'" }
    if ($Parameter.ApiName -match '(?i)volume') { return "'C'" }
    if ($Parameter.ApiName -match '(?i)id(s)?$') { return "'1234567890'" }

    return "'Example'"
}

function Get-OrdinalSortedItem {
    # Culture independent sorting so that Windows, Linux, & macOS generate identical files
    param (
        [object[]]$Items,
        [scriptblock]$Key = { $_ }
    )

    if ($Items.Count -le 1) { return $Items }

    $Keys   = [string[]]@($Items | ForEach-Object { "$(& $Key)" })
    $Order  = [int[]]@(0..($Items.Count - 1))
    [System.Array]::Sort($Keys, $Order, [System.StringComparer]::Ordinal)

    return @($Order | ForEach-Object { $Items[$_] })
}

function Resolve-SchemaRef {
    # Follows a $ref (such as #/components/schemas/Device) to the object it points to
    param ($Schema)

    $Depth = 0
    while ($Schema -and $Schema -is [System.Collections.IDictionary] -and $Schema.Contains('$ref') -and $Depth -lt 10) {

        $Target = $Spec
        foreach ($Part in ($Schema['$ref'] -replace '^#/', '' -split '/')) {
            if ($Target -is [System.Collections.IDictionary] -and $Target.Contains($Part)) { $Target = $Target[$Part] } else { return $null }
        }

        $Schema = $Target
        $Depth++

    }

    return $Schema
}

function Get-RequestBody {
    # Returns the json schema of the request body of an operation
    param ($Operation)

    $Body = Resolve-SchemaRef -Schema $Operation.requestBody
    if (-not $Body) { return $null }

    $Content = $Body.content
    $Media   = if ($Content -and $Content.Contains('application/json')) { $Content['application/json'] } elseif ($Content -and $Content.Count) { $Content[@($Content.Keys)[0]] }

    return [PSCustomObject]@{
        Required    = [bool]$Body.required
        Description = $Body.description
        Schema      = Resolve-SchemaRef -Schema $Media.schema
    }
}

function Get-BodyHelp {
    # Lists the top level properties of a request body so that the -Data parameter is documented
    param ($Body)

    $Schema = $Body.Schema
    $Lines  = [System.Collections.Generic.List[string]]::new()

    if ($Schema -and $Schema.properties) {

        foreach ($Name in (Get-OrdinalSortedItem -Items @($Schema.properties.Keys) | Select-Object -First 30)) {

            $Property   = Resolve-SchemaRef -Schema $Schema.properties[$Name]
            $Type       = if ($Property.type) { $Property.type } elseif ($Property.properties) { 'object' } else { 'any' }
            $Text       = (ConvertTo-HelpText -Text $Property.description) -split "`n" | Select-Object -First 1
            if ($Text.Length -gt 160) { $Text = $Text.Substring(0, 157) + '...' }

            $Lines.Add("- $Name ($Type)$(if ($Text) { ' - ' + $Text })")

        }

    }

    return ($Lines -join "`n")
}

function Get-WriteVerb {
    # GET = Get, POST = New, PUT\PATCH = Set, DELETE = Remove
    param (
        [string]$Method
    )

    switch ($Method) {
        'POST'      { return 'New' }
        'DELETE'    { return 'Remove' }
        default     { return 'Set' }
    }
}

function ConvertTo-PsType {
    # Converts an OpenAPI schema type to a PowerShell type
    param ($Schema)

    $Type   = $Schema.type
    $Format = $Schema.format
    $Items  = Resolve-SchemaRef -Schema $Schema.items

    switch ($Type) {
        'integer'   { return '[int64]' }
        'number'    { return '[double]' }
        'boolean'   { return '[bool]' }
        'object'    { return '[hashtable]' }
        'array'     {
            switch ($Items.type) {
                'integer'   { return '[int64[]]' }
                'number'    { return '[double[]]' }
                'boolean'   { return '[bool[]]' }
                default     { return '[string[]]' }
            }
        }
        default     { if ($Format -eq 'date-time') { return '[datetime]' } else { return '[string]' } }
    }
}

function Get-SchemaEnum {
    param ($Schema)

    $Items  = Resolve-SchemaRef -Schema $Schema.items
    $Enum   = if ($Schema.type -eq 'array') { $Items.enum } else { $Schema.enum }
    $Enum   = @($Enum | Where-Object { $null -ne $_ } | ForEach-Object { "$_" } | Select-Object -Unique)
    if ($Enum.Count -gt 0 -and ($Enum | Where-Object { $_ -match "[\r\n]" })) { $Enum = @() }

    return ,$Enum
}

function Test-FlatBody {
    # A request body is generated as parameters when it is an object with only simple properties
    param ($Body)

    $Schema = $Body.Schema
    if (-not $Schema -or -not $Schema.properties -or $Schema.properties.Count -eq 0) { return $false }

    foreach ($Name in $Schema.properties.Keys) {
        $Property = Resolve-SchemaRef -Schema $Schema.properties[$Name]
        if ($Property.type -notin 'string', 'integer', 'number', 'boolean', 'array') { return $false }
        if ($Property.type -eq 'array' -and (Resolve-SchemaRef -Schema $Property.items).type -notin 'string', 'integer', 'number', 'boolean') { return $false }
    }

    return $true
}

function Get-ParameterModel {
    param (
        $Operation,
        [string]$Path
    )

    $Parameters = [System.Collections.Generic.List[object]]::new()

    foreach ($Parameter in @($Operation.parameters)) {

        $Parameter = Resolve-SchemaRef -Schema $Parameter
        if ($null -eq $Parameter) { continue }

        $ApiName    = $Parameter.name
        $In         = $Parameter.in
        $Schema     = Resolve-SchemaRef -Schema $Parameter.schema

        $Name = ConvertTo-PascalCase -Text $ApiName

        if ($In -eq 'query' -and ($CommonParameters -contains $Name -or $AutomaticVariables -contains $Name)) { $Name = $Name + 'Value' }

        $PsType = ConvertTo-PsType -Schema $Schema
        $Enum   = Get-SchemaEnum -Schema $Schema

        $Min = $Schema.minimum
        $Max = $Schema.maximum
        $UseRange = ($PsType -in '[int64]','[int64[]]') -and ($null -ne $Min) -and ($null -ne $Max) -and ("$Min" -match '^-?\d+$') -and ("$Max" -match '^-?\d+$')

        $Description = ConvertTo-HelpText -Text $Parameter.description
        if (-not $Description -and $ParameterHelpMap.ContainsKey($ApiName)) { $Description = $ParameterHelpMap[$ApiName] }
        if (-not $Description) {
            $Description = switch ($ApiName) {
                '_page'     { 'Defines the page number to return' }
                '_perPage'  { 'Defines the number of items to return with each page' }
                default     { "Defines the $ApiName value" }
            }
        }
        if ($null -ne $Schema.default -and "$($Schema.default)" -ne '') { $Description += "`n`nDefault value: $($Schema.default)" }

        $Parameters.Add([PSCustomObject]@{
            Name        = $Name
            ApiName     = $ApiName
            In          = $In
            PsType      = $PsType
            Mandatory   = ($In -eq 'path') -or ($Parameter.required -eq $true)
            Enum        = $Enum
            Range       = if ($UseRange) { @($Min, $Max) } else { $null }
            Description = $Description
        })

    }

    $RequestBody = Get-RequestBody -Operation $Operation
    if ($RequestBody -and (Test-FlatBody -Body $RequestBody)) {

        # Every property of a flat request body is a parameter
        $Required = @($RequestBody.Schema.required)

        foreach ($ApiName in (Get-OrdinalSortedItem -Items @($RequestBody.Schema.properties.Keys))) {

            $Property       = Resolve-SchemaRef -Schema $RequestBody.Schema.properties[$ApiName]
            $Description    = ConvertTo-HelpText -Text $Property.description
            if (-not $Description -and $ParameterHelpMap.ContainsKey($ApiName)) { $Description = $ParameterHelpMap[$ApiName] }
            if (-not $Description) { $Description = "Defines the $ApiName property of the request body" }

            # A nullable number can be sent as null, such as a bandwidth limit that is removed
            $PsType = ConvertTo-PsType -Schema $Property
            if ($Property.nullable -eq $true -and $PsType -in '[int64]', '[double]') { $PsType = "[System.Nullable[$($PsType.Trim('[]'))]]" }

            $Parameters.Add([PSCustomObject]@{
                Name        = ConvertTo-PascalCase -Text $ApiName
                ApiName     = $ApiName
                In          = 'body'
                PsType      = $PsType
                Mandatory   = $Required -contains $ApiName
                Enum        = Get-SchemaEnum -Schema $Property
                Range       = $null
                Description = $Description
            })

        }

    }
    elseif ($RequestBody) {

        $Description = "Defines the request body. Accepts a hashtable, an object, or a JSON string"
        $BodyDescription = ConvertTo-HelpText -Text $RequestBody.Description
        if ($BodyDescription) { $Description += "`n`n$BodyDescription" }
        $BodyHelp = Get-BodyHelp -Body $RequestBody
        if ($BodyHelp) { $Description += "`n`nBody properties:`n$BodyHelp" }

        $Parameters.Add([PSCustomObject]@{
            Name        = 'Data'
            ApiName     = $null
            In          = 'data'
            PsType      = '[object]'
            # A write request without a body changes nothing
            Mandatory   = $true
            Enum        = @()
            Range       = $null
            Description = $Description
        })

    }

    # A path parameter that the spec does not declare
    foreach ($PathName in ([regex]::Matches($Path, '\{([^}]+)\}') | ForEach-Object { $_.Groups[1].Value })) {
        if (-not ($Parameters | Where-Object { $_.In -eq 'path' -and $_.ApiName -eq $PathName })) {
            $Parameters.Add([PSCustomObject]@{
                Name        = ConvertTo-PascalCase -Text $PathName
                ApiName     = $PathName
                In          = 'path'
                PsType      = '[string]'
                Mandatory   = $true
                Enum        = @()
                Range       = $null
                Description = "Defines the $PathName value"
            })
        }
    }

    $PathParameters = @($Parameters | Where-Object In -eq 'path')

    # A query or body parameter that shares its name with a path parameter is renamed
    foreach ($Parameter in ($Parameters | Where-Object { $_.In -ne 'path' })) {
        if ($PathParameters | Where-Object { $_.Name -ieq $Parameter.Name }) { $Parameter.Name = $Parameter.Name + 'Filter' }
    }

    $Header     = @($Parameters | Where-Object In -eq 'header')
    $Body       = @($Parameters | Where-Object { $_.In -in 'body', 'data' })
    $Query      = @(Get-OrdinalSortedItem -Items @($Parameters | Where-Object In -eq 'query') -Key { $_.Name.ToLowerInvariant() })

    # Binary responses (such as screenshots) can be saved to a file
    $Success    = $Operation.responses['200']
    $IsBinary   = [bool]($Success -and $Success.content -and ($Success.content.Keys | Where-Object { $_ -match '^image/|octet-stream' }))

    return [PSCustomObject]@{
        PathParameters      = $PathParameters
        HeaderParameters    = $Header
        BodyParameters      = $Body
        QueryParameters     = $Query
        HasPaging           = [bool]($Query | Where-Object { $_.ApiName -eq '_page' })
        HasPerPage          = [bool]($Query | Where-Object { $_.ApiName -eq '_perPage' })
        IsBinary            = $IsBinary
        RenamedParameters   = @($Query | Where-Object { ($_.Name.Substring(0,1).ToLowerInvariant() + $_.Name.Substring(1)) -cne $_.ApiName })
        OrderedParameters   = @(
                                $PathParameters
                                $Header | Where-Object Mandatory
                                $Body | Where-Object Mandatory
                                $Query | Where-Object Mandatory
                                $Body | Where-Object { -not $_.Mandatory }
                                $Query | Where-Object { -not $_.Mandatory }
                                $Header | Where-Object { -not $_.Mandatory }
                            ) | Where-Object { $_ }
    }
}

function Get-MemberCode {
    # Creates the code that builds the request for one endpoint of a function
    param (
        $Member,
        [string]$Pad
    )

    $Model      = $Member.Model
    $Endpoint   = $Member.Endpoint
    $Lines      = [System.Collections.Generic.List[string]]::new()

    $UriTemplate = $Endpoint.Path
    foreach ($PathParameter in $Model.PathParameters) {
        $UriTemplate = $UriTemplate.Replace("{$($PathParameter.ApiName)}", "`$([System.Uri]::EscapeDataString(`$$($PathParameter.Name)))")
    }
    $Lines.Add("$Pad`$ResourceUri = `"$UriTemplate`"")

    $ExcludeNames = @($Model.PathParameters + $Model.HeaderParameters + $Model.BodyParameters | ForEach-Object { "'$($_.Name)'" })
    $UriCall = "$Pad`$UriParameters = Get-$($Prefix)UriParameter -BoundParameter `$PSBoundParameters"
    if ($ExcludeNames.Count) { $UriCall += " -Exclude $($ExcludeNames -join ', ')" }
    if ($Model.RenamedParameters.Count) {
        $UriCall += " -NameMap @{ $(($Model.RenamedParameters | ForEach-Object { "'$($_.Name)' = '$($_.ApiName)'" }) -join '; ') }"
    }
    $Lines.Add($UriCall)

    if ($Model.HasPaging -and $Model.HasPerPage) {
        $Lines.Add("${Pad}if (`$AllResults -and -not `$PSBoundParameters.ContainsKey('PerPage')) { `$UriParameters['_perPage'] = $AllResultsPageSize }")
    }

    foreach ($HeaderParameter in $Model.HeaderParameters) {
        $Lines.Add("${Pad}if (`$PSBoundParameters.ContainsKey('$($HeaderParameter.Name)')) { `$RequestHeaders['$($HeaderParameter.ApiName)'] = `$$($HeaderParameter.Name) }")
    }

    foreach ($BodyParameter in $Model.BodyParameters) {
        if ($BodyParameter.In -eq 'data') {
            $Lines.Add("${Pad}if (`$PSBoundParameters.ContainsKey('Data')) { `$HasData = `$true; `$RequestData = `$Data }")
        }
        else {
            $Lines.Add("${Pad}if (`$PSBoundParameters.ContainsKey('$($BodyParameter.Name)')) { `$HasData = `$true; `$RequestData['$($BodyParameter.ApiName)'] = `$$($BodyParameter.Name) }")
        }
    }

    return $Lines
}

#EndRegion  [ Helper Functions ]

#Region     [ Read Spec ]

Write-Verbose " - (1/5) - $(Get-Date -Format MM-dd-HH:mm) - Reading OpenAPI spec"

$Spec = Get-Content -Path $JsonSpec -Raw | ConvertFrom-Json -AsHashtable -Depth 100

# Private functions, they can not be reused as public function names
$PrivateFiles       = @(Get-OrdinalSortedItem -Items @(Get-ChildItem -Path $PrivatePath -Filter '*.ps1' -Recurse) -Key { $_.FullName -replace '\\', '/' })
$PrivateFunctions   = foreach ($File in $PrivateFiles) {
    $Ast = [System.Management.Automation.Language.Parser]::ParseFile($File.FullName, [ref]$null, [ref]$null)
    $Defined = $Ast.EndBlock.Statements | Where-Object { $_ -is [System.Management.Automation.Language.FunctionDefinitionAst] }
    foreach ($Function in $Defined) { [PSCustomObject]@{ Name = $Function.Name; File = $File } }
}

$Endpoints      = [System.Collections.Generic.List[object]]::new()
$HeadEndpoints  = [System.Collections.Generic.List[object]]::new()

foreach ($Path in (Get-OrdinalSortedItem -Items @($Spec.paths.Keys))) {
    foreach ($Method in 'get','post','put','patch','delete','head') {

        $Operation = $Spec.paths[$Path][$Method]
        if (-not $Operation) { continue }

        $Tag        = if ($Operation.tags) { @($Operation.tags)[0] } else { 'Other' }
        $Summary    = ((ConvertTo-HelpText -Text $Operation.summary) -split "`n")[0]

        if ($Method -eq 'head') {
            $HeadEndpoints.Add([PSCustomObject]@{ Path = $Path; Method = 'HEAD'; Category = ConvertTo-CategoryName -Tag $Tag; Summary = $Summary })
            continue
        }

        $IsWrite = $Method -ne 'get'
        $Verb    = if ($IsWrite) { Get-WriteVerb -Method $Method.ToUpper() } else { 'Get' }

        $Endpoints.Add([PSCustomObject]@{
            Path        = $Path
            Method      = $Method.ToUpper()
            Operation   = $Operation
            Tag         = $Tag
            Category    = ConvertTo-CategoryName -Tag $Tag
            Summary     = $Summary
            IsWrite     = $IsWrite
            Verb        = $Verb
            Function    = $null
            SetName     = $null
            Mapped      = $false
        })

    }
}

foreach ($Endpoint in $Endpoints) {
    $Endpoint | Add-Member -NotePropertyName Model -NotePropertyValue (Get-ParameterModel -Operation $Endpoint.Operation -Path $Endpoint.Path)
}

#EndRegion  [ Read Spec ]

#Region     [ Function Names ]

Write-Verbose " - (2/5) - $(Get-Date -Format MM-dd-HH:mm) - Creating unique function names"

$Reserved = @($PrivateFunctions.Name)

foreach ($Endpoint in $Endpoints) { $Endpoint.Function = "$($Endpoint.Verb)-$Prefix" + (ConvertTo-FunctionNoun -Path $Endpoint.Path -InlineParameters $false) }

# Paths that only differ by a path parameter need the parameter in the name
$Duplicates = $Endpoints | Group-Object -Property Function | Where-Object { $_.Count -gt 1 -or $_.Name -in $Reserved }
foreach ($Group in $Duplicates) {
    foreach ($Endpoint in $Group.Group) { $Endpoint.Function = "$($Endpoint.Verb)-$Prefix" + (ConvertTo-FunctionNoun -Path $Endpoint.Path -InlineParameters $true) }
}

# Different methods with the same verb (such as PUT & PATCH) need the method in the name
$Duplicates = $Endpoints | Group-Object -Property Function | Where-Object { $_.Count -gt 1 -or $_.Name -in $Reserved }
foreach ($Group in $Duplicates) {
    if (($Group.Group.Method | Select-Object -Unique).Count -gt 1) {
        foreach ($Endpoint in $Group.Group) { $Endpoint.Function = $Endpoint.Function + (ConvertTo-PascalCase -Text $Endpoint.Method.ToLowerInvariant()) }
    }
}

$Duplicates = $Endpoints | Group-Object -Property Function | Where-Object { $_.Count -gt 1 -or $_.Name -in $Reserved }
foreach ($Group in $Duplicates) {
    foreach ($Endpoint in $Group.Group) { $Endpoint.Function = $Endpoint.Function + (ConvertTo-PascalCase -Text $Endpoint.Tag) }
}

$Duplicates = $Endpoints | Group-Object -Property Function | Where-Object { $_.Count -gt 1 -or $_.Name -in $Reserved }
if ($Duplicates) { throw "Unable to create unique function names for [ $($Duplicates.Name -join ', ') ]" }

#EndRegion  [ Function Names ]

#Region     [ Combine Endpoints ]

Write-Verbose " - (3/5) - $(Get-Date -Format MM-dd-HH:mm) - Combining list & single item endpoints"

# Endpoints in the name map use the defined function name & parameter set
foreach ($Endpoint in $Endpoints) {
    $Key = "$($Endpoint.Method) $($Endpoint.Path)"
    if ($FunctionNameMap.ContainsKey($Key)) {
        $Endpoint.Function  = $FunctionNameMap[$Key].Name
        $Endpoint.SetName   = $FunctionNameMap[$Key].Set
        $Endpoint.Mapped    = $true
    }
}

# Any other endpoint is combined with its single item endpoint, such as /things & /things/{id}
foreach ($Endpoint in ($Endpoints | Where-Object { -not $_.Mapped -and $_.Path -notmatch '\}$' })) {

    $Child = $Endpoints | Where-Object {
        -not $_.Mapped -and -not $_.SetName -and $_.Path -match '^(?<parent>.+)/\{[^/{}]+\}$' -and $Matches['parent'] -eq $Endpoint.Path -and
        $_.Method -eq $Endpoint.Method -and $_.Category -eq $Endpoint.Category -and -not $_.IsWrite
    } | Select-Object -First 1

    if ($Child) {
        $Child.Function     = $Endpoint.Function
        $Child.SetName      = 'ById'
        $Endpoint.SetName   = 'List'
    }

}

$Units = [System.Collections.Generic.List[object]]::new()

foreach ($Group in ($Endpoints | Group-Object -Property Function)) {

    $Members = @($Group.Group | Sort-Object -Stable -Property { if ($_.SetName -eq 'List') { 0 } else { 1 } })

    if ($Members.Count -gt 1) {
        if ($Members | Where-Object { -not $_.SetName }) { throw "Every endpoint of [ $($Group.Name) ] needs a parameter set name" }
        if (($Members.SetName | Select-Object -Unique).Count -ne $Members.Count) { throw "The parameter set names of [ $($Group.Name) ] are not unique" }
        if ($Members[0].SetName -ne 'List') { throw "The combined function [ $($Group.Name) ] needs a 'List' parameter set" }
        if (($Members.Method | Select-Object -Unique).Count -gt 1) { throw "The endpoints of [ $($Group.Name) ] use different methods" }
    }
    else { $Members[0].SetName = $null }

    if ($Group.Name -in $Reserved) { throw "The function name [ $($Group.Name) ] is already used by a private function" }

    $Units.Add([PSCustomObject]@{
        Function    = $Group.Name
        Method      = $Members[0].Method
        Category    = $Members[0].Category
        IsWrite     = $Members[0].IsWrite
        Members     = @($Members | ForEach-Object { [PSCustomObject]@{ Endpoint = $_; Model = $_.Model; SetName = $_.SetName } })
        Aliases     = @($FunctionAliasMap[$Group.Name] | Where-Object { $_ })
    })

}

$Units = @(Get-OrdinalSortedItem -Items @($Units) -Key { "$($_.Category)|$($_.Function)" })

#EndRegion  [ Combine Endpoints ]

#Region     [ Generate Functions ]

Write-Verbose " - (4/5) - $(Get-Date -Format MM-dd-HH:mm) - Generating [ $($Units.Count) ] functions"

if ($PSCmdlet.ShouldProcess($PublicPath, 'Prepare the public function folder')) {
    if (-not (Test-Path -Path $PublicPath)) { New-Item -Path $PublicPath -ItemType Directory > $null }
}

$GeneratedFiles = [System.Collections.Generic.List[string]]::new()

foreach ($Unit in $Units) {

    $FunctionName   = $Unit.Function
    $Merged         = $Unit.Members.Count -gt 1
    $Members        = $Unit.Members
    $AllModels      = @($Members.Model)

    $AllNames       = @($AllModels.OrderedParameters.Name)
    $PagedMembers   = @($Members | Where-Object { $_.Model.HasPaging })
    $AnyPaging      = $PagedMembers.Count -gt 0
    $AnyHeader      = [bool]($AllModels | Where-Object { $_.HeaderParameters.Count })
    $AnyBody        = [bool]($AllModels | Where-Object { $_.BodyParameters.Count })
    $AnyBinary      = [bool]($AllModels | Where-Object IsBinary)

    #Region     [ Help ]

    $Help = [System.Collections.Generic.List[string]]::new()
    $Help.Add('<#')
    $Help.Add('    .SYNOPSIS')
    $Help.Add((Format-HelpBlock -Text (($Members | ForEach-Object { if ($_.Endpoint.Summary) { $_.Endpoint.Summary.TrimEnd('.') } else { "Calls the $($_.Endpoint.Method) method of the $($_.Endpoint.Path) endpoint" } } | Select-Object -Unique) -join ' / ')))
    $Help.Add('')
    $Help.Add('    .DESCRIPTION')

    foreach ($Member in $Members) {

        $Endpoint       = $Member.Endpoint
        $Summary        = if ($Endpoint.Summary) { $Endpoint.Summary } else { "Calls the $($Endpoint.Path) endpoint" }
        $Description    = ConvertTo-HelpText -Text $Endpoint.Operation.description

        $SetPrefix = if ($Merged) { "Parameter set [ $($Member.SetName) ] - " } else { '' }
        $Help.Add((Format-HelpBlock -Text "${SetPrefix}The $FunctionName cmdlet invokes the $($Endpoint.Method) method of the $($Endpoint.Path) endpoint ($($Summary.TrimEnd('.')))"))
        $Help.Add('')
        if ($Description) {
            $Help.Add((Format-HelpBlock -Text $Description))
            $Help.Add('')
        }

        if ($Endpoint.Operation.deprecated -eq $true -or $Endpoint.Operation.summary -match 'DEPRECATED') {
            $Help.Add('        This endpoint is deprecated by Datto and may be removed in a future API version')
            $Help.Add('')
        }

    }

    if ($Unit.IsWrite) {
        $Help.Add('        This is a write function. It changes data in Datto. Use -WhatIf to see the request without sending it')
    }
    else { $Help.RemoveAt($Help.Count - 1) }

    $Documented = @{}
    foreach ($Member in $Members) {
        foreach ($Parameter in $Member.Model.OrderedParameters) {

            if ($Documented.ContainsKey($Parameter.Name)) { continue }
            $Documented[$Parameter.Name] = $true

            $Help.Add('')
            $Help.Add("    .PARAMETER $($Parameter.Name)")
            $Help.Add((Format-HelpBlock -Text $Parameter.Description))

            if ($Parameter.Enum.Count -gt 0 -and $Parameter.Enum.Count -le 25) {
                $Help.Add('')
                $Help.Add('        Allowed values:')
                $Help.Add("        $(($Parameter.Enum | ForEach-Object { "'$_'" }) -join ', ')")
            }
            elseif ($Parameter.Enum.Count -gt 25) {
                $Help.Add('')
                $Help.Add("        Allowed values: $($Parameter.Enum.Count) values are accepted, use tab completion to view them")
            }

            if ($Parameter.PsType -like '*[[]]' -and $Parameter.In -ne 'body') {
                $Help.Add('')
                $Help.Add('        Accepts multiple values which are sent to the API as a comma separated list')
            }

        }
    }

    if ($AnyPaging) {
        $Help.Add('')
        $Help.Add('    .PARAMETER AllResults')
        $Help.Add('        Returns all items from the endpoint by requesting every page of the results')
        if ($PagedMembers | Where-Object { $_.Model.HasPerPage }) {
            $Help.Add('')
            $Help.Add("        When PerPage is not defined $AllResultsPageSize items are requested with each page")
        }
    }

    if ($AnyBinary) {
        $Help.Add('')
        $Help.Add('    .PARAMETER OutFile')
        $Help.Add('        Saves the image to the defined file & returns the file object')
        $Help.Add('')
        $Help.Add('        When not defined the image is returned as a byte array')
    }

    $Help.Add('')
    $Help.Add('    .PARAMETER Raw')
    $Help.Add('        Returns the full API response (pagination & data) instead of only the data')

    foreach ($Member in $Members) {

        $Endpoint   = $Member.Endpoint
        $Model      = $Member.Model

        $MandatorySplat = ($Model.OrderedParameters | Where-Object Mandatory | ForEach-Object {
            if ($_.In -eq 'data') { '-Data @{}' }
            elseif ($_.PsType -like '*[[]]' -and -not $_.Enum) { "-$($_.Name) $(Get-SampleValue -Parameter $_), $(Get-SampleValue -Parameter $_)" }
            else { "-$($_.Name) $(Get-SampleValue -Parameter $_)" }
        }) -join ' '

        $BaseCommand = (@($FunctionName, $MandatorySplat) | Where-Object { $_ }) -join ' '

        $Help.Add('')
        $Help.Add('    .EXAMPLE')
        $Help.Add("        $BaseCommand$(if ($Endpoint.IsWrite) { ' -WhatIf' })")
        $Help.Add('')

        if ($Endpoint.IsWrite)      { $Help.Add("        Shows the $($Endpoint.Method) request to the $($Endpoint.Path) endpoint without sending it") }
        elseif ($Model.IsBinary)    { $Help.Add("        Returns the image of the $($Endpoint.Path) endpoint as a byte array") }
        else                        { $Help.Add("        Returns the result of the $($Endpoint.Path) endpoint") }

        if ($Model.IsBinary) {
            $Help.Add('')
            $Help.Add('    .EXAMPLE')
            # The API returns JPEG images, even for the endpoints that the spec documents as PNG
            $Help.Add("        $BaseCommand -OutFile '.\screenshot.jpg'")
            $Help.Add('')
            $Help.Add("        Saves the image of the $($Endpoint.Path) endpoint to a file")
        }

        if ($Model.HasPaging -and $Model.HasPerPage) {
            $Help.Add('')
            $Help.Add('    .EXAMPLE')
            $Help.Add("        $BaseCommand -Page 2 -PerPage 10")
            $Help.Add('')
            $Help.Add("        Returns the second page of 10 items from the $($Endpoint.Path) endpoint")
        }

        if ($Model.HasPaging) {
            $Help.Add('')
            $Help.Add('    .EXAMPLE')
            $Help.Add("        $BaseCommand -AllResults")
            $Help.Add('')
            $Help.Add("        Returns every item from the $($Endpoint.Path) endpoint by requesting every page of the results")
        }

    }

    $Help.Add('')
    $Help.Add('    .NOTES')

    foreach ($Member in $Members) {
        $Help.Add("        Endpoint : $($Member.Endpoint.Method) $($Member.Endpoint.Path)")
    }

    $Help.Add('')
    $Help.Add('    .LINK')
    $Help.Add("        $GithubPageUri/site/$($Unit.Category)/$FunctionName.html")
    $Help.Add('#>')

    #EndRegion  [ Help ]

    #Region     [ Code ]

    $Binding = @()
    if ($Merged) { $Binding += "DefaultParameterSetName = 'List'" }
    if ($Unit.IsWrite) { $Binding += 'SupportsShouldProcess = $true'; $Binding += "ConfirmImpact = 'High'" }

    $Code = [System.Collections.Generic.List[string]]::new()
    $Code.Add("function $FunctionName {")
    foreach ($Line in $Help) { $Code.Add($Line) }
    $Code.Add('')
    $Code.Add("    [CmdletBinding($($Binding -join ', '))]")
    if ($Unit.Aliases.Count) { $Code.Add("    [Alias($(($Unit.Aliases | ForEach-Object { "'$_'" }) -join ', '))]") }
    $Code.Add('    param (')

    $ParamLines = [System.Collections.Generic.List[string]]::new()

    # A parameter that is in more than one parameter set is only declared once
    $Declared = [ordered]@{}
    foreach ($Member in $Members) {
        $Position = 0
        foreach ($Parameter in $Member.Model.OrderedParameters) {
            $Key = $Parameter.Name.ToLowerInvariant()
            if (-not $Declared.Contains($Key)) { $Declared[$Key] = [System.Collections.Generic.List[object]]::new() }
            $Declared[$Key].Add([PSCustomObject]@{ Member = $Member; Parameter = $Parameter; Position = $(if ($Parameter.In -eq 'path') { $Position++; $Position - 1 }) })
        }
    }

    # Path parameters are listed first
    foreach ($Entries in ($Declared.Values | Sort-Object -Stable -Property { if ($_ | Where-Object { $_.Parameter.In -eq 'path' }) { 0 } else { 1 } })) {

        $First  = $Entries[0].Parameter
        $Lines  = [System.Collections.Generic.List[string]]::new()

        if (($Entries.Parameter.PsType | Select-Object -Unique).Count -gt 1) {
            throw "The parameter [ $($First.Name) ] of [ $FunctionName ] uses different types in its parameter sets"
        }

        foreach ($Entry in $Entries) {

            $SetText = if ($Entry.Member.SetName) { ", ParameterSetName = '$($Entry.Member.SetName)'" } else { '' }

            if ($Entry.Parameter.In -eq 'path') {
                $Lines.Add("        [Parameter(Mandatory = `$true, Position = $($Entry.Position), ValueFromPipelineByPropertyName = `$true$SetText)]")
            }
            else {
                $Lines.Add("        [Parameter(Mandatory = `$$($Entry.Parameter.Mandatory.ToString().ToLower())$SetText)]")
            }

        }

        $ParameterAliases = [System.Collections.Generic.List[string]]::new()

        $PathEntry = $Entries | Where-Object { $_.Parameter.In -eq 'path' } | Select-Object -First 1
        if ($PathEntry) {
            $PathParameter = $PathEntry.Parameter
            if ($PathEntry.Member.Model.PathParameters.Count -eq 1 -and $PathParameter.ApiName -match '(?i)id$' -and $PathParameter.Name -ine 'id' -and -not ($AllNames | Where-Object { $_ -ieq 'id' })) { $ParameterAliases.Add("'Id'") }
        }
        if ($First.ApiName -and $First.Name -ine $First.ApiName -and $First.ApiName -notmatch '^_') { $ParameterAliases.Add("'$($First.ApiName)'") }
        foreach ($Alias in @($ParameterAliasMap["$FunctionName|$($First.Name)"] | Where-Object { $_ })) { $ParameterAliases.Add("'$Alias'") }
        if ($ParameterAliases.Count) { $Lines.Add("        [Alias($($ParameterAliases -join ', '))]") }

        if ($PathEntry) { $Lines.Add('        [ValidateNotNullOrEmpty()]') }
        elseif ($Entries | Where-Object { $_.Parameter.Mandatory -and $_.Parameter.PsType -in '[string]', '[string[]]' }) { $Lines.Add('        [ValidateNotNullOrEmpty()]') }

        if ($First.Enum.Count -gt 0) { $Lines.Add("        [ValidateSet($(($First.Enum | ForEach-Object { "'" + ($_ -replace "'", "''") + "'" }) -join ', '))]") }
        if ($First.Range) { $Lines.Add("        [ValidateRange($($First.Range[0]), $($First.Range[1]))]") }
        if ($First.ApiName -in '_page', '_perPage') { $Lines.Add('        [ValidateRange(1, [int64]::MaxValue)]') }

        $Lines.Add("        $($First.PsType)`$$($First.Name)")
        $ParamLines.Add(($Lines -join "`n"))

    }

    if ($AnyBinary) {
        $BinarySets = @($Members | Where-Object { $_.Model.IsBinary })
        $Lines = foreach ($BinaryMember in $BinarySets) {
            $SetText = if ($BinaryMember.SetName) { ", ParameterSetName = '$($BinaryMember.SetName)'" } else { '' }
            "        [Parameter(Mandatory = `$false$SetText)]"
        }
        $ParamLines.Add((@($Lines) + '        [ValidateNotNullOrEmpty()]' + '        [string]$OutFile') -join "`n")
    }

    if ($AnyPaging) {
        $Lines = foreach ($PagedMember in $PagedMembers) {
            $SetText = if ($PagedMember.SetName) { ", ParameterSetName = '$($PagedMember.SetName)'" } else { '' }
            "        [Parameter(Mandatory = `$false$SetText)]"
        }
        $ParamLines.Add((@($Lines) + '        [switch]$AllResults') -join "`n")
    }

    $ParamLines.Add("        [Parameter(Mandatory = `$false)]`n        [switch]`$Raw")

    $Code.Add(($ParamLines -join ",`n`n"))
    $Code.Add('    )')
    $Code.Add('')
    $Code.Add('    begin {')
    $Code.Add('')
    $Code.Add('        $FunctionName   = $MyInvocation.InvocationName')
    $Code.Add('        $ParameterName  = $FunctionName + ''_Parameters'' -replace ''-'',''_''')
    $Code.Add('')
    $Code.Add('    }')
    $Code.Add('')
    $Code.Add('    process {')
    $Code.Add('')
    $Code.Add('        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"')
    $Code.Add('')

    if ($AnyHeader) { $Code.Add('        $RequestHeaders = @{}') }
    if ($AnyBody)   { $Code.Add('        $HasData = $false'); $Code.Add('        $RequestData = @{}') }
    if ($AnyHeader -or $AnyBody) { $Code.Add('') }

    if ($Merged) {

        $Code.Add('        switch ($PSCmdlet.ParameterSetName) {')
        foreach ($Member in ($Members | Sort-Object -Stable -Property { $_.SetName -eq 'List' })) {
            $Label = if ($Member.SetName -eq 'List') { 'default' } else { "'$($Member.SetName)'" }
            $Code.Add("            $Label {")
            foreach ($Line in (Get-MemberCode -Member $Member -Pad '                ')) { $Code.Add($Line) }
            $Code.Add('            }')
        }
        $Code.Add('        }')

    }
    else {
        foreach ($Line in (Get-MemberCode -Member $Members[0] -Pad '        ')) { $Code.Add($Line) }
    }

    $Code.Add('')
    $Code.Add('        $InvokeParams = @{')
    $Code.Add("            Method      = '$($Unit.Method)'")
    $Code.Add('            ResourceURI = $ResourceUri')
    $Code.Add('            UriFilter   = $UriParameters')
    if ($AnyPaging) { $Code.Add('            AllResults  = $AllResults') }
    $Code.Add('            Raw         = $Raw')
    $Code.Add('        }')
    if ($AnyHeader) { $Code.Add('        if ($RequestHeaders.Count) { $InvokeParams.Headers = $RequestHeaders }') }
    if ($AnyBody)   { $Code.Add('        if ($HasData) { $InvokeParams.Data = $RequestData }') }
    if ($AnyBinary) { $Code.Add('        if ($OutFile) { $InvokeParams.OutFile = $OutFile }') }

    $Code.Add('')
    $Code.Add('        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false')
    $Code.Add('')

    if ($Unit.IsWrite) {
        $Code.Add("        if (`$PSCmdlet.ShouldProcess(`$ResourceUri, `"`$FunctionName ($($Unit.Method))`")) {")
        $Code.Add("            return Invoke-$($Prefix)Request @InvokeParams")
        $Code.Add('        }')
    }
    else {
        $Code.Add("        return Invoke-$($Prefix)Request @InvokeParams")
    }

    $Code.Add('')
    $Code.Add('    }')
    $Code.Add('')
    $Code.Add('    end {}')
    $Code.Add('')
    $Code.Add('}')

    #EndRegion  [ Code ]

    $FolderPath = Join-Path -Path $PublicPath -ChildPath $Unit.Category
    $FilePath   = Join-Path -Path $FolderPath -ChildPath "$FunctionName.ps1"

    if ($PSCmdlet.ShouldProcess($FilePath, 'Create public function')) {
        if (-not (Test-Path -Path $FolderPath)) { New-Item -Path $FolderPath -ItemType Directory > $null }
        [System.IO.File]::WriteAllText($FilePath, (($Code -join "`n") + "`n"), $Utf8NoBom)
    }

    $GeneratedFiles.Add($FilePath)

}

# Nothing is deleted. Files that are no longer generated (such as functions of an older spec) are moved to the archive folder
# because ModuleBuilder would add every file in the Public folder to the built module
$GeneratedSet = [System.Collections.Generic.HashSet[string]]::new([string[]]@($GeneratedFiles), [System.StringComparer]::OrdinalIgnoreCase)
$StaleFiles   = @(Get-ChildItem -Path $PublicPath -Recurse -File -ErrorAction SilentlyContinue | Where-Object { -not $GeneratedSet.Contains($_.FullName) })

foreach ($StaleFile in $StaleFiles) {

    $ArchiveFile = Join-Path -Path $ArchivePath -ChildPath $StaleFile.FullName.Substring($ModulePath.Length + 1)

    if ($PSCmdlet.ShouldProcess($StaleFile.FullName, "Move to [ $ArchiveFile ]")) {
        New-Item -Path (Split-Path -Path $ArchiveFile -Parent) -ItemType Directory -Force > $null
        Move-Item -Path $StaleFile.FullName -Destination $ArchiveFile -Force
    }

}

if ($StaleFiles.Count) { Write-Verbose " -       - Moved [ $($StaleFiles.Count) ] files that are no longer generated to [ $ArchivePath ]" }

#EndRegion  [ Generate Functions ]

#Region     [ Manifest & CSV ]

Write-Verbose " - (5/5) - $(Get-Date -Format MM-dd-HH:mm) - Updating module manifest & endpoints.csv"

$ModuleFileEntries = @(
    foreach ($File in $PrivateFiles) { 'Private/' + (($File.FullName.Substring($ModulePath.Length + 1)) -replace '^Private[\\/]', '' -replace '\\', '/') }
    foreach ($File in (Get-OrdinalSortedItem -Items @($GeneratedFiles) -Key { $_ -replace '\\', '/' })) { 'Public/' + (($File.Substring($PublicPath.Length + 1)) -replace '\\', '/') }
)

$NestedModules      = ($ModuleFileEntries | ForEach-Object { "                    '$_'" }) -join ",`n"
$ExportedFunctions  = (@(Get-OrdinalSortedItem -Items @((@($PrivateFunctions.Name) + @($Units.Function) | Select-Object -Unique))) | ForEach-Object { "        '$_'" }) -join ",`n"

$PrivateAliases = foreach ($File in $PrivateFiles) {
    $Ast = [System.Management.Automation.Language.Parser]::ParseFile($File.FullName, [ref]$null, [ref]$null)
    $Defined = $Ast.EndBlock.Statements | Where-Object { $_ -is [System.Management.Automation.Language.FunctionDefinitionAst] }
    foreach ($Function in $Defined) {
        foreach ($Attribute in $Function.Body.ParamBlock.Attributes | Where-Object { $_.TypeName.Name -eq 'Alias' }) {
            foreach ($Argument in $Attribute.PositionalArguments) { $Argument.Value }
        }
    }
}

$AllAliases         = @(@($PrivateAliases) + @($Units.Aliases) | Where-Object { $_ } | Select-Object -Unique)
$ExportedAliases    = (@(Get-OrdinalSortedItem -Items $AllAliases) | ForEach-Object { "        '$_'" }) -join ",`n"

if ($PSCmdlet.ShouldProcess($ManifestPath, 'Update NestedModules, FunctionsToExport, & AliasesToExport')) {

    $Manifest = [System.IO.File]::ReadAllText($ManifestPath)

    $Manifest = [regex]::Replace($Manifest, '(?s)    NestedModules = .*?(?=\r?\n\r?\n    # Functions to export)', "    NestedModules = @(`n$NestedModules`n    )")
    $Manifest = [regex]::Replace($Manifest, '(?s)    FunctionsToExport = .*?(?=\r?\n\r?\n    # Cmdlets to export)', "    FunctionsToExport = @(`n$ExportedFunctions`n    )")
    $Manifest = [regex]::Replace($Manifest, '(?s)    AliasesToExport = .*?(?=\r?\n\r?\n    # List of all modules)', "    AliasesToExport = @(`n$ExportedAliases`n    )")

    [System.IO.File]::WriteAllText($ManifestPath, $Manifest, $Utf8NoBom)

}

# endpoints.csv
$CsvRows = [System.Collections.Generic.List[object]]::new()

foreach ($Function in (Get-OrdinalSortedItem -Items @($PrivateFunctions) -Key { $_.File.FullName -replace '\\', '/' })) {

    $Method = switch -Regex ($Function.Name) {
        '^(Get|Test|Invoke|ConvertTo|Import)-'          { 'GET' }
        '^Remove-'                                      { 'DELETE' }
        default                                         { 'PUT' }
    }

    $CsvRows.Add([PSCustomObject]@{ Category = 'Internal'; EndpointUri = ''; Method = $Method; Function = $Function.Name; Example = 'N/A'; Complete = 'Yes'; Notes = '' })

}

foreach ($Endpoint in (Get-OrdinalSortedItem -Items @($Endpoints) -Key { "$($_.Path)|$(@('GET','POST','PUT','PATCH','DELETE').IndexOf($_.Method))" })) {

    $Notes = [System.Collections.Generic.List[string]]::new()

    if ($Endpoint.SetName) { $Notes.Add("Parameter set $($Endpoint.SetName)") }
    if ($Endpoint.Model.IsBinary) { $Notes.Add('Binary response') }
    if ($Endpoint.IsWrite) { $Notes.Add('Write') }

    $Example = if ($ExampleMap.ContainsKey($Endpoint.Function)) { $ExampleMap[$Endpoint.Function] } else { '' }

    $CsvRows.Add([PSCustomObject]@{ Category = $Endpoint.Category; EndpointUri = $Endpoint.Path; Method = $Endpoint.Method; Function = $Endpoint.Function; Example = $Example; Complete = 'Yes'; Notes = ($Notes -join '; ') })

}

# HEAD endpoints only check if an item exists & are tracked without a function
foreach ($Endpoint in (Get-OrdinalSortedItem -Items @($HeadEndpoints) -Key { $_.Path })) {
    $CsvRows.Add([PSCustomObject]@{ Category = $Endpoint.Category; EndpointUri = $Endpoint.Path; Method = $Endpoint.Method; Function = ''; Example = ''; Complete = 'No'; Notes = 'Not generated' })
}

if ($PSCmdlet.ShouldProcess($CsvPath, 'Update endpoints.csv')) {
    # Written with LF line endings on every platform so that the generated file is identical on Windows, Linux, & macOS
    $CsvText = (@($CsvRows | ConvertTo-Csv -NoTypeInformation -UseQuotes AsNeeded) -join "`n") + "`n"
    [System.IO.File]::WriteAllText($CsvPath, $CsvText, $Utf8NoBom)
}

#EndRegion  [ Manifest & CSV ]

Write-Verbose ''
Write-Verbose "END - $(Get-Date -Format yyyy-MM-dd-HH:mm)"
Write-Verbose ''

$TimeToComplete = New-TimeSpan -Start $StartDate -End (Get-Date)
Write-Verbose 'Time to complete'
Write-Verbose ($TimeToComplete | Select-Object * -ExcludeProperty Ticks,Total*,Milli* | Out-String)

$MergedCount    = @($Units | Where-Object { $_.Members.Count -gt 1 }).Count
$WriteCount     = @($Units | Where-Object IsWrite).Count

Write-Output "Generated [ $($Units.Count) ] functions ([ $WriteCount ] write, [ $MergedCount ] combined) across [ $(($Units.Category | Select-Object -Unique).Count) ] categories, tracked [ $($Endpoints.Count) ] endpoints"
