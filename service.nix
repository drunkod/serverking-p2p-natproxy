{ pkgs, ... }:
let
  release = pkgs.fetchurl {
    url = "https://github.com/mahsanet/natproxy/releases/download/v1.0.0/natproxy-cli-linux-64.zip";
    sha256 = "5d08d5541f7b56a162ed3e2f52b4df6eba82e74191c172d25f601cc55e925276";
  };
  binary = pkgs.runCommand "natproxy-cli-1.0.0" { nativeBuildInputs = [ pkgs.unzip ]; } ''
    unzip -q ${release}
    mkdir -p $out/bin
    install -m755 "$(find . -type f -name natproxy-cli -print -quit)" $out/bin/natproxy-cli
  '';
in {
  environment.systemPackages = [ binary pkgs.curl pkgs.jq ];
  systemd.services.natproxy = {
    description = "Private NATProxy exit gateway";
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    wantedBy = [ "multi-user.target" ];
    unitConfig.ConditionPathExists = "/etc/natproxy/server.env";
    serviceConfig = {
      DynamicUser = true;
      StateDirectory = "natproxy";
      WorkingDirectory = "/var/lib/natproxy";
      EnvironmentFile = "/etc/natproxy/server.env";
      ExecStart = "${binary}/bin/natproxy-cli serve --nat-method holepunch --no-discovery --signaling-url ${"$"}{SIGNALING_URL}";
      Restart = "on-failure";
      RestartSec = 10;
      NoNewPrivileges = true;
      PrivateTmp = true;
    };
  };
}
