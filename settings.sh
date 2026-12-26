# Settings of the queue. Nothing has to be changed. A variable that is set before a command wins over the value here.

# The folder with your builds. While a timing runs, quiet.sh reports programs from this folder that were started without the queue.
# Empty: CARGO_TARGET_DIR if it is set, otherwise the git checkout you are in. Example: 'C:\dev'
: "${QUEUE_BUILDS_FOLDER:=}"

# Compilers and build tools that quiet.sh reports as well, wherever they are. Names with .exe, with spaces between them.
: "${QUEUE_COMPILERS:=cargo.exe rustc.exe rust-lld.exe cl.exe link.exe clang.exe clang-cl.exe lld-link.exe gcc.exe g++.exe ninja.exe MSBuild.exe}"

# A second build starts beside the first one only while this much memory is free, in GB.
: "${QUEUE_SECOND_BUILD_GB:=24}"

# How many jobs one build uses. As it is: half of the processors. Cargo and "cmake --build" read it from the two variables below;
# give other build tools their own option, such as "make -j4".
: "${QUEUE_BUILD_JOBS:=$(( ($(nproc) + 1) / 2 ))}"
: "${CARGO_BUILD_JOBS:=$QUEUE_BUILD_JOBS}"
: "${CMAKE_BUILD_PARALLEL_LEVEL:=$QUEUE_BUILD_JOBS}"

export QUEUE_COMPILERS QUEUE_SECOND_BUILD_GB CARGO_BUILD_JOBS CMAKE_BUILD_PARALLEL_LEVEL
if [ -z "$QUEUE_BUILDS_FOLDER" ]; then QUEUE_BUILDS_FOLDER=${CARGO_TARGET_DIR:-$(git rev-parse --show-toplevel 2>/dev/null)}; fi
[ -z "$QUEUE_BUILDS_FOLDER" ] || QUEUE_BUILDS_FOLDER=$(cygpath -aw "$QUEUE_BUILDS_FOLDER"); export QUEUE_BUILDS_FOLDER
