#!/bin/bash
# create_isaac_ros_workspace.sh
# Cross-platform script to create Isaac Sim + ROS2 workspace structure

# Function to display colored output
print_color() {
    local color=$1
    local message=$2
    case $color in
        "red") echo -e "\033[31m$message\033[0m" ;;
        "green") echo -e "\033[32m$message\033[0m" ;;
        "yellow") echo -e "\033[33m$message\033[0m" ;;
        "blue") echo -e "\033[34m$message\033[0m" ;;
        *) echo "$message" ;;
    esac
}

# Function to detect OS
detect_os() {
    if [[ "$OSTYPE" == "linux-gnu"* ]]; then
        echo "linux"
    elif [[ "$OSTYPE" == "msys" ]] || [[ "$OSTYPE" == "cygwin" ]] || [[ "$OSTYPE" == "win32" ]]; then
        echo "windows"
    elif [[ "$OSTYPE" == "darwin"* ]]; then
        echo "macos"
    else
        echo "unknown"
    fi
}

# Function to validate directory path
validate_path() {
    local path="$1"
    if [ -d "$path" ]; then
        return 0
    else
        return 1
    fi
}

# Function to create directory with error handling
create_directory() {
    local dir_path="$1"
    if [ ! -d "$dir_path" ]; then
        mkdir -p "$dir_path"
        if [ $? -eq 0 ]; then
            print_color "green" "✓ Created: $dir_path"
        else
            print_color "red" "✗ Failed to create: $dir_path"
            return 1
        fi
    else
        print_color "yellow" "→ Directory already exists: $dir_path"
    fi
    return 0
}

# Function to create a file with content
create_file() {
    local file_path="$1"
    local content="$2"
    if [ ! -f "$file_path" ]; then
        echo -e "$content" > "$file_path"
        if [ $? -eq 0 ]; then
            print_color "green" "✓ Created: $file_path"
        else
            print_color "red" "✗ Failed to create: $file_path"
            return 1
        fi
    else
        print_color "yellow" "→ File already exists: $file_path"
    fi
    return 0
}

# Function to prompt for Isaac Sim path with validation
get_isaac_sim_path() {
    local os_type="$1"
    local default_path=""
    
    # Set default paths based on OS
    case $os_type in
        "linux")
            default_path="$HOME/.local/share/ov/pkg/isaac_sim-2023.1.0"
            ;;
        "windows")
            default_path="C:/Users/$USERNAME/Documents/IsaacSim/isaac_sim-2023.1.0"
            ;;
        *)
            default_path=""
            ;;
    esac
    
    print_color "yellow" "\nPlease enter the path to your Isaac Sim installation:"
    print_color "blue" "Default: $default_path"
    
    while true; do
        read -p "Isaac Sim path: " ISAAC_SIM_PATH
        ISAAC_SIM_PATH=${ISAAC_SIM_PATH:-$default_path}
        
        # Clean up path
        ISAAC_SIM_PATH=$(echo "$ISAAC_SIM_PATH" | sed 's/\\/\//g' | sed 's/\/$//')
        
        # On Windows, convert to Unix path if using Cygwin/MSYS
        if [[ "$os_type" == "windows" ]] && command -v cygpath &> /dev/null; then
            ISAAC_SIM_PATH=$(cygpath -u "$ISAAC_SIM_PATH" 2>/dev/null || echo "$ISAAC_SIM_PATH")
        fi
        
        # Validate path
        if validate_path "$ISAAC_SIM_PATH"; then
            # Check for key Isaac Sim files
            if [[ -f "$ISAAC_SIM_PATH/isaac-sim.sh" ]] || [[ -f "$ISAAC_SIM_PATH/isaac-sim.bat" ]] || [[ -d "$ISAAC_SIM_PATH/apps" ]]; then
                print_color "green" "✓ Isaac Sim path validated successfully!"
                return 0
            else
                print_color "red" "✗ Isaac Sim installation not found in the specified path."
                print_color "yellow" "Please make sure the path contains Isaac Sim files."
                echo "  - Looking for: isaac-sim.sh, isaac-sim.bat, or apps/ directory"
                read -p "Do you want to continue anyway? (y/N): " continue_anyway
                if [[ "$continue_anyway" == "y" ]] || [[ "$continue_anyway" == "Y" ]]; then
                    print_color "yellow" "⚠ Continuing with unverified path..."
                    return 0
                fi
            fi
        else
            print_color "red" "✗ Path does not exist: $ISAAC_SIM_PATH"
            read -p "Do you want to create this directory? (y/N): " create_dir
            if [[ "$create_dir" == "y" ]] || [[ "$create_dir" == "Y" ]]; then
                mkdir -p "$ISAAC_SIM_PATH"
                print_color "green" "✓ Created directory: $ISAAC_SIM_PATH"
                return 0
            fi
        fi
        echo "Please try again or press Ctrl+C to cancel."
    done
}

