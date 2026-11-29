#Region '.\Private\ApiCalls\ConvertTo-DattoBCDRQueryString.ps1' -1

function ConvertTo-DattoBCDRQueryString {
<#
    .SYNOPSIS
        Converts uri filter parameters into a query string

    .DESCRIPTION
        The ConvertTo-DattoBCDRQueryString cmdlet converts & formats a hashtable
        of parameters into a url encoded query string that is later appended to
        the resource uri of an API call

        This is an internal helper function that is used by Invoke-DattoBCDRRequest

        Conversion rules:
            - $null values are skipped
            - Arrays are sent as comma separated lists
            - Dates are converted to UTC and formatted as yyyy-MM-ddTHH:mm:ss.fffZ
            - Booleans are sent as lowercase true\false
            - Hashtables & objects are sent as compressed JSON

    .PARAMETER UriFilter
        Hashtable of query string parameters

    .PARAMETER MultiValueParameter
        Defines the names of the UriFilter keys that must be sent as repeated
        key\value pairs instead of a comma separated list

    .EXAMPLE
        ConvertTo-DattoBCDRQueryString -UriFilter @{ limit = 10; ids = 1,2,3 }

        Returns 'ids=1,2,3&limit=10'

    .EXAMPLE
        ConvertTo-DattoBCDRQueryString -UriFilter @{ states = 'active','expired' } -MultiValueParameter 'states'

        Returns 'states=active&states=expired'

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/Internal/ConvertTo-DattoBCDRQueryString.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $false, ValueFromPipeline = $true)]
        [hashtable]$UriFilter,

        [Parameter(Mandatory = $false)]
        [string[]]$MultiValueParameter
    )

    begin {

        function ConvertTo-QueryValue {
            param ($Value)

            if ($Value -is [bool]) { return $Value.ToString().ToLowerInvariant() }

            if ($Value -is [datetime]) {
                return $Value.ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ss.fffZ', [System.Globalization.CultureInfo]::InvariantCulture)
            }

            if ($Value -is [System.Collections.IDictionary] -or $Value -is [System.Management.Automation.PSCustomObject]) {
                return (ConvertTo-Json -InputObject $Value -Compress -Depth 10)
            }

            return [System.Convert]::ToString($Value, [System.Globalization.CultureInfo]::InvariantCulture)
        }

    }

    process {

        if (-not $UriFilter -or $UriFilter.Count -eq 0) { return '' }

        $Pairs = foreach ($Key in ($UriFilter.Keys | Sort-Object)) {

            $Value = $UriFilter[$Key]
            if ($null -eq $Value) { continue }

            $EncodedKey = [System.Uri]::EscapeDataString($Key)

            if ($Value -is [System.Collections.IEnumerable] -and $Value -isnot [string] -and $Value -isnot [System.Collections.IDictionary]) {

                $Items = @($Value | Where-Object { $null -ne $_ } | ForEach-Object { [System.Uri]::EscapeDataString( (ConvertTo-QueryValue -Value $_) ) })
                if ($Items.Count -eq 0) { continue }

                if ($MultiValueParameter -contains $Key) { foreach ($Item in $Items) { "$EncodedKey=$Item" } }
                else { "$EncodedKey=$($Items -join ',')" }

            }
            else {
                "$EncodedKey=$([System.Uri]::EscapeDataString( (ConvertTo-QueryValue -Value $Value) ))"
            }

        }

        return ($Pairs -join '&')

    }

    end {}

}
#EndRegion '.\Private\ApiCalls\ConvertTo-DattoBCDRQueryString.ps1' 106
#Region '.\Private\ApiCalls\Get-DattoBCDRUriParameter.ps1' -1

function Get-DattoBCDRUriParameter {
<#
    .SYNOPSIS
        Gets the query string parameters from a public function

    .DESCRIPTION
        The Get-DattoBCDRUriParameter cmdlet filters the bound parameters of a public
        function down to only the ones that are sent as query string parameters

        PowerShell common parameters, module parameters (AllResults, Raw, & OutFile), and any
        parameter used elsewhere in the request (path, header, & body parameters) are removed

        This is an internal helper function that is used by all public functions

    .PARAMETER BoundParameter
        The $PSBoundParameters hashtable of the calling function

    .PARAMETER Exclude
        Names of parameters that are not query string parameters

    .PARAMETER NameMap
        Hashtable that maps a PowerShell parameter name to the API parameter name

        Parameters without a mapping are sent using their PascalCase name with the first letter lowercased (Filter = filter)

    .EXAMPLE
        Get-DattoBCDRUriParameter -BoundParameter $PSBoundParameters -Exclude 'SerialNumber'

        Returns a hashtable of all bound parameters except common parameters & SerialNumber

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/Internal/Get-DattoBCDRUriParameter.html
#>

    [CmdletBinding()]
    [OutputType([hashtable])]
    param (
        [Parameter(Mandatory = $true)]
        [hashtable]$BoundParameter,

        [Parameter(Mandatory = $false)]
        [string[]]$Exclude = @(),

        [Parameter(Mandatory = $false)]
        [hashtable]$NameMap = @{}
    )

    begin {

        $ExcludedParameters = @(
            'Debug', 'ErrorAction', 'ErrorVariable', 'InformationAction', 'InformationVariable', 'OutBuffer', 'OutVariable',
            'PipelineVariable', 'ProgressAction', 'Verbose', 'WarningAction', 'WarningVariable', 'WhatIf', 'Confirm',
            'AllResults', 'Raw', 'OutFile'
        ) + $Exclude

    }

    process {

        $UriFilter = @{}

        foreach ($Key in $BoundParameter.Keys) {

            if ($ExcludedParameters -contains $Key) { continue }

            $ApiName = if ($NameMap.ContainsKey($Key)) { $NameMap[$Key] } else { $Key.Substring(0,1).ToLowerInvariant() + $Key.Substring(1) }
            $UriFilter[$ApiName] = $BoundParameter[$Key]

        }

        return $UriFilter

    }

    end {}

}
#EndRegion '.\Private\ApiCalls\Get-DattoBCDRUriParameter.ps1' 81
#Region '.\Private\ApiCalls\Invoke-DattoBCDRRequest.ps1' -1

