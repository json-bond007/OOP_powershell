Param(
  [CdmletBinding(DefaultParameterSetName = 'ByIdParam')](
  [Parameter(Mandatory, ParameterSetName = 'ByIdParam')]
  [switch]$Generate,
  [switch]$Check,
  )
  [ValidateNotNullOrEmpty()]
  [string]$IntegrityFile,
  [Parameter(Mandatory)]
  [string]$Directory,
)

