{ config, lib, ... }:

let
  cfg = config.platform.security;
  bannerText = ''
    ========================================================================
    *                          ATTENTION !                                 *
    *  Ce systeme est reserve a un usage professionnel et aux personnes     *
    *  autorisees. Tout acces non autorise est strictement interdit et      *
    *  sera passible de poursuites judiciaires.                            *
    ========================================================================
  '';
in
{
  config = lib.mkIf cfg.enable {
    environment.etc = {
      "issue".text = bannerText;
      "issue.net".text = bannerText;
      "motd".text = ''
        ========================================================================
        *  Bienvenue sur votre station de travail securisee DevOps/SRE.        *
        *  Toutes vos actions font l'objet d'un audit de securite.             *
        ========================================================================
      '';
    };

    services.openssh.settings.Banner = lib.mkDefault "/etc/issue.net";
  };
}