function Invoke-DattoBCDRRequest {
<#
    .SYNOPSIS
        Makes an API request to the Datto BCDR API

    .DESCRIPTION
        The Invoke-DattoBCDRRequest cmdlet invokes an API request to the Datto BCDR API

        This is an internal function that is used by all public functions

        GET requests are read-only. Any request that is not a GET request is a write request.
        Write requests are never retried

        By default only the data of a response is returned, such as the items of a paged response.
        Use -Raw to return the full response (pagination & data)

    .PARAMETER Method
        Defines the type of API method to use

        Allowed values:
        'GET', 'POST', 'PUT', 'PATCH', 'DELETE'

    .PARAMETER ResourceURI
        Defines the resource uri (url) path to use when creating the API call

        The path is appended to the base URI defined by Add-DattoBCDRBaseURI

    .PARAMETER UriFilter
        Hashtable of query string parameters to append to the resource uri

        Arrays are sent as comma separated lists, dates are converted to UTC,
        and booleans are sent as lowercase true\false values

    .PARAMETER MultiValueParameter
        Defines the names of the UriFilter keys that must be sent as repeated
        key\value pairs instead of a comma separated list

    .PARAMETER Headers
        Hashtable of additional request headers

        The Authorization header cannot be overwritten

    .PARAMETER Data
        Optional object to send as the JSON request body

        A string is sent as is and must already be JSON, any other object is converted to JSON

    .PARAMETER AllResults
        Returns all items from an endpoint by requesting every page (_page) of the results

        Ignored for write requests

    .PARAMETER Raw
        Returns the full API response object (pagination & data) instead of only the data

    .PARAMETER OutFile
        Saves the response to the defined file instead of returning it, used by endpoints that
        return binary data such as screenshots

        The file object is returned

    .EXAMPLE
        Invoke-DattoBCDRRequest -Method GET -ResourceURI '/v1/bcdr/device' -UriFilter @{ _perPage = 10 }

        Invoke a rest method against the defined resource using the provided query parameters

    .EXAMPLE
        Invoke-DattoBCDRRequest -ResourceURI '/v1/bcdr/device' -UriFilter @{ _perPage = 500 } -AllResults

        Returns every device by requesting every page of the results

    .EXAMPLE
        Invoke-DattoBCDRRequest -Method PUT -ResourceURI '/v1/dtc/agent/12345/bandwidth' -Data @{ pauseWhileMetered = $true }

        Sends a write request with a JSON body

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/Internal/Invoke-DattoBCDRRequest.html
#>

    [CmdletBinding()]
    param (
        [Parameter()]
        [ValidateSet('GET', 'POST', 'PUT', 'PATCH', 'DELETE')]
        [string]$Method = 'GET',

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$ResourceURI,

        [Parameter()]
        [hashtable]$UriFilter,

        [Parameter()]
        [string[]]$MultiValueParameter,

        [Parameter()]
        [hashtable]$Headers,

        [Parameter()]
        $Data,

        [Parameter()]
        [switch]$AllResults,

        [Parameter()]
        [switch]$Raw,

        [Parameter()]
        [ValidateNotNullOrEmpty()]
        [string]$OutFile
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

        $IsWrite        = $Method -ne 'GET'
        $PageResults    = $AllResults -and -not $IsWrite

        $BaseUri = Get-DattoBCDRBaseURI -WarningAction SilentlyContinue
        $ApiKey  = Get-DattoBCDRAPIKey -AsPlainText -WarningAction SilentlyContinue
        if (-not $BaseUri -or -not $ApiKey) {
            throw "No authentication method or base uri found, please run Add-DattoBCDRAPIKey & Add-DattoBCDRBaseURI to continue"
        }

        # Windows PowerShell does not always negotiate TLS 1.2 by default
        if ($PSEdition -eq 'Desktop') {
            [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
        }

        # The Datto API uses basic authentication, the public key is the username & the secret key is the password
        $Credential = [Convert]::ToBase64String( [System.Text.Encoding]::ASCII.GetBytes( ('{0}:{1}' -f $ApiKey.PublicKey, $ApiKey.SecretKey) ) )
        $ApiKey     = $null

        $RequestHeaders = @{}
        foreach ($Key in $Headers.Keys) { $RequestHeaders[$Key] = $Headers[$Key] }
        $RequestHeaders['Authorization']    = "Basic $Credential"
        $RequestHeaders['Accept']           = if ($OutFile) { '*/*' } else { 'application/json' }

        $ResourceURI = '/' + $ResourceURI.TrimStart('/')

        function Get-ResponseDataName {
            # Paged responses return the data in the items property (or clients for /v1/bcdr/agent) next to the pagination property
            param ($Response)

            if ($Response -isnot [System.Management.Automation.PSCustomObject]) { return $null }

            $Names = @($Response.PSObject.Properties.Name)
            if ($Names -contains 'pagination') {
                if ($Names -contains 'items') { return 'items' }
                return ($Names | Where-Object { $_ -ne 'pagination' } | Select-Object -First 1)
            }
            if ($Names.Count -eq 1 -and $Names[0] -eq 'items') { return 'items' }

            return $null
        }

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $AllResponseData    = [System.Collections.Generic.List[object]]::new()
        $LastResponse       = $null
        $DataName           = $null
        $MorePages          = $false

        $Filter = @{}
        foreach ($Key in $UriFilter.Keys) { $Filter[$Key] = $UriFilter[$Key] }

        $Page = if ($Filter['_page']) { [int]$Filter['_page'] } else { 1 }

        do {

            if ($PageResults) { $Filter['_page'] = $Page }

            $QueryString    = ConvertTo-DattoBCDRQueryString -UriFilter $Filter -MultiValueParameter $MultiValueParameter
            $TargetUri      = $BaseUri + $ResourceURI
            if ($QueryString) { $TargetUri = $TargetUri + '?' + $QueryString }

            $InvokeParams = @{
                Method          = $Method
                Uri             = $TargetUri
                Headers         = $RequestHeaders
                UserAgent       = $DattoBCDRModuleUserAgent
                UseBasicParsing = $true
                ErrorAction     = 'Stop'
            }

            if ($PSBoundParameters.ContainsKey('Data')) {
                $InvokeParams.Body          = if ($Data -is [string]) { $Data } else { ConvertTo-Json -InputObject $Data -Depth $DattoBCDRModuleJSONConversionDepth -Compress }
                $InvokeParams.ContentType   = 'application/json; charset=utf-8'
            }

            # Keeps the API keys out of the debug variable
            $DebugParams = @{} + $InvokeParams
            $DebugParams.Headers = @{} + $RequestHeaders
            $DebugParams.Headers['Authorization'] = 'Basic *******'
            Set-Variable -Name $ParameterName -Value $DebugParams -Scope Global -Force -Confirm:$false

            $RetryCount = 0
            $RetryMax   = 3
            $Response   = $null

            while ($null -eq $Response) {

                try {
                    $WebResponse    = Invoke-WebRequest @InvokeParams
                    $Bytes          = $WebResponse.RawContentStream.ToArray()
                    $ContentType    = "$($WebResponse.Headers['Content-Type'])"

                    if ($OutFile) {
                        $Response = $Bytes
                    }
                    elseif ($ContentType -and $ContentType -notmatch 'json|text|xml') {
                        # Binary data such as a screenshot is returned as a byte array
                        $Response = $Bytes
                    }
                    else {
                        # Windows PowerShell decodes responses without a charset as ISO-8859-1
                        $Content = [System.Text.Encoding]::UTF8.GetString($Bytes)

                        if ($ContentType -match 'json' -or $Content.TrimStart() -match '^[\{\[]') {
                            if ($Content.Trim()) { $Response = $Content | ConvertFrom-Json }

                            # An array with zero or one item is not returned as an array when it is converted from JSON
                            if ($Content.TrimStart().StartsWith('[')) { $Response = @($Response | Where-Object { $null -ne $_ }) }
                        }
                        else { $Response = $Content }
                    }

                    if ($null -eq $Response -or ($Response -is [string] -and -not $Response.Trim())) { $Response = [PSCustomObject]@{} }
                }
                catch {

                    $ErrorRecord    = $_
                    $StatusCode     = $null
                    $RetryAfter     = $null

                    if ($ErrorRecord.Exception.Response) {
                        $StatusCode = [int]$ErrorRecord.Exception.Response.StatusCode
                        try {
                            $ResponseHeaders = $ErrorRecord.Exception.Response.Headers
                            if ($ResponseHeaders.GetType().Name -eq 'HttpResponseHeaders') {
                                if ($ResponseHeaders.RetryAfter.Delta) { $RetryAfter = [int]$ResponseHeaders.RetryAfter.Delta.TotalSeconds }
                            }
                            elseif ($ResponseHeaders['Retry-After']) { $RetryAfter = [int]$ResponseHeaders['Retry-After'] }
                        }
                        catch { Write-Verbose "[ $FunctionName ] - Unable to read the Retry-After header" }
                    }

                    # Prefer the error detail returned by the API
                    $Detail = $ErrorRecord.Exception.Message
                    if ($ErrorRecord.ErrorDetails.Message) {
                        try {
                            $ApiError = $ErrorRecord.ErrorDetails.Message | ConvertFrom-Json -ErrorAction Stop
                            if ($ApiError.message)          { $Detail = "$($ApiError.message)" }
                            elseif ($ApiError.error.message){ $Detail = "$($ApiError.error.message)" }
                            elseif ($ApiError.error)        { $Detail = "$($ApiError.error)" }
                            else                            { $Detail = $ErrorRecord.ErrorDetails.Message }
                        }
                        catch { $Detail = $ErrorRecord.ErrorDetails.Message }
                    }

                    # A write request is never sent again because it could be applied twice
                    $Retryable = (-not $IsWrite) -and ( ( $null -eq $StatusCode ) -or ( $StatusCode -in 429, 502, 503, 504 ) )

                    if (-not $Retryable) {
                        Write-Warning 'The [ Invoke_DattoBCDRRequest_Parameters & CmdletName_Parameters ] variables can provide extra details'
                        switch ($StatusCode) {
                            401     { throw "Invoke-DattoBCDRRequest : [ 401 ] Unauthorized, verify the API keys - [ $ResourceURI ]" }
                            403     { throw "Invoke-DattoBCDRRequest : [ 403 ] Forbidden, the API keys are not allowed to access this resource - [ $ResourceURI ]" }
                            404     { throw "Invoke-DattoBCDRRequest : [ 404 ] URI not found - [ $ResourceURI ]" }
                            default { throw "Invoke-DattoBCDRRequest : [ $StatusCode ] $Detail - [ $ResourceURI ]" }
                        }
                    }

                    $RetryCount++
                    if ($RetryCount -ge $RetryMax) {
                        throw "Invoke-DattoBCDRRequest : Maximum retry attempts reached [ $RetryCount/$RetryMax ] - [ $StatusCode ] $Detail - [ $ResourceURI ]"
                    }

                    $WaitTime = [Math]::Min( [Math]::Pow(2, $RetryCount) + (Get-Random -Minimum 0 -Maximum 5), 60 )
                    if ($RetryAfter) { $WaitTime = [Math]::Min($RetryAfter, 120) }

                    Write-Warning "Invoke-DattoBCDRRequest : [ $StatusCode ] Retrying request [ $ResourceURI ] in [ $WaitTime ] seconds - Attempt [ $RetryCount/$RetryMax ]"
                    Start-Sleep -Seconds $WaitTime

                }

            }

            $LastResponse   = $Response
            $MorePages      = $false
            $DataName       = Get-ResponseDataName -Response $Response

            if ($PageResults -and $DataName -and $Response.PSObject.Properties['pagination']) {

                $TotalPages = [int]$Response.pagination.totalPages
                Write-Verbose "[ $FunctionName ] - Processing page [ $Page ] of [ $TotalPages ]"

                foreach ($Item in @($Response.$DataName)) { if ($null -ne $Item) { $AllResponseData.Add($Item) } }

                if ($Page -lt $TotalPages) {
                    $Page++
                    $MorePages = $true
                }

            }

        } while ($MorePages)

        if ($OutFile) {
            $OutPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutFile)
            [System.IO.File]::WriteAllBytes($OutPath, [byte[]]$LastResponse)
            return (Get-Item -LiteralPath $OutPath)
        }

        $WasPaged = $PageResults -and $DataName -and $LastResponse.PSObject.Properties['pagination']

        if ($WasPaged -and $Raw) {
            return [PSCustomObject]@{
                pagination  = [PSCustomObject]@{
                    page        = 1
                    perPage     = $LastResponse.pagination.perPage
                    totalPages  = $LastResponse.pagination.totalPages
                    count       = $LastResponse.pagination.count
                }
                $DataName   = $AllResponseData.ToArray()
            }
        }
        if ($WasPaged)  { return $AllResponseData.ToArray() }
        if ($Raw)       { return $LastResponse }

        if ($DataName)  { return $LastResponse.$DataName }

        if ($LastResponse -is [byte[]]) { return ,$LastResponse }

        return $LastResponse

    }

    end {}

}
#EndRegion '.\Private\ApiCalls\Invoke-DattoBCDRRequest.ps1' 352
#Region '.\Private\ApiKeys\Add-DattoBCDRAPIKey.ps1' -1

function Add-DattoBCDRAPIKey {
<#
    .SYNOPSIS
        Sets the API public & secret keys used to authenticate all API calls

    .DESCRIPTION
        The Add-DattoBCDRAPIKey cmdlet sets the API public & secret keys which are used to
        authenticate all API calls made to the Datto BCDR API

        The public key is stored in memory as plain text & the secret key is stored in memory
        as a SecureString

        Datto API keys are created in the Datto Partner Portal
            Admin > Integrations > API Keys

        The keys are sent using basic authentication, the public key is the username & the
        secret key is the password

        Use keys that are restricted to the minimum organizations that are required

    .PARAMETER ApiKeyPublic
        Defines your API public key

    .PARAMETER ApiKeySecret
        Defines your API secret key as plain text

        If neither ApiKeySecret nor ApiKeySecretSecureString is defined the cmdlet will prompt
        you to enter the secret key which will be stored as a SecureString

    .PARAMETER ApiKeySecretSecureString
        Input a SecureString object containing the API secret key

    .EXAMPLE
        Add-DattoBCDRAPIKey -ApiKeyPublic '12345'

        Uses '12345' as the public key & prompts to enter in the secret key which
        will be stored as a SecureString

    .EXAMPLE
        Add-DattoBCDRAPIKey -ApiKeyPublic '12345' -ApiKeySecret '123456789'

        Converts the secret key to a SecureString and stores both keys in global variables

    .EXAMPLE
        '123456789' | Add-DattoBCDRAPIKey -ApiKeyPublic '12345'

        The secret key is passed in from the pipeline

    .EXAMPLE
        Add-DattoBCDRAPIKey -ApiKeyPublic '12345' -ApiKeySecretSecureString (Read-Host -AsSecureString)

        Stores an existing SecureString object as the secret key

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/Internal/Add-DattoBCDRAPIKey.html
#>

    [CmdletBinding(DefaultParameterSetName = 'AsPlainText')]
    [Alias('Set-DattoBCDRAPIKey')]
    Param (
        [Parameter(Mandatory = $true, Position = 0)]
        [ValidateNotNullOrEmpty()]
        [string]$ApiKeyPublic,

        [Parameter(Mandatory = $false, Position = 1, ValueFromPipeline = $true, ParameterSetName = 'AsPlainText')]
        [AllowEmptyString()]
        [string]$ApiKeySecret,

        [Parameter(Mandatory = $true, ParameterSetName = 'AsSecureString')]
        [ValidateNotNullOrEmpty()]
        [securestring]$ApiKeySecretSecureString
    )

    begin {}

    process {

        switch ($PSCmdlet.ParameterSetName) {

            'AsPlainText'       {
                if ($ApiKeySecret) {
                    $SecureString = ConvertTo-SecureString $ApiKeySecret -AsPlainText -Force
                }
                else {
                    $SecureString = Read-Host -Prompt 'Please enter your API secret key' -AsSecureString
                }
            }

            'AsSecureString'    { $SecureString = $ApiKeySecretSecureString }

        }

        Set-Variable -Name 'DattoBCDRModuleApiKey'          -Value $ApiKeyPublic -Option ReadOnly -Scope Global -Force
        Set-Variable -Name 'DattoBCDRModuleApiSecretKey'    -Value $SecureString -Option ReadOnly -Scope Global -Force

    }

    end {}

}
#EndRegion '.\Private\ApiKeys\Add-DattoBCDRAPIKey.ps1' 104
#Region '.\Private\ApiKeys\Get-DattoBCDRAPIKey.ps1' -1

function Get-DattoBCDRAPIKey {
<#
    .SYNOPSIS
        Gets the Datto BCDR API public & secret keys

    .DESCRIPTION
        The Get-DattoBCDRAPIKey cmdlet gets the Datto BCDR API public & secret keys from
        the global variables and returns them as an object

        By default the secret key is returned as a SecureString

    .PARAMETER AsPlainText
        Decrypt and return the API secret key in plain text

    .EXAMPLE
        Get-DattoBCDRAPIKey

        Gets the API public & secret keys and returns them as an object with the
        secret key as a SecureString

    .EXAMPLE
        Get-DattoBCDRAPIKey -AsPlainText

        Gets the API public & secret keys and returns them as an object with the
        secret key as plain text

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/Internal/Get-DattoBCDRAPIKey.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    Param (
        [Parameter(Mandatory = $false)]
        [switch]$AsPlainText
    )

    begin {}

    process {

        try {

            if ($DattoBCDRModuleApiKey -and $DattoBCDRModuleApiSecretKey) {

                if ($AsPlainText) {
                    $BSTR = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($DattoBCDRModuleApiSecretKey)
                    [PSCustomObject]@{
                        PublicKey = $DattoBCDRModuleApiKey
                        SecretKey = [System.Runtime.InteropServices.Marshal]::PtrToStringBSTR($BSTR)
                    }
                }
                else {
                    [PSCustomObject]@{
                        PublicKey = $DattoBCDRModuleApiKey
                        SecretKey = $DattoBCDRModuleApiSecretKey
                    }
                }

            }
            else { Write-Warning "The Datto BCDR API keys are not set. Run Add-DattoBCDRAPIKey to set the API keys" }

        }
        catch {
            Write-Error $_
        }
        finally {
            if ($BSTR) { [System.Runtime.InteropServices.Marshal]::ZeroFreeBSTR($BSTR) }
        }

    }

    end {}

}
#EndRegion '.\Private\ApiKeys\Get-DattoBCDRAPIKey.ps1' 78
#Region '.\Private\ApiKeys\Remove-DattoBCDRAPIKey.ps1' -1

