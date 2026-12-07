# Copyright (c) 2019-2021, see AUTHORS. Licensed under MIT License, see LICENSE.

{ config, lib, pkgs, ... }:

with lib;

{

  ###### interface

  options = { };


  ###### implementation

  config = {

    environment.etc = {
      "profile".text = ''
        . "${config.build.sessionInit}/etc/profile.d/nix-on-droid-session-init.sh"
      '';

      "zshenv".text = ''
        . "${config.build.sessionInit}/etc/profile.d/nix-on-droid-session-init.sh"
      '';

      # Like zsh, fish is only configured here, not installed. nixpkgs fish
      # bakes `__fish_sysconfdir` into its store path, so it does not read
      # /etc/fish on its own; with `useOperatingSystemEtc = true` (the
      # default) its store config.fish sources /etc/fish/config.fish.
      # Fish cannot source POSIX shell code, so the session init goes
      # through foreign-env's fenv.
      "fish/config.fish".text = ''
        if status is-login
          set -gx PATH ${lib.makeBinPath [ pkgs.coreutils ]} $PATH
          set fish_function_path ${pkgs.fishPlugins.foreign-env}/share/fish/vendor_functions.d $fish_function_path
          fenv source ${config.build.sessionInit}/etc/profile.d/nix-on-droid-session-init.sh > /dev/null
          set -e fish_function_path[1]
        end
      '';
    };

  };

}
