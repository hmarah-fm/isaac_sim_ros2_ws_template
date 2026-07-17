# Isaac Sim + ROS2 Workspace Creator

## Overview

This script automates the creation of a complete development workspace for integrating NVIDIA Isaac Sim with ROS2. It handles the entire setup process, creating all necessary directories, configuration files, and helper scripts.

## Features

- **Cross-Platform**: Works on Ubuntu/Linux and Windows (via Git Bash or WSL)
- **Interactive Setup**: Prompts for workspace name, location, and Isaac Sim path
- **Path Validation**: Automatically validates the Isaac Sim installation path
- **Complete Structure**: Creates a well-organized workspace with all necessary directories
- **Helper Scripts**: Generates setup, build, and launch scripts for easy workflow
- **ROS2 Integration**: Includes a sample ROS2 bridge package with Python code
- **Environment Configuration**: Sets up all required environment variables
- **Git Ready**: Includes a comprehensive `.gitignore` file
- **Documentation**: Automatically generates a README.md with workspace details

## What Gets Created

### Directory Structure

#### Setup Scripts
- **setup_workspace.sh**: Sources ROS2, sets environment variables, and configures paths
- **setup_workspace.bat**: Windows equivalent of the setup script

#### Build Script
- **build_workspace.sh**: Builds ROS2 packages with colcon (supports clean builds)

#### Launch Script
- **launch_isaac_sim.sh**: Launches Isaac Sim with the configured environment

#### Configuration
- **config_paths.env**: Stores workspace and Isaac Sim paths for reference

#### Sample Code
- **isaac_ros_bridge**: A complete ROS2 package template with:
  - Python bridge node
  - Launch file
  - CMakeLists.txt and package.xml
  - Setup.py for Python package installation

## Prerequisites

- **Operating System**: Ubuntu 20.04/22.04 or Windows 10/11
- **ROS2**: Humble, Foxy, or Galactic distribution
- **Isaac Sim**: 2023.1.0 or later
- **Python**: 3.8 or higher
- **Other Tools**: 
  - `git` (recommended)
  - `colcon` (ROS2 build tool)
  - `tree` (optional, for viewing directory structure)

## Usage

### 1. Download the Script

Save the script as `create_isaac_ros_workspace.sh`.

### 2. Make it Executable

**On Ubuntu/Linux:**
```bash
chmod +x create_isaac_ros_workspace.sh
