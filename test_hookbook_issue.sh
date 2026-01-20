#!/usr/bin/env bash

# Reproduce stat errors by simulating Claude Code's socket environment

echo "Attempting to reproduce stat errors outside Claude Code..."
echo ""

# Run a subprocess that:
# 1. Redirects stderr to a process substitution (creates a socket-like FD)
# 2. Sources hookbook (sets up DEBUG trap)
# 3. Runs commands that trigger the trap
# 4. The FD closes while stat is still trying to access it

{
    # Redirect stderr through a process substitution
    # This makes /dev/fd/2 point to a pipe/socket
    exec 2> >(cat >&2)

    # Source hookbook
    source sh/hookbook.sh

    # Add hook
    test_func() { :; }
    hookbook_add_hook test_func

    # Run commands that trigger DEBUG trap
    # Each one will try to stat /dev/fd/2 which is now a pipe
    echo "Command 1" >&2
    :
    true
    echo "Command 2" >&2
    false || :
    echo "Command 3" >&2

} 2>&1

echo ""
echo "Test complete. Check for 'stat: cannot statx' errors above."
