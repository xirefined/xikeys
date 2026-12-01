# What's changing

One small file per change, named after it (`report-dll-names.md`), holding the changelog's lines exactly as they should
read:

    - `/xk report` lists only the suite's current DLL names.

Lines only contributors care about start `- For contributors: `. No heading and no version: the files wait here until a
release, which gathers them into CHANGELOG.md under its version, in the order they came onto main, and deletes them
([CONTRIBUTING.md](../CONTRIBUTING.md#releases)). `python tools/xiver.py pending` shows what is waiting.
Nobody edits CHANGELOG.md or `addon.version` by hand, so two changes never collide there.
