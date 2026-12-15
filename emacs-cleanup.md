# Emacs cleanup plan

Agreed scope as of October 14, 2026. Implementation has not started.

## Workflow

- Create branch `emacs-cleanup` for implementation.
- Make each numbered item below a separate commit, with its purpose, behavior
  changes, and focused validation described in the commit message.
- Edit the chezmoi source files; do not apply changes to the live configuration
  as part of this work.
- Preserve unrelated workspace changes.
- Keep the main configuration in `.emacs`, with only a small startup shim in
  `early-init.el`.
- Do not delete installed package directories, fonts, grammars, caches, or
  existing backups during implementation. The retention policy will take effect
  when the updated configuration is used.
- Keep supply-chain policy changes and package-manager migration outside this
  cleanup. Continue using `package.el` and `use-package`.

## Separate implementation commits

1. **Add the early-init shim.** Add `dot_emacs.d/early-init.el` containing
   `(setq package-enable-at-startup nil)` and an explanatory comment. Remove the
   late setting from `dot_emacs`. Keep version/architecture directory selection
   and explicit `package-initialize` in the main file. This prevents automatic
   activation from the default directory before the intended directory is chosen.

2. **Remove Claude Code IDE.** Remove its declaration, setup call, and tracked
   configuration references. Leave installed copies untouched.

3. **Remove Jedi.** Remove its declaration and tracked configuration references.
   Preserve Python completion through LSP and Company. Leave installed copies
   and their dependencies untouched.

4. **Remove Polymode.** Remove its declaration and mixed-language associations
   for `.Snw`, `.Rnw`, and `.Rmd`. These files will no longer receive the configured
   Polymode modes. Do not introduce a replacement package.

5. **Remove wc-mode.** Remove its declaration and `C-c w` binding. Built-in
   word-count commands remain available.

6. **Remove reverse-theme.** Remove its declaration. Preserve the active Zenburn
   theme.

7. **Fix Hunspell arguments and dictionary selection.** Pass switches and values
   separately, rather than as `"-d en_US"`. Reconcile the default dictionary with
   the French/English switching command so an extra argument does not defeat
   switching. Preserve the Aspell fallback.

8. **Fix minibuffer hooks.** Give the GC and keymap functions distinct names.
   Restore the previous GC threshold on exit rather than hard-coding it. Keep
   the personal keymap disabled in minibuffers. Account for recursive minibuffers
   when implementing threshold restoration.

9. **Scope Enter to programming modes.** Put the `RET` binding in
   `prog-mode-map`. Other buffers will use their normal Enter behavior.

10. **Fix Dired/Ediff cleanup.** Make the window-restoration callback remove only
    itself instead of clearing other Ediff callbacks. Correct the triple-quoted
    docstring. Preserve the existing Dired comparison binding.

11. **Unify C/C++ initialization.** Consolidate immediate and deferred LSP startup
    paths. Consistently configure ccls and applicable LLDB setup for classic and
    tree-sitter C/C++ modes. Preserve ccls hierarchy commands; do not switch to
    Eglot or another server as part of this cleanup.

12. **Simplify tree-sitter remapping.** Let treesit-auto manage grammar-aware
    remapping and fallback instead of replacing `major-mode-remap-alist` manually.
    Preserve prompted grammar installation and support for machines without
    tree-sitter.

13. **Localize environment settings.** Remove the obsolete absolute path in the
    PeleG debugger template; use project-relative configuration where meaningful.
    Stop globally activating the `dotfiles` Python environment. Preserve manual
    Pyvenv use and workspace restart behavior. Do not guess new machine paths or
    automatically trust project-local executable configuration.

14. **Clean package declarations and loading.** Remove redundant installation
    requests for built-ins, explicitly declare Consult installation, replace the
   synthetic `music-setup` package wrapper with personal setup code, and defer
   optional music and AI functionality until needed. Remove `dap-mode` and its
   LLDB template/setup. Preserve the remaining commands and bindings and check
   dependencies before changing load timing.

15. **Scope Company's shell backends.** Use shell command and environment-variable
    backends in shell buffers. Preserve CAPF/LSP completion and useful fallback
    completion elsewhere. Keep Company and consult-company. Completion candidates
    may change; document the final backend lists in the commit.

16. **Clean naming, duplicates, and regexes.** Use descriptive, unprefixed
    names for personal functions and state, replacing the current mix of `my-`,
    `my/`, `fd-`, and package-prefixed helpers, and update their references. Check
    for existing definitions before choosing names. Prefer Emacs's built-in
    `unfill-paragraph` when available and retain a guarded fallback for older
    versions. Use idiomatic zero-argument function definitions, including
    `emacs-reloaded`. Remove duplicate keybindings, consolidate tracked EMMS face
    settings, and escape literal dots in LSP ignore patterns. Do not edit the
    live, untracked `custom.el`; distinguish source cleanup from existing local
    Customize state.

