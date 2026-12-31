{
  traits."software/proxy" =
    { pkgs, ... }:
    {
      services.v2raya = {
        enable = true;
        package = pkgs.callPackage (
          {
            lib,
            stdenv,
            buildGoModule,
            fetchFromGitHub,
            fetchYarnDeps,
            symlinkJoin,

            yarnConfigHook,
            yarnBuildHook,
            nodejs,

            makeWrapper,
            v2ray,
            v2ray-geoip,
            v2ray-domain-list-community,
            nix-update-script,
          }:
          let
            pname = "v2raya";
            version = "2.5.18";
            src = fetchFromGitHub {
              owner = "v2rayA";
              repo = "v2rayA";
              tag = "v${version}";
              hash = "sha256-3YRyIh4k1WFBH/VD3O8Naa+DekoWbtKd+CObqfbjPdQ=";
              postFetch = "sed -i -e 's/npmmirror/yarnpkg/g' $out/gui/yarn.lock";
            };
            web = stdenv.mkDerivation {
              inherit pname version src;
              sourceRoot = "${src.name}/gui";
              offlineCache = fetchYarnDeps {
                yarnLock = "${src}/gui/yarn.lock";
                hash = "sha256-vxvvB4xvOiACX3kgY8DEVtnNo3CNoLOtpoouPFTCZ68=";
              };
              env.OUTPUT_DIR = placeholder "out";
              nativeBuildInputs = [
                yarnConfigHook
                yarnBuildHook
                nodejs
              ];
            };
            assetsDir = symlinkJoin {
              name = "assets";
              paths = [
                v2ray-geoip
                v2ray-domain-list-community
              ];
            };
            core = buildGoModule {
              pname = "v2raya-core";
              inherit version src;
              sourceRoot = "${src.name}/core";
              vendorHash = "sha256-+qPqtsLScL0UafNnwQK2+bS5g+4KzkabU/Q0kOCpnU8=";
              ldflags = [
                "-s"
                "-w"
                "-X main.Version=${version}"
              ];
              subPackages = [ "./main" ];
              postInstall = "mv $out/bin/main $out/bin/v2raya_core";
            };
          in
          buildGoModule {
            inherit pname version src;
            sourceRoot = "${src.name}/service";
            vendorHash = "sha256-PE36aAmvazZVsFCmkYfEQe05/pWiE4CiEgtVnVBqqEs=";
            ldflags = [
              "-s"
              "-w"
              "-X github.com/v2rayA/v2rayA/conf.Version=${version}"
            ];
            subPackages = [ "." ];
            nativeBuildInputs = [ makeWrapper ];
            preBuild = "cp -a ${web} server/router/web";
            postInstall = ''
              install -Dm 444 ../install/universal/v2raya.desktop -t $out/share/applications
              install -Dm 444 ../install/universal/v2raya.png -t $out/share/icons/hicolor/512x512/apps
              substituteInPlace $out/share/applications/v2raya.desktop \
                --replace-fail 'Icon=/usr/share/icons/hicolor/512x512/apps/v2raya.png' 'Icon=v2raya'

              wrapProgram $out/bin/v2rayA \
                --prefix PATH ":" "${lib.makeBinPath [ core ]}" \
                --prefix XDG_DATA_DIRS ":" ${assetsDir}/share
            '';
            passthru = {
              inherit core web;
              updateScript = nix-update-script {
                extraArgs = [
                  "--subpackage"
                  "core"
                  "--subpackage"
                  "web"
                ];
              };
            };
            meta.mainProgram = "v2rayA";
          }
        ) { };
      };

      systemd.tmpfiles.rules = [
        "L+ /root/.local/share/v2raya/geoip.dat   - root root - ${pkgs.v2ray-geoip}/share/v2ray/geoip.dat"
        "L+ /root/.local/share/v2raya/geosite.dat - root root - ${pkgs.v2ray-domain-list-community}/share/v2ray/geosite.dat"
      ];
    };
}
