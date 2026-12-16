# Teammates log in as themselves and land in Artomatic's herdr session. That session runs as arto,
# so its panes are shells as arto: this names who logged in and where they start, nothing more.
{ config, lib, ... }:
let
  teammates = {
    gytis = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIO7mTyrrbc73Ur8apY3Idf5p6WqprJkurreA8oBCGpPf gytis";
    yuliya = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFrAtNIP6uppAOcMrg3V/aJ9t+3eG5+7TNkJ5gQi6/iz yuliya";
    alexey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICvuu06nXsOlUH9ku4EavxKqKLeFCUDHtLofg8beHWgy alexey";
  };
  attach = "${lib.getExe config.home-manager.users.arto.programs.herdr.package} session attach artomatic";
in
{
  users.groups.artomatic-guests = { };
  users.users = lib.mapAttrs (_: key: {
    isNormalUser = true;
    group = "artomatic-guests";
    openssh.authorizedKeys.keys = [ key ];
  }) teammates;

  services.openssh.extraConfig = ''
    Match Group artomatic-guests
      AuthorizedKeysFile /etc/ssh/authorized_keys.d/%u
      ForceCommand sudo -H -u arto ${attach}
      AllowAgentForwarding no
      AllowTcpForwarding no
      X11Forwarding no
      PermitTunnel no
  '';

  security.sudo.extraRules = [
    {
      groups = [ "artomatic-guests" ];
      runAs = "arto";
      commands = [
        {
          command = attach;
          options = [ "NOPASSWD" ];
        }
      ];
    }
  ];
}