17. **Bound backup retention to the latest 20 versions per file.** Set
    `version-control` to `t`, `delete-old-versions` to `t`,
    `kept-new-versions` to `20`, and `kept-old-versions` to `0`. Preserve backups
    for version-controlled files and the current backup destination. Emacs will
    automatically trim excess numbered backups when creating a new backup; this
    is not an age-based sweep or a backup on every save. Do not sweep existing
    backups during implementation.

18. **Make the startup greeting buffer-safe.** Replace animation and buffer
    insertion with `message`. Preserve the greeting and version information in
    the echo area and `*Messages*`. It will no longer appear as buffer text or
    move the cursor.

19. **Bind flyspell-correct commands.** Keep the package and replace its
    commented-out binding with the following in its `use-package` declaration:

    ```elisp
    :bind (:map flyspell-mode-map
                ("C-." . flyspell-correct-at-point)
                ("C-;" . flyspell-correct-wrapper))
    ```

    With Flyspell active, `C-.` will offer completion-based corrections for the
    word at point instead of cycling corrections automatically. `C-;` will offer
    corrections for a previous misspelling instead of automatically correcting
    it. Preserve `C-,` for the next spelling error and `M-$` for `ispell-word`.

20. **Make named hook function references consistent.** Use `#'` for named
    function references passed to hook APIs. Leave anonymous lambdas and
    `use-package :hook` declarations in their existing syntax. This is a notation
    cleanup; preserve hook behavior.

21. **Fix Hunspell apostrophe handling.** Task 7 selects `en_US` through Emacs
    and removes forced dictionary arguments, but the installed dictionary's
    auto-detected word rules still omit apostrophes. A focused check confirms
    that `ispell-get-word` extracts `doesn` from `doesn't`, so Flyspell checks a
    fragment instead of the complete contraction. Configure English word
    recognition to include both straight (`'`) and curly (`’`, U+2019)
    apostrophes while preserving French/English switching and the Aspell
    fallback. Keep this in the Emacs configuration rather than editing downloaded
    dictionary files. Verify whole-word extraction and actual spell-checker
    acceptance for `doesn't` and `doesn’t`, and test French contractions where
    the French dictionary is available. Do not add word fragments to the personal
    dictionary to hide the issue.

22. **Ghostel.** Consider using Ghostel instead of vterm; evaluate separately
    before deciding on a replacement.

23. **Use `:custom` consistently for package user options.** Audit existing
    assignments and selectively move ordinary, documented `defcustom` options
    into their package's `:custom` section. This honors custom setter functions;
    do not mechanically convert every `setq`. Keep mode activation and setup
    calls in `:config`, settings required before loading in `:init` or early-init
    as appropriate, internal state and buffer-local assignments in `setq` or
    `setq-local`, and list extensions in the appropriate setup code. Check each
    option's setter, initialization timing, dependencies, and any duplicate
    setting in the loaded `custom.el` before moving it. Preserve existing
    behavior and deferred loading; do not edit the live `custom.el`. Validate
    the migrated options in an isolated session, including options with setters.
    Keep this migration in its own reviewable commit.

## Package decisions

Approved removals: `claude-code-ide`, `dap-mode`, `jedi`, `polymode`,
`wc-mode`, and `reverse-theme`.

Keep the other packages unless further removal is explicitly agreed. In
particular, do not replace LSP, Flycheck, Projectile, Company, or the
Vertico/Orderless/Consult/Embark/Marginalia interface in this cleanup.

**Keep flyspell-correct and add the bindings in item 19.** It provides
completion-based selection of spelling suggestions through the existing Vertico
interface, and commands for correcting several words in sequence.

Other candidates discussed but not approved for removal: `treesit-fold`,
`clang-format`, `modern-cpp-font-lock`, and `pianobar`. The enabled
`all-the-icons-completion` interface also remains.

## Validation

- Check Lisp syntax and whitespace for each changed file.
- Use focused checks for startup order, minibuffer GC restoration, keymap scope,
  Ediff callback isolation, backend selection, and backup retention where useful.
- Exercise destructive retention behavior only against temporary test files.
- Validate the final configuration with isolated state and downloads disabled;
  report any checks that cannot run without external programs or a GUI.
- Verify that removed package declarations and obsolete symbol references are
  gone and that remaining bindings resolve as intended.
- Inspect every commit's diff and the final aggregate diff. Do not apply the
  configuration, upgrade packages, or run cleanup against live user data.

## Historical context for early-init

`package-enable-at-startup nil` was introduced on January 30, 2017 in commit
`41da930f` ("Major refactoring of my emacs setup for use-package"). Version-specific
package directories were added on April 10, 2025 in `8801cc7`; architecture
separation and native-comp cache configuration followed on February 12, 2026 in
`44d912e9`.

Since Emacs 27, automatic package activation happens before the regular init
file. The shim preserves the current intent: select package directories according
to Emacs version and architecture before manually activating packages.
