---
document type: cmdlet
external help file: Celerium.DattoBCDR-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.DattoBCDR/site/Internal/Add-DattoBCDRBaseURI.html
Locale: en-US
Module Name: Celerium.DattoBCDR
parent: PUT
PlatyPS schema version: 2024-05-01
title: Add-DattoBCDRBaseURI
---

# Add-DattoBCDRBaseURI

## SYNOPSIS

Sets the base URI for the Datto BCDR API connection

## SYNTAX

### CustomUri (Default)

```
Add-DattoBCDRBaseURI [[-BaseURI] <string>] [<CommonParameters>]
```

### DataCenter

```
Add-DattoBCDRBaseURI -DataCenter <string> [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - Set-DattoBCDRBaseURI

## DESCRIPTION

The Add-DattoBCDRBaseURI cmdlet sets the base URI which is used
to construct the full URI for all API calls

Only the scheme and host of the URL are kept, the API paths such as
/v1/bcdr/device are added by each function.
This means an older base URI
such as https://api.datto.com/v1 is also accepted

## EXAMPLES

### EXAMPLE 1

```powershell
Add-DattoBCDRBaseURI
```

The base URI will use https://api.datto.com

### EXAMPLE 2

```powershell
Add-DattoBCDRBaseURI -DataCenter US
```

The base URI will use https://api.datto.com

### EXAMPLE 3

```powershell
'https://myapi.gateway.celerium.org' | Add-DattoBCDRBaseURI
```

The base URI is passed in from the pipeline and will use https://myapi.gateway.celerium.org

## PARAMETERS

### -BaseURI

Sets the base URI for the Datto BCDR API connection

The URL must use https

Default value: https://api.datto.com

```yaml
Type: System.String
DefaultValue: https://api.datto.com
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: CustomUri
  Position: 0
  IsRequired: false
  ValueFromPipeline: true
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -DataCenter

Defines the data center to use, which sets a predefined base URI

Allowed values:
'US'

US = https://api.datto.com

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: DataCenter
  Position: Named
  IsRequired: true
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

### System.String

{{ Fill in the Description }}

## OUTPUTS

## NOTES

N/A


## RELATED LINKS

- [](https://celerium.github.io/Celerium.DattoBCDR/site/Internal/Add-DattoBCDRBaseURI.html)
