# Druid Action Bar Pager roadmap

## Current state

The add-on switches action-bar pages when a druid changes form. The [compatibility matrix](docs/compatibility.md) lists the supported bar-handling paths and what their offline tests cover. It does not establish live compatibility for a specific third-party add-on version.

## Next checks

- Test the stock action bar on the exact Forever build: shift between forms, enter and leave Prowl, and return from vehicle or override bars.
- Check that changes requested during combat apply afterward and that action bars return to their original pages when disabled.
- Start with one replacement bar. Record its version and check that it keeps control when the pager is turned off. Add results to the matrix only after a live test.
