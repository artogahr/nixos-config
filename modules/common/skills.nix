# User-level skill directories, per upstream docs:
#   ~/.claude/skills      Claude Code (only path it reads)
#   ~/.agents/skills      Codex and opencode (the cross-agent convention)
{
  lib,
  pkgs,
  ...
}:
let
  skillDirs = [
    ".claude/skills"
    ".agents/skills"
  ];

  # nixpkgs' installAgentSkills hook installs to $out/share/skills/<pname>/<skill>/;
  # see doc/hooks/installAgentSkills.section.md.
  fromPackage =
    pkg: base: skill:
    "${pkg}/share/skills/${base}/${skill}";

  skillSources = {
    herdr = fromPackage pkgs.herdr "herdr" "herdr";
    # Copied from herdrdev/herdr-core skills/herdr-core: herdr-core is not in nixpkgs.
    herdr-core = ./skills/herdr-core;
    owed = ./skills/owed;
    ai-review = ./ai-check/ai-review;
  };

  # A home.file source that does not resolve produces a dangling symlink, and every
  # agent skips those without a word. Wrap each source so a wrong path fails the
  # build instead.
  checked =
    name: src:
    pkgs.runCommandLocal "agent-skill-${name}" { } ''
      test -f ${lib.escapeShellArg src}/SKILL.md \
        || { echo "skill '${name}': no SKILL.md under ${src}" >&2; exit 1; }
      ln -s ${lib.escapeShellArg src} "$out"
    '';

  checkedSources = lib.mapAttrs checked skillSources;
in
{
  home.file = lib.listToAttrs (
    lib.concatMap (
      dir:
      lib.mapAttrsToList (
        name: source: lib.nameValuePair "${dir}/${name}" { inherit source; }
      ) checkedSources
    ) skillDirs
  );
}
