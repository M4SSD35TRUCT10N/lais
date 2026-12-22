# LAIS — Frequently asked questions

[Deutsch](FAQ.de.md)

**Do I need programming skills to chat?**
No. After setup, open LAIS, start a suitable profile, wait and open the
browser chat from a second LAIS window. The [manual](guides/LAIS-1.0.1-User-Manual-EN.pdf)
explains both windows.

**Why does one window remain open?**
It runs the AI server. When the answer is finished, close chat and press
Ctrl+C in the server window. Closing the browser alone does not stop it.

**Do I need Internet access or an account?**
Possibly for initial acquisition of tools and models. Local inference with
existing compatible models needs no cloud. Optional agents and external
programs may use their own network services.

**Why does the model not start?**
Check `lais status`, `lais devices` and `lais doctor`. The profile must
match hardware and model. A plan starts nothing and does not prove memory fit.

**What does Cold: NICHT ABGEFRAGT mean?**
Not queried. Status and plans do not contact the NAS; only specifically
authorized archive maintenance does.

**What does SizeOnly mean?**
Length matches; no current hash evidence. `lais model verify ID --tier 1`
fully verifies a local bundle (similarly Tier 2).

**Why does an action continue at 100%?**
Hash comparison, flush and publication may follow reading or copying.
Only final success message and exit code 0 confirm completion.

**Can I simply delete a model file or lock?**
Not during running or interrupted maintenance. Use explicit maintenance
and recovery commands in the manual. Protected copies must not be lost
through adaptive eviction.

**Can LAIS already research the Internet or write code overnight on its own?**
The chat has no automatic Internet search supplied by LAIS. Optional agents
have their own capabilities; unattended operation is not an accepted
LAIS 1.0 workflow. See [security](SECURITY.md).