# Main script starts here
print_color "blue" "========================================="
print_color "blue" "  Isaac Sim + ROS2 Workspace Creator"
print_color "blue" "========================================="
echo ""

# Detect OS
OS=$(detect_os)
print_color "blue" "Detected OS: $OS"
echo ""

# Get current path
CURRENT_PATH=$(pwd)

# Get project name from user
read -p "Enter project name: " PROJECT_NAME
PROJECT_NAME=${PROJECT_NAME}


# Get workspace name from user
read -p "Enter workspace name [default: isaac_ros_ws]: " WORKSPACE_NAME
WORKSPACE_NAME=${WORKSPACE_NAME:-isaac_ros_ws}

# Get workspace path with default as CURRENT_PATH/WORKSPACE_NAME
read -p "Enter workspace path [default: $CURRENT_PATH/$WORKSPACE_NAME]: " WORKSPACE_PATH
WORKSPACE_PATH=${WORKSPACE_PATH:-$CURRENT_PATH/$WORKSPACE_NAME}

# Convert ~ to $HOME if user entered it
WORKSPACE_PATH=${WORKSPACE_PATH/#\~/$HOME}

# Convert Windows path if needed
if [[ "$OS" == "windows" ]]; then
    WORKSPACE_PATH=$(cygpath -u "$WORKSPACE_PATH" 2>/dev/null || echo "$WORKSPACE_PATH")
fi

# Get Isaac Sim path from user
get_isaac_sim_path "$OS"

print_color "blue" "\nCreating workspace at: $WORKSPACE_PATH"
print_color "blue" "Isaac Sim path: $ISAAC_SIM_PATH"
print_color "blue" "========================================="

# Create main workspace structure
print_color "yellow" "\nCreating main directories..."
create_directory "$WORKSPACE_PATH"
create_directory "$WORKSPACE_PATH/src"
create_directory "$WORKSPACE_PATH/src/isaac_sim_ros"
create_directory "$WORKSPACE_PATH/src/ros2_packages"
create_directory "$WORKSPACE_PATH/src/isaac_sim_ros/scripts"
create_directory "$WORKSPACE_PATH/src/isaac_sim_ros/config"
create_directory "$WORKSPACE_PATH/src/isaac_sim_ros/worlds"
create_directory "$WORKSPACE_PATH/src/isaac_sim_ros/models"
create_directory "$WORKSPACE_PATH/src/isaac_sim_ros/launch"
create_directory "$WORKSPACE_PATH/src/isaac_sim_ros/params"
create_directory "$WORKSPACE_PATH/src/isaac_sim_ros/maps"
create_directory "$WORKSPACE_PATH/logs"
create_directory "$WORKSPACE_PATH/build"
create_directory "$WORKSPACE_PATH/install"

# Create ROS2 package structure example
print_color "yellow" "\nCreating example ROS2 package..."
create_directory "$WORKSPACE_PATH/src/ros2_packages/isaac_ros_bridge"
create_directory "$WORKSPACE_PATH/src/ros2_packages/isaac_ros_bridge/launch"
create_directory "$WORKSPACE_PATH/src/ros2_packages/isaac_ros_bridge/config"
create_directory "$WORKSPACE_PATH/src/ros2_packages/isaac_ros_bridge/scripts"
create_directory "$WORKSPACE_PATH/src/ros2_packages/isaac_ros_bridge/src"
create_directory "$WORKSPACE_PATH/src/ros2_packages/isaac_ros_bridge/include"
create_directory "$WORKSPACE_PATH/src/ros2_packages/isaac_ros_bridge/isaac_ros_bridge"

# Create helper scripts
print_color "yellow" "\nCreating helper scripts..."

# Setup script for ROS2 environment
SETUP_SCRIPT="$WORKSPACE_PATH/setup_workspace.sh"
SETUP_CONTENT='#!/bin/bash
# Setup script for Isaac Sim + ROS2 workspace

# Set workspace root
export ISAAC_ROS_WS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Set Isaac Sim path
export ISAAC_SIM_PATH="'"$ISAAC_SIM_PATH"'"

# Source ROS2 setup (adjust path based on your ROS2 installation)
if [ -f /opt/ros/humble/setup.bash ]; then
    source /opt/ros/humble/setup.bash
elif [ -f /opt/ros/foxy/setup.bash ]; then
    source /opt/ros/foxy/setup.bash
elif [ -f /opt/ros/galactic/setup.bash ]; then
    source /opt/ros/galactic/setup.bash
else
    echo "Warning: ROS2 setup not found. Please source ROS2 manually."
    echo "  Common paths: /opt/ros/humble/setup.bash, /opt/ros/foxy/setup.bash"
fi

# Source workspace setup if it exists
if [ -f "$ISAAC_ROS_WS/install/setup.bash" ]; then
    source "$ISAAC_ROS_WS/install/setup.bash"
fi

# Add custom scripts to PATH
export PATH="$ISAAC_ROS_WS/src/isaac_sim_ros/scripts:$PATH"

# Python path
export PYTHONPATH="$ISAAC_ROS_WS/src/isaac_sim_ros:$ISAAC_SIM_PATH/python:$PYTHONPATH"

# Additional Isaac Sim environment variables
export ISAAC_SIM_WORLD_PATH="$ISAAC_ROS_WS/src/isaac_sim_ros/worlds"
export ISAAC_SIM_MODEL_PATH="$ISAAC_ROS_WS/src/isaac_sim_ros/models"
export ISAAC_SIM_CONFIG_PATH="$ISAAC_ROS_WS/src/isaac_sim_ros/config"

# Print workspace info
echo "========================================="
echo "Isaac ROS Workspace: $ISAAC_ROS_WS"
echo "Isaac Sim Path: $ISAAC_SIM_PATH"
echo "ROS2 version: $(ros2 --version 2>/dev/null || echo "Not sourced")"
echo "========================================="
echo "Environment set up successfully!"
'
create_file "$SETUP_SCRIPT" "$SETUP_CONTENT"
chmod +x "$SETUP_SCRIPT"

# Batch script for Windows
if [[ "$OS" == "windows" ]]; then
    SETUP_BAT="$WORKSPACE_PATH/setup_workspace.bat"
    SETUP_BAT_CONTENT='@echo off
REM Setup script for Isaac Sim + ROS2 workspace on Windows

set ISAAC_ROS_WS=%~dp0

REM Set Isaac Sim path
set ISAAC_SIM_PATH='"$ISAAC_SIM_PATH"'

REM Source ROS2 setup (adjust path based on your ROS2 installation)
if exist "C:\dev\ros2_humble\setup.bat" (
    call C:\dev\ros2_humble\setup.bat
) else if exist "C:\dev\ros2_foxy\setup.bat" (
    call C:\dev\ros2_foxy\setup.bat
) else (
    echo Warning: ROS2 setup not found. Please source ROS2 manually.
)

REM Source workspace setup
if exist "%ISAAC_ROS_WS%install\setup.bat" (
    call "%ISAAC_ROS_WS%install\setup.bat"
)

REM Add custom scripts to PATH
set PATH=%ISAAC_ROS_WS%src\isaac_sim_ros\scripts;%ISAAC_SIM_PATH%\python;%PATH%

REM Set additional Isaac Sim environment variables
set ISAAC_SIM_WORLD_PATH=%ISAAC_ROS_WS%src\isaac_sim_ros\worlds
set ISAAC_SIM_MODEL_PATH=%ISAAC_ROS_WS%src\isaac_sim_ros\models
set ISAAC_SIM_CONFIG_PATH=%ISAAC_ROS_WS%src\isaac_sim_ros\config

echo =========================================
echo Isaac ROS Workspace: %ISAAC_ROS_WS%
echo Isaac Sim Path: %ISAAC_SIM_PATH%
echo Environment set up successfully!
echo =========================================
'
    create_file "$SETUP_BAT" "$SETUP_BAT_CONTENT"
fi

# Build script
BUILD_SCRIPT="$WORKSPACE_PATH/build_workspace.sh"
BUILD_CONTENT='#!/bin/bash
# Build script for Isaac Sim + ROS2 workspace

cd "$(dirname "${BASH_SOURCE[0]}")"

# Source workspace setup
source ./setup_workspace.sh

# Print colors
print_color() {
    local color=$1
    local message=$2
    case $color in
        "red") echo -e "\033[31m$message\033[0m" ;;
        "green") echo -e "\033[32m$message\033[0m" ;;
        "yellow") echo -e "\033[33m$message\033[0m" ;;
        *) echo "$message" ;;
    esac
}

