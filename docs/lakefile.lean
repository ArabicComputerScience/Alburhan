import Lake
open Lake DSL

-- AlBurhan's documentation, written in Verso. Every ```lean block is
-- AlBurhan code that Lean checks when the site is built.
--
--   lake exe alburhan-docs --output _out     (the site goes to _out/html-multi)

package «alburhan-docs» where

require verso from git "https://github.com/leanprover/verso.git" @ "v4.36.0"
require alburhan from ".."

@[default_target]
lean_lib AlBurhanDocs where

@[default_target]
lean_exe «alburhan-docs» where
  root := `AlBurhanDocsMain
