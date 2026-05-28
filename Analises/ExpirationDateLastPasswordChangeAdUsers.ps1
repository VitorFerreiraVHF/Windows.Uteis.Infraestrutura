Import-Module ActiveDirectory
 
$Hoje = Get-Date
 
# Pega a política de senha do domínio
$MaxPasswordAge = (Get-ADDefaultDomainPasswordPolicy).MaxPasswordAge.Days
 
Get-ADUser -Filter * -Properties PasswordLastSet, PasswordNeverExpires |
Where-Object {
    $_.PasswordLastSet -ne $null -and
    $_.PasswordNeverExpires -eq $false
} |
Select-Object `
    Name,
    @{Name="UltimaAlteracaoSenha"; Expression={$_.PasswordLastSet}},
    @{Name="DiasDesdeUltimaTroca"; Expression={(New-TimeSpan -Start $_.PasswordLastSet -End $Hoje).Days}},
    @{Name="DiasParaVencer"; Expression={
        $dias = $MaxPasswordAge - (New-TimeSpan -Start $_.PasswordLastSet -End $Hoje).Days
        if ($dias -lt 0) { 0 } else { $dias }
    }} |
Sort-Object DiasParaVencer |
Format-Table -AutoSize