print_color "green" "Building ROS2 workspace..."

# Clean build if requested
if [ "$1" == "--clean" ]; then
    print_color "yellow" "Cleaning build directories..."
    rm -rf build install log
fi

# Build all packages or specific ones
if [ -n "$2" ]; then
    print_color "yellow" "Building specific packages: $2"
    colcon build --symlink-install \
        --packages-select $2 \
        --cmake-args -DCMAKE_BUILD_TYPE=Release
else
    colcon build --symlink-install \
        --cmake-args -DCMAKE_BUILD_TYPE=Release
fi

if [ $? -eq 0 ]; then
    print_color "green" "Build completed successfully!"
    print_color "yellow" "To source the workspace, run: source ./setup_workspace.sh"
else
    print_color "red" "Build failed!"
    exit 1
fi
'
create_file "$BUILD_SCRIPT" "$BUILD_CONTENT"
chmod +x "$BUILD_SCRIPT"

# Launch script for Isaac Sim
LAUNCH_SCRIPT="$WORKSPACE_PATH/launch_isaac_sim.sh"
LAUNCH_CONTENT='#!/bin/bash
# Launch Isaac Sim with ROS2 integration

cd "$(dirname "${BASH_SOURCE[0]}")"

# Source workspace
source ./setup_workspace.sh

