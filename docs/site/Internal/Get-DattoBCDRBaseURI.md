---
document type: cmdlet
external help file: Celerium.DattoBCDR-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.DattoBCDR/site/Internal/Get-DattoBCDRBaseURI.html
Locale: en-US
Module Name: Celerium.DattoBCDR
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-DattoBCDRBaseURI
---

# Get-DattoBCDRBaseURI

## SYNOPSIS

Shows the Datto BCDR base URI

## SYNTAX

### Index (Default)

```
Get-DattoBCDRBaseURI [-AndApiUri] [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-DattoBCDRBaseURI cmdlet shows the DattoBCDR base URI from
the global variable

## EXAMPLES

### EXAMPLE 1

```powershell
Get-DattoBCDRBaseURI
```

Shows the Datto BCDR base URI value defined in the global variable

### EXAMPLE 2

```powershell
Get-DattoBCDRBaseURI -AndApiUri
```

Shows the Datto BCDR base URI value with the default API path defined in the global variable

## PARAMETERS

### -AndApiUri

Also include the default API path (/v1)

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

N/A


## RELATED LINKS

- [](https://celerium.github.io/Celerium.DattoBCDR/site/Internal/Get-DattoBCDRBaseURI.html)