function Remove-DattoBCDRAPIKey {
<#
    .SYNOPSIS
        Removes the API public & secret keys from the global variables

    .DESCRIPTION
        The Remove-DattoBCDRAPIKey cmdlet removes the API public & secret keys
        from the global variables

    .EXAMPLE
        Remove-DattoBCDRAPIKey

        Removes the API public & secret keys from the global variables

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/Internal/Remove-DattoBCDRAPIKey.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Destroy', SupportsShouldProcess, ConfirmImpact = 'None')]
    Param ()

    begin {}

    process {

        if ([bool]$DattoBCDRModuleApiKey -or [bool]$DattoBCDRModuleApiSecretKey) {
            if ($PSCmdlet.ShouldProcess('DattoBCDRModuleApiKey, DattoBCDRModuleApiSecretKey')) {
                Remove-Variable -Name 'DattoBCDRModuleApiKey' -Scope Global -Force -ErrorAction SilentlyContinue
                Remove-Variable -Name 'DattoBCDRModuleApiSecretKey' -Scope Global -Force -ErrorAction SilentlyContinue
            }
        }
        else { Write-Warning "The Datto BCDR API keys are not set. Nothing to remove" }

    }

    end {}

}
#EndRegion '.\Private\ApiKeys\Remove-DattoBCDRAPIKey.ps1' 42
#Region '.\Private\ApiKeys\Test-DattoBCDRAPIKey.ps1' -1

