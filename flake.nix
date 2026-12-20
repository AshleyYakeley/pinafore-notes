{
  inputs =
    {
      nixpkgs =
        {
          type = "github";
          owner = "NixOS";
          repo = "nixpkgs";
          ref = "nixos-26.05";
        };

      pinafore =
        {
          type = "git";
          url = "https://github.com/AshleyYakeley/Truth";
          submodules = true;
          rev = "ef3fc362182e41a179b0d5be00db925c112d6de0";
        };
    };

  outputs = { self, nixpkgs, pinafore }:
    let
      packages = import nixpkgs
        {
          system = "x86_64-linux";
          config.allowUnfree = true;
        };

      joplinPP =
        {
          src = ./joplin;
          package = "pinafore-lib-joplin";
          module = "Pinafore.Library.Joplin";
          name = "joplinPackages";
        };

      pinaforePackage = pinafore.packages.x86_64-linux.pinafore.withPackages (pp: [ pp.pinafore pp.media pp.gnome pp.script joplinPP ]);
      src = ./src;

      package = packages.symlinkJoin {
        name = "pinafore-notes-package";

        paths = [
          (packages.writeShellApplication {
            name = "pinafore-notes";
            runtimeInputs = [ pinaforePackage ];
            text = ''
              ${pinaforePackage}/bin/pinafore1 -I ${src} ${src}/pinafore-notes "$@"
            '';
          })

          (packages.writeShellApplication {
            name = "import-joplin";
            runtimeInputs = [ pinaforePackage ];
            text = ''
              ${pinaforePackage}/bin/pinafore1 -I ${src} ${src}/import-joplin "$@"
            '';
          })
        ];
      };
    in
    {
      apps.x86_64-linux.default =
        {
          type = "app";
          program = "${package}/bin/pinafore-notes";
        };
      apps.x86_64-linux.import-joplin =
        {
          type = "app";
          program = "${package}/bin/import-joplin";
        };
      packages.x86_64-linux.default = package;
      formatter.x86_64-linux = packages.nixpkgs-fmt;
      checks.x86_64-linux =
        {
          notes-interpret = packages.runCommand "notes-interpret" { } "${pinaforePackage}/bin/pinafore1 -I ${src} -n ${src}/pinafore-notes > $out";
          import-interpret = packages.runCommand "import-interpret" { } "${pinaforePackage}/bin/pinafore1 -I ${src} -n ${src}/import-joplin > $out";
        };
      devShells.x86_64-linux.default = packages.mkShell { buildInputs = with packages; [ just ]; };
    };
}
