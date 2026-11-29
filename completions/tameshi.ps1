# PowerShell completion for tameshi
Register-ArgumentCompleter -Native -CommandName tameshi -ScriptBlock {
    param($wordToComplete, $commandAst, $cursorPosition)
    $elements = $commandAst.CommandElements
    $subcommands = @('assemble', 'rule', 'validate', 'validate-ruling')
    $subcmd = $null
    if ($elements.Count -ge 2) {
        $candidateSub = $elements[1].Extent.Text
        if ($subcommands -contains $candidateSub -and ($wordToComplete -eq '' -or $cursorPosition -gt $elements[1].Extent.EndOffset)) {
            $subcmd = $candidateSub
        }
    }
    if (-not $subcmd) {
        $top = if ($wordToComplete -like '-*') { @('-h', '--help') } else { $subcommands }
        $top | Where-Object { $_ -like "$wordToComplete*" } | ForEach-Object {
            [System.Management.Automation.CompletionResult]::new($_, $_, 'ParameterValue', $_)
        }
        return
    }
    if ($wordToComplete -like '-*') {
        $opts = switch ($subcmd) {
            'assemble' { @('--catchledger', '--canaryfield', '--blindgate', '--decision', '--packs-dir', '-h', '--help') }
            'rule' { @('--pack', '--ruling', '--expires', '--today', '--out', '-h', '--help') }
            'validate' { @('--pack', '--catchledger', '--canaryfield', '--blindgate', '--decision', '-h', '--help') }
            'validate-ruling' { @('--pack', '--ruling', '--body', '-h', '--help') }
            default { @('-h', '--help') }
        }
        $opts | Where-Object { $_ -like "$wordToComplete*" } | ForEach-Object {
            [System.Management.Automation.CompletionResult]::new($_, $_, 'ParameterName', $_)
        }
    }
}
