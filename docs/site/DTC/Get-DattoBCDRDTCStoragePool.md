---
document type: cmdlet
external help file: Celerium.DattoBCDR-Help.xml
grand_parent: DTC
HelpUri: https://celerium.github.io/Celerium.DattoBCDR/site/DTC/Get-DattoBCDRDTCStoragePool.html
Locale: en-US
Module Name: Celerium.DattoBCDR
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-DattoBCDRDTCStoragePool
---

# Get-DattoBCDRDTCStoragePool

## SYNOPSIS

Get storage pool usage by pool name

## SYNTAX

### __AllParameterSets

```
Get-DattoBCDRDTCStoragePool [-Raw] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-DattoBCDRDTCStoragePool cmdlet invokes the GET method of the /v1/dtc/storage-pool endpoint (Get storage pool usage by pool name)

## EXAMPLES

### EXAMPLE 1

```powershell
Get-DattoBCDRDTCStoragePool
```

Returns the result of the /v1/dtc/storage-pool endpoint

## PARAMETERS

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

## OUTPUTS

## NOTES

Endpoint : GET /v1/dtc/storage-pool


## RELATED LINKS

- [](https://celerium.github.io/Celerium.DattoBCDR/site/DTC/Get-DattoBCDRDTCStoragePool.html)
