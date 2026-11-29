---
Module Name: Celerium.DattoBCDR
online version: https://github.com/Celerium/Celerium.DattoBCDR
title: Home
has_children: true
layout: default
nav_order: 1
---

<h1 align="center">
  <br>
  <a href="https://celerium.org"><img src="https://raw.githubusercontent.com/Celerium/Celerium.DattoBCDR/refs/heads/main/.github/images/PoSHGallery_Celerium.DattoBCDR.png" alt="Celerium.DattoBCDR" width="200"></a>
  <br>
  Celerium.DattoBCDR
  <br>
</h1>

[![CI][CI-shield]][CI-url]
[![GitHub_Pages][GitHub_Pages-shield]][GitHub_Pages-url]

[![PoshGallery_Version][PoshGallery_Version-shield]][PoshGallery_Version-url]
[![PoshGallery_Platforms][PoshGallery_Platforms-shield]][PoshGallery_Platforms-url]
[![PoshGallery_Downloads][PoshGallery_Downloads-shield]][PoshGallery_Downloads-url]
[![codeSize][codeSize-shield]][codeSize-url]

[![Contributors][contributors-shield]][contributors-url]
[![Forks][forks-shield]][forks-url]
[![Stargazers][stars-shield]][stars-url]
[![Issues][issues-shield]][issues-url]

[![GitHub_License][GitHub_License-shield]][GitHub_License-url]

<a name="readme-top"></a>

<!-- PROJECT LOGO -->
<br />
<div align="center">
  <a href="https://celerium.org">
    <img src="https://raw.githubusercontent.com/Celerium/Celerium.DattoBCDR/refs/heads/main/.github/images/PoSHGitHub_Celerium.DattoBCDR.png" alt="Logo">
  </a>

  <p align="center">
    <a href="https://www.powershellgallery.com/packages/Celerium.DattoBCDR" target="_blank">PowerShell Gallery</a>
    ·
    <a href="https://github.com/Celerium/Celerium.DattoBCDR/issues/new/choose" target="_blank">Report Bug</a>
    ·
    <a href="https://github.com/Celerium/Celerium.DattoBCDR/issues/new/choose" target="_blank">Request Feature</a>
  </p>
</div>

---

## Buy me a coffee

Whether you use this project, have learned something from it, or just like it, please consider supporting it by buying me a coffee, so I can dedicate more time on open-source projects like this :)

<a href="https://www.buymeacoffee.com/Celerium" target="_blank"><img src="https://www.buymeacoffee.com/assets/img/guidelines/download-assets-sm-2.svg" alt="Buy Me A Coffee" style="width:150px;height:50px;"></a>

## About The Project

