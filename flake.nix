{
  description = "BCC (Python) development environment for Learning eBPF";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
  };

  outputs =
    { self, ... }@inputs:

    let
      supportedSystems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      forEachSupportedSystem =
        f:
        inputs.nixpkgs.lib.genAttrs supportedSystems (
          system:
          f {
            pkgs = import inputs.nixpkgs { inherit system; };
          }
        );
    in
    {
      devShells = forEachSupportedSystem (
        { pkgs }:
        let
          python = pkgs.python313.withPackages (ps: [
            ps.numpy
            ps.numba
          ]);
        in
        {
          default = pkgs.mkShell {
            packages = [
              python
              pkgs.bcc
              pkgs.clang
              pkgs.libbpf
              pkgs.bpftools
              (pkgs.writeShellScriptBin "nixsudo" ''
                exec sudo PYTHONPATH="$PYTHONPATH" PATH="$PATH" "$@"
              '')
            ];
            hardeningDisable = [ "stackprotector" "zerocallusedregs" ];
          };
        }
      );
    };
}
