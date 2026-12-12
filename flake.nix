{
  description = "llvm-tutor devenv";

  inputs = {
    tsssni.url = "github:tsssni/tsssni.nix";
    nixpkgs.follows = "tsssni/nixpkgs";
    systems.follows = "tsssni/systems";
    flake-parts.follows = "tsssni/flake-parts";
  };

  outputs =
    {
      flake-parts,
      ...
    }@inputs:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = import inputs.systems;

      perSystem =
        {
          pkgs,
          system,
          ...
        }:
        let
          llvm = pkgs.llvmPackages_23;
          treesitters = pkgs.symlinkJoin {
            name = "nvim-treesitters";
            paths = (pkgs.vimPlugins.nvim-treesitter.withPlugins (p: [ p.llvm ])).dependencies;
          };
        in
        {
          _module.args.pkgs = import inputs.nixpkgs {
            inherit system;
            overlays = with inputs; [ tsssni.overlays.extensions ];
          };

          devShells.default = pkgs.mkShell.override { stdenv = llvm.stdenv; } {
            packages = [
              llvm.libllvm.dev
              llvm.llvm
              llvm.clang-tools
              llvm.lldb
              pkgs.clice
              pkgs.cmake
              pkgs.cmake-language-server
              pkgs.lit
              pkgs.ninja
            ];
            shellHook = ''
              export LT_LLVM_INSTALL_DIR=${llvm.libllvm.dev}
              export NVIM_TREESITTERS=${treesitters}
            '';
          };
        };
    };
}
