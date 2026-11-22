{
  description = "bend-libs: a web backend's libraries in Bend (wire, route, json, files, md, sha2, radix, text, time, entropy, bcrypt, bucket)";

  inputs = {
    # the pinned Bend (2.0.39, with BendTT for --verdict), as mugen-app's
    bend-frp.url = "github:hhefesto/bend-frp";
    nixpkgs.follows = "bend-frp/nixpkgs";
  };

  outputs = { self, nixpkgs, bend-frp }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      bend = bend-frp.packages.${system}.bend;
      lib = pkgs.lib;

      # the libraries with laws, each proved in its PROOF.bend
      proved = [ "wire" "route" "json" "md" "bucket" ];
      # every library's modules (laws and proofs apart)
      modules = [
        "bcrypt/Bcrypt" "bcrypt/Pi" "bucket/Bucket" "entropy/Entropy"
        "json/Json" "json/Codec" "json/Real" "md/Md" "radix/Radix"
        "route/Route" "sha2/Sha2" "text/Text" "time/Time" "wire/Wire"
      ];
      # modules over foreign (C) effects: the check names those defs, and
      # nothing else may fail
      foreign = [ "files/Files" "files/Stat" "wire/Serve" ];

      # run `script` in a writable copy of the source
      inSource = name: inputs': script:
        pkgs.runCommand "bend-libs-${name}" { nativeBuildInputs = [ bend ] ++ inputs'; } ''
          export HOME=$TMPDIR BEND_NO_TELEMETRY=1
          cp -r ${self} src
          chmod -R u+w src
          cd src
          ${script}
          touch $out
        '';
    in {
      packages.${system} = {
        inherit bend;
        # the libraries' source, to copy beside a Bend program
        default = pkgs.runCommand "bend-libs" { } ''
          mkdir -p $out
          cp -r ${self}/. $out/
          rm -f $out/flake.nix $out/flake.lock
        '';
      };

      checks.${system} = {
        proofs = inSource "proofs" [ ] (lib.concatMapStrings (l: ''
          echo "== ${l}"
          (cd ${l} && bend PROOF.bend --verdict 2>&1 | tee ../${l}.log)
          grep -qx 'ALL PROOFS CHECK' ${l}.log
        '') proved);

        mutants = inSource "mutants" [ pkgs.bash pkgs.patch ] ''
          bash ./mutants.sh ${lib.concatStringsSep " " proved}
        '';

        modules = inSource "modules" [ ] (lib.concatMapStrings (m: ''
          echo "== ${m}"
          (cd ${dirOf m} && bend ${baseNameOf m}.bend --check-only 2>&1 | tee m.log)
          grep -q 'ALL PROOFS CHECK' ${dirOf m}/m.log
        '') modules + lib.concatMapStrings (m: ''
          echo "== ${m} (foreign effects)"
          (cd ${dirOf m} && bend ${baseNameOf m}.bend --check-only 2>&1 | tee m.log) || true
          grep -q '^defs that depend on foreign effects: ' ${dirOf m}/m.log
          ! grep -v -e '^SOME PROOFS FAIL$' -e '^Error: [0-9]* defs\? rel[a-z]* on unsafe or foreign code:$' \
            -e '^defs that depend on foreign effects: ' ${dirOf m}/m.log
        '') foreign);
      };
    };
}