print_color() {
    local color=$1
    local message=$2
    case $color in
        "green") echo -e "\033[32m$message\033[0m" ;;
        "yellow") echo -e "\033[33m$message\033[0m" ;;
        "red") echo -e "\033[31m$message\033[0m" ;;
        *) echo "$message" ;;
    esac
}

# Check if Isaac Sim path is set
if [ -z "$ISAAC_SIM_PATH" ] || [ ! -d "$ISAAC_SIM_PATH" ]; then
    print_color "red" "Error: ISAAC_SIM_PATH not set or invalid."
    print_color "yellow" "Current path: $ISAAC_SIM_PATH"
    print_color "yellow" "Please check setup_workspace.sh and update ISAAC_SIM_PATH."
    exit 1
fi

print_color "green" "Launching Isaac Sim with ROS2 integration..."
print_color "yellow" "Isaac Sim path: $ISAAC_SIM_PATH"

# Check for Isaac Sim launcher
if [ -f "$ISAAC_SIM_PATH/isaac-sim.sh" ]; then
    cd "$ISAAC_SIM_PATH"
    ./isaac-sim.sh --allow-root "$@"
elif [ -f "$ISAAC_SIM_PATH/isaac-sim.bat" ]; then
    cd "$ISAAC_SIM_PATH"
    ./isaac-sim.bat "$@"
else
    print_color "red" "Error: Isaac Sim launcher not found in $ISAAC_SIM_PATH"
    exit 1
fi
'
create_file "$LAUNCH_SCRIPT" "$LAUNCH_CONTENT"
chmod +x "$LAUNCH_SCRIPT"

