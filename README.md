# ROS 2 Security (SROS2) Demo — Nix Flake Environment

This repository provides a reproducible Nix-based environment for running the ROS 2 Security (SROS2) tutorial from the Kilted ROS distribution:

**Tutorial**:
https://docs.ros.org/en/kilted/Tutorials/Advanced/Security/Introducing-ros2-security.html

The flake sets up a fully working ROS 2 Kilted environment with:

- FastDDS + RMW FastRTPS security compiled (-DSECURITY=ON)
- sros2 tooling installed
- Automatic keystore/enclave creation on first shell entry
- Security environment variables pre-configured
- demo-nodes-cpp talker/listener using DDS security

Everything is done without touching your system install — all ROS components are isolated inside the Nix shell.

## Features
✔ DDS Security enabled (Fast DDS)

A custom overlay (overlays/ros-security.nix) patches the necessary ROS packages in the Kilted distro:

- fastdds
- rmw_fastrtps_cpp
- rmw_fastrtps_dynamic_cpp
- rmw_fastrtps_shared_cpp

Each is rebuilt with:

`-DSECURITY=ON`

This ensures the FastDDS RMW layer supports encrypted DDS communication.

## Automatically creates an SROS2 keystore

The flake's shell hook checks whether demo_keystore/ exists. If not, it automatically runs:

```bash
ros2 security create_keystore demo_keystore
ros2 security create_enclave demo_keystore /talker_listener/talker
ros2 security create_enclave demo_keystore /talker_listener/listener
```

This mirrors the setup steps in the tutorial, but fully automated.

## ROS 2 Security enabled by default

The shell exports:

```bash
export ROS_SECURITY_KEYSTORE=~/dev/sros2_demo/demo_keystore
export ROS_SECURITY_ENABLE=true
export ROS_SECURITY_STRATEGY=Enforce
```

So nodes launched inside the devShell will automatically use DDS encryption and authentication.

## Includes useful tools

The devShell includes:

ROS packages: ros-core, sros2, demo-nodes-cpp

You may add more ROS or non-ROS packages as needed.

## Usage

1. Enter the environment

nix develop

On the first run you will see:

A new demo_keystore/ folder created

Enclaves generated

Environment variables set

2. Run the Demo (Talker/Listener)

In one terminal:

`ros2 run demo_nodes_cpp talker`

In another:

`ros2 run demo_nodes_cpp listener`

If everything is configured correctly, nodes will output messages like:

```bash
[INFO] [rcl]: Found security directory: .../demo_keystore/enclaves/talker_listener/talker
```

This confirms that DDS-Security is active.

3. What to expect

You will see encrypted DDS communication enforced via FastDDS:

Listener receives messages normally

But only because matching enclave keys exist

If an unauthorized node joins, it won’t communicate

If you delete an enclave, the node fails to start

Exactly as described in the official tutorial.

Repository Structure
.
├── flake.nix                 # The main Nix flake
├── overlays/
│   └── ros-security.nix      # Patches FastDDS & RMW to enable security
└── README.md                 # This file

## Notes

This uses the Kilted ROS distribution, which supports DDS Security out of the box once FastDDS+RMW are compiled correctly. Other distros not tested.

Substituters from ros.cachix.org are configured to speed up ROS builds.

If you delete demo_keystore/, a fresh one will be generated automatically on next nix develop.

## Troubleshooting
Node crashes with:
`This Fast DDS version doesn't have the security libraries`

This means the overlay didn't apply or you’re inside a non-flake environment. Re-enter the devShell:

nix develop

and make sure your overlay file is included at:

```nix
overlays = [
  nix-ros-overlay.overlays.default
  (import ./overlays/ros-security.nix)
];
```

## License

Use this freely for ROS2 Security experiments, demos, or production environments.

If you'd like, I can also generate a diagram, a justfile, or a script for running the encrypted talker/listener in tmux panes automatically.
