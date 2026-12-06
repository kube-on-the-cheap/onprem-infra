terraform {
  source = "../../..//modules/mikrotik/edge/"

  extra_arguments "provider_config" {
    commands = ["plan", "apply", "refresh", "import"]
    env_vars = {
      MIKROTIK_HOST     = "http://192.168.20.1"
      MIKROTIK_USER     = local.tg_credentials.username
      MIKROTIK_PASSWORD = local.tg_credentials.password
      MIKROTIK_INSECURE = true
    }
  }
}

include "general" {
  path = find_in_parent_folders("general.include.hcl")
}

locals {
  tg_credentials   = yamldecode(sops_decrypt_file("./tg_credentials.sops.yaml"))
  hass_credentials = yamldecode(sops_decrypt_file("./hass_credentials.sops.yaml"))
}

inputs = {
  admin_ssh_public_keys = {
    simpleton = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEKuPV6H09Xnq05D3+kfJNVBKKZqXIB5+lGaYvg3Htuc marco@simpleton"
    maccone   = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQC8Juw2v5/gm8oKm01CYkFWExUt+C/WSKESxijyHWXo+s+pscWkbCQhQZG/JGwe3goexvNOeh2cqhXUlqdYu9DBp9QV/WZ8SzUude4ofne6LsfT+k6vjVRoGtSUey4E18HwAO1yLg9Q17meqIW8xqy5HdsMxd7b8mIzyapNbLsbwcgsystZVk1+hc5nN8npgvNaKRoMm0zFi3fzlTMBveK/5dUaeaERyc4stJeyfJyQrGTnsZshpx8o6grJ4FqeSEqdABqwEKFY/yqDf6TKSA4XO6xzC/mwwTGXZdY+VRWE9uiuHkV6WISl+vlX/4xJzAx77bknk1mNY67VV3JzlkUe8BMRAVCUxoCkmO3k5haNHPsXYfsv9liQVi/f2BZeWKdWSlxjaoI1KI1ytuxlFCtpLa+edneV1Xyupf8CHv0KrW6leyxp+7DM6w6wfDwLkse0xuM3JpIUmITMkRROJHb2wI6zGNJ3MtFW3r7fgtjnU42XwJSgmwHqPbDNoGvKohLoQ26TgfaGkWoq5lnzOMn9CYhSp6F6+++FlSMSucc4/NJz0kcSESkpiPQwVXa7PTZDNfPIYCFLSHswPCPjzWCq1lTCrmrSU8ElKV2icaGUsnfMg22/JF15VM8+ZcrXcODNlas9IXZlSPUQ2poPOVz010mItiSra5yaA/tk5JF2MQ== marco@maccone"
  }
  pppoe_credentials = yamldecode(sops_decrypt_file("./pppoe_credentials.sops.yaml"))
  home_assistant_credentials = {
    username = local.hass_credentials.username
    password = local.hass_credentials.password
  }
}
