
# mad(1)

  `mad(1)` is a markdown driven manual page viewer,
  this makes manuals easier to _write_, _reuse_, and
  _read_.

## Usage

    Usage: mad <file>

    Options:

      -U, --update-self  update mad(1) itself
      -u, --update       update remote mad-pages
      -s, --sync         synchronize page repositories
      -r, --rm           delete a mad page
      -v, --version      output mad version
      -h, --help         output this help information
      -l, --list         list mad-pages
      -                  read from stdin

## Installation

  Install `mad(1)` and its associated mad page.

    $ make install

  Uninstall both `mad(1)` and the associated mad page.

    $ make uninstall

## Page lookup

  Use the __MAD_PATH__ environment variable to control
  where `mad(1)` will look for a manual page.
  The ".md" extension may be omitted.

  For example:
  
    MAD_PATH="/usr/share/mad:share/mad"

  When a path is a Git working copy, use `mad sync` to fetch changes from
  another host and optionally push local commits. Synchronization stops on
  uncommitted changes or divergent histories.

  Delete a page with `mad rm <page>`. The command asks for confirmation and
  commits the deletion locally; use `mad rm --force <page>` to skip it.

  The following paths will always be searched:
  
     - .
     - /usr/local/share/mad
     - /usr/share/mad