The [Celerium.DattoBCDR](https://www.powershellgallery.com/packages/Celerium.DattoBCDR) PowerShell wrapper offers a way to read & (with safeguards) change data in the Datto BCDR REST API (v1), which covers Datto BCDR devices, Direct-to-Cloud (Datto Endpoint Backup & Datto Backup for Microsoft Azure), SaaS Protection, & activity log reporting. This module serves to abstract away the details of interacting with Datto's API endpoints in such a way that is consistent with PowerShell nomenclature. This gives system administrators and PowerShell developers a convenient and familiar way of using Datto's API to create documentation scripts, automation, and integrations.

- :book: **Celerium.DattoBCDR** project documentation can be found on [Github Pages](https://celerium.github.io/Celerium.DattoBCDR/)
- :book: Datto's REST API documentation can be found in the [Datto REST API guide](https://continuity.datto.com/help/Content/kb/DBMA/KB400000010980.htm) & the OpenAPI spec is published at `https://api.datto.com/v1/api/spec/raw`

A function is generated for every endpoint in the Datto BCDR OpenAPI spec ([DattoBCDR-v1.json](https://github.com/Celerium/Celerium.DattoBCDR/blob/main/docs/DattoBCDR-v1.json)) and every endpoint is tracked in the [endpoints.csv](https://github.com/Celerium/Celerium.DattoBCDR/blob/main/docs/endpoints.csv) file.

:warning: **Any function that is not a read-only `Get-` function can change data.** See [Write functions](#write-functions).

In order to maintain PowerShell best practices, only approved verbs are used and PowerShell's `verb-noun` nomenclature is respected. Each noun is prefixed with `DattoBCDR` in an attempt to prevent naming problems.

- GET -> `Get-DattoBCDR*`
- POST -> `New-DattoBCDR*`
- PATCH -> `Set-DattoBCDR*`
- PUT -> `Set-DattoBCDR*`
- DELETE -> `Remove-DattoBCDR*`

For example, one might access the `/v1/bcdr/device` endpoint by running the following PowerShell command:

```posh
Get-DattoBCDRDevice
```

- Some functions cover more than one endpoint with parameter sets. `Get-DattoBCDRDevice` lists devices & `Get-DattoBCDRDevice -SerialNumber ABC123` gets one device
- By default only the data of a response is returned, such as the devices of `/v1/bcdr/device`. Use `-Raw` to return the full response, including the pagination
- Paged endpoints have `-Page` & `-PerPage` parameters and an `-AllResults` switch that requests every page for you (500 items per page unless `-PerPage` is used)
- Screenshot endpoints return the image as a byte array or save it to a file with `-OutFile`

### Write functions

The `Set-` functions change data in Datto. Use them with care on a production account:

- Every write function supports `-WhatIf`, which shows what would be sent without sending anything
- Every write function has a `ConfirmImpact` of `High`, so PowerShell asks for confirmation before the request is sent unless `-Confirm:$false` is used
- A write request is never retried automatically
- The unit tests, the live tests, & the examples never send a write request

```posh
# Shows the request that would be sent, nothing is sent
Set-DattoBCDRDTCBandwidth -AgentUuid '00000000-0000-0000-0000-000000000000' -PauseWhileMetered $true -WhatIf
```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Install

This module can be installed directly from the [PowerShell Gallery](https://www.powershellgallery.com/packages/Celerium.DattoBCDR) with the following command:

```posh
Install-Module -Name Celerium.DattoBCDR
```

- :information_source: This module supports Windows PowerShell 5.1 and PowerShell 7+ on Windows, Linux, & macOS. Every change is tested on all of them by the [CI workflow](https://github.com/Celerium/Celerium.DattoBCDR/blob/main/.github/workflows/ci.yml).
- :information_source: If PowerShellGet is unavailable, you can manually download the *main* branch and place the latest version of *Celerium.DattoBCDR* from the build folder into the *(default)* `C:\Program Files\WindowsPowerShell\Modules` folder.

**Celerium.DattoBCDR** project documentation can be found on [Github Pages](https://celerium.github.io/Celerium.DattoBCDR/)

- A full list of functions can be retrieved by running `Get-Command -Module Celerium.DattoBCDR`.
- Help info and a list of parameters can be found by running `Get-Help <command name>`, such as:

```posh
Get-Help Get-DattoBCDRDevice
Get-Help Get-DattoBCDRDevice -Full
```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Initial Setup

After installing this module, you will need to configure your *API data* that is used to talk with the Datto API.

1. Run `Add-DattoBCDRBaseURI`
   - By default, Datto's `https://api.datto.com` uri is used
   - If you have your own API gateway or proxy, you can use `Add-DattoBCDRBaseURI -BaseURI https://myapi.gateway.example.org`, only `https` is supported
   <br>

2. Run `Add-DattoBCDRAPIKey -ApiKeyPublic '12345'`
   - It will prompt you to enter your API secret key as a secure string, or use `Add-DattoBCDRAPIKey -ApiKeyPublic '12345' -ApiKeySecret '123456789'`
   - Create API keys in the Datto Partner Portal via *Admin > Integrations > API Keys*. Use keys that are restricted to the minimum organizations that you need
   - The keys are sent with basic authentication, the public key is the username & the secret key is the password
   <br>

3. [**optional**] Run `Test-DattoBCDRAPIKey`
   - Makes a single GET request to the `/v1/bcdr/device` endpoint to validate the base uri & API keys
   <br>

4. [**optional**] Run `Export-DattoBCDRModuleSettings`
   - This will create a config file at `%UserProfile%\Celerium.DattoBCDR` that holds the *base uri* & *API key* information.
   - Next time you run `Import-Module -Name Celerium.DattoBCDR`, this configuration file will automatically be loaded.
   - :warning: Exporting module settings encrypts your API secret key in a format that can **only be unencrypted by the user principal** that encrypted the secret. It makes use of .NET DPAPI, which for Windows uses reversible encrypted tied to your user principal. This means that you **cannot copy** your configuration file to another computer or user account and expect it to work.
   - :warning: However in Linux\Unix operating systems the secret keys are more obfuscated than encrypted so it is recommend to use environment variables or a more secure & cross-platform storage method.

**Environment variables** (recommended for CI\CD, Linux, & macOS) are loaded when the module is imported and take precedence over the configuration file:

```posh
$env:DATTOBCDR_BASE_URI         = 'https://api.datto.com'   # Optional
$env:DATTOBCDR_API_KEY_PUBLIC   = 'your-public-key'
$env:DATTOBCDR_API_KEY_SECRET   = 'your-secret-key'
Import-Module -Name Celerium.DattoBCDR
```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## Usage

Calling an API endpoint is as simple as running its `Get-DattoBCDR*` function.

```posh
# Get the first 25 devices
Get-DattoBCDRDevice

# Get every device, 500 at a time
Get-DattoBCDRDevice -AllResults

# Get a single device & its assets, agents, shares, & alerts
Get-DattoBCDRDevice -SerialNumber 'ABC123ABC1'
Get-DattoBCDRAsset  -SerialNumber 'ABC123ABC1'
Get-DattoBCDRAgent  -SerialNumber 'ABC123ABC1'
Get-DattoBCDRShare  -SerialNumber 'ABC123ABC1'
Get-DattoBCDRAlert  -SerialNumber 'ABC123ABC1'

# Get the pagination & the data
(Get-DattoBCDRDevice -PerPage 10 -Raw).pagination

# Save the latest screenshot of a protected volume
Get-DattoBCDRAssetScreenshot -SerialNumber 'ABC123ABC1' -VolumeName 'C' -OutFile '.\screenshot.jpg'

# Direct-to-Cloud & SaaS Protection
Get-DattoBCDRDTCAsset -AllResults
Get-DattoBCDRSaaSDomain
Get-DattoBCDRSaaSSeat -SaasCustomerId 12345 -SeatType 'User', 'SharedMailbox'

# Activity log of the last 12 hours
Get-DattoBCDRActivityLog -Since 12 -SinceUnits 'hours' -AllResults
```

- The full list of endpoints & their functions is tracked in the [endpoints.csv](https://github.com/Celerium/Celerium.DattoBCDR/blob/main/docs/endpoints.csv) file and on [Github Pages](https://celerium.github.io/Celerium.DattoBCDR/).
- Example scripts can be found in the [examples](https://github.com/Celerium/Celerium.DattoBCDR/tree/main/examples) folder of this repository. They only use read-only requests.

### Supported functions

The module has **18** public functions in **4** categories that cover all **22** endpoints in the spec. **16** are read-only `Get-` functions & **2** are write functions.

|Category    |EndpointUri                                                          |Method|Function                          |
|------------|---------------------------------------------------------------------|------|----------------------------------|
|BCDR        |/v1/bcdr/agent                                                       |GET   |Get-DattoBCDRAgent                |
|BCDR        |/v1/bcdr/device/{serialNumber}/asset/agent                           |GET   |Get-DattoBCDRAgent (BySerialNumber)|
|BCDR        |/v1/bcdr/device                                                      |GET   |Get-DattoBCDRDevice               |
|BCDR        |/v1/bcdr/device/{serialNumber}                                       |GET   |Get-DattoBCDRDevice (ById)        |
|BCDR        |/v1/bcdr/device/{serialNumber}/asset                                 |GET   |Get-DattoBCDRAsset                |
|BCDR        |/v1/bcdr/device/{serialNumber}/asset/{volumeName}                    |GET   |Get-DattoBCDRAsset (ById)         |
|BCDR        |/v1/bcdr/device/{serialNumber}/asset/{volumeName}/screenshot/latest  |GET   |Get-DattoBCDRAssetScreenshot      |
|BCDR        |/v1/bcdr/device/{serialNumber}/asset/share                           |GET   |Get-DattoBCDRShare                |
|BCDR        |/v1/bcdr/device/{serialNumber}/alert                                 |GET   |Get-DattoBCDRAlert                |
|BCDR        |/v1/bcdr/device/{serialNumber}/vm-restores                           |GET   |Get-DattoBCDRVMRestore            |
|DTC         |/v1/dtc/assets                                                       |GET   |Get-DattoBCDRDTCAsset             |
|DTC         |/v1/dtc/{clientId}/assets/{assetUuid}                                |GET   |Get-DattoBCDRDTCAsset (ById)      |
|DTC         |/v1/dtc/{clientId}/assets                                            |GET   |Get-DattoBCDRDTCClientAsset       |
|DTC         |/v1/dtc/{clientId}/assets/{assetUuid}/screenshot/latest              |GET   |Get-DattoBCDRDTCAssetScreenshot   |
|DTC         |/v1/dtc/agent/{agentUuid}/bandwidth                                  |PUT   |Set-DattoBCDRDTCBandwidth         |
|DTC         |/v1/dtc/rmm-templates                                                |GET   |Get-DattoBCDRDTCRMMTemplate       |
|DTC         |/v1/dtc/storage-pool                                                 |GET   |Get-DattoBCDRDTCStoragePool       |
|Reporting   |/v1/report/activity-log                                              |GET   |Get-DattoBCDRActivityLog          |
|SaaS        |/v1/saas/domains                                                     |GET   |Get-DattoBCDRSaaSDomain           |
|SaaS        |/v1/saas/{saasCustomerId}/seats                                      |GET   |Get-DattoBCDRSaaSSeat             |
|SaaS        |/v1/saas/{saasCustomerId}/applications                               |GET   |Get-DattoBCDRSaaSApplication      |
|SaaS        |/v1/saas/{saasCustomerId}/{externalSubscriptionId}/bulkSeatChange    |PUT   |Set-DattoBCDRSaaSBulkSeatChange   |

### Upgrading from 1.x

Version 2.0.0 generates every function from the OpenAPI spec, which changes some behavior:

- Functions return the data of a response (such as the devices) instead of an object with `pagination` & `items` properties. Use `-Raw` for the full response
- `-AllResults` now returns every page, version 1.x only returned the first page
- The base uri is now `https://api.datto.com` (the `/v1` path is part of each endpoint), a saved `https://api.datto.com/v1` base uri still works
- `Get-DattoBCDRVolume` is an alias of `Get-DattoBCDRAsset -SerialNumber <serial> -VolumeName <volume>`
- `Get-DattoBCDRSaaSBackupStats` was removed, its endpoint is not part of the API spec & returns an error
- `Get-DattoBCDRDTCAsset -AssetsOnly` was removed, use `Get-DattoBCDRDTCAsset -ClientId <id>` or `Get-DattoBCDRDTCClientAsset -ClientId <id>`
- `Set-DattoBCDRDTCBandwidth -PauseWhileMetered` is a `[bool]` instead of a `[switch]`, such as `-PauseWhileMetered $true`
- `Set-DattoBCDRSaaSBulkSeatChange -RemoteId` is now `-Ids` (`-RemoteId` still works as an alias)
- The module settings parameters are now `-DattoBCDRConfigPath`, `-DattoBCDRConfigFile`, & `-OpenConfigFile` (the 1.x names still work as aliases)
- The `ShowHiddenDevices` & `ShowChildResellerDevices` parameters are integers, such as `-ShowHiddenDevices 0`

### Development

The module is built from the files in this repository with the scripts in the [build](https://github.com/Celerium/Celerium.DattoBCDR/tree/main/build) folder. The same steps are run by the GitHub Actions workflows in [.github/workflows](https://github.com/Celerium/Celerium.DattoBCDR/tree/main/.github/workflows).

|Script                      |Description                                                                                                  |
|----------------------------|-------------------------------------------------------------------------------------------------------------|
|Install-Prerequisites.ps1   |Installs the latest ModuleBuilder, Pester, Microsoft.PowerShell.PlatyPS, PSScriptAnalyzer, & powershell-yaml |
|New-PublicFunctions.ps1     |(PowerShell 7+) Regenerates every public function, the manifest entries, & `docs/endpoints.csv` from the spec|
|Get-DattoBCDRSpec.ps1       |(PowerShell 7+) Downloads the online spec (YAML) & saves it as `docs/DattoBCDR-<version>.json`               |
|Compare-DattoBCDRSpec.ps1   |Compares the newest local spec in `docs` with the online spec & optionally updates it                         |
|Invoke-ModuleBuild.ps1      |Builds the module & the spec into `build/Celerium.DattoBCDR/<version>`                                       |
|Invoke-PesterTests.ps1      |Runs the Pester tests against the source or built module                                                     |
|Invoke-HelpContent.ps1      |Regenerates the GitHub pages documentation in `docs` with Microsoft.PowerShell.PlatyPS                       |
|Publish-CeleriumModule.ps1  |Publishes the built module to the PowerShell Gallery                                                         |

The scripts never delete files. Public functions that are no longer generated are moved to `build/Archive/<date>`.

```posh
./build/Install-Prerequisites.ps1
./build/Invoke-ModuleBuild.ps1 -Version 2.0.0
./build/Invoke-PesterTests.ps1 -Version 2.0.0 -BuildTarget built
```

To support a newer version of the API, run `./build/Compare-DattoBCDRSpec.ps1` to see what changed in the online spec compared with the newest spec in `docs`. Run `./build/Get-DattoBCDRSpec.ps1` to download the online spec as `docs/DattoBCDR-<version>.json` (a different file with the same name is first copied to `build/Archive`), then run `./build/New-PublicFunctions.ps1`. The function names of the endpoints are defined in the `$FunctionNameMap` table of `New-PublicFunctions.ps1`.

**Live tests** make real, read-only GET requests. They are excluded unless the following environment variables are set and the `Live` tag is included:

```posh
$env:DATTOBCDR_API_KEY_PUBLIC   = 'your-public-key'
$env:DATTOBCDR_API_KEY_SECRET   = 'your-secret-key'
./build/Invoke-PesterTests.ps1 -Version 2.0.0 -IncludeTag Live -ExcludeTag Online
```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

---

## Contributing

Contributions are what makes the open-source community such an amazing place to learn, inspire, and create. Any contributions you make are **greatly appreciated**.

If you have a suggestion that would make this better, please fork the repo and create a pull request. You can also simply open an issue with the tag "enhancement".
Don't forget to give the project a star! Thanks again!

See the [CONTRIBUTING](https://github.com/Celerium/Celerium.DattoBCDR/blob/main/.github/CONTRIBUTING.md) guide for more information about contributing.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

## License

Distributed under the MIT license. See [LICENSE](https://github.com/Celerium/Celerium.DattoBCDR/blob/main/LICENSE) for more information.

[![GitHub_License][GitHub_License-shield]][GitHub_License-url]

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- MARKDOWN LINKS & IMAGES -->
<!-- https://www.markdownguide.org/basic-syntax/#reference-style-links -->

[CI-shield]:                        https://img.shields.io/github/actions/workflow/status/Celerium/Celerium.DattoBCDR/ci.yml?style=for-the-badge&label=CI
[CI-url]:                           https://github.com/Celerium/Celerium.DattoBCDR/actions/workflows/ci.yml

[GitHub_Pages-shield]:              https://img.shields.io/github/actions/workflow/status/celerium/Celerium.DattoBCDR/pages%2Fpages-build-deployment?style=for-the-badge&label=GitHub%20Pages
[GitHub_Pages-url]:                 https://github.com/Celerium/Celerium.DattoBCDR/actions/workflows/pages/pages-build-deployment

[GitHub_License-shield]:            https://img.shields.io/github/license/celerium/Celerium.DattoBCDR?style=for-the-badge
[GitHub_License-url]:               https://github.com/Celerium/Celerium.DattoBCDR/blob/main/LICENSE

[PoshGallery_Version-shield]:       https://img.shields.io/powershellgallery/v/Celerium.DattoBCDR?include_prereleases&style=for-the-badge
[PoshGallery_Version-url]:          https://www.powershellgallery.com/packages/Celerium.DattoBCDR

[PoshGallery_Platforms-shield]:     https://img.shields.io/powershellgallery/p/Celerium.DattoBCDR?style=for-the-badge
[PoshGallery_Platforms-url]:        https://www.powershellgallery.com/packages/Celerium.DattoBCDR

[PoshGallery_Downloads-shield]:     https://img.shields.io/powershellgallery/dt/Celerium.DattoBCDR?style=for-the-badge
[PoshGallery_Downloads-url]:        https://www.powershellgallery.com/packages/Celerium.DattoBCDR

[codeSize-shield]:                  https://img.shields.io/github/repo-size/celerium/Celerium.DattoBCDR?style=for-the-badge
[codeSize-url]:                     https://github.com/Celerium/Celerium.DattoBCDR

[contributors-shield]:              https://img.shields.io/github/contributors/celerium/Celerium.DattoBCDR?style=for-the-badge
[contributors-url]:                 https://github.com/Celerium/Celerium.DattoBCDR/graphs/contributors

[forks-shield]:                     https://img.shields.io/github/forks/celerium/Celerium.DattoBCDR?style=for-the-badge
[forks-url]:                        https://github.com/Celerium/Celerium.DattoBCDR/network/members

[stars-shield]:                     https://img.shields.io/github/stars/celerium/Celerium.DattoBCDR?style=for-the-badge
[stars-url]:                        https://github.com/Celerium/Celerium.DattoBCDR/stargazers

[issues-shield]:                    https://img.shields.io/github/issues/Celerium/Celerium.DattoBCDR?style=for-the-badge
[issues-url]:                       https://github.com/Celerium/Celerium.DattoBCDR/issues
