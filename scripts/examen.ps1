[cmdletBinding()]
Param(
  [Parameter(Mandatory=$true, ParameterSetName = 'Generate')]
  [switch]$Generate,
  [Parameter(Mandatory=$true, ParameterSetName = 'Check', HelpMessage = 'Need to provide either either check or generate')]
  [switch]$Check,
  [ValidateScript({Test-Path -Path $_ -PathType leaf})]
  [string]$IntegrityFile,
  [Parameter(Mandatory=$true)]
  [ValidateScript({Test-Path  $_ -PathType Container})]
  [string]$Directory
)
# KISS
# Class Definitions
## Initialize the array containing the items to process in the generate method
## "{}" -f alias of static method String.Format
## Convert Integrity file to pscustomobject
# Define class and method for integrity file with format HASH|SiZE|PATH
class Integrity
{
  [string]$Directory
  [string]$ObjectPath
  ## define main method for -Generate
  [void]GenerateHash()
  {
    [object[]]$files=@(Get-ChildItem -LiteralPath $this.Directory -Recurse -File) 
    $Path = $this.ObjectPath
    if ([string]::IsNullOrWhiteSpace($Path))
    {
      $Path = 'ficheros.txt'
    }
    try
    { 
      Remove-Item -LiteralPath  @($Path,"ficheros.txt")  -ErrorAction Stop
    } catch
    {
      Write-Output "File $Path not found: $($_.Exception.Message)"
    } finally
    {
      $files|ForEach-Object{
        [pscustomobject]@{
          Hash = (Get-FileHash $_.FullName -Algorithm MD5).Hash
          Size = $_.length
          path = $_.FullName
        }
      }|Export-Csv -Path $Path -NoClobber -Delimiter '|'
    }
  }
  ## Define main method for -Check
  [void]Check()
  {
    if($this.ObjectPath)
    {
      [string[]]$headers =@( "Hash", "Size", "Path")
      [object[]]$IntegrityPSObject= @(Import-CSV -Header $headers -LiteralPath $this.ObjectPath -Delimiter '|')
      foreach ($j in $IntegrityPSObject)
      {
        $md5UwU=(Get-FileHash $_.Fullname -Algorithm MD5).hash
        <# $j is the current item #>
        if($md5UwU -eq $j.Hash)
        {
          Write-Host "Files $($IntegrityPSObject.Path) match"
        }
      }
    } 
  }
}

# Instantiate the class with default construct
$Integrity=[Integrity]::new()
$Integrity.Directory = $PWD.Path 
$Integrity.ObjectPath = $IntegrityFile
# Main method	
if ($check)
{
  $Integrity.Check()
} elseif ($Generate)
{
  $Integrity.GenerateHash()
}
