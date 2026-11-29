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
