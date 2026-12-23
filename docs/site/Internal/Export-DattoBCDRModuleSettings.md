---
document type: cmdlet
external help file: Celerium.DattoBCDR-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.DattoBCDR/site/Internal/Export-DattoBCDRModuleSettings.html
Locale: en-US
Module Name: Celerium.DattoBCDR
parent: PUT
PlatyPS schema version: 2024-05-01
title: Export-DattoBCDRModuleSettings
---

# Export-DattoBCDRModuleSettings

## SYNOPSIS

Exports the DattoBCDR BaseURI, API, & JSON configuration information to file

## SYNTAX

### Set (Default)

```
Export-DattoBCDRModuleSettings [[-DattoBCDRConfigPath] <string>] [[-DattoBCDRConfigFile] <string>]
 [<CommonParameters>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Export-DattoBCDRModuleSettings cmdlet exports the DattoBCDR BaseURI, API, & JSON configuration information to file

Making use of PowerShell's System.Security.SecureString type, exporting module settings encrypts your API secret key in a format
that can only be unencrypted with the your Windows account as this encryption is tied to your user principal
This means that you cannot copy your configuration file to another computer or user account and expect it to work

On Linux & macOS the SecureString is NOT encrypted, it is recommended to use the DATTOBCDR_BASE_URI,
DATTOBCDR_API_KEY_PUBLIC, & DATTOBCDR_API_KEY_SECRET environment variables or a secret store instead

## EXAMPLES

### EXAMPLE 1

```powershell
Export-DattoBCDRModuleSettings
```

Validates that the BaseURI, API, and JSON depth are set then exports their values
to the current user's DattoBCDR configuration file located at:
    $env:USERPROFILE\Celerium.DattoBCDR\config.psd1

### EXAMPLE 2

```powershell
Export-DattoBCDRModuleSettings -DattoBCDRConfigPath C:\Celerium.DattoBCDR -DattoBCDRConfigFile MyConfig.psd1
```

Validates that the BaseURI, API, and JSON depth are set then exports their values
to the current user's DattoBCDR configuration file located at:
    C:\Celerium.DattoBCDR\MyConfig.psd1

## PARAMETERS

### -DattoBCDRConfigFile

Define the name of the DattoBCDR configuration file

By default the configuration file is named:
    config.psd1

```yaml
Type: System.String
DefaultValue: config.psd1
SupportsWildcards: false
Aliases:
- DattoBCDRConfFile
ParameterSets:
- Name: (All)
  Position: 1
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -DattoBCDRConfigPath

Define the location to store the DattoBCDR configuration file

By default the configuration file is stored in the following location:
    $env:USERPROFILE\Celerium.DattoBCDR

```yaml
Type: System.String
DefaultValue: $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.DattoBCDR"}else{".Celerium.DattoBCDR"}) )
SupportsWildcards: false
Aliases:
- DattoBCDRConfPath
ParameterSets:
- Name: (All)
  Position: 0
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

- [](https://celerium.github.io/Celerium.DattoBCDR/site/Internal/Export-DattoBCDRModuleSettings.html)
