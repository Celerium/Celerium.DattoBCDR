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
