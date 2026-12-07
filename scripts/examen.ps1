[cmdletBinding()]
Param(
  [Parameter(Mandatory=$true, ParameterSetName = 'Generate')]
  [switch]$Generate,
  [Parameter(Mandatory=$true, ParameterSetName = 'Check', HelpMessage = 'Need to provide either either check or generate')]
  [switch]$Check,
  [ValidateScript({Test-Path -Path $_ -PathType leaf})]
  [Parameter(Mandatory=$true, ParameterSetName = 'Check')]
  [string]$IntegrityFile,
  [Parameter(Mandatory=$true)]
  [ValidateScript({Test-Path  $_ -PathType Container})]
  [string]$Directory
)
$DebugPreference = "Continue"
# KISS
# Class Definitions
## Initialize the array containing the items to process in the generate method
## "{}" -f alias of static method String.Format
# Define class and method for integrity file with format HASH|SiZE|PATH
class Integrity
{
  [string]$Directory
  [string]$ObjectPath
  [System.IO.FileInfo[]]$Files
  # Clean up, Class overload for generate method
  Integrity([string]$Directory,[string]$ObjectPath)
  {
    $this.ObjectPath = $ObjectPath
    [string]$this.Directory=$Directory
    [object[]]$this.files=@(Get-ChildItem -LiteralPath $this.Directory -Recurse -File) 

  }
  Integrity([string]$Directory)
  {
  
    $this.ObjectPath = 'ficheros.txt'
    [string]$this.Directory=$Directory
    [object[]]$this.files=@(Get-ChildItem -LiteralPath $this.Directory -Recurse -File) 
  }
  ## define main method for -Generate
  [void]GenerateHash()
  {
    try
    { 
      # Unecessary since export-csv does clobber the original file
      # Keeping it for the exam answer
      if (Test-Path -Path $this.ObjectPath -PathType leaf)
      {
        Remove-Item -LiteralPath $this.ObjectPath -Force
        Write-Host "$($this.ObjectPath) Was removed"
      }
      $this.files|ForEach-Object{
        [pscustomobject]@{
          Hash = (Get-FileHash $_.FullName -Algorithm MD5).Hash
          Size = $_.length
          path = $_.FullName
        }
      }|Export-Csv -Path $this.ObjectPath -Delimiter '|' -NoHeader
      Write-Host "One file: $($this.ObjectPath) was written"
    } catch
    {
      Write-Error "Could not write to File $($this.ObjectPath): $($_.Exception.Message)"
    } 
  }
  ## Method overload for check method
  [void]GenerateHash([Bool]$Append,$files)
  {
    if (Test-Path -LiteralPath $files -PathType leaf)
    {
      $files|ForEach-Object{
        [pscustomobject]@{
          Hash = (Get-FileHash $_.FullName -Algorithm MD5).Hash
          Size = $_.length
          path = $_.FullName
        }
      }|Export-Csv -Path $this.ObjectPath -Append -Delimiter '|'

      Write-Host "FICHERO NUEVO CREADO:  $($files) Hash añadido"
    }
  }
  ## Define main method for -Check
  [void]Check()
  {
    try
    {
      
      [object[]]$IntegrityPSObject= @(Import-CSV  -LiteralPath $this.ObjectPath -ErrorAction stop -Delimiter '|' -Header Hash, Size, Path)
      [object[]]$CurrentHash=(Get-FileHash $this.Files.FullName -Algorithm MD5)
      # Declare cases-sensitive lookup table
      $tmptable = [System.Collections.Generic.Dictionary[string, object]]::new([System.StringComparer]::Ordinal)
      ## Append to hashtable
      foreach ($i in $CurrentHash)
      {
        $tmptable[$i.Path]=$i
      }
      foreach ($j in $IntegrityPSObject)
      {
        #Check file exist in the current filesystem
        if ($tmptable.ContainsKey($j.Path))
        {
          $tmpvalue = $tmptable[$j.Path]
          # Check property of object its not null or empty
          if (-not $tmpvalue.Hash -ceq $j.Hash)
          {
            $this.GenerateHash($true,$j.Path.Normalize())
          } elseif ($tmpvalue.Hash -ceq $j.hash)
          {
            Write-Host "FICHERO COINCIDE:  $($j.Path)"
          } else 
          {
            Write-Host "FICHERO CAMBIADO:  $($j.Path),  $($j.size) -> $((Get-Item -LiteralPath $tmpvalue.path).Length)"
          }  
        } else
        {
          Write-Error -Message "File $($j.Path) Doesn't exist in the current filesystem"
        }
      }
    } catch
    {
      Throw "Could not  Validate File $($this.ObjectPath): $($_.Exception.Message)"
    }
  }
}

# Instantiate the class with values
# Main method	
if ($check)
{
  $Integrity=[Integrity]::new($Directory.Normalize(),$IntegrityFile.Normalize())
  $Integrity.Check()
} elseif ($Generate)
{
  $Integrity=[Integrity]::new($Directory.Normalize())
  $Integrity.GenerateHash()
}
