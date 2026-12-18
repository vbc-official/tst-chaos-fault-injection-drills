<#
.SYNOPSIS
PowerShell runner for standalone skill repository tst-chaos-fault-injection-drills.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/tst-chaos-fault-injection-drills'
)

$ErrorActionPreference = 'Stop'
$SkillId = '119'
$SkillSlug = 'tst-chaos-fault-injection-drills'
$RepoUrl = 'https://github.com/vbc-official/tst-chaos-fault-injection-drills.git'

$RequiredInputs = @(
    @{ Field = 'Target System & Env'; Detail = 'Isolated staging/test environment and explicit permission scope.' },
    @{ Field = 'Steady-State Metric'; Detail = 'Normal baseline success rate, latency, and fallback behavior.' },
    @{ Field = 'Fault Scenario'; Detail = 'Dependency to fault (DB replica, Redis, payment/email API) and fault type (delay, 503, drop).' },
    @{ Field = 'Abort Condition'; Detail = 'Exact threshold or manual kill-switch that immediately stops the drill.' }
)
$Checklist = @(
    'Written steady-state hypothesis and abort criteria.',
    'Fault injection drill executed in isolated environment.',
    'Verified graceful degradation and automatic post-fault recovery.',
    'Follow-up fixes or automated tests for any resilience gaps found.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Controlled Fault Injection and Resilience Verification Drills'
            Category = 'Testing, Debugging & Quality'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
