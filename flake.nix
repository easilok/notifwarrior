{
  inputs = { nixpkgs.url = "github:nixos/nixpkgs/nixos-25.05"; };

  outputs = { self, nixpkgs, ... }:
    let
      # system should match the system you are running on
      system = "x86_64-linux";
    in {
      devShells."${system}".default =
        let pkgs = import nixpkgs { inherit system; };
        in pkgs.mkShell { 
            packages = with pkgs; [ sbcl rlwrap roswell openssl.dev];
            shellHook = ''
                echo CommonLisp dev shell
                export LD_LIBRARY_PATH=${pkgs.openssl.out}/lib
                '';
        };
    };
}
