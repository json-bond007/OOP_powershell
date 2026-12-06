[cmdletBinding()]
Param(
  [Parameter(Mandatory, ParameterSetName = 'Generate')]
  [switch]$Generate,
  [Parameter(Mandatory, ParameterSetName = 'Check', HelpMessage = 'Need to provide either either check or generate')]
  [switch]$Check,
  [ValidateNotNullOrEmpty()]
  [string]$IntegrityFile,
  [Parameter(Mandatory)]
  [string[]]$Directory
)

