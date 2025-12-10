{
  description = "Link sharing website with paid upvotes on Base";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    ethereum.url = "github:nix-community/ethereum.nix";
  };

  outputs = { self, nixpkgs, ethereum }:
    let
      forEachSystem = nixpkgs.lib.genAttrs nixpkgs.lib.systems.flakeExposed;
    in
    {
      devShells = forEachSystem (system:
        let
          pkgs = import nixpkgs { inherit system; };
        in
        {
          default = pkgs.mkShell {
            buildInputs = [
              pkgs.nodejs_24
              pkgs.bun
              pkgs.git
              pkgs.postgresql_18
              ethereum.packages.${system}.foundry
            ];

            shellHook = ''
              echo "DoubleIt - Link Sharing with Paid Upvotes"
              echo "Platform: ${system}"
              echo "Node: $(node --version)"
              echo "Bun: $(bun --version)"
              echo "Postgres: $(postgres --version)"
              echo "Foundry: $(forge --version | head -n1)"
              echo ""
              echo "Ready to build!"
              echo ""

              # Launch the shell you were actually using
              parent_shell=$(ps -p $PPID -o comm= 2>/dev/null || echo "unknown")
              if echo "$parent_shell" | grep -q "fish"; then
                exec fish
              elif echo "$parent_shell" | grep -q "zsh"; then
                exec zsh
              fi
            '';
          };
        });
    };
}
