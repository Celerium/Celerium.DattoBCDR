---
document type: module
Help Version: 1.0.0.0
HelpInfoUri: 
Locale: en-US
Module Guid: c128e2d8-4d4c-48cc-8a9b-12457e57d1dd
Module Name: Celerium.DattoBCDR
PlatyPS schema version: 2024-05-01
title: Celerium.DattoBCDR Module
parent: Home
---

# Celerium.DattoBCDR Module

## Description

This module provides a PowerShell wrapper for the Datto BCDR REST API (v1) which covers Datto BCDR, Direct-to-Cloud (Endpoint Backup), SaaS Protection, & activity log reporting. Every endpoint has a function: GET = Get-DattoBCDR*, POST = New-DattoBCDR*, PUT & PATCH = Set-DattoBCDR*, DELETE = Remove-DattoBCDR*. Read (GET) requests work as normal. Write (POST, PUT, PATCH, DELETE) functions support -WhatIf & ask for confirmation before a request is sent

## Celerium.DattoBCDR

### [Add-DattoBCDRAPIKey](site/Internal/Add-DattoBCDRAPIKey.md)

Sets the API public & secret keys used to authenticate all API calls

### [Add-DattoBCDRBaseURI](site/Internal/Add-DattoBCDRBaseURI.md)

Sets the base URI for the Datto BCDR API connection

### [ConvertTo-DattoBCDRQueryString](site/Internal/ConvertTo-DattoBCDRQueryString.md)

Converts uri filter parameters into a query string

### [Export-DattoBCDRModuleSettings](site/Internal/Export-DattoBCDRModuleSettings.md)

Exports the DattoBCDR BaseURI, API, & JSON configuration information to file

### [Get-DattoBCDRActivityLog](site/Reporting/Get-DattoBCDRActivityLog.md)

Gets a filtered list of activity logs ordered by date

### [Get-DattoBCDRAgent](site/BCDR/Get-DattoBCDRAgent.md)

Returns a list of your clients (organizations) and their respective agents / Get agents for a given device

### [Get-DattoBCDRAlert](site/BCDR/Get-DattoBCDRAlert.md)

Get alerts for a given device

### [Get-DattoBCDRAPIKey](site/Internal/Get-DattoBCDRAPIKey.md)

Gets the Datto BCDR API public & secret keys

### [Get-DattoBCDRAsset](site/BCDR/Get-DattoBCDRAsset.md)

Get assets (agents and shares) for a given device / Get an asset(s)(agent or share) for a specific volume on a device

### [Get-DattoBCDRAssetScreenshot](site/BCDR/Get-DattoBCDRAssetScreenshot.md)

Get the latest screenshot binary image data for a specific volume on a device

### [Get-DattoBCDRBaseURI](site/Internal/Get-DattoBCDRBaseURI.md)

Shows the Datto BCDR base URI

### [Get-DattoBCDRDevice](site/BCDR/Get-DattoBCDRDevice.md)

Returns a list of your devices / Get device information by serial number

### [Get-DattoBCDRDTCAsset](site/DTC/Get-DattoBCDRDTCAsset.md)

Get details for direct-to-cloud assets / Get further details for a specific direct-to-cloud asset

### [Get-DattoBCDRDTCAssetScreenshot](site/DTC/Get-DattoBCDRDTCAssetScreenshot.md)

Get the latest screenshot binary image data for a specific direct-to-cloud asset

### [Get-DattoBCDRDTCClientAsset](site/DTC/Get-DattoBCDRDTCClientAsset.md)

Get all direct-to-cloud assets for a specified client

### [Get-DattoBCDRDTCRMMTemplate](site/DTC/Get-DattoBCDRDTCRMMTemplate.md)

Get RMM templates

### [Get-DattoBCDRDTCStoragePool](site/DTC/Get-DattoBCDRDTCStoragePool.md)

Get storage pool usage by pool name

### [Get-DattoBCDRModuleSettings](site/Internal/Get-DattoBCDRModuleSettings.md)

Gets the saved DattoBCDR configuration settings

### [Get-DattoBCDRSaaSApplication](site/SaaS/Get-DattoBCDRSaaSApplication.md)

Get SaaS Protection backup data for the given customer

### [Get-DattoBCDRSaaSDomain](site/SaaS/Get-DattoBCDRSaaSDomain.md)

Get SaaS Protection data about what domains are being protected

### [Get-DattoBCDRSaaSSeat](site/SaaS/Get-DattoBCDRSaaSSeat.md)

Get SaaS Protection seats data for the given customer

### [Get-DattoBCDRShare](site/BCDR/Get-DattoBCDRShare.md)

Get shares for a given device

### [Get-DattoBCDRUriParameter](site/Internal/Get-DattoBCDRUriParameter.md)

Gets the query string parameters from a public function

### [Get-DattoBCDRVMRestore](site/BCDR/Get-DattoBCDRVMRestore.md)

Get device VM restores by serial number

### [Import-DattoBCDRModuleSettings](site/Internal/Import-DattoBCDRModuleSettings.md)

Imports the DattoBCDR BaseURI, API, & JSON configuration information to the current session

### [Invoke-DattoBCDRRequest](site/Internal/Invoke-DattoBCDRRequest.md)

Makes an API request to the Datto BCDR API

### [Remove-DattoBCDRAPIKey](site/Internal/Remove-DattoBCDRAPIKey.md)

Removes the API public & secret keys from the global variables

### [Remove-DattoBCDRBaseURI](site/Internal/Remove-DattoBCDRBaseURI.md)

Removes the Datto BCDR base URI global variable

### [Remove-DattoBCDRModuleSettings](site/Internal/Remove-DattoBCDRModuleSettings.md)

Removes the stored DattoBCDR configuration folder

### [Set-DattoBCDRDTCBandwidth](site/DTC/Set-DattoBCDRDTCBandwidth.md)

Update the bandwidth settings for a single direct-to-cloud agent

### [Set-DattoBCDRSaaSBulkSeatChange](site/SaaS/Set-DattoBCDRSaaSBulkSeatChange.md)

Bulk seats assignment

### [Test-DattoBCDRAPIKey](site/Internal/Test-DattoBCDRAPIKey.md)

Test the Datto BCDR API public & secret keys
