{
  inputs = { nixpkgs.url = "github:nixos/nixpkgs/nixos-25.05"; };

  outputs = { self, nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
    in {
      devShells."${system}".default = pkgs.mkShell {
        packages = with pkgs; [ sbcl rlwrap roswell openssl.dev ];
        shellHook = ''
          echo CommonLisp dev shell
          export LD_LIBRARY_PATH=${pkgs.openssl.out}/lib
        '';
      };

      packages.${system}.default = let
        sbcl' = pkgs.sbcl.withPackages (ps: with ps; [ drakma babel cl-json ]);
      in pkgs.stdenv.mkDerivation {
        pname = "notifwarrior";
        version = "0.1.0";

        src = ./.;

        dontStrip = true;

        nativeBuildInputs = [ pkgs.makeWrapper ];

        buildInputs = [
          sbcl'
          pkgs.openssl
        ];

        buildPhase = ''
          export HOME=$(pwd)
          ${sbcl'}/bin/sbcl --no-userinit --no-sysinit --non-interactive \
            --load 'nix-build.lisp'
        '';

        installPhase = ''
          export LD_LIBRARY_PATH=${pkgs.openssl.out}/lib
          mkdir -p $out/bin
          mv notifwarrior $out/bin/
          wrapProgram $out/bin/notifwarrior \
            --prefix LD_LIBRARY_PATH : "$LD_LIBRARY_PATH" \
            --prefix TMPDIR : "/tmp"
        '';
      };

      apps.${system}.default = {
        type = "app";
        program = "${self.packages.${system}.default}/bin/notifwarrior";
      };
    };
}
