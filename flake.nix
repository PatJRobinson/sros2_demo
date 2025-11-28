{
  inputs = {
    nix-ros-overlay.url = "github:lopsided98/nix-ros-overlay/master";
    nixpkgs.follows = "nix-ros-overlay/nixpkgs";
  };
  outputs = {
    self,
    nix-ros-overlay,
    nixpkgs,
  }: let
    system = "x86_64-linux";

    pkgs = import nixpkgs {
      inherit system;
      config.allowUnfree = true;
      overlays = [nix-ros-overlay.overlays.default (import ./overlays/ros-security.nix)];
    };
  in {
    devShells.${system}.default = pkgs.mkShell {
      name = "Example project";
      packages = [
        (
          with pkgs.rosPackages.kilted;
            buildEnv {
              paths = [
                ros-core
                sros2
                demo-nodes-cpp
              ];
            }
        )
      ];

      shellHook = ''

        if [ ! -d "demo_keystore" ]; then
          ros2 security create_keystore demo_keystore
          ros2 security create_enclave demo_keystore /talker_listener/talker
          ros2 security create_enclave demo_keystore /talker_listener/listener
        fi

        export ROS_SECURITY_KEYSTORE=~/dev/sros2_demo/demo_keystore
        export ROS_SECURITY_ENABLE=true
        export ROS_SECURITY_STRATEGY=Enforce

        echo "To run the demo:"
        echo "ros2 run demo_nodes_cpp talker --ros-args --enclave /talker_listener/talker"
        echo "ros2 run demo_nodes_cpp listener --ros-args --enclave /talker_listener/listener"
      '';
    };
  };
  nixConfig = {
    extra-substituters = ["https://ros.cachix.org"];
    extra-trusted-public-keys = ["ros.cachix.org-1:dSyZxI8geDCJrwgvCOHDoAfOm5sV1wCPjBkKL+38Rvo="];
  };
}
