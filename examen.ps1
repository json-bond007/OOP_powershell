[cmdletBinding()]
Param(
  [Parameter(Mandatory=$true, ParameterSetName = 'Generate')]
  [switch]$Generate,
  [Parameter(Mandatory=$true, ParameterSetName = 'Check', HelpMessage = 'Need to provide either either check or generate')]
  [switch]$Check,
  [ValidateScript({Test-Path -Path $_ -PathType leaf -IsValid})]
  [string]$IntegrityFile,
  [Parameter(Mandatory=$true)]
  [ValidateScript({Test-Path  $_ -PathType Container -IsValid})]
  [string]$Directory
)
# KISS
# Definitions
## Initialize the array containing the items to process in the generate method
$Files = @()
(Get-ChildItem $Directory -Recurse -File).FullName| ForEach-Object {$Files += "$_"}
## "{}" -f alias of static method String.Format
## Convert Integrity file to pscustomobject
$headers = "Hash","Size","Path"
# Define class and method for integrity file with format HASH|SiZE|PATH
class IntegrityFile {
[string]$path
[string[]]$headers
[string[]]$values=@()

 #Function Check{
#	 [CmdletBinding]
#	 Param(
#		[string]placeholder
#	 )
#	
	#if ($check){
	 # $IntegrityPSObject= @(Import-CSV -LiteralPath $IntegrityFile -Delimiter '|' )
	  #$IntegrityPSObject |Format-Table Hash, Size , Path
	#}

	#}
  #Function Write-Integrity{
#	  [CmdletBinding]
#	  param(
 #	   [string]$path,
#	   [Parameter(ValueFromPipeline)]
#	   [object[]]$InputObject
#	  )
#	try{
#	$InputObject|Export-Csv -Path $path -NoClobber -Delimiter -NoHeaders'|'	
#	}catch{
	return $false
#	}
#
 #  }
## define main method for -Generate
## Create object to hold values to be written to the integrity file class
    #[object[]]
    GenerateHash([string]$Directory,[string[]]$files){
	$this.files|ForEach-Object{
	$IntegritFile = [pscustomobject]@{
	md5 = Get-FileHash $_ -Algorithm MD5
	size = ($_).length
	path = "$_"
	}
	}
   }
## Define main method for -Check
   # [object[]]

}


