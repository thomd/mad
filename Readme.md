
# mad(1)

`mad(1)` is a markdown driven manual page viewer.

## Usage

See

    mad --help

Get markdown rules for mad pages with `mad markdown`. Escape asterisks `*`, underscores `_` and tags `<tag>` with a backslash `\`.

## Installation

Install `mad(1)` and its associated mad page.

    $ make install

Uninstall both `mad(1)` and the associated mad page.

    $ make uninstall

## Page repository

  [mad-pages](https://github.com/thomd/mad-pages) is a collection of my mad pages.

## Page lookup

  Use the __MAD_PATH__ environment variable to control where `mad(1)` will look for a manual page.

## Synchronizing page repositories

Keep a clone of the page repository on each host and point `MAD_PATH` at it:

    export MAD_PATH="$HOME/src/mad-pages"

`mad edit` commits changes locally. Run `mad sync` to fetch changes from the
upstream repository and fast-forward the local clone. If the histories have
diverged, `mad sync` stops so the conflict can be resolved with Git. When the
local clone has commits to publish, `mad sync` asks before pushing them.

Delete a page with `mad rm <page>`. Deletion is confirmed and committed
locally; use `mad rm --force <page>` to skip the confirmation.

## Configuration

By default `mad(1)` installs and sources `/usr/local/etc/mad.conf` for its formatting. You may edit this file directly, or if you're scared of overwriting it when updating `mad(1)` you can copy this file to something like `~/mad.conf` and `export MAD_CONFIG=~/mad.conf`.

```
heading: 1m
code: 90m
strong: 1m
em: 4m
```
