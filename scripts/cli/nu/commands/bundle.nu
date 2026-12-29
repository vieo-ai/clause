# scripts/cli/nu/commands/bundle.nu
# ClauseOS Source Bundle & Git History Exporter (`cx bundle [--out <path>] [--pdf] [--include-docs]`)
# Packs all git-tracked source files, ADRs, TOML configs, and scripts into
# .ground/hermetics/06-clauseos-source-bundle.md and dumps git history into
# .ground/hermetics/11-git-history.csv.

export def main [
    --out (-o): string = ""          # Output Markdown path (defaults to .ground/hermetics/06-clauseos-source-bundle.md)
    --git-out: string = ""           # Output CSV path (defaults to <out_dir>/11-git-history.csv)
    --pdf                            # Also attempt direct PDF conversion via pandoc/typst/weasyprint
    --include-docs                   # Include docs/ markdown files alongside source code
] {
    let root = ($env.CLAUSE_PROJECT_ROOT? | default (pwd))
    let default_export_dir = ($root | path join ".ground" "hermetics")

    let out_md = if ($out | is-not-empty) {$out
    } else {
        $default_export_dir | path join "06-clauseos-source-bundle.md"
    }

    let out_dir = ($out_md | path dirname)
    mkdir $out_dir

    let out_csv = if ($git_out | is-not-empty) {$git_out
    } else {
        $out_dir | path join "11-git-history.csv"
    }

    print $"(ansi cyan)[ClauseOS Bundle](ansi reset) Scanning tracked repository files in ($root)..."

    # Collect git-tracked files cleanly (falls back to glob if not a git checkout)
    let is_git_repo = (($root | path join ".git") | path exists)
    let tracked_files = if $is_git_repo {
        cd $root
        (^git ls-files | lines | where {|f| ($f | str trim) != "" })
    } else {
        glob $"($root)/**/*"
        | where {|p| ($p | path type) == "file" }
        | each {|p| $p | path relative-to $root }
    }

    # Filter out binary assets, lockfiles, .home/ artifacts, and optionally docs/
    let skip_exts = [
        "png" "jpg" "jpeg" "gif" "webp" "ico" "svg" "pdf" "zip" "tar" "gz" "7z"
        "exe" "dll" "so" "dylib" "beam" "wasm" "vhdx" "qcow2" "iso" "lock" "woff" "woff2" "ttf"
    ]

    let source_files = (
        $tracked_files
        | where {|rel|
            let norm = ($rel | str replace -a "\\" "/")
            let ext = ($norm | path parse | get extension | str lowercase)
            let is_hidden_state = ($norm | str starts-with ".home/")
            let is_doc_excluded = (not $include_docs) and ($norm | str starts-with "docs/")
            let is_bin = ($ext in $skip_exts) or ($norm | str ends-with "Cargo.lock") or ($norm | str ends-with "manifest.lock")
            (not $is_hidden_state) and (not $is_doc_excluded) and (not $is_bin) and (($root | path join $rel) | path exists)
        }
        | sort
    )

    let timestamp = (date now | format date "%Y-%m-%d %H:%M:%S %Z")
    let file_count = ($source_files | length)

    # Build Header & Table of Contents
    mut sections = [
        "# ClauseOS Complete Source & Architecture Bundle"
        ""
        $"> **Generated:** ($timestamp)  "
        $"> **Tracked Files Included:** ($file_count)"
        ""
        "## Table of Contents"
        ""
    ]

    for rel in $source_files {
        let anchor = ($rel | str lowercase | str replace -a "/" "" | str replace -a "." "" | str replace -a "_" "-")
        $sections = ($sections | append $"- [`($rel)`]\(#($anchor)\)")
    }

    $sections = ($sections | append ["", "---", ""])

    # Append each file with an appropriate fenced code block
    for rel in $source_files {
        let full_path = ($root | path join $rel)
        let ext = ($rel | path parse | get extension | str lowercase)
        let base = ($rel | path basename | str lowercase)
        let lang = (map-fence-lang $ext $base)

        let raw_content = (try {
            open --raw $full_path | decode utf-8
        } catch {
            "[Binary or non-UTF8 file skipped]"
        })

        # Use 4 backticks if the file itself contains triple backticks (e.g. Markdown ADRs)
        let fence = if ($raw_content | str contains "```") { "````" } else { "```" }

        $sections = ($sections | append [
            $"## `($rel)`"
            ""
            $"($fence)($lang)"
            ($raw_content | str trim --right)
            $fence
            ""
        ])
    }

    let final_md = ($sections | str join "\n")
    $final_md | save -f $out_md
    print $"(ansi green)[ClauseOS Bundle](ansi reset) Wrote ($file_count) files -> ($out_md)"

    # Export Git History CSV into the same directory
    if $is_git_repo {
        cd $root
        let sep = "\u{1f}"
        let git_rows = (
            ^git log $"--pretty=format:%h($sep)%an($sep)%ai($sep)%s"
            | lines
            | where {|line| ($line | str trim) != "" }
            | each {|line|
                let parts = ($line | split row $sep)
                if ($parts | length) >= 4 {
                    let hash = ($parts | get 0 | str replace -a '"' '""')
                    let author = ($parts | get 1 | str replace -a '"' '""')
                    let date = ($parts | get 2 | str replace -a '"' '""')
                    let msg = ($parts | skip 3 | str join $sep | str replace -a '"' '""')
                    $"\"($hash)\",\"($author)\",\"($date)\",\"($msg)\""
                } else {
                    ""
                }
            }
            | where {|row| $row != "" }
        )
        ($git_rows | str join "\n") | save -f $out_csv
        print $"(ansi green)[ClauseOS Bundle](ansi reset) Wrote (($git_rows | length)) commits -> ($out_csv)"
    } else {
        print $"(ansi yellow)[ClauseOS Bundle](ansi reset) No .git directory found; skipped ($out_csv)."
    }

    if $pdf {
        let out_pdf = ($out_md | str replace -r '\.md$' '.pdf')
        if (which pandoc | is-not-empty) {
            print $"(ansi cyan)[ClauseOS Bundle](ansi reset) Rendering PDF via pandoc -> ($out_pdf)..."
            let pdf_engine = if (which typst | is-not-empty) {
                "typst"
            } else if (which weasyprint | is-not-empty) {
                "weasyprint"
            } else if (which wkhtmltopdf | is-not-empty) {
                "wkhtmltopdf"
            } else {
                ""
            }

            if ($pdf_engine | is-not-empty) {
                ^pandoc $out_md -o $out_pdf --pdf-engine=$pdf_engine -V geometry:margin=0.6in
                print $"(ansi green)[ClauseOS Bundle](ansi reset) PDF ready -> ($out_pdf)"
            } else {
                print $"(ansi yellow)[ClauseOS Bundle](ansi reset) pandoc found, but no PDF engine (typst/weasyprint/wkhtmltopdf) installed. Open ($out_md) in VS Code or browser and Print -> Save as PDF."
            }
        } else {
            print $"(ansi yellow)[ClauseOS Bundle](ansi reset) Open ($out_md) in VS Code Markdown Preview or Chrome/Edge and press Ctrl+P -> Save as PDF."
        }
    }
}

def map-fence-lang [ext: string, base: string] {
    match $ext {
        "nu" => "nushell"
        "ps1" | "psm1" | "psd1" => "powershell"
        "sh" | "bash" | "zsh" => "bash"
        "bat" | "cmd" => "batch"
        "toml" => "toml"
        "yaml" | "yml" => "yaml"
        "json" => "json"
        "rs" => "rust"
        "gleam" => "gleam"
        "erl" | "hrl" => "erlang"
        "ex" | "exs" => "elixir"
        "lua" => "lua"
        "hcl" | "tf" => "hcl"
        "ts" | "tsx" => "typescript"
        "js" | "jsx" => "javascript"
        "py" => "python"
        "md" => "markdown"
        "cx" | "seax" => "dart"
        _ => {
            if $base == "dockerfile" { "dockerfile" } else { "text" }
        }
    }
}
