<#
.SYNOPSIS
    Funções compartilhadas: cria as políticas de backup padrão de VM num Recovery Services Vault.
.DESCRIPTION
    Carregue com: . "$PSScriptRoot\az_backup_policies.ps1"
    Políticas disponíveis (o nome da política define o tipo):
      policy-prod-default        Standard, diário, retenção de 7 dias
      policy-non-prod-default    Standard, semanal (segunda), retenção de 2 semanas
      policy-e-non-prod-default  Enhanced, semanal (segunda), retenção de 2 semanas
    O horário é 00:00 de Brasília (03:00 UTC). O Azure exige horário em hora cheia ou meia hora.
#>

$script:BackupPolicyNames = 'policy-prod-default', 'policy-non-prod-default', 'policy-e-non-prod-default'

function New-DefaultVmBackupPolicy {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)] [string]$VaultId,
        [Parameter(Mandatory)] [ValidateSet('policy-prod-default', 'policy-non-prod-default', 'policy-e-non-prod-default')]
        [string]$PolicyName
    )
    # 00:00 em Brasília (UTC-3) = 03:00 UTC
    $runTime = (Get-Date).Date.AddHours(3)
    $runTime = [DateTime]::SpecifyKind($runTime, [DateTimeKind]::Utc)

    switch ($PolicyName) {
        'policy-prod-default' {
            $sch = Get-AzRecoveryServicesBackupSchedulePolicyObject -WorkloadType AzureVM -PolicySubType Standard
            $sch.ScheduleRunTimes.Clear(); $sch.ScheduleRunTimes.Add($runTime)
            $ret = Get-AzRecoveryServicesBackupRetentionPolicyObject -WorkloadType AzureVM
            $ret.DailySchedule.DurationCountInDays = 7
            $ret.IsWeeklyScheduleEnabled = $false; $ret.IsMonthlyScheduleEnabled = $false; $ret.IsYearlyScheduleEnabled = $false
        }
        'policy-non-prod-default' {
            $sch = Get-AzRecoveryServicesBackupSchedulePolicyObject -WorkloadType AzureVM -PolicySubType Standard
            $sch.ScheduleRunFrequency = 'Weekly'
            $sch.ScheduleRunDays = 'Monday'
            $sch.ScheduleRunTimes.Clear(); $sch.ScheduleRunTimes.Add($runTime)
            $ret = Get-AzRecoveryServicesBackupRetentionPolicyObject -WorkloadType AzureVM
            $ret.WeeklySchedule.DurationCountInWeeks = 2
            $ret.WeeklySchedule.DaysOfTheWeek = 'Monday'
            $ret.IsDailyScheduleEnabled = $false; $ret.IsWeeklyScheduleEnabled = $true
            $ret.IsMonthlyScheduleEnabled = $false; $ret.IsYearlyScheduleEnabled = $false
        }
        'policy-e-non-prod-default' {
            $sch = Get-AzRecoveryServicesBackupSchedulePolicyObject -WorkloadType AzureVM -BackupManagementType AzureVM `
                -PolicySubType Enhanced -ScheduleRunFrequency Weekly
            $sch.WeeklySchedule.ScheduleRunDays = 'Monday'
            $sch.WeeklySchedule.ScheduleRunTimes.Clear(); $sch.WeeklySchedule.ScheduleRunTimes.Add($runTime)
            $ret = Get-AzRecoveryServicesBackupRetentionPolicyObject -WorkloadType AzureVM -BackupManagementType AzureVM -ScheduleRunFrequency Weekly
            $ret.WeeklySchedule.DurationCountInWeeks = 2
            $ret.WeeklySchedule.DaysOfTheWeek = 'Monday'
            $ret.IsDailyScheduleEnabled = $false; $ret.IsWeeklyScheduleEnabled = $true
            $ret.IsMonthlyScheduleEnabled = $false; $ret.IsYearlyScheduleEnabled = $false
        }
    }
    New-AzRecoveryServicesBackupProtectionPolicy -Name $PolicyName -VaultId $VaultId -WorkloadType AzureVM `
        -RetentionPolicy $ret -SchedulePolicy $sch
}
