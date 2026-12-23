---
document type: cmdlet
external help file: Celerium.DattoBCDR-Help.xml
grand_parent: DTC
HelpUri: https://celerium.github.io/Celerium.DattoBCDR/site/DTC/Get-DattoBCDRDTCAsset.html
Locale: en-US
Module Name: Celerium.DattoBCDR
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-DattoBCDRDTCAsset
---

# Get-DattoBCDRDTCAsset

## SYNOPSIS

Get details for direct-to-cloud assets / Get further details for a specific direct-to-cloud asset

## SYNTAX

### List (Default)

```
Get-DattoBCDRDTCAsset [-ClientId <long>] [-Page <long>] [-PerPage <long>] [-AllResults] [-Raw]
 [<CommonParameters>]
```

### ById

```
Get-DattoBCDRDTCAsset [-ClientId] <long> [-AssetUuid] <string> [-Raw] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

Parameter set [ List ] - The Get-DattoBCDRDTCAsset cmdlet invokes the GET method of the /v1/dtc/assets endpoint (Get details for direct-to-cloud assets)

Results are filtered if your API key is restricted to an organization.

Parameter set [ ById ] - The Get-DattoBCDRDTCAsset cmdlet invokes the GET method of the /v1/dtc/{clientId}/assets/{assetUuid} endpoint (Get further details for a specific direct-to-cloud asset)

## EXAMPLES

### EXAMPLE 1

```powershell
Get-DattoBCDRDTCAsset
```

Returns the result of the /v1/dtc/assets endpoint

### EXAMPLE 2

```powershell
Get-DattoBCDRDTCAsset -Page 2 -PerPage 10
```

Returns the second page of 10 items from the /v1/dtc/assets endpoint

### EXAMPLE 3

```powershell
Get-DattoBCDRDTCAsset -AllResults
```

Returns every item from the /v1/dtc/assets endpoint by requesting every page of the results

### EXAMPLE 4

```powershell
Get-DattoBCDRDTCAsset -ClientId 12345 -AssetUuid '00000000-0000-0000-0000-000000000000'
```

Returns the result of the /v1/dtc/{clientId}/assets/{assetUuid} endpoint

## PARAMETERS

### -AllResults

Returns all items from the endpoint by requesting every page of the results

When PerPage is not defined 500 items are requested with each page

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: List
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -AssetUuid

The UUID of the asset

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: ById
  Position: 1
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -ClientId

The ID of the client to filter by

```yaml
Type: System.Int64
DefaultValue: 0
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: ById
  Position: 0
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
- Name: List
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Page

Defines the page number to return

Default value: 1

```yaml
Type: System.Int64
DefaultValue: 0
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: List
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -PerPage

Defines the number of items to return with each page

Default value: 25

```yaml
Type: System.Int64
DefaultValue: 0
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: List
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Raw

Returns the full API response (pagination & data) instead of only the data

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

### System.Int64

{{ Fill in the Description }}

### System.String

{{ Fill in the Description }}

## OUTPUTS

## NOTES

Endpoint : GET /v1/dtc/assets
Endpoint : GET /v1/dtc/{clientId}/assets/{assetUuid}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.DattoBCDR/site/DTC/Get-DattoBCDRDTCAsset.html)
