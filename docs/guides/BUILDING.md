# Build and test

[Deutsch](BUILDING.de.md)

LAIS 1.0.x does not require compilation. The released source is
`lais.cmd` itself, with embedded Windows PowerShell 5.1 and .NET.
Keep the root launcher and `lais_quickstart.md` together.

## Native validation

In a disposable local checkout, in PowerShell on Windows 11 x64:

```powershell
.\lais.cmd selftest
$LASTEXITCODE
.\lais.cmd help
.\lais.cmd setup "C:\KI-Tools" --plan
```

Expect the final selftest OK and exit 0. No models or NAS are needed for
the synthetic regression suite. The setup plan must not install anything.
Use the checkout's exact launcher, not a stale PATH entry. PowerShell 7
may be the calling terminal; it is not an additional LAIS requirement.

The development PowerShell-only check on Linux is useful for parsing
and regression coverage, but does not replace Windows CMD bootstrap,
NTFS/SMB, hardware or inference integration tests.

Real installation, model/agent startup and storage actions are separate
authorized acceptance procedures. See [test status](../TESTSTATUS.md)
and [release checklist](RELEASE-CHECKLIST.md).