# Create a configuration file with the paths
CONFIG_FILE="$WORKSPACE_PATH/config_paths.env"
CONFIG_CONTENT="# Configuration file for Isaac Sim + ROS2 workspace
ISAAC_ROS_WS=$WORKSPACE_PATH
ISAAC_SIM_PATH=$ISAAC_SIM_PATH
ROS2_DISTRO=$ROS_DISTRO  # Change to your ROS2 distribution (jazzy, humble, foxy, galactic)
"
create_file "$CONFIG_FILE" "$CONFIG_CONTENT"

# Create a .gitignore file
GITIGNORE="$WORKSPACE_PATH/.gitignore"
GITIGNORE_CONTENT="# Build directories
build/
install/
log/

# Python
__pycache__/
*.pyc
*.pyo
*.pyd
.Python
*.so
*.egg
*.egg-info/
dist/
build/
eggs/
parts/
var/
*.egg-info/
.installed.cfg
*.egg

# Isaac Sim
*.isaac
*.usd
*.usda
*.usdc

# IDE
.vscode/
.idea/
*.swp
*.swo
*~

# OS
.DS_Store
Thumbs.db

# Logs
*.log
*.tmp

# Environment files
.env
"
create_file "$GITIGNORE" "$GITIGNORE_CONTENT"

# Create a README file
README_FILE="$WORKSPACE_PATH/README.md"
README_CONTENT="# Isaac Sim & ROS2 Workspace for $PROJECT_NAME

## Workspace Structure

\`\`\`
$WORKSPACE_NAME/
├── src/
│   ├── isaac_sim_ros/          # Isaac Sim integration scripts
│   │   ├── scripts/            # Python scripts for Isaac Sim
│   │   ├── config/             # Configuration files
│   │   ├── worlds/             # USD world files
│   │   ├── models/             # USD model files
│   │   ├── launch/             # Launch files
│   │   ├── params/             # Parameter files
│   │   └── maps/               # Map files
│   └── ros2_packages/          # Custom ROS2 packages
│       └── isaac_ros_bridge/   # Example ROS2 bridge package
├── build/                      # Colcon build output (git-ignored)
├── install/                    # Colcon install output (git-ignored)
├── logs/                       # Log files (git-ignored)
├── setup_workspace.sh          # Source this to configure your environment
├── build_workspace.sh          # Build all ROS2 packages
├── launch_isaac_sim.sh         # Launch Isaac Sim with ROS2 integration
├── config_paths.env            # Path configuration
└── .gitignore
\`\`\`

## Getting Started

1. **Source the workspace environment:**
   \`\`\`bash
   source setup_workspace.sh
   \`\`\`

2. **Build the ROS2 packages:**
   \`\`\`bash
   ./build_workspace.sh
   \`\`\`

3. **Launch Isaac Sim with ROS2:**
   \`\`\`bash
   ./launch_isaac_sim.sh
   \`\`\`

## Requirements

- Isaac Sim (path configured in \`config_paths.env\`)
- ROS2 (Humble / Foxy / Galactic)
- Python 3.8+
- colcon build tools

## Configuration

Edit \`config_paths.env\` or \`setup_workspace.sh\` to update:
- \`ISAAC_SIM_PATH\` – path to your Isaac Sim installation
- \`ROS2_DISTRO\` – your ROS2 distribution name
"
create_file "$README_FILE" "$README_CONTENT"

# Final summary
echo ""
print_color "blue" "========================================="
print_color "green" "✓ Workspace created successfully!"
print_color "blue" "========================================="
echo ""
print_color "yellow" "Workspace location : $WORKSPACE_PATH"
print_color "yellow" "Isaac Sim path     : $ISAAC_SIM_PATH"
echo ""
print_color "blue" "Next steps:"
echo "  1. cd $WORKSPACE_PATH"
echo "  2. source setup_workspace.sh"
echo "  3. ./build_workspace.sh"
echo "  4. ./launch_isaac_sim.sh"
echo ""
print_color "green" "Happy coding with Isaac Sim + ROS2! 🚀"
