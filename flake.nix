{
  description = "backchannel: a shared one-line-per-event log for coding agents in separate worktrees";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      forAll = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});

      # What scripts/preflight.sh and the hook fixtures need (AGENTS.md, Commands):
      # bash and jq for tests/test_hooks.py, git for the tests that make repositories,
      # gh for scripts/threads.sh and scripts/ship.py.
      tools = pkgs: [ pkgs.bashInteractive pkgs.git pkgs.jq pkgs.gh ];

      # The floor is the oldest Python agent_log.py supports (README), so a newer
      # stdlib API fails in `nix develop` and not only in CI; `latest` is the newest.
      pythons = pkgs: { floor = pkgs.python312; latest = pkgs.python3; };

      shell = pkgs: python: pkgs.mkShell { packages = [ python ] ++ tools pkgs; };

      # preflight.sh in the sandbox: no network, no user git config, HOME a temp dir.
      # The flake's source has no .git, and the lints list tracked files, so the copy
      # becomes a one-commit repository first.
      preflight = pkgs: name: python: pkgs.runCommand "backchannel-preflight-${name}"
        { nativeBuildInputs = [ python pkgs.bash pkgs.git pkgs.jq ]; } ''
          export HOME=$TMPDIR
          cp -r ${self} src
          chmod -R u+w src
          patchShebangs src/scripts src/.githooks src/.agents/hooks
          git -C src init -q
          git -C src add -A
          git -C src -c user.name=check -c user.email=check@invalid commit -q -m "flake check"
          src/scripts/preflight.sh
          touch $out
        '';
    in
    {
      # `nix develop` gives the floor; `nix develop .#latest` the newest Python.
      devShells = forAll (pkgs: {
        default = shell pkgs (pythons pkgs).floor;
        latest = shell pkgs (pythons pkgs).latest;
      });

      # `nix flake check`: preflight on both Pythons.
      checks = forAll (pkgs: nixpkgs.lib.mapAttrs (preflight pkgs) (pythons pkgs));
    };
}