function Test-DattoBCDRAPIKey {
<#
    .SYNOPSIS
        Test the Datto BCDR API public & secret keys

    .DESCRIPTION
        The Test-DattoBCDRAPIKey cmdlet tests the base URI & API keys that
        are defined by the Add-DattoBCDRBaseURI & Add-DattoBCDRAPIKey cmdlets

        Helpful when needing to validate general functionality or when using
        RMM deployment tools

        The test makes a single GET request to the /v1/bcdr/device endpoint that
        only asks for one device

        A 200 status code means the base URI & API keys are valid. A 401 status code means
        the API keys were not accepted & a 403 status code means the keys are valid but are
        not allowed to read devices

    .PARAMETER BaseUri
        Define the base URI for the Datto BCDR API connection
        using Datto's URI or a custom URI

        By default the value used is the one defined by the
        Add-DattoBCDRBaseURI function

    .EXAMPLE
        Test-DattoBCDRAPIKey

        Tests the base URI & API keys that are defined by the
        Add-DattoBCDRBaseURI & Add-DattoBCDRAPIKey cmdlets

    .EXAMPLE
        Test-DattoBCDRAPIKey -BaseUri https://myapi.gateway.celerium.org

        Tests the defined base URI & the API keys that were defined by
        the Add-DattoBCDRAPIKey cmdlet

        The full test uri in this example is:
            https://myapi.gateway.celerium.org/v1/bcdr/device?_perPage=1

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/Internal/Test-DattoBCDRAPIKey.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Test')]
    Param (
        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$BaseUri = $DattoBCDRModuleBaseUri
    )

    begin { $ResourceUri = '/v1/bcdr/device?_perPage=1' }

    process {

        $ApiKey = Get-DattoBCDRAPIKey -AsPlainText -WarningAction SilentlyContinue

        if ([bool]$BaseUri -eq $false -or [bool]$ApiKey -eq $false) {
            Write-Error "The BaseUri and or API keys are not set. Please run the Add-DattoBCDRAPIKey & Add-DattoBCDRBaseURI cmdlets before running this function"
            return
        }

        $TargetUri = $BaseUri.TrimEnd('/') + $ResourceUri
        Write-Verbose "Testing API keys against [ $TargetUri ]"

        # Windows PowerShell does not always negotiate TLS 1.2 by default
        if ($PSEdition -eq 'Desktop') {
            [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
        }

        try {

            $Credential = [Convert]::ToBase64String( [System.Text.Encoding]::ASCII.GetBytes( ('{0}:{1}' -f $ApiKey.PublicKey, $ApiKey.SecretKey) ) )

            $Headers = @{
                'Authorization' = "Basic $Credential"
                'Accept'        = 'application/json'
            }

            $Parameters = @{
                'Method'            = 'GET'
                'Uri'               = $TargetUri
                'Headers'           = $Headers
                'UserAgent'         = $DattoBCDRModuleUserAgent
                'UseBasicParsing'   = $true
            }

            $RestOutput = Invoke-WebRequest @Parameters -ErrorAction Stop

        }
        catch {

            # Windows PowerShell exposes StatusDescription, PowerShell Core exposes ReasonPhrase
            $Description = if ($PSEdition -eq 'Desktop') { $_.Exception.Response.StatusDescription } else { $_.Exception.Response.ReasonPhrase }

            [PSCustomObject]@{
                Method              = 'GET'
                StatusCode          = [int]$_.Exception.Response.StatusCode
                StatusDescription   = $Description
                Message             = $_.Exception.Message
                URI                 = $TargetUri
            }

        }
        finally {
            $Headers    = $null
            $Credential = $null
            $ApiKey     = $null
        }

        if ($RestOutput) {

            [PSCustomObject]@{
                StatusCode          = [int]$RestOutput.StatusCode
                StatusDescription   = $RestOutput.StatusDescription
                URI                 = $TargetUri
            }

        }

    }

    end {}

}
#EndRegion '.\Private\ApiKeys\Test-DattoBCDRAPIKey.ps1' 130
#Region '.\Private\BaseUri\Add-DattoBCDRBaseURI.ps1' -1

function Add-DattoBCDRBaseURI {
<#
    .SYNOPSIS
        Sets the base URI for the Datto BCDR API connection

    .DESCRIPTION
        The Add-DattoBCDRBaseURI cmdlet sets the base URI which is used
        to construct the full URI for all API calls

        Only the scheme and host of the URL are kept, the API paths such as
        /v1/bcdr/device are added by each function. This means an older base URI
        such as https://api.datto.com/v1 is also accepted

    .PARAMETER BaseURI
        Sets the base URI for the Datto BCDR API connection

        The URL must use https

        Default value: https://api.datto.com

    .PARAMETER DataCenter
        Defines the data center to use, which sets a predefined base URI

        Allowed values:
        'US'

        US = https://api.datto.com

    .EXAMPLE
        Add-DattoBCDRBaseURI

        The base URI will use https://api.datto.com

    .EXAMPLE
        Add-DattoBCDRBaseURI -DataCenter US

        The base URI will use https://api.datto.com

    .EXAMPLE
        'https://myapi.gateway.celerium.org' | Add-DattoBCDRBaseURI

        The base URI is passed in from the pipeline and will use https://myapi.gateway.celerium.org

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/Internal/Add-DattoBCDRBaseURI.html
#>

    [CmdletBinding(DefaultParameterSetName = 'CustomUri')]
    [Alias('Set-DattoBCDRBaseURI')]
    Param (
        [Parameter(Mandatory = $false, ValueFromPipeline = $true, Position = 0, ParameterSetName = 'CustomUri')]
        [ValidateNotNullOrEmpty()]
        [string]$BaseURI = 'https://api.datto.com',

        [Parameter(Mandatory = $true, ParameterSetName = 'DataCenter')]
        [ValidateSet('US')]
        [string]$DataCenter
    )

    begin {}

    process {

        if ($PSCmdlet.ParameterSetName -eq 'DataCenter') {
            switch ($DataCenter) {
                'US' { $BaseURI = 'https://api.datto.com' }
            }
        }

        $ParsedUri = $null
        if (-not [System.Uri]::TryCreate($BaseURI.Trim(), [System.UriKind]::Absolute, [ref]$ParsedUri) -or $ParsedUri.Scheme -ne 'https') {
            throw "The base URI [ $BaseURI ] is not valid, it must be an absolute https url such as https://api.datto.com"
        }

        $NormalizedUri = $ParsedUri.GetLeftPart([System.UriPartial]::Authority)

        Write-Verbose "Using URI: [ $NormalizedUri ]"
        Set-Variable -Name 'DattoBCDRModuleBaseUri'          -Value $NormalizedUri               -Option ReadOnly -Scope Global -Force
        Set-Variable -Name 'DattoBCDRModuleBaseUriComplete'  -Value ($NormalizedUri + '/v1')     -Option ReadOnly -Scope Global -Force

    }

    end {}

}
#EndRegion '.\Private\BaseUri\Add-DattoBCDRBaseURI.ps1' 89
#Region '.\Private\BaseUri\Get-DattoBCDRBaseURI.ps1' -1

function Get-DattoBCDRBaseURI {
<#
    .SYNOPSIS
        Shows the Datto BCDR base URI

    .DESCRIPTION
        The Get-DattoBCDRBaseURI cmdlet shows the DattoBCDR base URI from
        the global variable

    .PARAMETER AndApiUri
        Also include the default API path (/v1)

    .EXAMPLE
        Get-DattoBCDRBaseURI

        Shows the Datto BCDR base URI value defined in the global variable

    .EXAMPLE
        Get-DattoBCDRBaseURI -AndApiUri

        Shows the Datto BCDR base URI value with the default API path defined in the global variable

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/Internal/Get-DattoBCDRBaseURI.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    Param (
        [Parameter(Mandatory = $false)]
        [switch]$AndApiUri
    )

    begin {}

    process {

        if ([bool]$DattoBCDRModuleBaseUri) {
            if ($AndApiUri) { $DattoBCDRModuleBaseUriComplete }
            else { $DattoBCDRModuleBaseUri }
        }
        else { Write-Warning "The Datto BCDR base URI is not set. Run Add-DattoBCDRBaseURI to set the base URI." }

    }

    end {}

}
#EndRegion '.\Private\BaseUri\Get-DattoBCDRBaseURI.ps1' 51
#Region '.\Private\BaseUri\Remove-DattoBCDRBaseURI.ps1' -1

function Remove-DattoBCDRBaseURI {
<#
    .SYNOPSIS
        Removes the Datto BCDR base URI global variable

    .DESCRIPTION
        The Remove-DattoBCDRBaseURI cmdlet removes the Datto BCDR base URI from
        the global variable

    .EXAMPLE
        Remove-DattoBCDRBaseURI

        Removes the Datto BCDR base URI value from the global variable

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/Internal/Remove-DattoBCDRBaseURI.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Destroy', SupportsShouldProcess, ConfirmImpact = 'None')]
    Param ()

    begin {}

    process {

        switch ([bool]$DattoBCDRModuleBaseUri) {

            $true   {
                if ($PSCmdlet.ShouldProcess('DattoBCDRModuleBaseUri')) {
                    Remove-Variable -Name "DattoBCDRModuleBaseUri" -Scope Global -Force
                    Remove-Variable -Name "DattoBCDRModuleBaseUriComplete" -Scope Global -Force
                }
            }
            $false  { Write-Warning "The Datto BCDR base URI variable is not set. Nothing to remove" }

        }

    }

    end {}

}
#EndRegion '.\Private\BaseUri\Remove-DattoBCDRBaseURI.ps1' 46
#Region '.\Private\ModuleSettings\Export-DattoBCDRModuleSettings.ps1' -1

function Export-DattoBCDRModuleSettings {
<#
    .SYNOPSIS
        Exports the DattoBCDR BaseURI, API, & JSON configuration information to file

    .DESCRIPTION
        The Export-DattoBCDRModuleSettings cmdlet exports the DattoBCDR BaseURI, API, & JSON configuration information to file

        Making use of PowerShell's System.Security.SecureString type, exporting module settings encrypts your API secret key in a format
        that can only be unencrypted with the your Windows account as this encryption is tied to your user principal
        This means that you cannot copy your configuration file to another computer or user account and expect it to work

        On Linux & macOS the SecureString is NOT encrypted, it is recommended to use the DATTOBCDR_BASE_URI,
        DATTOBCDR_API_KEY_PUBLIC, & DATTOBCDR_API_KEY_SECRET environment variables or a secret store instead

    .PARAMETER DattoBCDRConfigPath
        Define the location to store the DattoBCDR configuration file

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.DattoBCDR

    .PARAMETER DattoBCDRConfigFile
        Define the name of the DattoBCDR configuration file

        By default the configuration file is named:
            config.psd1

    .EXAMPLE
        Export-DattoBCDRModuleSettings

        Validates that the BaseURI, API, and JSON depth are set then exports their values
        to the current user's DattoBCDR configuration file located at:
            $env:USERPROFILE\Celerium.DattoBCDR\config.psd1

    .EXAMPLE
        Export-DattoBCDRModuleSettings -DattoBCDRConfigPath C:\Celerium.DattoBCDR -DattoBCDRConfigFile MyConfig.psd1

        Validates that the BaseURI, API, and JSON depth are set then exports their values
        to the current user's DattoBCDR configuration file located at:
            C:\Celerium.DattoBCDR\MyConfig.psd1

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/Internal/Export-DattoBCDRModuleSettings.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Set')]
    Param (
        [Parameter()]
        [Alias('DattoBCDRConfPath')]
        [string]$DattoBCDRConfigPath = $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.DattoBCDR"}else{".Celerium.DattoBCDR"}) ),

        [Parameter()]
        [Alias('DattoBCDRConfFile')]
        [string]$DattoBCDRConfigFile = 'config.psd1'
    )

    begin {}

    process {

        if ($IsWindows -or $PSEdition -eq 'Desktop') {
            Write-Verbose "Secrets are stored using the Windows Data Protection API (DPAPI)"
        }
        else {
            Write-Warning "DPAPI provides user context encryption in Windows but NOT in other operating systems like Linux or UNIX. It is recommended to use the DATTOBCDR_BASE_URI, DATTOBCDR_API_KEY_PUBLIC, & DATTOBCDR_API_KEY_SECRET environment variables or a more secure & cross-platform storage method"
        }

        $DattoBCDRConfig = Join-Path -Path $DattoBCDRConfigPath -ChildPath $DattoBCDRConfigFile

        $GlobalModuleVariables = @('DattoBCDRModuleBaseUri', 'DattoBCDRModuleBaseUriComplete', 'DattoBCDRModuleApiKey', 'DattoBCDRModuleApiSecretKey', 'DattoBCDRModuleJSONConversionDepth')

        $MissingVariables = foreach ($GlobalVariable in $GlobalModuleVariables) {
            if (-not (Get-Variable -Name $GlobalVariable -ErrorAction SilentlyContinue)) { $GlobalVariable }
        }

        if ($MissingVariables) {
            throw "Failed to export DattoBCDR Module settings, the required module variables [ $($MissingVariables -join ', ') ] are not set"
        }

        $SecureString = $DattoBCDRModuleApiSecretKey | ConvertFrom-SecureString

        if ($IsWindows -or $PSEdition -eq 'Desktop') {
            New-Item -Path $DattoBCDRConfigPath -ItemType Directory -Force | ForEach-Object { $_.Attributes = $_.Attributes -bor "Hidden" }
        }
        else {
            New-Item -Path $DattoBCDRConfigPath -ItemType Directory -Force > $null
        }

@"
@{
    DattoBCDRModuleBaseUri             = '$($DattoBCDRModuleBaseUri -replace "'","''")'
    DattoBCDRModuleBaseUriComplete     = '$($DattoBCDRModuleBaseUriComplete -replace "'","''")'
    DattoBCDRModuleApiKey              = '$($DattoBCDRModuleApiKey -replace "'","''")'
    DattoBCDRModuleApiSecretKey        = '$SecureString'
    DattoBCDRModuleJSONConversionDepth = '$DattoBCDRModuleJSONConversionDepth'
}
"@ | Out-File -FilePath $DattoBCDRConfig -Force

    }

    end {}

}
#EndRegion '.\Private\ModuleSettings\Export-DattoBCDRModuleSettings.ps1' 107
#Region '.\Private\ModuleSettings\Get-DattoBCDRModuleSettings.ps1' -1

function Get-DattoBCDRModuleSettings {
<#
    .SYNOPSIS
        Gets the saved DattoBCDR configuration settings

    .DESCRIPTION
        The Get-DattoBCDRModuleSettings cmdlet gets the saved DattoBCDR configuration settings
        from the local system

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.DattoBCDR

    .PARAMETER DattoBCDRConfigPath
        Define the location to store the DattoBCDR configuration file

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.DattoBCDR

    .PARAMETER DattoBCDRConfigFile
        Define the name of the DattoBCDR configuration file

        By default the configuration file is named:
            config.psd1

    .PARAMETER OpenConfigFile
        Opens the DattoBCDR configuration file

    .EXAMPLE
        Get-DattoBCDRModuleSettings

        Gets the contents of the configuration file that was created with the
        Export-DattoBCDRModuleSettings

        The default location of the DattoBCDR configuration file is:
            $env:USERPROFILE\Celerium.DattoBCDR\config.psd1

    .EXAMPLE
        Get-DattoBCDRModuleSettings -DattoBCDRConfigPath C:\Celerium.DattoBCDR -DattoBCDRConfigFile MyConfig.psd1 -OpenConfigFile

        Opens the configuration file from the defined location in the default editor

        The location of the DattoBCDR configuration file in this example is:
            C:\Celerium.DattoBCDR\MyConfig.psd1

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/Internal/Get-DattoBCDRModuleSettings.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    Param (
        [Parameter()]
        [Alias('DattoBCDRConfPath')]
        [string]$DattoBCDRConfigPath = $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.DattoBCDR"}else{".Celerium.DattoBCDR"}) ),

        [Parameter()]
        [Alias('DattoBCDRConfFile')]
        [string]$DattoBCDRConfigFile = 'config.psd1',

        [Parameter()]
        [Alias('OpenConfFile')]
        [switch]$OpenConfigFile
    )

    begin {
        $DattoBCDRConfig = Join-Path -Path $DattoBCDRConfigPath -ChildPath $DattoBCDRConfigFile
    }

    process {

        if (Test-Path -Path $DattoBCDRConfig) {

            if($OpenConfigFile) {
                Invoke-Item -Path $DattoBCDRConfig
            }
            else{
                Import-LocalizedData -BaseDirectory $DattoBCDRConfigPath -Filename $DattoBCDRConfigFile
            }

        }
        else{
            Write-Verbose "No configuration file found at [ $DattoBCDRConfig ]"
        }

    }

    end {}

}
#EndRegion '.\Private\ModuleSettings\Get-DattoBCDRModuleSettings.ps1' 92
#Region '.\Private\ModuleSettings\Import-DattoBCDRModuleSettings.ps1' -1

function Import-DattoBCDRModuleSettings {
<#
    .SYNOPSIS
        Imports the DattoBCDR BaseURI, API, & JSON configuration information to the current session

    .DESCRIPTION
        The Import-DattoBCDRModuleSettings cmdlet imports the DattoBCDR BaseURI, API, & JSON configuration
        information stored in the DattoBCDR configuration file to the users current session

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.DattoBCDR

        The DATTOBCDR_BASE_URI, DATTOBCDR_API_KEY_PUBLIC, & DATTOBCDR_API_KEY_SECRET environment variables
        are also supported and take precedence over the values stored in the configuration file

    .PARAMETER DattoBCDRConfigPath
        Define the location to store the DattoBCDR configuration file

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.DattoBCDR

    .PARAMETER DattoBCDRConfigFile
        Define the name of the DattoBCDR configuration file

        By default the configuration file is named:
            config.psd1

    .EXAMPLE
        Import-DattoBCDRModuleSettings

        Validates that the configuration file created with the Export-DattoBCDRModuleSettings cmdlet exists
        then imports the stored data into the current users session

        The default location of the DattoBCDR configuration file is:
            $env:USERPROFILE\Celerium.DattoBCDR\config.psd1

    .EXAMPLE
        Import-DattoBCDRModuleSettings -DattoBCDRConfigPath C:\Celerium.DattoBCDR -DattoBCDRConfigFile MyConfig.psd1

        Validates that the configuration file created with the Export-DattoBCDRModuleSettings cmdlet exists
        then imports the stored data into the current users session

        The location of the DattoBCDR configuration file in this example is:
            C:\Celerium.DattoBCDR\MyConfig.psd1

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/Internal/Import-DattoBCDRModuleSettings.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Set')]
    Param (
        [Parameter()]
        [Alias('DattoBCDRConfPath')]
        [string]$DattoBCDRConfigPath = $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.DattoBCDR"}else{".Celerium.DattoBCDR"}) ),

        [Parameter()]
        [Alias('DattoBCDRConfFile')]
        [string]$DattoBCDRConfigFile = 'config.psd1'
    )

    begin {

        $DattoBCDRConfig = Join-Path -Path $DattoBCDRConfigPath -ChildPath $DattoBCDRConfigFile

        $ModuleVersion = if ($MyInvocation.MyCommand.Version) { $MyInvocation.MyCommand.Version.ToString() } else { '1.0.0' }

        switch ($PSVersionTable.PSEdition){
            'Core'      { $UserAgent = "Celerium.DattoBCDR/$ModuleVersion - PowerShell/$($PSVersionTable.PSVersion) ($($PSVersionTable.Platform) $($PSVersionTable.OS))" }
            'Desktop'   { $UserAgent = "Celerium.DattoBCDR/$ModuleVersion - WindowsPowerShell/$($PSVersionTable.PSVersion) ($($PSVersionTable.BuildVersion))" }
            default     { $UserAgent = "Celerium.DattoBCDR/$ModuleVersion - PowerShell/$($PSVersionTable.PSVersion)" }
        }

    }

    process {

        Set-Variable -Name "DattoBCDRModuleUserAgent"            -Value $UserAgent -Scope Global -Force
        Set-Variable -Name "DattoBCDRModuleJSONConversionDepth"  -Value 100 -Scope Global -Force

        if (Test-Path -Path $DattoBCDRConfig) {

            try {
                $TempConfig = Import-PowerShellDataFile -Path $DattoBCDRConfig -ErrorAction Stop

                Set-Variable -Name "DattoBCDRModuleBaseUri"           -Value $TempConfig.DattoBCDRModuleBaseUri             -Option ReadOnly -Scope Global -Force
                Set-Variable -Name "DattoBCDRModuleBaseUriComplete"   -Value $TempConfig.DattoBCDRModuleBaseUriComplete     -Option ReadOnly -Scope Global -Force

                if ($TempConfig.DattoBCDRModuleJSONConversionDepth) {
                    Set-Variable -Name "DattoBCDRModuleJSONConversionDepth" -Value ([int]$TempConfig.DattoBCDRModuleJSONConversionDepth) -Scope Global -Force
                }

                if ($TempConfig.DattoBCDRModuleApiKey) {
                    Set-Variable -Name "DattoBCDRModuleApiKey"        -Value $TempConfig.DattoBCDRModuleApiKey -Option ReadOnly -Scope Global -Force
                }

                if ($TempConfig.DattoBCDRModuleApiSecretKey) {
                    $SecretKey = ConvertTo-SecureString $TempConfig.DattoBCDRModuleApiSecretKey
                    Set-Variable -Name "DattoBCDRModuleApiSecretKey"  -Value $SecretKey -Option ReadOnly -Scope Global -Force
                }

                Write-Verbose "Celerium.DattoBCDR Module configuration loaded successfully from [ $DattoBCDRConfig ]"
            }
            catch {
                Write-Warning "The Celerium.DattoBCDR Module configuration at [ $DattoBCDRConfig ] could not be loaded - $($_.Exception.Message)"
            }
            finally {
                Remove-Variable -Name "TempConfig" -ErrorAction SilentlyContinue
            }

        }
        else {
            Write-Verbose "No configuration file found at [ $DattoBCDRConfig ] run Add-DattoBCDRAPIKey & Add-DattoBCDRBaseURI to get started"
        }

        # Environment variables take precedence & are the recommended method for CI\CD, Linux, & macOS
        if ($env:DATTOBCDR_BASE_URI) {
            try { Add-DattoBCDRBaseURI -BaseUri $env:DATTOBCDR_BASE_URI }
            catch { Write-Warning "The DATTOBCDR_BASE_URI environment variable is not valid - $($_.Exception.Message)" }
        }

        if ($env:DATTOBCDR_API_KEY_PUBLIC -and $env:DATTOBCDR_API_KEY_SECRET) {
            Add-DattoBCDRAPIKey -ApiKeyPublic $env:DATTOBCDR_API_KEY_PUBLIC -ApiKeySecret $env:DATTOBCDR_API_KEY_SECRET
        }
        elseif ($env:DATTOBCDR_API_KEY_PUBLIC -or $env:DATTOBCDR_API_KEY_SECRET) {
            Write-Warning 'Both the DATTOBCDR_API_KEY_PUBLIC & DATTOBCDR_API_KEY_SECRET environment variables must be set, the API keys were not loaded from the environment'
        }

    }

    end {}

}
#EndRegion '.\Private\ModuleSettings\Import-DattoBCDRModuleSettings.ps1' 136
#Region '.\Private\ModuleSettings\Initialize-DattoBCDRModuleSettings.ps1' -1

#Used to auto load either baseline settings or saved configurations when the module is imported
Import-DattoBCDRModuleSettings -Verbose:$false
#EndRegion '.\Private\ModuleSettings\Initialize-DattoBCDRModuleSettings.ps1' 3
#Region '.\Private\ModuleSettings\Remove-DattoBCDRModuleSettings.ps1' -1

function Remove-DattoBCDRModuleSettings {
<#
    .SYNOPSIS
        Removes the stored DattoBCDR configuration folder

    .DESCRIPTION
        The Remove-DattoBCDRModuleSettings cmdlet removes the DattoBCDR folder and its files
        This cmdlet also has the option to remove sensitive DattoBCDR variables as well

        By default configuration files are stored in the following location and will be removed:
            $env:USERPROFILE\Celerium.DattoBCDR

    .PARAMETER DattoBCDRConfigPath
        Define the location of the DattoBCDR configuration folder

        By default the configuration folder is located at:
            $env:USERPROFILE\Celerium.DattoBCDR

    .PARAMETER AndVariables
        Define if sensitive DattoBCDR variables should be removed as well

        By default the variables are not removed

    .EXAMPLE
        Remove-DattoBCDRModuleSettings

        Checks to see if the default configuration folder exists and removes it if it does

        The default location of the DattoBCDR configuration folder is:
            $env:USERPROFILE\Celerium.DattoBCDR

    .EXAMPLE
        Remove-DattoBCDRModuleSettings -DattoBCDRConfigPath C:\Celerium.DattoBCDR -AndVariables

        Checks to see if the defined configuration folder exists and removes it if it does
        If sensitive DattoBCDR variables exist then they are removed as well

        The location of the DattoBCDR configuration folder in this example is:
            C:\Celerium.DattoBCDR

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/Internal/Remove-DattoBCDRModuleSettings.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Destroy',SupportsShouldProcess, ConfirmImpact = 'None')]
    Param (
        [Parameter()]
        [Alias('DattoBCDRConfPath')]
        [string]$DattoBCDRConfigPath = $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.DattoBCDR"}else{".Celerium.DattoBCDR"}) ),

        [Parameter()]
        [switch]$AndVariables
    )

    begin {}

    process {

        if(Test-Path $DattoBCDRConfigPath)  {

            Remove-Item -Path $DattoBCDRConfigPath -Recurse -Force -WhatIf:$WhatIfPreference

            If ($AndVariables) {
                Remove-DattoBCDRAPIKey
                Remove-DattoBCDRBaseURI
            }

            if ($WhatIfPreference -eq $false) {

                if (!(Test-Path $DattoBCDRConfigPath)) {
                    Write-Output "The Celerium.DattoBCDR configuration folder has been removed successfully from [ $DattoBCDRConfigPath ]"
                }
                else {
                    Write-Error "The Celerium.DattoBCDR configuration folder could not be removed from [ $DattoBCDRConfigPath ]"
                }

            }

        }
        else {
            Write-Warning "No configuration folder found at [ $DattoBCDRConfigPath ]"
        }

    }

    end {}

}
#EndRegion '.\Private\ModuleSettings\Remove-DattoBCDRModuleSettings.ps1' 92
#Region '.\Public\BCDR\Get-DattoBCDRAgent.ps1' -1

function Get-DattoBCDRAgent {
<#
    .SYNOPSIS
        Returns a list of your clients (organizations) and their respective agents / Get agents for a given device

    .DESCRIPTION
        Parameter set [ List ] - The Get-DattoBCDRAgent cmdlet invokes the GET method of the /v1/bcdr/agent endpoint (Returns a list of your clients (organizations) and their respective agents)

        Results are filtered if your API key is restricted to an organization.

        Parameter set [ BySerialNumber ] - The Get-DattoBCDRAgent cmdlet invokes the GET method of the /v1/bcdr/device/{serialNumber}/asset/agent endpoint (Get agents for a given device)

        If your API key is restricted to an organization, the device must belong to it.

    .PARAMETER Page
        Defines the page number to return

        Default value: 1

    .PARAMETER PerPage
        Defines the number of items to return with each page

        Default value: 25

    .PARAMETER SerialNumber
        Device's serial number

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PerPage is not defined 500 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (pagination & data) instead of only the data

    .EXAMPLE
        Get-DattoBCDRAgent

        Returns the result of the /v1/bcdr/agent endpoint

    .EXAMPLE
        Get-DattoBCDRAgent -Page 2 -PerPage 10

        Returns the second page of 10 items from the /v1/bcdr/agent endpoint

    .EXAMPLE
        Get-DattoBCDRAgent -AllResults

        Returns every item from the /v1/bcdr/agent endpoint by requesting every page of the results

    .EXAMPLE
        Get-DattoBCDRAgent -SerialNumber 'ABC123ABC1'

        Returns the result of the /v1/bcdr/device/{serialNumber}/asset/agent endpoint

    .EXAMPLE
        Get-DattoBCDRAgent -SerialNumber 'ABC123ABC1' -AllResults

        Returns every item from the /v1/bcdr/device/{serialNumber}/asset/agent endpoint by requesting every page of the results

    .NOTES
        Endpoint : GET /v1/bcdr/agent
        Endpoint : GET /v1/bcdr/device/{serialNumber}/asset/agent

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/BCDR/Get-DattoBCDRAgent.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'BySerialNumber')]
        [ValidateNotNullOrEmpty()]
        [string]$SerialNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'BySerialNumber')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$Page,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PerPage,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $false, ParameterSetName = 'BySerialNumber')]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'BySerialNumber' {
                $ResourceUri = "/v1/bcdr/device/$([System.Uri]::EscapeDataString($SerialNumber))/asset/agent"
                $UriParameters = Get-DattoBCDRUriParameter -BoundParameter $PSBoundParameters -Exclude 'SerialNumber' -NameMap @{ 'Page' = '_page' }
            }
            default {
                $ResourceUri = "/v1/bcdr/agent"
                $UriParameters = Get-DattoBCDRUriParameter -BoundParameter $PSBoundParameters -NameMap @{ 'Page' = '_page'; 'PerPage' = '_perPage' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PerPage')) { $UriParameters['_perPage'] = 500 }
            }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-DattoBCDRRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\BCDR\Get-DattoBCDRAgent.ps1' 132
#Region '.\Public\BCDR\Get-DattoBCDRAlert.ps1' -1

function Get-DattoBCDRAlert {
<#
    .SYNOPSIS
        Get alerts for a given device

    .DESCRIPTION
        The Get-DattoBCDRAlert cmdlet invokes the GET method of the /v1/bcdr/device/{serialNumber}/alert endpoint (Get alerts for a given device)

        If your API key is restricted to an organization, the device must belong to it.

    .PARAMETER SerialNumber
        Device's serial number

    .PARAMETER Page
        Defines the page number to return

        Default value: 1

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

    .PARAMETER Raw
        Returns the full API response (pagination & data) instead of only the data

    .EXAMPLE
        Get-DattoBCDRAlert -SerialNumber 'ABC123ABC1'

        Returns the result of the /v1/bcdr/device/{serialNumber}/alert endpoint

    .EXAMPLE
        Get-DattoBCDRAlert -SerialNumber 'ABC123ABC1' -AllResults

        Returns every item from the /v1/bcdr/device/{serialNumber}/alert endpoint by requesting every page of the results

    .NOTES
        Endpoint : GET /v1/bcdr/device/{serialNumber}/alert

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/BCDR/Get-DattoBCDRAlert.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$SerialNumber,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$Page,

        [Parameter(Mandatory = $false)]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/v1/bcdr/device/$([System.Uri]::EscapeDataString($SerialNumber))/alert"
        $UriParameters = Get-DattoBCDRUriParameter -BoundParameter $PSBoundParameters -Exclude 'SerialNumber' -NameMap @{ 'Page' = '_page' }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-DattoBCDRRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\BCDR\Get-DattoBCDRAlert.ps1' 90
#Region '.\Public\BCDR\Get-DattoBCDRAsset.ps1' -1

function Get-DattoBCDRAsset {
<#
    .SYNOPSIS
        Get assets (agents and shares) for a given device / Get an asset(s)(agent or share) for a specific volume on a device

    .DESCRIPTION
        Parameter set [ List ] - The Get-DattoBCDRAsset cmdlet invokes the GET method of the /v1/bcdr/device/{serialNumber}/asset endpoint (Get assets (agents and shares) for a given device)

        If your API key is restricted to an organization, the device must belong to it.

        Parameter set [ ById ] - The Get-DattoBCDRAsset cmdlet invokes the GET method of the /v1/bcdr/device/{serialNumber}/asset/{volumeName} endpoint (Get an asset(s)(agent or share) for a specific volume on a device)

        If your API key is restricted to an organization, the device must belong to it.

    .PARAMETER SerialNumber
        Device's serial number

    .PARAMETER Page
        Defines the page number to return

        Default value: 1

    .PARAMETER PerPage
        Defines the number of items to return with each page

        Default value: 25

    .PARAMETER VolumeName
        Name of the protected volume. (The content of the 'volume' field when calling '/v1/bcdr/device/{serialNumber}/asset')

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PerPage is not defined 500 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (pagination & data) instead of only the data

    .EXAMPLE
        Get-DattoBCDRAsset -SerialNumber 'ABC123ABC1'

        Returns the result of the /v1/bcdr/device/{serialNumber}/asset endpoint

    .EXAMPLE
        Get-DattoBCDRAsset -SerialNumber 'ABC123ABC1' -Page 2 -PerPage 10

        Returns the second page of 10 items from the /v1/bcdr/device/{serialNumber}/asset endpoint

    .EXAMPLE
        Get-DattoBCDRAsset -SerialNumber 'ABC123ABC1' -AllResults

        Returns every item from the /v1/bcdr/device/{serialNumber}/asset endpoint by requesting every page of the results

    .EXAMPLE
        Get-DattoBCDRAsset -SerialNumber 'ABC123ABC1' -VolumeName 'C'

        Returns the result of the /v1/bcdr/device/{serialNumber}/asset/{volumeName} endpoint

    .NOTES
        Endpoint : GET /v1/bcdr/device/{serialNumber}/asset
        Endpoint : GET /v1/bcdr/device/{serialNumber}/asset/{volumeName}

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/BCDR/Get-DattoBCDRAsset.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    [Alias('Get-DattoBCDRVolume')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'List')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [string]$SerialNumber,

        [Parameter(Mandatory = $true, Position = 1, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [string]$VolumeName,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$Page,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PerPage,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'ById' {
                $ResourceUri = "/v1/bcdr/device/$([System.Uri]::EscapeDataString($SerialNumber))/asset/$([System.Uri]::EscapeDataString($VolumeName))"
                $UriParameters = Get-DattoBCDRUriParameter -BoundParameter $PSBoundParameters -Exclude 'SerialNumber', 'VolumeName'
            }
            default {
                $ResourceUri = "/v1/bcdr/device/$([System.Uri]::EscapeDataString($SerialNumber))/asset"
                $UriParameters = Get-DattoBCDRUriParameter -BoundParameter $PSBoundParameters -Exclude 'SerialNumber' -NameMap @{ 'Page' = '_page'; 'PerPage' = '_perPage' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PerPage')) { $UriParameters['_perPage'] = 500 }
            }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-DattoBCDRRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\BCDR\Get-DattoBCDRAsset.ps1' 134
#Region '.\Public\BCDR\Get-DattoBCDRAssetScreenshot.ps1' -1

function Get-DattoBCDRAssetScreenshot {
<#
    .SYNOPSIS
        Get the latest screenshot binary image data for a specific volume on a device

    .DESCRIPTION
        The Get-DattoBCDRAssetScreenshot cmdlet invokes the GET method of the /v1/bcdr/device/{serialNumber}/asset/{volumeName}/screenshot/latest endpoint (Get the latest screenshot binary image data for a specific volume on a device)

        Returns the binary image data (PNG format) of the latest screenshot for the specified device and volume. If your API key is restricted to an organization, the device must belong to it.

    .PARAMETER SerialNumber
        Device's serial number

    .PARAMETER VolumeName
        Name of the protected volume. (The content of the 'volume' field when calling '/v1/bcdr/device/{serialNumber}/asset')

    .PARAMETER OutFile
        Saves the image to the defined file & returns the file object

        When not defined the image is returned as a byte array

    .PARAMETER Raw
        Returns the full API response (pagination & data) instead of only the data

    .EXAMPLE
        Get-DattoBCDRAssetScreenshot -SerialNumber 'ABC123ABC1' -VolumeName 'C'

        Returns the image of the /v1/bcdr/device/{serialNumber}/asset/{volumeName}/screenshot/latest endpoint as a byte array

    .EXAMPLE
        Get-DattoBCDRAssetScreenshot -SerialNumber 'ABC123ABC1' -VolumeName 'C' -OutFile '.\screenshot.jpg'

        Saves the image of the /v1/bcdr/device/{serialNumber}/asset/{volumeName}/screenshot/latest endpoint to a file

    .NOTES
        Endpoint : GET /v1/bcdr/device/{serialNumber}/asset/{volumeName}/screenshot/latest

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/BCDR/Get-DattoBCDRAssetScreenshot.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$SerialNumber,

        [Parameter(Mandatory = $true, Position = 1, ValueFromPipelineByPropertyName = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$VolumeName,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$OutFile,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/v1/bcdr/device/$([System.Uri]::EscapeDataString($SerialNumber))/asset/$([System.Uri]::EscapeDataString($VolumeName))/screenshot/latest"
        $UriParameters = Get-DattoBCDRUriParameter -BoundParameter $PSBoundParameters -Exclude 'SerialNumber', 'VolumeName'

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($OutFile) { $InvokeParams.OutFile = $OutFile }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-DattoBCDRRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\BCDR\Get-DattoBCDRAssetScreenshot.ps1' 91
#Region '.\Public\BCDR\Get-DattoBCDRDevice.ps1' -1

function Get-DattoBCDRDevice {
<#
    .SYNOPSIS
        Returns a list of your devices / Get device information by serial number

    .DESCRIPTION
        Parameter set [ List ] - The Get-DattoBCDRDevice cmdlet invokes the GET method of the /v1/bcdr/device endpoint (Returns a list of your devices)

        Results are filtered if your API key is restricted to an organization.

        Parameter set [ ById ] - The Get-DattoBCDRDevice cmdlet invokes the GET method of the /v1/bcdr/device/{serialNumber} endpoint (Get device information by serial number)

        If your API key is restricted to an organization, the device must belong to it.

    .PARAMETER Page
        Defines the page number to return

        Default value: 1

    .PARAMETER PerPage
        Defines the number of items to return with each page

        Default value: 25

    .PARAMETER ShowChildResellerDevices
        Whether child reseller devices should be included in your results

    .PARAMETER ShowHiddenDevices
        Whether hidden devices should be included in your results

    .PARAMETER SerialNumber
        Device's serial number

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PerPage is not defined 500 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (pagination & data) instead of only the data

    .EXAMPLE
        Get-DattoBCDRDevice

        Returns the result of the /v1/bcdr/device endpoint

    .EXAMPLE
        Get-DattoBCDRDevice -Page 2 -PerPage 10

        Returns the second page of 10 items from the /v1/bcdr/device endpoint

    .EXAMPLE
        Get-DattoBCDRDevice -AllResults

        Returns every item from the /v1/bcdr/device endpoint by requesting every page of the results

    .EXAMPLE
        Get-DattoBCDRDevice -SerialNumber 'ABC123ABC1'

        Returns the result of the /v1/bcdr/device/{serialNumber} endpoint

    .NOTES
        Endpoint : GET /v1/bcdr/device
        Endpoint : GET /v1/bcdr/device/{serialNumber}

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/BCDR/Get-DattoBCDRDevice.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [string]$SerialNumber,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$Page,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PerPage,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [int64]$ShowChildResellerDevices,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [int64]$ShowHiddenDevices,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'ById' {
                $ResourceUri = "/v1/bcdr/device/$([System.Uri]::EscapeDataString($SerialNumber))"
                $UriParameters = Get-DattoBCDRUriParameter -BoundParameter $PSBoundParameters -Exclude 'SerialNumber'
            }
            default {
                $ResourceUri = "/v1/bcdr/device"
                $UriParameters = Get-DattoBCDRUriParameter -BoundParameter $PSBoundParameters -NameMap @{ 'Page' = '_page'; 'PerPage' = '_perPage' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PerPage')) { $UriParameters['_perPage'] = 500 }
            }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-DattoBCDRRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\BCDR\Get-DattoBCDRDevice.ps1' 137
#Region '.\Public\BCDR\Get-DattoBCDRShare.ps1' -1

function Get-DattoBCDRShare {
<#
    .SYNOPSIS
        Get shares for a given device

    .DESCRIPTION
        The Get-DattoBCDRShare cmdlet invokes the GET method of the /v1/bcdr/device/{serialNumber}/asset/share endpoint (Get shares for a given device)

        If your API key is restricted to an organization, the device must belong to it.

    .PARAMETER SerialNumber
        Device's serial number

    .PARAMETER Page
        Defines the page number to return

        Default value: 1

    .PARAMETER PerPage
        Defines the number of items to return with each page

        Default value: 25

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PerPage is not defined 500 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (pagination & data) instead of only the data

    .EXAMPLE
        Get-DattoBCDRShare -SerialNumber 'ABC123ABC1'

        Returns the result of the /v1/bcdr/device/{serialNumber}/asset/share endpoint

    .EXAMPLE
        Get-DattoBCDRShare -SerialNumber 'ABC123ABC1' -Page 2 -PerPage 10

        Returns the second page of 10 items from the /v1/bcdr/device/{serialNumber}/asset/share endpoint

    .EXAMPLE
        Get-DattoBCDRShare -SerialNumber 'ABC123ABC1' -AllResults

        Returns every item from the /v1/bcdr/device/{serialNumber}/asset/share endpoint by requesting every page of the results

    .NOTES
        Endpoint : GET /v1/bcdr/device/{serialNumber}/asset/share

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/BCDR/Get-DattoBCDRShare.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$SerialNumber,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$Page,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PerPage,

        [Parameter(Mandatory = $false)]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/v1/bcdr/device/$([System.Uri]::EscapeDataString($SerialNumber))/asset/share"
        $UriParameters = Get-DattoBCDRUriParameter -BoundParameter $PSBoundParameters -Exclude 'SerialNumber' -NameMap @{ 'Page' = '_page'; 'PerPage' = '_perPage' }
        if ($AllResults -and -not $PSBoundParameters.ContainsKey('PerPage')) { $UriParameters['_perPage'] = 500 }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-DattoBCDRRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\BCDR\Get-DattoBCDRShare.ps1' 107
#Region '.\Public\BCDR\Get-DattoBCDRVMRestore.ps1' -1

function Get-DattoBCDRVMRestore {
<#
    .SYNOPSIS
        Get device VM restores by serial number

    .DESCRIPTION
        The Get-DattoBCDRVMRestore cmdlet invokes the GET method of the /v1/bcdr/device/{serialNumber}/vm-restores endpoint (Get device VM restores by serial number)

        If your API key is restricted to an organization, the device must belong to it.

    .PARAMETER SerialNumber
        Device's serial number

    .PARAMETER Page
        Defines the page number to return

        Default value: 1

    .PARAMETER PerPage
        Defines the number of items to return with each page

        Default value: 25

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PerPage is not defined 500 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (pagination & data) instead of only the data

    .EXAMPLE
        Get-DattoBCDRVMRestore -SerialNumber 'ABC123ABC1'

        Returns the result of the /v1/bcdr/device/{serialNumber}/vm-restores endpoint

    .EXAMPLE
        Get-DattoBCDRVMRestore -SerialNumber 'ABC123ABC1' -Page 2 -PerPage 10

        Returns the second page of 10 items from the /v1/bcdr/device/{serialNumber}/vm-restores endpoint

    .EXAMPLE
        Get-DattoBCDRVMRestore -SerialNumber 'ABC123ABC1' -AllResults

        Returns every item from the /v1/bcdr/device/{serialNumber}/vm-restores endpoint by requesting every page of the results

    .NOTES
        Endpoint : GET /v1/bcdr/device/{serialNumber}/vm-restores

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/BCDR/Get-DattoBCDRVMRestore.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$SerialNumber,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$Page,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PerPage,

        [Parameter(Mandatory = $false)]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/v1/bcdr/device/$([System.Uri]::EscapeDataString($SerialNumber))/vm-restores"
        $UriParameters = Get-DattoBCDRUriParameter -BoundParameter $PSBoundParameters -Exclude 'SerialNumber' -NameMap @{ 'Page' = '_page'; 'PerPage' = '_perPage' }
        if ($AllResults -and -not $PSBoundParameters.ContainsKey('PerPage')) { $UriParameters['_perPage'] = 500 }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-DattoBCDRRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\BCDR\Get-DattoBCDRVMRestore.ps1' 107
#Region '.\Public\DTC\Get-DattoBCDRDTCAsset.ps1' -1

function Get-DattoBCDRDTCAsset {
<#
    .SYNOPSIS
        Get details for direct-to-cloud assets / Get further details for a specific direct-to-cloud asset

    .DESCRIPTION
        Parameter set [ List ] - The Get-DattoBCDRDTCAsset cmdlet invokes the GET method of the /v1/dtc/assets endpoint (Get details for direct-to-cloud assets)

        Results are filtered if your API key is restricted to an organization.

        Parameter set [ ById ] - The Get-DattoBCDRDTCAsset cmdlet invokes the GET method of the /v1/dtc/{clientId}/assets/{assetUuid} endpoint (Get further details for a specific direct-to-cloud asset)

    .PARAMETER ClientId
        The ID of the client to filter by

    .PARAMETER Page
        Defines the page number to return

        Default value: 1

    .PARAMETER PerPage
        Defines the number of items to return with each page

        Default value: 25

    .PARAMETER AssetUuid
        The UUID of the asset

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PerPage is not defined 500 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (pagination & data) instead of only the data

    .EXAMPLE
        Get-DattoBCDRDTCAsset

        Returns the result of the /v1/dtc/assets endpoint

    .EXAMPLE
        Get-DattoBCDRDTCAsset -Page 2 -PerPage 10

        Returns the second page of 10 items from the /v1/dtc/assets endpoint

    .EXAMPLE
        Get-DattoBCDRDTCAsset -AllResults

        Returns every item from the /v1/dtc/assets endpoint by requesting every page of the results

    .EXAMPLE
        Get-DattoBCDRDTCAsset -ClientId 12345 -AssetUuid '00000000-0000-0000-0000-000000000000'

        Returns the result of the /v1/dtc/{clientId}/assets/{assetUuid} endpoint

    .NOTES
        Endpoint : GET /v1/dtc/assets
        Endpoint : GET /v1/dtc/{clientId}/assets/{assetUuid}

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/DTC/Get-DattoBCDRDTCAsset.html
#>

    [CmdletBinding(DefaultParameterSetName = 'List')]
    param (
        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [int64]$ClientId,

        [Parameter(Mandatory = $true, Position = 1, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ById')]
        [ValidateNotNullOrEmpty()]
        [string]$AssetUuid,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$Page,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PerPage,

        [Parameter(Mandatory = $false, ParameterSetName = 'List')]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        switch ($PSCmdlet.ParameterSetName) {
            'ById' {
                $ResourceUri = "/v1/dtc/$([System.Uri]::EscapeDataString($ClientId))/assets/$([System.Uri]::EscapeDataString($AssetUuid))"
                $UriParameters = Get-DattoBCDRUriParameter -BoundParameter $PSBoundParameters -Exclude 'ClientId', 'AssetUuid'
            }
            default {
                $ResourceUri = "/v1/dtc/assets"
                $UriParameters = Get-DattoBCDRUriParameter -BoundParameter $PSBoundParameters -NameMap @{ 'Page' = '_page'; 'PerPage' = '_perPage' }
                if ($AllResults -and -not $PSBoundParameters.ContainsKey('PerPage')) { $UriParameters['_perPage'] = 500 }
            }
        }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-DattoBCDRRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\DTC\Get-DattoBCDRDTCAsset.ps1' 131
#Region '.\Public\DTC\Get-DattoBCDRDTCAssetScreenshot.ps1' -1

function Get-DattoBCDRDTCAssetScreenshot {
<#
    .SYNOPSIS
        Get the latest screenshot binary image data for a specific direct-to-cloud asset

    .DESCRIPTION
        The Get-DattoBCDRDTCAssetScreenshot cmdlet invokes the GET method of the /v1/dtc/{clientId}/assets/{assetUuid}/screenshot/latest endpoint (Get the latest screenshot binary image data for a specific direct-to-cloud asset)

        Returns the binary image data (JPEG format) of the latest screenshot for the specified client and asset.

    .PARAMETER ClientId
        The ID of the client

    .PARAMETER AssetUuid
        The UUID of the asset

    .PARAMETER OutFile
        Saves the image to the defined file & returns the file object

        When not defined the image is returned as a byte array

    .PARAMETER Raw
        Returns the full API response (pagination & data) instead of only the data

    .EXAMPLE
        Get-DattoBCDRDTCAssetScreenshot -ClientId 12345 -AssetUuid '00000000-0000-0000-0000-000000000000'

        Returns the image of the /v1/dtc/{clientId}/assets/{assetUuid}/screenshot/latest endpoint as a byte array

    .EXAMPLE
        Get-DattoBCDRDTCAssetScreenshot -ClientId 12345 -AssetUuid '00000000-0000-0000-0000-000000000000' -OutFile '.\screenshot.jpg'

        Saves the image of the /v1/dtc/{clientId}/assets/{assetUuid}/screenshot/latest endpoint to a file

    .NOTES
        Endpoint : GET /v1/dtc/{clientId}/assets/{assetUuid}/screenshot/latest

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/DTC/Get-DattoBCDRDTCAssetScreenshot.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [ValidateNotNullOrEmpty()]
        [int64]$ClientId,

        [Parameter(Mandatory = $true, Position = 1, ValueFromPipelineByPropertyName = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$AssetUuid,

        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$OutFile,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/v1/dtc/$([System.Uri]::EscapeDataString($ClientId))/assets/$([System.Uri]::EscapeDataString($AssetUuid))/screenshot/latest"
        $UriParameters = Get-DattoBCDRUriParameter -BoundParameter $PSBoundParameters -Exclude 'ClientId', 'AssetUuid'

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($OutFile) { $InvokeParams.OutFile = $OutFile }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-DattoBCDRRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\DTC\Get-DattoBCDRDTCAssetScreenshot.ps1' 91
#Region '.\Public\DTC\Get-DattoBCDRDTCClientAsset.ps1' -1

function Get-DattoBCDRDTCClientAsset {
<#
    .SYNOPSIS
        Get all direct-to-cloud assets for a specified client

    .DESCRIPTION
        The Get-DattoBCDRDTCClientAsset cmdlet invokes the GET method of the /v1/dtc/{clientId}/assets endpoint (Get all direct-to-cloud assets for a specified client)

    .PARAMETER ClientId
        The ID of the client

    .PARAMETER Page
        Defines the page number to return

        Default value: 1

    .PARAMETER PerPage
        Defines the number of items to return with each page

        Default value: 25

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PerPage is not defined 500 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (pagination & data) instead of only the data

    .EXAMPLE
        Get-DattoBCDRDTCClientAsset -ClientId 12345

        Returns the result of the /v1/dtc/{clientId}/assets endpoint

    .EXAMPLE
        Get-DattoBCDRDTCClientAsset -ClientId 12345 -Page 2 -PerPage 10

        Returns the second page of 10 items from the /v1/dtc/{clientId}/assets endpoint

    .EXAMPLE
        Get-DattoBCDRDTCClientAsset -ClientId 12345 -AllResults

        Returns every item from the /v1/dtc/{clientId}/assets endpoint by requesting every page of the results

    .NOTES
        Endpoint : GET /v1/dtc/{clientId}/assets

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/DTC/Get-DattoBCDRDTCClientAsset.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('Id')]
        [ValidateNotNullOrEmpty()]
        [int64]$ClientId,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$Page,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PerPage,

        [Parameter(Mandatory = $false)]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/v1/dtc/$([System.Uri]::EscapeDataString($ClientId))/assets"
        $UriParameters = Get-DattoBCDRUriParameter -BoundParameter $PSBoundParameters -Exclude 'ClientId' -NameMap @{ 'Page' = '_page'; 'PerPage' = '_perPage' }
        if ($AllResults -and -not $PSBoundParameters.ContainsKey('PerPage')) { $UriParameters['_perPage'] = 500 }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-DattoBCDRRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\DTC\Get-DattoBCDRDTCClientAsset.ps1' 106
#Region '.\Public\DTC\Get-DattoBCDRDTCRMMTemplate.ps1' -1

function Get-DattoBCDRDTCRMMTemplate {
<#
    .SYNOPSIS
        Get RMM templates

    .DESCRIPTION
        The Get-DattoBCDRDTCRMMTemplate cmdlet invokes the GET method of the /v1/dtc/rmm-templates endpoint (Get RMM templates)

    .PARAMETER ClientId
        client ID to specify by

    .PARAMETER Raw
        Returns the full API response (pagination & data) instead of only the data

    .EXAMPLE
        Get-DattoBCDRDTCRMMTemplate

        Returns the result of the /v1/dtc/rmm-templates endpoint

    .NOTES
        Endpoint : GET /v1/dtc/rmm-templates

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/DTC/Get-DattoBCDRDTCRMMTemplate.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $false)]
        [string]$ClientId,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/v1/dtc/rmm-templates"
        $UriParameters = Get-DattoBCDRUriParameter -BoundParameter $PSBoundParameters

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-DattoBCDRRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\DTC\Get-DattoBCDRDTCRMMTemplate.ps1' 66
#Region '.\Public\DTC\Get-DattoBCDRDTCStoragePool.ps1' -1

function Get-DattoBCDRDTCStoragePool {
<#
    .SYNOPSIS
        Get storage pool usage by pool name

    .DESCRIPTION
        The Get-DattoBCDRDTCStoragePool cmdlet invokes the GET method of the /v1/dtc/storage-pool endpoint (Get storage pool usage by pool name)

    .PARAMETER Raw
        Returns the full API response (pagination & data) instead of only the data

    .EXAMPLE
        Get-DattoBCDRDTCStoragePool

        Returns the result of the /v1/dtc/storage-pool endpoint

    .NOTES
        Endpoint : GET /v1/dtc/storage-pool

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/DTC/Get-DattoBCDRDTCStoragePool.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/v1/dtc/storage-pool"
        $UriParameters = Get-DattoBCDRUriParameter -BoundParameter $PSBoundParameters

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-DattoBCDRRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\DTC\Get-DattoBCDRDTCStoragePool.ps1' 60
#Region '.\Public\DTC\Set-DattoBCDRDTCBandwidth.ps1' -1

function Set-DattoBCDRDTCBandwidth {
<#
    .SYNOPSIS
        Update the bandwidth settings for a single direct-to-cloud agent

    .DESCRIPTION
        The Set-DattoBCDRDTCBandwidth cmdlet invokes the PUT method of the /v1/dtc/agent/{agentUuid}/bandwidth endpoint (Update the bandwidth settings for a single direct-to-cloud agent)

        This is a write function. It changes data in Datto. Use -WhatIf to see the request without sending it

    .PARAMETER AgentUuid
        The UUID of the agent

    .PARAMETER MaximumBandwidthInBits
        The maximum bandwidth the agent can use in bits per second, $null removes the limit

    .PARAMETER MaximumThrottledBandwidthInBits
        The maximum bandwidth the agent can use while it is throttled in bits per second, $null removes the limit

    .PARAMETER PauseWhileMetered
        Whether the backups of the agent are paused while the agent uses a metered connection

    .PARAMETER Raw
        Returns the full API response (pagination & data) instead of only the data

    .EXAMPLE
        Set-DattoBCDRDTCBandwidth -AgentUuid '00000000-0000-0000-0000-000000000000' -WhatIf

        Shows the PUT request to the /v1/dtc/agent/{agentUuid}/bandwidth endpoint without sending it

    .NOTES
        Endpoint : PUT /v1/dtc/agent/{agentUuid}/bandwidth

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/DTC/Set-DattoBCDRDTCBandwidth.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('Id')]
        [ValidateNotNullOrEmpty()]
        [string]$AgentUuid,

        [Parameter(Mandatory = $false)]
        [System.Nullable[int64]]$MaximumBandwidthInBits,

        [Parameter(Mandatory = $false)]
        [System.Nullable[int64]]$MaximumThrottledBandwidthInBits,

        [Parameter(Mandatory = $false)]
        [bool]$PauseWhileMetered,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        $ResourceUri = "/v1/dtc/agent/$([System.Uri]::EscapeDataString($AgentUuid))/bandwidth"
        $UriParameters = Get-DattoBCDRUriParameter -BoundParameter $PSBoundParameters -Exclude 'AgentUuid', 'MaximumBandwidthInBits', 'MaximumThrottledBandwidthInBits', 'PauseWhileMetered'
        if ($PSBoundParameters.ContainsKey('MaximumBandwidthInBits')) { $HasData = $true; $RequestData['maximumBandwidthInBits'] = $MaximumBandwidthInBits }
        if ($PSBoundParameters.ContainsKey('MaximumThrottledBandwidthInBits')) { $HasData = $true; $RequestData['maximumThrottledBandwidthInBits'] = $MaximumThrottledBandwidthInBits }
        if ($PSBoundParameters.ContainsKey('PauseWhileMetered')) { $HasData = $true; $RequestData['pauseWhileMetered'] = $PauseWhileMetered }

        $InvokeParams = @{
            Method      = 'PUT'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (PUT)")) {
            return Invoke-DattoBCDRRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\DTC\Set-DattoBCDRDTCBandwidth.ps1' 97
#Region '.\Public\Reporting\Get-DattoBCDRActivityLog.ps1' -1

function Get-DattoBCDRActivityLog {
<#
    .SYNOPSIS
        Gets a filtered list of activity logs ordered by date

    .DESCRIPTION
        The Get-DattoBCDRActivityLog cmdlet invokes the GET method of the /v1/report/activity-log endpoint (Gets a filtered list of activity logs ordered by date)

        Results are filtered if your API key is restricted to an organization.

    .PARAMETER ClientName
        A client name with which to do a partial/prefix match

    .PARAMETER Page
        Defines the page number to return

        Default value: 1

    .PARAMETER PerPage
        Defines the number of items to return with each page

        Default value: 25

    .PARAMETER Since
        The number of days (unless overridden with sinceUnits), up until now, for which to produce logs

        Default value: 1

    .PARAMETER SinceUnits
        The units to use for the since filter

        Default value: days

        Allowed values:
        'days', 'hours', 'minutes'

    .PARAMETER Target
        A comma-separated array of targetType:targetId tuples

    .PARAMETER TargetType
        The type of target for which to find activity logs

    .PARAMETER User
        A username with which to do a partial/prefix match

    .PARAMETER AllResults
        Returns all items from the endpoint by requesting every page of the results

        When PerPage is not defined 500 items are requested with each page

    .PARAMETER Raw
        Returns the full API response (pagination & data) instead of only the data

    .EXAMPLE
        Get-DattoBCDRActivityLog

        Returns the result of the /v1/report/activity-log endpoint

    .EXAMPLE
        Get-DattoBCDRActivityLog -Page 2 -PerPage 10

        Returns the second page of 10 items from the /v1/report/activity-log endpoint

    .EXAMPLE
        Get-DattoBCDRActivityLog -AllResults

        Returns every item from the /v1/report/activity-log endpoint by requesting every page of the results

    .NOTES
        Endpoint : GET /v1/report/activity-log

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/Reporting/Get-DattoBCDRActivityLog.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $false)]
        [string]$ClientName,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$Page,

        [Parameter(Mandatory = $false)]
        [ValidateRange(1, [int64]::MaxValue)]
        [int64]$PerPage,

        [Parameter(Mandatory = $false)]
        [int64]$Since,

        [Parameter(Mandatory = $false)]
        [ValidateSet('days', 'hours', 'minutes')]
        [string]$SinceUnits,

        [Parameter(Mandatory = $false)]
        [string[]]$Target,

        [Parameter(Mandatory = $false)]
        [string]$TargetType,

        [Parameter(Mandatory = $false)]
        [string]$User,

        [Parameter(Mandatory = $false)]
        [switch]$AllResults,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/v1/report/activity-log"
        $UriParameters = Get-DattoBCDRUriParameter -BoundParameter $PSBoundParameters -NameMap @{ 'Page' = '_page'; 'PerPage' = '_perPage' }
        if ($AllResults -and -not $PSBoundParameters.ContainsKey('PerPage')) { $UriParameters['_perPage'] = 500 }

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            AllResults  = $AllResults
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-DattoBCDRRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\Reporting\Get-DattoBCDRActivityLog.ps1' 144
#Region '.\Public\SaaS\Get-DattoBCDRSaaSApplication.ps1' -1

function Get-DattoBCDRSaaSApplication {
<#
    .SYNOPSIS
        Get SaaS Protection backup data for the given customer

    .DESCRIPTION
        The Get-DattoBCDRSaaSApplication cmdlet invokes the GET method of the /v1/saas/{saasCustomerId}/applications endpoint (Get SaaS Protection backup data for the given customer)

        If your API key is restricted to an organization, the SaaS Protection customer must belong to it.

    .PARAMETER SaasCustomerId
        The ID of the SaaS Protection customer

    .PARAMETER DaysUntil
        Days until the report should be generated

    .PARAMETER Raw
        Returns the full API response (pagination & data) instead of only the data

    .EXAMPLE
        Get-DattoBCDRSaaSApplication -SaasCustomerId 12345

        Returns the result of the /v1/saas/{saasCustomerId}/applications endpoint

    .NOTES
        Endpoint : GET /v1/saas/{saasCustomerId}/applications

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/SaaS/Get-DattoBCDRSaaSApplication.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('Id')]
        [ValidateNotNullOrEmpty()]
        [int64]$SaasCustomerId,

        [Parameter(Mandatory = $false)]
        [int64]$DaysUntil,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/v1/saas/$([System.Uri]::EscapeDataString($SaasCustomerId))/applications"
        $UriParameters = Get-DattoBCDRUriParameter -BoundParameter $PSBoundParameters -Exclude 'SaasCustomerId'

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-DattoBCDRRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\SaaS\Get-DattoBCDRSaaSApplication.ps1' 76
#Region '.\Public\SaaS\Get-DattoBCDRSaaSDomain.ps1' -1

function Get-DattoBCDRSaaSDomain {
<#
    .SYNOPSIS
        Get SaaS Protection data about what domains are being protected

    .DESCRIPTION
        The Get-DattoBCDRSaaSDomain cmdlet invokes the GET method of the /v1/saas/domains endpoint (Get SaaS Protection data about what domains are being protected)

        Results are filtered if your API key is restricted to an organization.

    .PARAMETER Raw
        Returns the full API response (pagination & data) instead of only the data

    .EXAMPLE
        Get-DattoBCDRSaaSDomain

        Returns the result of the /v1/saas/domains endpoint

    .NOTES
        Endpoint : GET /v1/saas/domains

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/SaaS/Get-DattoBCDRSaaSDomain.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/v1/saas/domains"
        $UriParameters = Get-DattoBCDRUriParameter -BoundParameter $PSBoundParameters

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-DattoBCDRRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\SaaS\Get-DattoBCDRSaaSDomain.ps1' 62
#Region '.\Public\SaaS\Get-DattoBCDRSaaSSeat.ps1' -1

function Get-DattoBCDRSaaSSeat {
<#
    .SYNOPSIS
        Get SaaS Protection seats data for the given customer

    .DESCRIPTION
        The Get-DattoBCDRSaaSSeat cmdlet invokes the GET method of the /v1/saas/{saasCustomerId}/seats endpoint (Get SaaS Protection seats data for the given customer)

        If your API key is restricted to an organization, the SaaS Protection customer must belong to it.

    .PARAMETER SaasCustomerId
        The ID of the SaaS Protection customer

    .PARAMETER SeatType
        Type of a seat or comma-separate list of seat types to filter for in the query

        Allowed values:
        'User', 'Site', 'TeamSite', 'SharedMailbox', 'Team', 'SharedDrive'

    .PARAMETER Raw
        Returns the full API response (pagination & data) instead of only the data

    .EXAMPLE
        Get-DattoBCDRSaaSSeat -SaasCustomerId 12345

        Returns the result of the /v1/saas/{saasCustomerId}/seats endpoint

    .NOTES
        Endpoint : GET /v1/saas/{saasCustomerId}/seats

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/SaaS/Get-DattoBCDRSaaSSeat.html
#>

    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [Alias('Id')]
        [ValidateNotNullOrEmpty()]
        [int64]$SaasCustomerId,

        [Parameter(Mandatory = $false)]
        [ValidateSet('User', 'Site', 'TeamSite', 'SharedMailbox', 'Team', 'SharedDrive')]
        [string[]]$SeatType,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/v1/saas/$([System.Uri]::EscapeDataString($SaasCustomerId))/seats"
        $UriParameters = Get-DattoBCDRUriParameter -BoundParameter $PSBoundParameters -Exclude 'SaasCustomerId'

        $InvokeParams = @{
            Method      = 'GET'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-DattoBCDRRequest @InvokeParams

    }

    end {}

}
#EndRegion '.\Public\SaaS\Get-DattoBCDRSaaSSeat.ps1' 80
#Region '.\Public\SaaS\Set-DattoBCDRSaaSBulkSeatChange.ps1' -1

function Set-DattoBCDRSaaSBulkSeatChange {
<#
    .SYNOPSIS
        Bulk seats assignment

    .DESCRIPTION
        The Set-DattoBCDRSaaSBulkSeatChange cmdlet invokes the PUT method of the /v1/saas/{saasCustomerId}/{externalSubscriptionId}/bulkSeatChange endpoint (Bulk seats assignment)

        If your API key is restricted to an organization, the SaaS Protection customer must belong to it.

        This is a write function. It changes data in Datto. Use -WhatIf to see the request without sending it

    .PARAMETER SaasCustomerId
        The ID of the desired SaaS Protection customer

    .PARAMETER ExternalSubscriptionId
        The external subscription ID of the desired customer

    .PARAMETER ActionType
        The action to apply to the seats

        Allowed values:
        'License', 'Unlicense', 'Pause'

    .PARAMETER Ids
        The remote IDs of the seats to change

    .PARAMETER SeatType
        The type of seat to change

        Allowed values:
        'User', 'SharedMailbox', 'Site', 'TeamSite', 'SharedDrive', 'Team'

    .PARAMETER Raw
        Returns the full API response (pagination & data) instead of only the data

    .EXAMPLE
        Set-DattoBCDRSaaSBulkSeatChange -SaasCustomerId 12345 -ExternalSubscriptionId '1234567890' -ActionType 'License' -Ids '1234567890' -SeatType 'User' -WhatIf

        Shows the PUT request to the /v1/saas/{saasCustomerId}/{externalSubscriptionId}/bulkSeatChange endpoint without sending it

    .NOTES
        Endpoint : PUT /v1/saas/{saasCustomerId}/{externalSubscriptionId}/bulkSeatChange

    .LINK
        https://celerium.github.io/Celerium.DattoBCDR/site/SaaS/Set-DattoBCDRSaaSBulkSeatChange.html
#>

    [CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
    param (
        [Parameter(Mandatory = $true, Position = 0, ValueFromPipelineByPropertyName = $true)]
        [ValidateNotNullOrEmpty()]
        [int64]$SaasCustomerId,

        [Parameter(Mandatory = $true, Position = 1, ValueFromPipelineByPropertyName = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$ExternalSubscriptionId,

        [Parameter(Mandatory = $true)]
        [Alias('action_type')]
        [ValidateNotNullOrEmpty()]
        [ValidateSet('License', 'Unlicense', 'Pause')]
        [string]$ActionType,

        [Parameter(Mandatory = $true)]
        [Alias('RemoteId')]
        [ValidateNotNullOrEmpty()]
        [string[]]$Ids,

        [Parameter(Mandatory = $true)]
        [Alias('seat_type')]
        [ValidateNotNullOrEmpty()]
        [ValidateSet('User', 'SharedMailbox', 'Site', 'TeamSite', 'SharedDrive', 'Team')]
        [string]$SeatType,

        [Parameter(Mandatory = $false)]
        [switch]$Raw
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $HasData = $false
        $RequestData = @{}

        $ResourceUri = "/v1/saas/$([System.Uri]::EscapeDataString($SaasCustomerId))/$([System.Uri]::EscapeDataString($ExternalSubscriptionId))/bulkSeatChange"
        $UriParameters = Get-DattoBCDRUriParameter -BoundParameter $PSBoundParameters -Exclude 'SaasCustomerId', 'ExternalSubscriptionId', 'ActionType', 'Ids', 'SeatType'
        if ($PSBoundParameters.ContainsKey('ActionType')) { $HasData = $true; $RequestData['action_type'] = $ActionType }
        if ($PSBoundParameters.ContainsKey('Ids')) { $HasData = $true; $RequestData['ids'] = $Ids }
        if ($PSBoundParameters.ContainsKey('SeatType')) { $HasData = $true; $RequestData['seat_type'] = $SeatType }

        $InvokeParams = @{
            Method      = 'PUT'
            ResourceURI = $ResourceUri
            UriFilter   = $UriParameters
            Raw         = $Raw
        }
        if ($HasData) { $InvokeParams.Data = $RequestData }

        Set-Variable -Name $ParameterName -Value $InvokeParams -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess($ResourceUri, "$FunctionName (PUT)")) {
            return Invoke-DattoBCDRRequest @InvokeParams
        }

    }

    end {}

}
#EndRegion '.\Public\SaaS\Set-DattoBCDRSaaSBulkSeatChange.ps1' 119

