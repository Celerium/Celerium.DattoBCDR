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
